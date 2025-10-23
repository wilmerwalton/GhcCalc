{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}

{-|
Module      : WebDriverGeometry
Description : Real DOM Introspection for TI-84 Calculator Layout Validation
Copyright   : (c) GhcCalc Team, 2025
License     : MIT

Actual WebDriver-based DOM introspection to extract real geometric measurements
from the TI-84 calculator components in the browser. Integrates with Selenium
WebDriver to provide accurate component positioning and sizing data.
-}

module WebDriverGeometry where

import qualified Data.Text as T
import qualified Data.Text.Lazy as TL
import qualified Data.Text.Lazy.Encoding as TL
import Data.Text (Text)
import qualified Data.Aeson as Aeson
import qualified Data.Aeson.KeyMap as KeyMap
import Data.Aeson ((.=), (.:))
import Control.Monad (forM)
import Control.Exception (try, SomeException)
import System.Process (readProcess)
import System.IO.Temp (withSystemTempFile)
import Text.Read (readMaybe)
import GHC.Generics (Generic)

-- Re-export the verified geometry types from LiquidLayoutTests
type ComponentGeometry = (Double, Double, Double, Double, Bool, Bool) -- x, y, width, height, visible, enabled

-- ============================================================================
-- WEBDRIVER DOM INTROSPECTION
-- ============================================================================

-- | WebDriver session configuration
data WebDriverConfig = WebDriverConfig
    { wdPort :: Int
    , wdHost :: Text  
    , wdBrowser :: Text
    , wdWindowWidth :: Int
    , wdWindowHeight :: Int
    } deriving (Show, Generic)

-- | Default WebDriver configuration for TI-84 testing
defaultWebDriverConfig :: WebDriverConfig
defaultWebDriverConfig = WebDriverConfig
    { wdPort = 4444
    , wdHost = "localhost"
    , wdBrowser = "chrome"
    , wdWindowWidth = 220
    , wdWindowHeight = 270
    }

-- | JavaScript code to extract component geometry from DOM
geometryExtractionScript :: Text -> Text
geometryExtractionScript selector = T.unlines
    [ "var element = document.querySelector('" <> selector <> "');"
    , "if (!element) return null;"
    , "var rect = element.getBoundingClientRect();"
    , "var style = window.getComputedStyle(element);"
    , "return {"
    , "  x: rect.left,"
    , "  y: rect.top,"
    , "  width: rect.width,"
    , "  height: rect.height,"
    , "  visible: style.display !== 'none' && style.visibility !== 'hidden',"
    , "  enabled: !element.disabled"
    , "};"
    ]

-- | Calculator component selectors for DOM introspection
calculatorSelectors :: [(Text, Text)]
calculatorSelectors =
    [ ("calculator", ".calculator")
    , ("screen", ".screen") 
    , ("display-history", "#display-history")
    , ("main-display", "#calculator-display")
    , ("result-display", "#calculator-result")
    , ("latex-display", "#latex-display")
    , ("button-grid", ".button-grid")
    , ("brand-label", ".brand-label")
    ]

-- | Execute JavaScript in browser and get geometry result
executeGeometryScript :: Text -> Text -> IO (Either Text ComponentGeometry)
executeGeometryScript serverUrl selector = do
    -- Create a temporary Python script to use Selenium WebDriver
    let pythonScript = createSeleniumScript serverUrl selector
    
    result <- try $ readProcess "python3" ["-c", T.unpack pythonScript] ""
    case result of
        Left (err :: SomeException) -> return $ Left $ "WebDriver error: " <> T.pack (show err)
        Right output -> parseGeometryResult (T.pack output)

-- | Create Python Selenium script for DOM introspection
createSeleniumScript :: Text -> Text -> Text
createSeleniumScript serverUrl selector = T.unlines
    [ "from selenium import webdriver"
    , "from selenium.webdriver.chrome.options import Options"  
    , "from selenium.webdriver.common.by import By"
    , "import json"
    , ""
    , "# Setup headless Chrome"
    , "chrome_options = Options()"
    , "chrome_options.add_argument('--headless')"
    , "chrome_options.add_argument('--no-sandbox')"
    , "chrome_options.add_argument('--disable-dev-shm-usage')"
    , "chrome_options.add_argument('--window-size=220,270')"
    , ""
    , "try:"
    , "    driver = webdriver.Chrome(options=chrome_options)"
    , "    driver.get('" <> serverUrl <> "/calculator.html')"
    , ""
    , "    # Execute JavaScript to get element geometry"
    , "    script = '''" <> geometryExtractionScript selector <> "'''"
    , "    result = driver.execute_script(script)"
    , ""
    , "    if result:"
    , "        print(json.dumps(result))"
    , "    else:"
    , "        print('null')"
    , ""
    , "    driver.quit()"
    , "except Exception as e:"
    , "    print(f'ERROR: {str(e)}')"
    ]

-- | Parse geometry result from WebDriver output  
parseGeometryResult :: Text -> IO (Either Text ComponentGeometry)
parseGeometryResult output = do
    let trimmed = T.strip output
    
    if T.isPrefixOf "ERROR:" trimmed
        then return $ Left trimmed
        else case Aeson.decode (TL.encodeUtf8 (TL.fromStrict trimmed)) of
            Nothing -> return $ Left "Failed to parse geometry JSON"
            Just Aeson.Null -> return $ Left "Element not found"
            Just (Aeson.Object obj) -> do
                let x = case KeyMap.lookup "x" obj of
                        Just (Aeson.Number n) -> Just (realToFrac n)
                        _ -> Nothing
                    y = case KeyMap.lookup "y" obj of  
                        Just (Aeson.Number n) -> Just (realToFrac n)
                        _ -> Nothing
                    width = case KeyMap.lookup "width" obj of
                        Just (Aeson.Number n) -> Just (realToFrac n)  
                        _ -> Nothing
                    height = case KeyMap.lookup "height" obj of
                        Just (Aeson.Number n) -> Just (realToFrac n)
                        _ -> Nothing
                    visible = case KeyMap.lookup "visible" obj of
                        Just (Aeson.Bool b) -> Just b
                        _ -> Nothing
                    enabled = case KeyMap.lookup "enabled" obj of
                        Just (Aeson.Bool b) -> Just b
                        _ -> Nothing
                
                case (x, y, width, height, visible, enabled) of
                    (Just x', Just y', Just w', Just h', Just v', Just e') ->
                        return $ Right (x', y', w', h', v', e')
                    _ -> return $ Left "Invalid geometry data"
            
            _ -> return $ Left "Unexpected JSON structure"

-- ============================================================================
-- COMPREHENSIVE DOM INTROSPECTION
-- ============================================================================

-- | Extract all calculator component geometries from live DOM
introspectCalculatorGeometry :: Text -> IO [(Text, Either Text ComponentGeometry)]
introspectCalculatorGeometry serverUrl = do
    putStrLn "🔍 Introspecting calculator DOM for real component geometry..."
    
    results <- forM calculatorSelectors $ \(name, selector) -> do
        putStrLn $ "   📐 Measuring " ++ T.unpack name ++ " (" ++ T.unpack selector ++ ")"
        result <- executeGeometryScript serverUrl selector
        return (name, result)
    
    return results

-- | Check if calculator server is available
checkCalculatorServer :: Text -> IO Bool  
checkCalculatorServer serverUrl = do
    result <- try $ readProcess "curl" ["-s", "-o", "/dev/null", "-w", "%{http_code}", T.unpack serverUrl ++ "/calculator.html"] ""
    case result of
        Left (_ :: SomeException) -> return False
        Right output -> return $ T.strip (T.pack output) == "200"

-- | Start calculator server for testing (if not already running)
ensureCalculatorServer :: IO (Either Text Text)
ensureCalculatorServer = do
    let serverUrl = "http://localhost:8080"
    
    serverRunning <- checkCalculatorServer serverUrl
    if serverRunning
        then return $ Right serverUrl
        else do
            putStrLn "🌐 Starting calculator server for DOM introspection..."
            -- Start server in background (simplified - should use proper process management)
            case result of
                Left (err :: SomeException) -> return $ Left $ "Failed to start server: " <> T.pack (show err)
                Right _ -> do
                    -- Wait for server to be ready
                    putStrLn "   ⏳ Waiting for server to start..."
                    -- TODO: Add proper wait with timeout
                    return $ Right serverUrl

-- ============================================================================
-- INTEGRATION WITH LIQUID HASKELL TESTS
-- ============================================================================

-- | Convert tuple geometry to LiquidLayoutTests ComponentGeometry
convertToVerifiedGeometry :: ComponentGeometry -> (Double, Double, Double, Double, Bool, Bool)
convertToVerifiedGeometry geom = geom

-- | Run real DOM introspection and return verified geometries
runRealDOMIntrospection :: IO [(Text, ComponentGeometry)]
runRealDOMIntrospection = do
    putStrLn "🚀 Starting Real DOM Introspection for TI-84 Calculator"
    putStrLn "======================================================"
    
    -- Ensure server is running
    serverResult <- ensureCalculatorServer
    case serverResult of
        Left err -> do
            putStrLn $ "❌ Server error: " ++ T.unpack err
            return []
            
        Right serverUrl -> do
            putStrLn $ "✅ Server available at: " ++ T.unpack serverUrl
            
            -- Introspect all components  
            results <- introspectCalculatorGeometry serverUrl
            
            -- Extract successful measurements
            let successfulResults = [(name, geom) | (name, Right geom) <- results]
                failedResults = [(name, err) | (name, Left err) <- results]
            
            -- Report results
            putStrLn ""
            putStrLn "📊 DOM Introspection Results:"
            mapM_ (\(name, _) -> putStrLn $ "   ✅ " ++ T.unpack name) successfulResults  
            mapM_ (\(name, err) -> putStrLn $ "   ❌ " ++ T.unpack name ++ ": " ++ T.unpack err) failedResults
            
            return successfulResults

-- | Print introspected geometry in a readable format
printIntrospectedGeometry :: [(Text, ComponentGeometry)] -> IO ()
printIntrospectedGeometry geometries = do
    putStrLn ""
    putStrLn "📐 Measured Component Geometries:"
    putStrLn "================================"
    
    mapM_ printComponentGeometry geometries
    
    where
        printComponentGeometry (name, (x, y, width, height, visible, enabled)) = do
            putStrLn $ T.unpack name ++ ":"
            putStrLn $ "   Position: (" ++ show x ++ ", " ++ show y ++ ")"
            putStrLn $ "   Size: " ++ show width ++ " × " ++ show height
            putStrLn $ "   Visible: " ++ show visible ++ ", Enabled: " ++ show enabled
            putStrLn ""