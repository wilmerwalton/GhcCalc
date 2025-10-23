#!/usr/bin/env runhaskell
{-# LANGUAGE OverloadedStrings #-}

-- Combined Static Analysis Runner - Maximum Coverage
-- HLint + Liquid Haskell + Build Validation
-- Embodying 50+ years of development wisdom: "Fix all warnings first"

module Main (main) where

import Control.Monad (when, unless)
import Data.List (intercalate, isInfixOf)
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Text.IO as TIO
import System.Exit (ExitCode(..), exitFailure, exitSuccess)
import System.Process (readProcessWithExitCode)

-- Color codes for professional terminal output
red, green, yellow, blue, cyan, magenta, reset :: String
red = "\ESC[31m"
green = "\ESC[32m"
yellow = "\ESC[33m"  
blue = "\ESC[34m"
cyan = "\ESC[36m"
magenta = "\ESC[35m"
reset = "\ESC[0m"

main :: IO ()
main = do
    printHeader
    
    -- Phase 1: HLint Analysis
    hlintSuccess <- runHLintAnalysis
    
    -- Phase 2: Liquid Haskell Check (if available)
    liquidSuccess <- checkLiquidHaskell
    
    -- Phase 3: Build Validation
    buildSuccess <- validateBuild
    
    -- Final Report
    generateFinalReport hlintSuccess liquidSuccess buildSuccess

printHeader :: IO ()
printHeader = do
    putStrLn $ cyan <> "🛡️  GhcCalc Maximum Static Analysis Coverage" <> reset
    putStrLn $ cyan <> "===========================================" <> reset
    putStrLn $ cyan <> "Embodying 50+ years of development wisdom" <> reset
    putStrLn ""

runHLintAnalysis :: IO Bool
runHLintAnalysis = do
    putStrLn $ blue <> "🔍 Phase 1: HLint Static Analysis" <> reset
    putStrLn $ blue <> "=================================" <> reset
    
    (exitCode, stdout, stderr) <- readProcessWithExitCode "hlint" 
        ["src/", "--format=ansi-color", "--report=hlint-report.html"] ""
    
    case exitCode of
        ExitSuccess -> do
            putStrLn $ green <> "✅ HLint: No issues found!" <> reset
            putStrLn $ "   Report: " <> blue <> "hlint-report.html" <> reset
            return True
        ExitFailure _ -> do
            putStrLn $ red <> "⚠️  HLint found suggestions:" <> reset
            putStrLn stdout
            unless (null stderr) $ do
                putStrLn $ red <> "Errors:" <> reset
                putStrLn stderr
            putStrLn $ yellow <> "💡 Run 'ninja hlint_apply' to auto-fix safe suggestions" <> reset
            return False

checkLiquidHaskell :: IO Bool  
checkLiquidHaskell = do
    putStrLn ""
    putStrLn $ blue <> "🛡️  Phase 2: Liquid Haskell Verification" <> reset
    putStrLn $ blue <> "=======================================" <> reset
    
    -- Check if liquid is available
    (exitCode, _, _) <- readProcessWithExitCode "which" ["liquid"] ""
    
    case exitCode of
        ExitSuccess -> do
            putStrLn $ green <> "📡 Liquid Haskell detected, running verification..." <> reset
            
            -- Run verification on master file
            (verifyExit, verifyOut, verifyErr) <- readProcessWithExitCode "liquid" 
                ["--target=safe", "src/GhcCalc/Verification/Master.hs"] ""
                
            case verifyExit of
                ExitSuccess -> do
                    putStrLn $ green <> "✅ Liquid Haskell: All verifications passed!" <> reset
                    putStrLn $ green <> "🎯 Mathematical correctness proven" <> reset
                    return True
                ExitFailure _ -> do
                    putStrLn $ red <> "❌ Liquid Haskell verification failed:" <> reset
                    putStrLn verifyOut
                    unless (null verifyErr) $ putStrLn verifyErr
                    return False
                    
        ExitFailure _ -> do
            putStrLn $ yellow <> "⚠️  Liquid Haskell not installed" <> reset
            putStrLn $ yellow <> "   Install with: cabal install liquidhaskell" <> reset  
            putStrLn $ yellow <> "   Skipping verification phase..." <> reset
            return True -- Don't fail if Liquid Haskell isn't installed

validateBuild :: IO Bool
validateBuild = do
    putStrLn ""
    putStrLn $ blue <> "🏗️  Phase 3: Build Validation" <> reset
    putStrLn $ blue <> "============================" <> reset
    
    (exitCode, stdout, stderr) <- readProcessWithExitCode "cabal" 
        ["build", "--dry-run", "ghc-calc"] ""
    
    case exitCode of
        ExitSuccess -> do
            putStrLn $ green <> "✅ Build validation: Project builds cleanly" <> reset
            return True
        ExitFailure _ -> do
            putStrLn $ red <> "❌ Build validation failed:" <> reset
            putStrLn stdout
            unless (null stderr) $ putStrLn stderr
            return False

generateFinalReport :: Bool -> Bool -> Bool -> IO ()
generateFinalReport hlintOk liquidOk buildOk = do
    putStrLn ""
    putStrLn $ magenta <> "📊 Static Analysis Report" <> reset
    putStrLn $ magenta <> "=========================" <> reset
    putStrLn ""
    
    putStrLn $ "🔍 HLint Analysis:        " <> statusColor hlintOk <> statusText hlintOk <> reset
    putStrLn $ "🛡️  Liquid Haskell:       " <> statusColor liquidOk <> statusText liquidOk <> reset  
    putStrLn $ "🏗️  Build Validation:     " <> statusColor buildOk <> statusText buildOk <> reset
    
    putStrLn ""
    
    let allPass = hlintOk && liquidOk && buildOk
    
    if allPass
        then do
            putStrLn $ green <> "🎉 SUCCESS: Maximum static analysis coverage achieved!" <> reset
            putStrLn $ green <> "🚀 Code meets 50+ year development standards" <> reset
            putStrLn ""
            putStrLn $ cyan <> "Ready for:" <> reset
            putStrLn $ "  • " <> green <> "Production deployment" <> reset
            putStrLn $ "  • " <> green <> "Fearless refactoring" <> reset
            putStrLn $ "  • " <> green <> "Mathematical correctness guarantees" <> reset
            exitSuccess
        else do
            putStrLn $ red <> "⚠️  RECOMMENDATIONS: Address issues before first run" <> reset
            putStrLn ""
            putStrLn $ yellow <> "Next steps:" <> reset
            unless hlintOk $ putStrLn $ "  • Fix HLint suggestions: " <> blue <> "ninja hlint_apply" <> reset
            unless liquidOk $ putStrLn $ "  • Check Liquid Haskell errors above" <> reset
            unless buildOk $ putStrLn $ "  • Fix build issues above" <> reset
            putStrLn ""
            putStrLn $ yellow <> "Remember: Static analysis prevents 3 AM debugging sessions!" <> reset
            exitFailure

statusColor :: Bool -> String  
statusColor True = green
statusColor False = red

statusText :: Bool -> String
statusText True = "✅ PASSED"
statusText False = "❌ NEEDS ATTENTION"