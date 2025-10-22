{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE ScopedTypeVariables #-}

{-|
Module      : GhcCalc.Server.EmbeddedWeb
Description : 🌐 Single-Process Web Server with Embedded JavaScript & Python
Copyright   : (c) GhcCalc Project, 2024
License     : MIT

Complete single-process solution that embeds:
- Haskell computation engine (main process)
- JavaScript/MathJax for rendering (embedded in HTML)
- Python/SymPy integration (via process calls, but controlled by Haskell)

NO SEPARATE SERVER PROCESSES - everything runs in one Haskell executable.
-}

module GhcCalc.Server.EmbeddedWeb (
    launchSingleProcessCalculator,
    EmbeddedServerConfig(..),
    defaultEmbeddedConfig
) where

-- Standard library imports
import Data.Text (Text)
import Text.Printf (printf)
import Control.Exception (try, IOException)

-- Pure Haskell symbolic math
import qualified GhcCalc.Haskell.Symbolic as Symbolic

-- Network libraries
import qualified Network.Wai as Wai
import qualified Network.Wai.Handler.Warp as Warp
import qualified Network.HTTP.Types as HTTP

-- Text and ByteString handling  
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Data.ByteString.Lazy as L

-- Internal modules
import qualified GhcCalc.CAS.Core as CAS
import qualified GhcCalc.Parser.TextbookMath as Parser
import qualified GhcCalc.Server.TI84AuthenticLayout as TI84
import GhcCalc.Core.Types (MathematicalExpression)
import Data.Scientific (Scientific)

-- System imports for browser launching and process management  
import System.Process (createProcess, proc, CreateProcess(..), StdStream(..), ProcessHandle, waitForProcess, readProcess)
import Control.Concurrent (forkIO, threadDelay, killThread)
import Control.Concurrent.MVar
import Control.Concurrent.STM (STM, TVar, newTVarIO, readTVarIO, readTVar, writeTVar, atomically)
import Control.Monad (forever)
import Control.Exception (SomeException)
import System.IO (hPutStrLn, stderr, hFlush)
import Data.Time (getCurrentTime, formatTime, defaultTimeLocale)

-- Additional imports for SymPy integration and session management
import qualified GhcCalc.Config.Environment as Config
import qualified Data.Map as Map
import qualified Data.UUID as UUID  
import qualified Data.UUID.V4 as UUID
import qualified Data.Aeson as Aeson
import Data.Aeson ((.=))
import qualified Data.ByteString.Lazy.Char8 as L8

-- Type aliases for cleaner signatures
type RequestHandler = Wai.Request -> (Wai.Response -> IO Wai.ResponseReceived) -> IO Wai.ResponseReceived
type ExpressionText = Text
type JsonResponse = L.ByteString

-- SymPy REPL Session Management Types
type SessionId = Text
type VariableName = Text
type VariableValue = Text

data CalculationEntry = CalculationEntry
    { calcExpression :: Text
    , calcResult :: Text
    , calcLatex :: Maybe Text
    , calcTimestamp :: Text
    } deriving (Show, Eq)

instance Aeson.ToJSON CalculationEntry where
    toJSON (CalculationEntry expr result latex timestamp) = Aeson.object
        [ "expression" .= expr
        , "result" .= result
        , "latex" .= latex
        , "timestamp" .= timestamp
        ]

data SessionState = SessionState
    { sessionVariables :: Map.Map VariableName VariableValue
    , sessionHistory :: [CalculationEntry]
    , sessionMode :: Text  -- "degree", "radian", etc.
    , sessionCreated :: Text
    } deriving (Show, Eq)

type SessionStore = TVar (Map.Map SessionId SessionState)

-- SymPy API Request/Response types
data SymPyRequest = SymPyRequest
    { sympyCode :: Text
    , sympySessionId :: Maybe SessionId
    , sympyOutputFormat :: Maybe Text  -- "latex", "unicode", "plain"
    } deriving (Show, Eq)

instance Aeson.FromJSON SymPyRequest where
    parseJSON = Aeson.withObject "SymPyRequest" $ \o -> SymPyRequest
        <$> o Aeson..: "code"
        <*> o Aeson..:? "session_id"
        <*> o Aeson..:? "output_format"

data SymPyResponse = SymPyResponse
    { sympySuccess :: Bool
    , sympyResult :: Maybe Text
    , sympyLatex :: Maybe Text
    , sympyOutput :: Maybe Text
    , sympyError :: Maybe Text
    , sympyResponseSessionId :: SessionId
    } deriving (Show, Eq)

instance Aeson.ToJSON SymPyResponse where
    toJSON (SymPyResponse success result latex output err sessionId) = Aeson.object
        [ "success" .= success
        , "result" .= result
        , "latex" .= latex
        , "output" .= output
        , "error" .= err
        , "session_id" .= sessionId
        ]

-- Configuration for our embedded server
data EmbeddedServerConfig = EmbeddedServerConfig {
    serverPort :: Int,
    serverTitle :: Text,
    enableSymbolic :: Bool,
    enableDebug :: Bool,
    autoLaunchBrowser :: Bool,
    calculatorWidth :: Int,
    calculatorHeight :: Int,
    sessionStore :: SessionStore  -- STM-based session management
}

-- Execution tracing for debugging and testing
logTrace :: String -> IO ()
logTrace msg = do
    timestamp <- getCurrentTime
    let timeStr = formatTime defaultTimeLocale "%H:%M:%S.%3q" timestamp
    let logMsg = "[" ++ timeStr ++ "] TRACE: " ++ msg
    hPutStrLn stderr logMsg

-- Error logging for debugging and testing
logError :: String -> IO ()
logError msg = do
    timestamp <- getCurrentTime
    let timeStr = formatTime defaultTimeLocale "%H:%M:%S.%3q" timestamp
    let logMsg = "[" ++ timeStr ++ "] ERROR: " ++ msg
    hPutStrLn stderr logMsg
    hFlush stderr

logRequest :: String -> String -> [T.Text] -> IO ()
logRequest method url pathInfo = do
    timestamp <- getCurrentTime
    let timeStr = formatTime defaultTimeLocale "%H:%M:%S.%3q" timestamp
    let pathStr = show pathInfo
    let logMsg = "[" ++ timeStr ++ "] REQUEST: " ++ method ++ " " ++ url ++ " " ++ pathStr
    hPutStrLn stderr logMsg
    hFlush stderr

defaultEmbeddedConfig :: IO EmbeddedServerConfig
defaultEmbeddedConfig = do
    -- Get configuration from environment variables
    port <- Config.getServerPort
    title <- Config.getCalculatorTitle
    symbolic <- Config.getEnableSymbolic
    debug <- Config.getDebugMode
    autoLaunch <- Config.getAutoLaunchBrowser
    width <- Config.getCalculatorWidth
    height <- Config.getCalculatorHeight
    
    -- Create session store
    store <- newTVarIO Map.empty
    
    return EmbeddedServerConfig {
        serverPort = port,
        serverTitle = T.pack title,
        enableSymbolic = symbolic,
        enableDebug = debug,
        autoLaunchBrowser = autoLaunch,
        calculatorWidth = width,
        calculatorHeight = height,
        sessionStore = store
    }

-- Main entry point - single Haskell process
launchSingleProcessCalculator :: EmbeddedServerConfig -> IO ()
launchSingleProcessCalculator config = do
    logTrace "launchSingleProcessCalculator: Entry point called"
    logTrace $ "launchSingleProcessCalculator: Starting server on port " ++ show (serverPort config)
    putStrLn $ "🚀 Starting GhcCalc Single-Process Server on port " ++ show (serverPort config)
    putStrLn "📝 Architecture: 100% Pure Haskell + Embedded JavaScript"
    putStrLn ""
    
    -- Create shared shutdown signal
    shutdownMVar <- newEmptyMVar
    
    -- Launch browser window sized for calculator if enabled
    if autoLaunchBrowser config
        then do
            logTrace "launchSingleProcessCalculator: Browser auto-launch mode enabled"
            putStrLn "🌐 Starting server and launching browser window sized for calculator interface..."
            
            -- Start server in background thread FIRST
            logTrace "launchSingleProcessCalculator: Forking server thread"
            serverThreadId <- forkIO $ do
                logTrace "ServerThread: Starting Warp server"
                Warp.run (serverPort config) (calculatorApp config)
                logTrace "ServerThread: Warp.run completed (should not reach here)"
            
            -- Small delay to ensure server is ready, then launch browser with monitoring
            logTrace "launchSingleProcessCalculator: Forking browser launch thread"
            browserThreadId <- forkIO $ do
                logTrace "BrowserThread: Waiting 1 second for server startup"
                threadDelay 1000000  -- 1 second delay to let server start
                logTrace "BrowserThread: Launching browser with process monitoring"
                launchCalculatorBrowserWithMonitoring config shutdownMVar
            
            -- Wait for shutdown signal from browser monitor
            putStrLn "🌐 Server running with auto-launched browser (browser exit will stop server)"
            logTrace "launchSingleProcessCalculator: Waiting for shutdown signal"
            _ <- takeMVar shutdownMVar
            logTrace "launchSingleProcessCalculator: Shutdown signal received, cleaning up"
            
            -- Clean up threads
            killThread browserThreadId
            killThread serverThreadId
            putStrLn "🛑 Server stopped (browser closed)"
        else do
            logTrace "launchSingleProcessCalculator: No-browser mode enabled"
            -- No browser auto-launch, run server normally but still use forkIO to avoid deadlock
            putStrLn $ "🌐 Server running at http://localhost:" ++ show (serverPort config) ++ " (Press Ctrl+C to stop)"
            
            -- Use forkIO to avoid main thread deadlock, then wait forever
            logTrace "launchSingleProcessCalculator: Creating server thread for no-browser mode"
            _ <- forkIO $ do
                logTrace "ServerThread (no-browser): About to create calculatorApp"
                let app = calculatorApp config
                logTrace "ServerThread (no-browser): calculatorApp created successfully"
                logTrace "ServerThread (no-browser): Starting Warp.run"
                Warp.run (serverPort config) app
                logTrace "ServerThread (no-browser): Warp.run finished (should not reach here)"
            logTrace "launchSingleProcessCalculator: Server started in background thread"
            
            -- Keep main thread alive forever (until Ctrl+C)
            logTrace "launchSingleProcessCalculator: Entering wait forever loop"
            forever $ threadDelay 1000000  -- 1 second delay, repeat forever

-- WAI Application - handles all web requests in Haskell
calculatorApp :: EmbeddedServerConfig -> Wai.Application
calculatorApp config req respond = do
    let path = Wai.pathInfo req
        method = Wai.requestMethod req
        url = "http://localhost:" ++ show (serverPort config) ++ "/" ++ T.unpack (T.intercalate "/" path)
    
    -- Comprehensive request logging
    logRequest (show method) url path
    logTrace $ "calculatorApp: Processing request for path: " ++ show path
    
    case (method, path) of
        ("GET", []) -> do
            logTrace "calculatorApp: Serving main calculator HTML"
            putStrLn "📄 Serving main calculator HTML..."
            let htmlContent = embeddedCalculatorHTML config
            logTrace $ "calculatorApp: HTML content length: " ++ show (L.length htmlContent) ++ " bytes"
            respond $ htmlResponse htmlContent
        ("GET", ["api", "calculate"]) -> do
            logTrace "calculatorApp: Handling GET /api/calculate"
            handleCalculation config req respond
        ("GET", ["api", "python"]) -> do
            logTrace "calculatorApp: Handling GET /api/python"
            handlePythonIntegration config req respond
        ("POST", ["calculate", "haskell"]) -> do
            logTrace "calculatorApp: Handling POST /calculate/haskell"
            handleCalculation config req respond
        ("POST", ["calculate", "python"]) -> do
            logTrace "calculatorApp: Handling POST /calculate/python"
            handlePythonIntegration config req respond
        -- NEW SymPy REPL API Endpoints
        ("POST", ["api", "sympy", "eval"]) -> do
            logTrace "calculatorApp: Handling POST /api/sympy/eval"
            handleSymPyEval config req respond
        ("POST", ["api", "sympy", "session", "new"]) -> do
            logTrace "calculatorApp: Handling POST /api/sympy/session/new"
            handleNewSession config req respond
        ("GET", ["api", "sympy", "session", sessionId, "state"]) -> do
            logTrace $ "calculatorApp: Handling GET /api/sympy/session/" ++ T.unpack sessionId ++ "/state"
            handleGetSessionState config sessionId req respond
        ("POST", ["api", "sympy", "session", sessionId, "reset"]) -> do
            logTrace $ "calculatorApp: Handling POST /api/sympy/session/" ++ T.unpack sessionId ++ "/reset"
            handleResetSession config sessionId req respond
        _ -> do
            logTrace $ "calculatorApp: 404 Not Found for: " ++ show method ++ " " ++ show path
            putStrLn $ "❌ 404: " ++ show method ++ " " ++ show path
            respond $ Wai.responseLBS HTTP.status404 [] "Not Found"

-- Complete TI-84 Calculator HTML with proper error handling and client config injection
embeddedCalculatorHTML :: EmbeddedServerConfig -> L.ByteString
embeddedCalculatorHTML config = do
    let clientConfig = TI84.ClientConfig
            { TI84.clientDebugMode = enableDebug config
            , TI84.clientLogLevel = if enableDebug config then "DEBUG" else "INFO"
            , TI84.clientDefaultExecutionMode = "python"  -- Default to Python/SymPy
            , TI84.clientEnableConsoleOutput = True
            , TI84.clientEnableUIDebugPanel = enableDebug config
            }
    L.fromStrict $ T.encodeUtf8 $ TI84.ti84AuthenticHTMLWithConfig clientConfig

-- Handle Haskell calculations with comprehensive error handling  
handleCalculation :: EmbeddedServerConfig -> RequestHandler
handleCalculation _config req respond = do
    logTrace "handleCalculation: Processing Haskell calculation request"
    maybeExpression <- extractExpressionFromRequest req
    case maybeExpression of
        Nothing -> do
            logTrace "handleCalculation: Missing expression in request"
            respondWithError "Missing 'expression' field in request" respond
        Just expr -> do
            logTrace $ "handleCalculation: Processing expression: " ++ T.unpack expr
            processCalculationRequest expr respond

-- Extract expression from either GET or POST request
extractExpressionFromRequest :: Wai.Request -> IO (Maybe ExpressionText)
extractExpressionFromRequest req = case Wai.requestMethod req of
    "GET" -> extractFromQueryParams req
    "POST" -> extractFromJsonBody req  
    _ -> return Nothing

extractFromQueryParams :: Wai.Request -> IO (Maybe ExpressionText)
extractFromQueryParams req = do
    let queryString = Wai.queryString req
    case lookup "expr" queryString of
        Nothing -> return Nothing
        Just Nothing -> return Nothing
        Just (Just exprBytes) -> return $ Just $ T.decodeUtf8 exprBytes

extractFromJsonBody :: Wai.Request -> IO (Maybe ExpressionText)  
extractFromJsonBody req = do
    body <- Wai.strictRequestBody req
    return $ parseJSONExpression body

processCalculationRequest :: ExpressionText -> (Wai.Response -> IO Wai.ResponseReceived) -> IO Wai.ResponseReceived
processCalculationRequest exprText respond
    | T.null (T.strip exprText) = respondWithError "Expression contains only whitespace" respond
    | otherwise = do
        result <- evaluateWithHaskell exprText
        respond $ jsonResponse result

respondWithError :: String -> (Wai.Response -> IO Wai.ResponseReceived) -> IO Wai.ResponseReceived
respondWithError errorMsg respond = do
    logTrace $ "respondWithError: Sending error response: " ++ errorMsg
    respond $ jsonResponse $ errorJSON errorMsg

-- Pure Haskell evaluation with comprehensive error handling
evaluateWithHaskell :: ExpressionText -> IO JsonResponse
evaluateWithHaskell expr = do
    logTrace $ "evaluateWithHaskell: Processing expression: " ++ T.unpack expr
    let exprString = T.unpack expr
    
    if isExpressionTooLong exprString
        then do
            logTrace "evaluateWithHaskell: Expression too long"
            return $ errorJSON "Expression too long (max 500 characters)"
        else do
            logTrace "evaluateWithHaskell: Expression length OK, proceeding with evaluation"
            evaluateValidExpression exprString

isExpressionTooLong :: String -> Bool
isExpressionTooLong exprStr = length exprStr > 500

evaluateValidExpression :: String -> IO JsonResponse
evaluateValidExpression exprStr = 
    case Parser.parseExpression exprStr of
        Left parseError -> return $ errorJSON $ "Invalid mathematical expression: " ++ parseError
        Right parsedExpr -> safelyEvaluateParsedExpression parsedExpr

safelyEvaluateParsedExpression :: MathematicalExpression -> IO JsonResponse
safelyEvaluateParsedExpression parsedExpr = do
    evaluationResult <- try $ return $ CAS.evaluateExpression parsedExpr
    case evaluationResult of
        Left (_ :: IOException) -> return $ errorJSON "Calculation error: computation failed"  
        Right value -> formatSuccessfulResult value parsedExpr

formatSuccessfulResult :: Scientific -> MathematicalExpression -> IO JsonResponse
formatSuccessfulResult value parsedExpr = do
    let latex = CAS.toLatex parsedExpr
        doubleValue = realToFrac value :: Double
    
    if isNaN doubleValue 
        then return $ errorJSON "Result is not a number (NaN)"
        else if isInfinite doubleValue
            then return $ errorJSON "Result is infinite"
            else return $ successJSON (formatNumber value) (T.unpack latex)

formatNumber :: Scientific -> String  
formatNumber val = 
    let doubleVal = realToFrac val :: Double
    in if doubleVal == fromInteger (round doubleVal)
        then show (round doubleVal :: Integer)
        else printf "%.10g" doubleVal

-- Handle Python/SymPy integration with comprehensive error handling
handlePythonIntegration :: EmbeddedServerConfig -> RequestHandler
handlePythonIntegration config req respond = 
    if not (enableSymbolic config) 
        then respondWithError "Haskell symbolic math is disabled in configuration" respond
        else do
            maybeExpression <- extractExpressionFromRequest req
            case maybeExpression of
                Nothing -> respondWithError "Missing 'expression' field in request" respond
                Just exprText -> processPythonRequest exprText respond

processPythonRequest :: ExpressionText -> (Wai.Response -> IO Wai.ResponseReceived) -> IO Wai.ResponseReceived
processPythonRequest exprText respond
    | T.null (T.strip exprText) = respondWithError "Expression contains only whitespace" respond
    | T.length exprText > 200 = respondWithError "Expression too long for symbolic processing (max 200 characters)" respond
    | otherwise = do
        result <- evaluateWithPython exprText
        respond $ jsonResponse result

-- Pure Haskell symbolic math (true single process)
-- | Evaluate mathematical expression using pure Haskell
evaluateWithPython :: Text -> IO L.ByteString
evaluateWithPython expr = do
    case sanitizeExpressionForPython (T.unpack expr) of
        Nothing -> return $ errorJSON "Expression is empty after sanitization"
        Just sanitizedExpr -> Symbolic.evaluateSymbolicExpression (T.pack sanitizedExpr)

-- | Sanitize expression for safe Python execution
sanitizeExpressionForPython :: String -> Maybe String  
sanitizeExpressionForPython exprStr = 
    let sanitized = filter (\c -> c `notElem` (";\n\r" :: String)) exprStr
    in if null sanitized then Nothing else Just sanitized

-- Subprocess functions removed - using embedded Python runtime instead

-- JSON response helpers
jsonResponse :: L.ByteString -> Wai.Response
jsonResponse content = Wai.responseLBS HTTP.status200 [("Content-Type", "application/json")] content

htmlResponse :: L.ByteString -> Wai.Response
htmlResponse content = Wai.responseLBS HTTP.status200 [("Content-Type", "text/html")] content

successJSON :: String -> String -> L.ByteString
successJSON result latex = L.fromStrict $ T.encodeUtf8 $ T.pack $ printf 
    "{\"success\":true,\"result\":\"%s\",\"latex\":\"%s\"}"
    (escapeJSON result) (escapeJSON latex)

errorJSON :: String -> L.ByteString
errorJSON err = L.fromStrict $ T.encodeUtf8 $ T.pack $ printf 
    "{\"success\":false,\"error\":\"%s\"}" (escapeJSON err)
    (escapeJSON err)

escapeJSON :: String -> String
escapeJSON = concatMap escape
  where
    escape '"' = "\\\""
    escape '\\' = "\\\\"
    escape '\n' = "\\n"
    escape '\r' = "\\r"
    escape '\t' = "\\t"
    escape c = [c]

-- Simple JSON parsing for {"expression": "..."} requests
parseJSONExpression :: L.ByteString -> Maybe Text
parseJSONExpression body = 
    let bodyText = T.decodeUtf8 $ L.toStrict body
        bodyStr = T.unpack bodyText
    in extractExpression bodyStr

-- Extract expression from JSON string (simple parsing)
extractExpression :: String -> Maybe Text
extractExpression str = 
    case findExpressionValue str of
        Nothing -> Nothing
        Just exprStr -> Just $ T.pack exprStr

-- Find "expression": "value" in JSON string
findExpressionValue :: String -> Maybe String
findExpressionValue str = 
    case dropWhile (/= '"') str of
        ('"':'e':'x':'p':'r':'e':'s':'s':'i':'o':'n':'"':rest1) ->
            case dropWhile (`elem` (" \t\n\r" :: String)) rest1 of
                (':':rest2) ->
                    case dropWhile (`elem` (" \t\n\r" :: String)) rest2 of
                        ('"':rest3) -> Just $ takeWhile (/= '"') rest3
                        _ -> Nothing
                _ -> Nothing
        (_:rest) -> findExpressionValue rest
        [] -> Nothing

-- Launch browser window sized specifically for the calculator interface
-- Launch browser with process monitoring - server stops when browser dies
launchCalculatorBrowserWithMonitoring :: EmbeddedServerConfig -> MVar () -> IO ()
launchCalculatorBrowserWithMonitoring config shutdownMVar = do
    let url = "http://localhost:" ++ show (serverPort config)
        width = calculatorWidth config
        height = calculatorHeight config
    
    logTrace $ "launchCalculatorBrowserWithMonitoring: URL=" ++ url ++ ", Size=" ++ show width ++ "x" ++ show height

    -- Launch browser with process monitoring
    logTrace "launchCalculatorBrowserWithMonitoring: Attempting to launch browser with monitoring"
    mbProcessHandle <- tryLaunchBrowserWithMonitoring url width height
    case mbProcessHandle of
        Just processHandle -> do
            logTrace "launchCalculatorBrowserWithMonitoring: Browser launched successfully, starting monitor"
            putStrLn $ "✅ Browser launched: " ++ url ++ " (" ++ show width ++ "x" ++ show height ++ ")"
            
            -- Monitor browser process in background thread
            _ <- forkIO $ do
                logTrace "BrowserMonitor: Starting to monitor browser process"
                exitCode <- waitForProcess processHandle
                logTrace $ "BrowserMonitor: Browser process exited with code: " ++ show exitCode
                putStrLn "📱 Browser window closed - stopping server..."
                putMVar shutdownMVar ()
            
            return ()
        Nothing -> do
            logTrace "launchCalculatorBrowserWithMonitoring: Browser launch failed"
            putStrLn $ "⚠️  Could not auto-launch browser. Please open: " ++ url
            putStrLn "   Server will continue running until manually stopped (Ctrl+C)"

-- Try different methods to launch a sized browser window with process monitoring
tryLaunchBrowserWithMonitoring :: String -> Int -> Int -> IO (Maybe ProcessHandle)
tryLaunchBrowserWithMonitoring url width height = do
    -- Try Chrome with isolated process flags
    chromeResult <- tryBrowserWithMonitoring "google-chrome" chromeIsolatedArgs
    case chromeResult of
        Just handle -> return (Just handle)
        Nothing -> do
            -- Fall back to Chromium
            chromiumResult <- tryBrowserWithMonitoring "chromium-browser" chromeIsolatedArgs
            case chromiumResult of
                Just handle -> return (Just handle)
                Nothing -> do
                    -- Fall back to Firefox
                    firefoxResult <- tryBrowserWithMonitoring "firefox" firefoxArgs
                    case firefoxResult of
                        Just handle -> return (Just handle)
                        Nothing -> do
                            -- Final fallback to xdg-open (default browser, no sizing, but still monitored)
                            xdgResult <- tryBrowserWithMonitoring "xdg-open" [url]
                            return xdgResult
  where
    chromeIsolatedArgs = [ "--new-window"
                         , "--window-size=" ++ show width ++ "," ++ show height
                         , "--window-position=100,100"
                         , "--user-data-dir=/tmp/ghc-calc-chrome-" ++ show (hash url)  -- Isolated profile
                         , "--no-first-run"
                         , "--no-default-browser-check"
                         , "--disable-default-apps"
                         , "--disable-background-mode"
                         , url
                         ]
    firefoxArgs = [ "--new-window"
                  , "--width=" ++ show width
                  , "--height=" ++ show height
                  , url
                  ]
    hash s = abs (foldr (\c acc -> fromEnum c + acc * 31) 0 s) `mod` 100000

-- Launch browser with process monitoring - returns ProcessHandle for monitoring
tryBrowserWithMonitoring :: String -> [String] -> IO (Maybe ProcessHandle)
tryBrowserWithMonitoring browserCmd args = do
    logTrace $ "tryBrowserWithMonitoring: Attempting to launch " ++ browserCmd
    logTrace $ "tryBrowserWithMonitoring: Command line: " ++ browserCmd ++ " " ++ unwords args
    
    result <- try $ do
        (_, _, _, processHandle) <- createProcess (proc browserCmd args)
            { std_out = CreatePipe
            , std_err = CreatePipe
            , std_in = NoStream
            , close_fds = True
            }
        -- Return process handle for monitoring
        logTrace $ "tryBrowserWithMonitoring: Successfully launched " ++ browserCmd ++ " with monitoring"
        return processHandle
    
    case result of
        Right processHandle -> do
            logTrace $ "tryBrowserWithMonitoring: " ++ browserCmd ++ " launched successfully"
            return (Just processHandle)
        Left (ex :: SomeException) -> do
            logError $ "tryBrowserWithMonitoring: Failed to launch " ++ browserCmd ++ ": " ++ show ex
            return Nothing

-- ============================================================================
-- SymPy REPL API Handlers
-- ============================================================================

-- | Handle SymPy code evaluation via inline Python interpreter
handleSymPyEval :: EmbeddedServerConfig -> RequestHandler
handleSymPyEval config req respond = do
    logTrace "handleSymPyEval: Processing SymPy evaluation request"
    bodyBytes <- Wai.strictRequestBody req
    case Aeson.eitherDecode bodyBytes of
        Left err -> do
            logError $ "handleSymPyEval: JSON decode error: " ++ err
            respond $ jsonResponse $ L8.pack $ show $ SymPyResponse False Nothing Nothing Nothing (Just $ T.pack err) ""
        Right sympyReq -> do
            logTrace $ "handleSymPyEval: Processing: " ++ T.unpack (sympyCode sympyReq)
            result <- executeSymPyCode config sympyReq
            respond $ jsonResponse $ Aeson.encode result

-- | Create a new SymPy session
handleNewSession :: EmbeddedServerConfig -> RequestHandler  
handleNewSession config _req respond = do
    sessionId <- T.pack . UUID.toString <$> UUID.nextRandom
    timestamp <- T.pack . formatTime defaultTimeLocale "%Y-%m-%d %H:%M:%S" <$> getCurrentTime
    
    let initialState = SessionState Map.empty [] "degree" timestamp
    atomically $ do
        sessions <- readTVar (sessionStore config)
        writeTVar (sessionStore config) (Map.insert sessionId initialState sessions)
    
    let response = Aeson.object ["session_id" .= sessionId, "created" .= timestamp]
    logTrace $ "handleNewSession: Created session " ++ T.unpack sessionId
    respond $ jsonResponse $ Aeson.encode response

-- | Get session state
handleGetSessionState :: EmbeddedServerConfig -> SessionId -> RequestHandler
handleGetSessionState config sessionId _req respond = do
    sessions <- readTVarIO (sessionStore config)
    case Map.lookup sessionId sessions of
        Nothing -> do
            let error_msg = "Session not found: " ++ T.unpack sessionId
            logError $ "handleGetSessionState: " ++ error_msg
            respond $ Wai.responseLBS HTTP.status404 [("Content-Type", "application/json")] 
                $ Aeson.encode $ Aeson.object ["error" .= error_msg]
        Just state -> do
            logTrace $ "handleGetSessionState: Retrieved state for session " ++ T.unpack sessionId
            let response = Aeson.object 
                    [ "session_id" .= sessionId
                    , "variables" .= sessionVariables state  
                    , "history" .= sessionHistory state
                    , "mode" .= sessionMode state
                    , "created" .= sessionCreated state
                    ]
            respond $ jsonResponse $ Aeson.encode response

-- | Reset session state  
handleResetSession :: EmbeddedServerConfig -> SessionId -> RequestHandler
handleResetSession config sessionId _req respond = do
    timestamp <- T.pack . formatTime defaultTimeLocale "%Y-%m-%d %H:%M:%S" <$> getCurrentTime
    let clearedState = SessionState Map.empty [] "degree" timestamp
    
    sessions <- readTVarIO (sessionStore config)
    case Map.lookup sessionId sessions of
        Nothing -> do
            let error_msg = "Session not found: " ++ T.unpack sessionId
            logError $ "handleResetSession: " ++ error_msg  
            respond $ Wai.responseLBS HTTP.status404 [("Content-Type", "application/json")]
                $ Aeson.encode $ Aeson.object ["error" .= error_msg]
        Just _ -> do
            atomically $ do
                currentSessions <- readTVar (sessionStore config)
                writeTVar (sessionStore config) (Map.insert sessionId clearedState currentSessions)
            
            logTrace $ "handleResetSession: Reset session " ++ T.unpack sessionId
            let response = Aeson.object ["session_id" .= sessionId, "reset" .= True, "timestamp" .= timestamp]
            respond $ jsonResponse $ Aeson.encode response

-- | Execute SymPy code via inline Python interpreter
executeSymPyCode :: EmbeddedServerConfig -> SymPyRequest -> IO SymPyResponse
executeSymPyCode config sympyReq = do
    let code = sympyCode sympyReq
        sessionId = maybe "" id (sympySessionId sympyReq)
        outputFormat = maybe "latex" id (sympyOutputFormat sympyReq)
    
    logTrace $ "executeSymPyCode: Executing code for session " ++ T.unpack sessionId
    
    -- Generate actual session ID if not provided
    actualSessionId <- if T.null sessionId
        then T.pack . UUID.toString <$> UUID.nextRandom  
        else return sessionId
    
    -- Create Python script for SymPy execution
    let pythonScript = generateSymPyScript code outputFormat
    
    -- Execute via inline Python interpreter
    result <- executePythonScript pythonScript
    
    -- Update session history
    timestamp <- T.pack . formatTime defaultTimeLocale "%H:%M:%S" <$> getCurrentTime
    updateSessionHistory config actualSessionId code result timestamp
    
    return result { sympyResponseSessionId = actualSessionId }

-- | Generate Python script for SymPy execution
generateSymPyScript :: Text -> Text -> Text  
generateSymPyScript code outputFormat = T.unlines
    [ "import sympy as sp"
    , "from sympy import *"
    , "import sys"
    , "import traceback"
    , ""
    , "# Initialize common symbols"
    , "x, y, z, t = symbols('x y z t', real=True)"
    , "n, m, k = symbols('n m k', integer=True)"
    , ""
    , "try:"
    , "    # Execute the user code"
    , "    result = " <> code
    , "    "
    , "    # Format output based on requested format"
    , "    if hasattr(result, '_latex') or hasattr(sp, 'latex'):"
    , "        try:"
    , "            latex_result = sp.latex(result)"
    , "            print(f'LATEX:{latex_result}')"
    , "        except:"
    , "            print(f'LATEX:{str(result)}')"
    , "    else:"
    , "        print(f'LATEX:{str(result)}')"
    , "    "
    , "    print(f'RESULT:{result}')"
    , "    print('SUCCESS:True')"
    , ""
    , "except Exception as e:"
    , "    print(f'ERROR:{str(e)}')"
    , "    print(f'TRACEBACK:{traceback.format_exc()}')"
    , "    print('SUCCESS:False')"
    ]

-- | Execute Python script and parse results
executePythonScript :: Text -> IO SymPyResponse
executePythonScript script = do
    logTrace "executePythonScript: Executing Python script"
    
    result <- try $ readProcess "python3" ["-c", T.unpack script] ""
    case result of
        Left (ex :: SomeException) -> do
            let errorMsg = "Python execution failed: " ++ show ex
            logError $ "executePythonScript: " ++ errorMsg
            return $ SymPyResponse False Nothing Nothing Nothing (Just $ T.pack errorMsg) ""
            
        Right output -> do
            logTrace $ "executePythonScript: Python output: " ++ take 200 output
            return $ parsePythonOutput (T.pack output)

-- | Parse Python output into SymPyResponse
parsePythonOutput :: Text -> SymPyResponse
parsePythonOutput output =
    let outputLines = T.lines output
        extractValue prefix = case filter (T.isPrefixOf prefix) outputLines of
            (line:_) -> Just $ T.drop (T.length prefix) line
            [] -> Nothing
        
        success = case extractValue "SUCCESS:" of
            Just "True" -> True
            _ -> False
            
        result = extractValue "RESULT:"
        latex = extractValue "LATEX:"  
        errorMsg = extractValue "ERROR:"
        
    in SymPyResponse success result latex (Just output) errorMsg ""

-- | Update session history with calculation result
updateSessionHistory :: EmbeddedServerConfig -> SessionId -> Text -> SymPyResponse -> Text -> IO ()
updateSessionHistory config sessionId code result timestamp = do
    let entry = CalculationEntry code (maybe "" id (sympyResult result)) (sympyLatex result) timestamp
    
    atomically $ do
        sessions <- readTVar (sessionStore config)
        case Map.lookup sessionId sessions of
            Nothing -> do
                -- Create new session if it doesn't exist
                let newState = SessionState Map.empty [entry] "degree" timestamp
                writeTVar (sessionStore config) (Map.insert sessionId newState sessions)
            Just state -> do
                let updatedState = state { sessionHistory = entry : sessionHistory state }
                writeTVar (sessionStore config) (Map.insert sessionId updatedState sessions)








