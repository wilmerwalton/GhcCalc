{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : Main  
Description : 🎯 Single-Process Haskell Calculator - Updated Architecture
Copyright   : (c) GhcCalc Project, 2024

ARCHITECTURE CHANGE: Pure single-process solution
- ✅ One Haskell executable
- ✅ Embedded web server (WAI/Warp)
- ✅ JavaScript embedded in HTML (MathJax)
- ✅ Python integration via controlled process calls
- ❌ NO separate Node.js/Vite servers
- ❌ NO multiple running processes
-}

module Main (main) where

import System.Environment (getArgs)
import Control.Monad (when)
import Data.Maybe (fromMaybe)

-- Our single-process pure Haskell architecture
import qualified GhcCalc.Server.EmbeddedWeb as Web
import qualified GhcCalc.Haskell.Symbolic as Symbolic
import qualified GhcCalc.Config.Environment as Config

main :: IO ()
main = do
    args <- getArgs
    
    defaultConfig <- Web.defaultEmbeddedConfig
    let config = parseArgs args defaultConfig
    
    -- Initialize pure Haskell symbolic math if enabled
    when (Web.enableSymbolic config) $ do
        putStrLn "🧮 Initializing pure Haskell symbolic math..."
        mathResult <- Symbolic.initializeSymbolicMath
        case mathResult of
            Left err -> do
                putStrLn $ "❌ Haskell math initialization failed: " ++ err
                putStrLn "   Continuing with basic numerical mode..."
            Right _ -> putStrLn "✅ Pure Haskell symbolic math ready"
    
    -- Display beautiful startup message
    putStrLn "╔══════════════════════════════════════════╗"
    putStrLn "║        🧮 GhcCalc Calculator 🧮         ║"
    putStrLn "║                                          ║"
    putStrLn "║    100% Haskell + Embedded Web Stack    ║"
    putStrLn "╚══════════════════════════════════════════╝"
    putStrLn ""
    putStrLn "🎯 Architecture:"
    putStrLn "   • Single Haskell process (this executable)"
    putStrLn "   • Embedded WAI/Warp web server"
    putStrLn "   • JavaScript embedded in HTML responses"
    putStrLn "   • MathJax for LaTeX rendering"
    putStrLn "   • Pure Haskell symbolic mathematics"
    putStrLn ""
    putStrLn $ "🌐 Server will start on: http://localhost:" ++ show (Web.serverPort config)
    putStrLn ""
    
    -- Launch single-process calculator
    Web.launchSingleProcessCalculator config
    
    -- Cleanup (pure Haskell needs no cleanup)
    when (Web.enableSymbolic config) Symbolic.shutdownSymbolicMath

-- Parse command line arguments
parseArgs :: [String] -> Web.EmbeddedServerConfig -> Web.EmbeddedServerConfig
parseArgs [] config = config
parseArgs ("--port":port:rest) config = parseArgs rest config { Web.serverPort = read port }
parseArgs ("--no-symbolic":rest) config = parseArgs rest config { Web.enableSymbolic = False }
parseArgs ("--debug":rest) config = parseArgs rest config { Web.enableDebug = True }
parseArgs ("--no-browser":rest) config = parseArgs rest config { Web.autoLaunchBrowser = False }
parseArgs ("--headless":rest) config = parseArgs rest config { Web.autoLaunchBrowser = False, Web.enableDebug = True }
parseArgs (_:rest) config = parseArgs rest config  -- Ignore unknown arguments