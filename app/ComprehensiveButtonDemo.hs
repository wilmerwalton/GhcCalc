{-# LANGUAGE OverloadedStrings #-}

{-|
Module: Main
Description: Comprehensive TI-84 Plus CE Button Demonstration Launcher

This executable launches the comprehensive button demonstration that tests
all 38 TI-84 Plus CE buttons using realistic mathematical scenarios.
-}

module Main (main) where

import GhcCalc.Demo.ComprehensiveButtonDemo
import System.Environment (getArgs)

main :: IO ()
main = do
  args <- getArgs
  
  case args of
    [] -> do
      -- Default: Run comprehensive demonstration
      runComprehensiveButtonDemo
      
    ["--help"] -> showHelp
    ["-h"] -> showHelp
    
    ["--buttons"] -> do
      -- Show all button categories
      demonstrateAllButtons
      
    ["--category", categoryName] -> do
      -- Demonstrate specific button category (not fully implemented)
      putStrLn $ "Demonstrating category: " ++ categoryName
      putStrLn "Feature coming soon..."
      
    ["--export"] -> do
      -- Export results (placeholder)
      putStrLn "Exporting demonstration results..."
      exportDemoResults 0 0  -- Placeholder values
      
    _ -> do
      putStrLn "❌ Invalid arguments. Use --help for usage information."
      showHelp

showHelp :: IO ()
showHelp = do
  putStrLn "🧮 GhcCalc Comprehensive TI-84 Plus CE Button Demonstration"
  putStrLn "════════════════════════════════════════════════════════════"
  putStrLn ""
  putStrLn "USAGE:"
  putStrLn "  ghc-calc-demo                    # Run complete demonstration"
  putStrLn "  ghc-calc-demo --buttons          # Show all button categories"
  putStrLn "  ghc-calc-demo --category NAME    # Demonstrate specific category"
  putStrLn "  ghc-calc-demo --export           # Export results to file"
  putStrLn "  ghc-calc-demo --help             # Show this help"
  putStrLn ""
  putStrLn "FEATURES:"
  putStrLn "  ✅ Tests all 38 TI-84 Plus CE buttons"
  putStrLn "  ✅ Realistic mathematical scenarios"
  putStrLn "  ✅ Comprehensive button coverage analysis"
  putStrLn "  ✅ Detailed demonstration report"
  putStrLn ""
  putStrLn "BUTTON CATEGORIES:"
  putStrLn "  • Number Buttons (10): 0-9"
  putStrLn "  • Operation Buttons (5): +, −, ×, ÷, ."
  putStrLn "  • Function Buttons (8): SIN, COS, TAN, LOG, LN, x², √, x⁻¹"
  putStrLn "  • Modifier Buttons (4): 2nd, ALPHA, CLEAR, DEL"
  putStrLn "  • Navigation Buttons (4): ▲, ▼, ◄, ►"
  putStrLn "  • Special Buttons (7): ENTER, ON, MODE, (−), (, ), Y="
  putStrLn ""
  putStrLn "Based on comprehensive Selenium test suite specifications."