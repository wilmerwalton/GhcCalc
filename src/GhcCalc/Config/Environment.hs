{-|
Module      : GhcCalc.Config.Environment
Description : Centralized configuration system with environment variable support
Copyright   : (c) 2024 GhcCalc Project
License     : MIT

=== 🔧 Centralized Configuration Management

This module provides a unified configuration system that:

* 📋 Centralizes all application flags and settings
* 🌍 Supports environment variables with sensible defaults
* 🔄 Provides clean getEnv function access throughout the codebase
* 📝 Self-documenting configuration with clear descriptions

Environment Variables:
* GHCCALC_PORT - Server port (default: 8080)
* GHCCALC_AUTO_LAUNCH_BROWSER - Auto-launch browser (default: true)
* GHCCALC_CLI_MODE - CLI mode enabled (default: false)  
* GHCCALC_WEB_MODE - Web mode enabled (default: true)
* GHCCALC_DEBUG_MODE - Debug logging enabled (default: false)
* GHCCALC_ENABLE_SYMBOLIC - Symbolic math enabled (default: true)
* GHCCALC_HEADLESS_MODE - Headless mode (no browser + debug) (default: false)
* GHCCALC_CALCULATOR_WIDTH - Browser window width (default: 420)
* GHCCALC_CALCULATOR_HEIGHT - Browser window height (default: 520)
* GHCCALC_CALCULATOR_TITLE - Application title
* GHCCALC_ENABLE_LATEX - LaTeX rendering enabled (default: true)
* GHCCALC_ENABLE_ADVANCED_CAS - Advanced CAS features (default: true)
* GHCCALC_CUSTOM_STYLESHEET - Custom CSS stylesheet path
* GHCCALC_BUILD_JOBS - Number of parallel build jobs (default: 24)

-}

module GhcCalc.Config.Environment (
    -- * Configuration Data Types
    GhcCalcConfig(..),
    LaunchMode(..),
    
    -- * Environment Variable Accessors
    getGhcCalcConfig,
    getServerPort,
    getAutoLaunchBrowser,
    getCliMode,
    getWebMode,
    getDebugMode,
    getEnableSymbolic,
    getHeadlessMode,
    getCalculatorWidth,
    getCalculatorHeight,
    getCalculatorTitle,
    getEnableLatex,
    getEnableAdvancedCAS,
    getCustomStylesheet,
    getBuildJobs,
    
    -- * Client-Side Configuration Accessors
    getClientDebugMode,
    getClientLogLevel,
    getClientDefaultExecutionMode,
    getClientEnableConsoleOutput,
    getClientEnableUIDebugPanel,
    
    -- * Default Values
    defaultGhcCalcConfig,
    
    -- * Utility Functions
    parseEnvBool,
    parseEnvInt,
    parseEnvString
) where

import System.Environment (lookupEnv)
import Data.Maybe (fromMaybe)

-- ============================================================================
-- Configuration Data Types
-- ============================================================================

{-|
=== 📋 Complete Application Configuration

Centralized configuration that replaces scattered settings throughout the codebase.
All fields can be overridden via environment variables.
-}
data GhcCalcConfig = GhcCalcConfig {
    -- Server Configuration
    configServerPort :: Int,
    configServerTitle :: String,
    
    -- Launch Mode Configuration
    configAutoLaunchBrowser :: Bool,
    configCliMode :: Bool,
    configWebMode :: Bool,
    
    -- Feature Configuration  
    configDebugMode :: Bool,
    configEnableSymbolic :: Bool,
    configEnableLatex :: Bool,
    configEnableAdvancedCAS :: Bool,
    configHeadlessMode :: Bool,
    
    -- UI Configuration
    configCalculatorWidth :: Int,
    configCalculatorHeight :: Int,
    configCustomStylesheet :: Maybe String,
    
    -- Build System Configuration
    configBuildJobs :: Int,
    
    -- Client-Side Configuration
    configClientDebugMode :: Bool,
    configClientLogLevel :: String,
    configClientDefaultExecutionMode :: String,
    configClientEnableConsoleOutput :: Bool,
    configClientEnableUIDebugPanel :: Bool
} deriving (Show, Eq)

{-|
=== 🚀 Launch Mode Selection

Clean enumeration of available launch modes.
-}
data LaunchMode = WebMode | CLIMode | TestMode deriving (Show, Eq)

-- ============================================================================
-- Default Configuration Values
-- ============================================================================

{-|
=== ⚙️ Default Configuration

Sensible defaults that provide the full TI-84 experience.
All values can be overridden by environment variables.
-}
defaultGhcCalcConfig :: GhcCalcConfig
defaultGhcCalcConfig = GhcCalcConfig {
    -- Server Configuration
    configServerPort = 8080,
    configServerTitle = "🧮 GhcCalc - Pure Haskell Calculator with SymPy REPL",
    
    -- Launch Mode Configuration
    configAutoLaunchBrowser = True,
    configCliMode = False,
    configWebMode = True,
    
    -- Feature Configuration
    configDebugMode = False,
    configEnableSymbolic = True,
    configEnableLatex = True,
    configEnableAdvancedCAS = True,
    configHeadlessMode = False,
    
    -- UI Configuration
    configCalculatorWidth = 420,
    configCalculatorHeight = 520,
    configCustomStylesheet = Nothing,
    
    -- Build System Configuration
    configBuildJobs = 24,
    
    -- Client-Side Configuration
    configClientDebugMode = False,
    configClientLogLevel = "INFO",
    configClientDefaultExecutionMode = "python",
    configClientEnableConsoleOutput = True,
    configClientEnableUIDebugPanel = True
}

-- ============================================================================
-- Environment Variable Accessors
-- ============================================================================

{-|
=== 🌍 Get Complete Configuration from Environment

Reads all environment variables and returns a complete configuration.
This is the primary function to use for getting application configuration.
-}
getGhcCalcConfig :: IO GhcCalcConfig
getGhcCalcConfig = do
    port <- getServerPort
    title <- getCalculatorTitle
    autoLaunch <- getAutoLaunchBrowser
    cli <- getCliMode
    web <- getWebMode
    debug <- getDebugMode
    symbolic <- getEnableSymbolic
    latex <- getEnableLatex
    advancedCAS <- getEnableAdvancedCAS
    headless <- getHeadlessMode
    width <- getCalculatorWidth
    height <- getCalculatorHeight
    stylesheet <- getCustomStylesheet
    clientDebug <- getClientDebugMode
    clientLogLevel <- getClientLogLevel
    clientExecutionMode <- getClientDefaultExecutionMode
    clientConsoleOutput <- getClientEnableConsoleOutput
    clientUIDebugPanel <- getClientEnableUIDebugPanel
    buildJobs <- getBuildJobs
    
    return GhcCalcConfig {
        configServerPort = port,
        configServerTitle = title,
        configAutoLaunchBrowser = autoLaunch,
        configCliMode = cli,
        configWebMode = web,
        configDebugMode = debug,
        configEnableSymbolic = symbolic,
        configEnableLatex = latex,
        configEnableAdvancedCAS = advancedCAS,
        configHeadlessMode = headless,
        configCalculatorWidth = width,
        configCalculatorHeight = height,
        configCustomStylesheet = stylesheet,
        configClientDebugMode = clientDebug,
        configClientLogLevel = clientLogLevel,
        configClientDefaultExecutionMode = clientExecutionMode,
        configClientEnableConsoleOutput = clientConsoleOutput,
        configClientEnableUIDebugPanel = clientUIDebugPanel,
        configBuildJobs = buildJobs
    }

{-|
=== 🔌 Individual Environment Variable Getters

These functions provide clean access to individual configuration values.
Use these throughout the codebase instead of direct lookupEnv calls.
-}

-- Server Configuration
getServerPort :: IO Int
getServerPort = parseEnvInt "GHCCALC_PORT" (configServerPort defaultGhcCalcConfig)

getCalculatorTitle :: IO String
getCalculatorTitle = parseEnvString "GHCCALC_CALCULATOR_TITLE" (configServerTitle defaultGhcCalcConfig)

-- Launch Mode Configuration
getAutoLaunchBrowser :: IO Bool
getAutoLaunchBrowser = parseEnvBool "GHCCALC_AUTO_LAUNCH_BROWSER" (configAutoLaunchBrowser defaultGhcCalcConfig)

getCliMode :: IO Bool
getCliMode = parseEnvBool "GHCCALC_CLI_MODE" (configCliMode defaultGhcCalcConfig)

getWebMode :: IO Bool
getWebMode = parseEnvBool "GHCCALC_WEB_MODE" (configWebMode defaultGhcCalcConfig)

-- Feature Configuration
getDebugMode :: IO Bool
getDebugMode = parseEnvBool "GHCCALC_DEBUG_MODE" (configDebugMode defaultGhcCalcConfig)

getEnableSymbolic :: IO Bool
getEnableSymbolic = parseEnvBool "GHCCALC_ENABLE_SYMBOLIC" (configEnableSymbolic defaultGhcCalcConfig)

getEnableLatex :: IO Bool
getEnableLatex = parseEnvBool "GHCCALC_ENABLE_LATEX" (configEnableLatex defaultGhcCalcConfig)

getEnableAdvancedCAS :: IO Bool
getEnableAdvancedCAS = parseEnvBool "GHCCALC_ENABLE_ADVANCED_CAS" (configEnableAdvancedCAS defaultGhcCalcConfig)

getHeadlessMode :: IO Bool
getHeadlessMode = parseEnvBool "GHCCALC_HEADLESS_MODE" (configHeadlessMode defaultGhcCalcConfig)

-- UI Configuration
getCalculatorWidth :: IO Int
getCalculatorWidth = parseEnvInt "GHCCALC_CALCULATOR_WIDTH" (configCalculatorWidth defaultGhcCalcConfig)

getCalculatorHeight :: IO Int
getCalculatorHeight = parseEnvInt "GHCCALC_CALCULATOR_HEIGHT" (configCalculatorHeight defaultGhcCalcConfig)

getCustomStylesheet :: IO (Maybe String)
getCustomStylesheet = do
    envVal <- lookupEnv "GHCCALC_CUSTOM_STYLESHEET"
    return envVal

-- Build System Configuration  
getBuildJobs :: IO Int
getBuildJobs = parseEnvInt "GHCCALC_BUILD_JOBS" (configBuildJobs defaultGhcCalcConfig)

-- ============================================================================
-- Client-Side Configuration Accessors
-- ============================================================================

{-|
=== 💻 Client-Side Debug Mode

Controls client-side JavaScript debug logging and tracing.
Environment Variable: GHCCALC_CLIENT_DEBUG_MODE (true/false)
-}
getClientDebugMode :: IO Bool
getClientDebugMode = parseEnvBool "GHCCALC_CLIENT_DEBUG_MODE" (configClientDebugMode defaultGhcCalcConfig)

{-|
=== 📊 Client-Side Log Level

Sets the JavaScript logging level (TRACE, DEBUG, INFO, WARN, ERROR).
Environment Variable: GHCCALC_CLIENT_LOG_LEVEL
-}
getClientLogLevel :: IO String
getClientLogLevel = parseEnvString "GHCCALC_CLIENT_LOG_LEVEL" (configClientLogLevel defaultGhcCalcConfig)

{-|
=== 🎯 Client-Side Default Execution Mode

Default execution backend (javascript, python, haskell).
Environment Variable: GHCCALC_CLIENT_DEFAULT_EXECUTION_MODE
-}
getClientDefaultExecutionMode :: IO String
getClientDefaultExecutionMode = parseEnvString "GHCCALC_CLIENT_DEFAULT_EXECUTION_MODE" (configClientDefaultExecutionMode defaultGhcCalcConfig)

{-|
=== 🖥️ Client-Side Console Output

Controls whether client debug output goes to browser console.
Environment Variable: GHCCALC_CLIENT_ENABLE_CONSOLE_OUTPUT (true/false)
-}
getClientEnableConsoleOutput :: IO Bool
getClientEnableConsoleOutput = parseEnvBool "GHCCALC_CLIENT_ENABLE_CONSOLE_OUTPUT" (configClientEnableConsoleOutput defaultGhcCalcConfig)

{-|
=== 🛠️ Client-Side UI Debug Panel

Controls whether the client shows the on-screen debug panel.
Environment Variable: GHCCALC_CLIENT_ENABLE_UI_DEBUG_PANEL (true/false)
-}
getClientEnableUIDebugPanel :: IO Bool
getClientEnableUIDebugPanel = parseEnvBool "GHCCALC_CLIENT_ENABLE_UI_DEBUG_PANEL" (configClientEnableUIDebugPanel defaultGhcCalcConfig)

-- ============================================================================
-- Environment Variable Parsing Utilities
-- ============================================================================

{-|
=== 🔧 Environment Variable Parsing Helpers

Clean, reusable functions for parsing different types of environment variables.
-}

-- Parse boolean environment variable
parseEnvBool :: String -> Bool -> IO Bool
parseEnvBool envVar defaultVal = do
    envVal <- lookupEnv envVar
    case envVal of
        Nothing -> return defaultVal
        Just val -> return $ val `elem` ["true", "True", "TRUE", "1", "yes", "Yes", "YES", "on", "On", "ON"]

-- Parse integer environment variable
parseEnvInt :: String -> Int -> IO Int
parseEnvInt envVar defaultVal = do
    envVal <- lookupEnv envVar
    case envVal of
        Nothing -> return defaultVal
        Just val -> case reads val of
            [(num, "")] -> return num
            _ -> return defaultVal  -- Invalid integer, use default

-- Parse string environment variable
parseEnvString :: String -> String -> IO String
parseEnvString envVar defaultVal = do
    envVal <- lookupEnv envVar
    return $ fromMaybe defaultVal envVal