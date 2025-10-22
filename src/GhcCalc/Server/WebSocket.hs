{-# LANGUAGE OverloadedStrings #-}
module GhcCalc.Server.WebSocket where

import qualified Network.WebSockets as WS
import qualified Network.Wai.Handler.WebSockets as WaiWS
import qualified Data.Text as T
import qualified Network.Wai as Wai

-- Import shared types
import GhcCalc.Server.Types

-- Simple logging functions  
logTrace :: String -> IO ()
logTrace msg = putStrLn $ "[TRACE WebSocket] " ++ msg

logError :: String -> IO ()
logError msg = putStrLn $ "[ERROR WebSocket] " ++ msg

-- WebSocket application handler (simplified)
wsApplication :: EmbeddedServerConfig -> WS.ServerApp
wsApplication _config pending = do
    logTrace "WebSocket: New connection request"
    conn <- WS.acceptRequest pending
    logTrace "WebSocket: Connection accepted"
    
    -- Send welcome message
    WS.sendTextData conn ("{\"type\":\"connected\",\"message\":\"WebSocket calculator ready\"}" :: T.Text)
    
    -- Handle messages in a simple loop
    handleMessages conn
  where
    handleMessages conn = do
        msgData <- WS.receiveData conn
        logTrace $ "WebSocket: Received message: " ++ T.unpack msgData
        
        -- Echo back for testing
        WS.sendTextData conn ("{\"type\":\"echo\",\"message\":\"Server received message\"}" :: T.Text)
        
        -- Continue handling
        handleMessages conn

-- WebSocket integration for WAI application
integrateWebSocket :: EmbeddedServerConfig -> Wai.Application -> Wai.Application  
integrateWebSocket config fallbackApp = 
    WaiWS.websocketsOr WS.defaultConnectionOptions (wsApplication config) fallbackApp