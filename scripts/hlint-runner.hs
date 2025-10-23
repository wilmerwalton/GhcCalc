#!/usr/bin/env runhaskell
{-# LANGUAGE OverloadedStrings #-}

-- HLint Runner for GhcCalc - Maximum Static Analysis Coverage
-- Embodying 50+ years of software development wisdom

module Main (main) where

import Data.List (intercalate)
import System.Exit (exitFailure, exitSuccess)
import System.Process (readProcessWithExitCode)
import Language.Haskell.HLint3 (hlint)

-- Color codes for beautiful terminal output
red, green, yellow, blue, reset :: String
red = "\ESC[31m"
green = "\ESC[32m"  
yellow = "\ESC[33m"
blue = "\ESC[34m"
reset = "\ESC[0m"

main :: IO ()
main = do
    putStrLn $ blue <> "🔍 GhcCalc HLint Static Analysis - Maximum Coverage" <> reset
    putStrLn $ blue <> "=================================================" <> reset
    putStrLn ""
    
    -- Run HLint on source directories
    putStrLn $ yellow <> "📂 Analyzing source directories..." <> reset
    ideas <- hlint ["src/", "--report=hlint-report.html", "--json"]
    
    if null ideas
        then do
            putStrLn $ green <> "✅ HLint Analysis Complete - No Issues Found!" <> reset
            putStrLn $ green <> "🎯 Code quality meets 50+ year development standards" <> reset
            putStrLn ""
            putStrLn $ blue <> "📊 Analysis Summary:" <> reset  
            putStrLn $ "   • Static warnings: " <> green <> "0" <> reset
            putStrLn $ "   • Code quality: " <> green <> "Excellent" <> reset
            putStrLn $ "   • Report generated: " <> blue <> "hlint-report.html" <> reset
            exitSuccess
        else do
            putStrLn $ red <> "⚠️  HLint found " <> show (length ideas) <> " suggestions:" <> reset
            putStrLn ""
            
            mapM_ printIdea ideas
            
            putStrLn ""
            putStrLn $ yellow <> "💡 Recommendation: Address these suggestions before first run" <> reset
            putStrLn $ yellow <> "   (Following 50+ years of development experience)" <> reset
            putStrLn $ "   • Report: " <> blue <> "hlint-report.html" <> reset
            putStrLn $ "   • Auto-fix: " <> blue <> "ninja hlint_apply" <> reset
            exitFailure

-- Pretty print HLint ideas with colors            
printIdea :: Show a => a -> IO ()
printIdea idea = do
    let ideaStr = show idea
    putStrLn $ yellow <> "📝 " <> ideaStr <> reset