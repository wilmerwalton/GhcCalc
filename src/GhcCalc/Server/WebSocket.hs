{-# LANGUAGE OverloadedStrings #-}
module GhcCalc.Server.WebSocket where

import qualified Network.WebSockets as WS
import qualified Data.Aeson as Aeson
import qualified Data.Text as T
import qualified Data.ByteString.Lazy as L8
import Control.Concurrent (forkIO)
import Control.Exception (finally)
import Data.IORef
import qualified Data.Map as Map

-- Example WebSocket integration for GhcCalc
-- This shows how WebSocket could be integrated with the existing server

-- WebSocket message types for calculator operations
data WSMessage
  = SymPyEvalMessage 
    { msgId :: T.Text
    , msgCode :: T.Text
    , msgSessionId :: Maybe T.Text
    , msgOutputFormat :: Maybe T.Text
    }
  | SessionNewMessage
    { msgId :: T.Text
    }
  | SessionStateMessage
    { msgId :: T.Text
    , msgSessionId :: T.Text
    }
  | ProgressUpdate
    { msgId :: T.Text
    , msgProgress :: Int
    , msgMessage :: T.Text
    }
  deriving (Show, Eq)

-- WebSocket response types
data WSResponse
  = SymPyResultResponse
    { respId :: T.Text
    , respSuccess :: Bool
    , respResult :: Maybe T.Text
    , respLatex :: Maybe T.Text
    , respError :: Maybe T.Text
    , respSessionId :: T.Text
    }
  | ProgressResponse
    { respId :: T.Text
    , respProgress :: Int
    , respMessage :: T.Text
    }
  | ErrorResponse
    { respId :: T.Text
    , respError :: T.Text
    }
  deriving (Show, Eq)

-- WebSocket application handler
wsApplication :: EmbeddedServerConfig -> WS.ServerApp
wsApplication config pending = do
    conn <- WS.acceptRequest pending
    putStrLn "WebSocket connection established"
    
    -- Send welcome message
    WS.sendTextData conn $ Aeson.encode $ ProgressResponse "welcome" 0 "Calculator ready"
    
    -- Handle messages until connection closes
    finally (handleMessages config conn) (putStrLn "WebSocket connection closed")

-- Main message handling loop
handleMessages :: EmbeddedServerConfig -> WS.Connection -> IO ()
handleMessages config conn = do
    msg <- WS.receiveData conn
    case Aeson.eitherDecode msg of
        Left err -> do
            putStrLn $ "WebSocket JSON decode error: " ++ err
            let errorResp = ErrorResponse "unknown" (T.pack err)
            WS.sendTextData conn $ Aeson.encode errorResp
        Right wsMsg -> do
            -- Process message and send response
            response <- processWSMessage config wsMsg
            WS.sendTextData conn $ Aeson.encode response
    
    -- Continue handling messages
    handleMessages config conn

-- Process individual WebSocket messages
processWSMessage :: EmbeddedServerConfig -> WSMessage -> IO WSResponse
processWSMessage config (SymPyEvalMessage msgId code sessionId outputFormat) = do
    putStrLn $ "Processing SymPy evaluation: " ++ T.unpack code
    
    -- Send progress update for long operations
    -- (This would be sent via a separate thread in real implementation)
    
    -- Create SymPy request from WebSocket message
    let sympyReq = SymPyRequest 
            { sympyCode = code
            , sympySessionId = sessionId
            , sympyOutputFormat = outputFormat
            }
    
    -- Execute using existing SymPy infrastructure
    sympyResp <- executeSymPyCode config sympyReq
    
    -- Convert to WebSocket response
    return $ SymPyResultResponse
        { respId = msgId
        , respSuccess = sympySuccess sympyResp
        , respResult = sympyResult sympyResp
        , respLatex = sympyLatex sympyResp
        , respError = sympyError sympyResp
        , respSessionId = sympyResponseSessionId sympyResp
        }

processWSMessage config (SessionNewMessage msgId) = do
    putStrLn "Creating new WebSocket session"
    -- Create new session using existing session management
    sessionId <- T.pack . UUID.toString <$> UUID.nextRandom
    timestamp <- T.pack . formatTime defaultTimeLocale "%H:%M:%S" <$> getCurrentTime
    
    let newSession = SessionState Map.empty [] "degree" timestamp
    
    -- Store session in STM
    atomically $ do
        sessions <- readTVar (sessionStore config)
        writeTVar (sessionStore config) (Map.insert sessionId newSession sessions)
    
    return $ SymPyResultResponse msgId True (Just sessionId) Nothing Nothing sessionId

processWSMessage config (SessionStateMessage msgId sessionId) = do
    putStrLn $ "Getting session state: " ++ T.unpack sessionId
    -- Get session state using existing session management
    sessions <- readTVarIO (sessionStore config)
    case Map.lookup sessionId sessions of
        Nothing -> return $ ErrorResponse msgId "Session not found"
        Just sessionState -> do
            let stateJson = Aeson.encode sessionState
            return $ SymPyResultResponse msgId True (Just $ T.decodeUtf8 $ L8.toStrict stateJson) Nothing Nothing sessionId

-- JSON instances for WebSocket messages
instance Aeson.FromJSON WSMessage where
    parseJSON = Aeson.withObject "WSMessage" $ \o -> do
        msgType <- o Aeson..: "type"
        case (msgType :: T.Text) of
            "sympy_eval" -> SymPyEvalMessage
                <$> o Aeson..: "id"
                <*> o Aeson..: "code"  
                <*> o Aeson..:? "session_id"
                <*> o Aeson..:? "output_format"
            "session_new" -> SessionNewMessage
                <$> o Aeson..: "id"
            "session_state" -> SessionStateMessage
                <$> o Aeson..: "id"
                <*> o Aeson..: "session_id"
            _ -> fail $ "Unknown message type: " ++ T.unpack msgType

instance Aeson.ToJSON WSResponse where
    toJSON (SymPyResultResponse respId success result latex err sessionId) = Aeson.object
        [ "type" .= ("result" :: T.Text)
        , "id" .= respId
        , "success" .= success
        , "result" .= result
        , "latex" .= latex  
        , "error" .= err
        , "session_id" .= sessionId
        ]
    toJSON (ProgressResponse respId progress message) = Aeson.object
        [ "type" .= ("progress" :: T.Text)
        , "id" .= respId
        , "progress" .= progress
        , "message" .= message
        ]
    toJSON (ErrorResponse respId err) = Aeson.object
        [ "type" .= ("error" :: T.Text)
        , "id" .= respId
        , "error" .= err
        ]

-- Integration with existing server
-- This would be added to the main server application
integrateWebSocket :: EmbeddedServerConfig -> Wai.Application -> Wai.Application  
integrateWebSocket config fallbackApp req respond =
    case Wai.pathInfo req of
        ["ws", "calculator"] -> do
            -- Upgrade HTTP connection to WebSocket
            WS.websocketsOr WS.defaultConnectionOptions (wsApplication config) fallbackApp req respond
        _ -> fallbackApp req respond

-- Client-side JavaScript example for reference
{-
const ws = new WebSocket('ws://localhost:8080/ws/calculator');

// Send SymPy evaluation
ws.send(JSON.stringify({
    type: 'sympy_eval',
    id: 'calc_' + Date.now(),
    code: 'expand((x+1)**2)',
    output_format: 'latex'
}));

// Handle responses
ws.onmessage = (event) => {
    const response = JSON.parse(event.data);
    switch(response.type) {
        case 'result':
            updateCalculatorDisplay(response);
            break;
        case 'progress':
            updateProgressBar(response.progress, response.message);
            break;
        case 'error':
            showError(response.error);
            break;
    }
};
-}