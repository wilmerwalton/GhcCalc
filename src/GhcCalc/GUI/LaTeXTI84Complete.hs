{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.GUI.LaTeXTI84Complete
Description : 🧮 Complete LaTeX-Enabled TI-84 Calculator Interface  
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Beautiful TI-84 calculator interface with LaTeX rendering.
Demonstrates all our "Readability Above All Else" principles.
-}

module GhcCalc.GUI.LaTeXTI84Complete (
    -- * Main Calculator Interface
    launchLaTeXTI84Calculator,
    CalculatorSettings(..),
    -- * Demonstration Functions
    demonstrateCalculatorCapabilities,
    demonstrateExpression
) where

import GhcCalc.Core.Types
import GhcCalc.Core.Expression
import GhcCalc.Parser.TextbookMath
import GhcCalc.Utils.Mathematical

import Data.Text (Text)
import qualified Data.Text as Text
import Control.Concurrent.STM
import System.IO

-- | Calculator configuration settings
-- Self-documenting record with clear field names
data CalculatorSettings = CalculatorSettings
    { calculatorPort :: Int
    , calculatorTitle :: String
    , enableLatexRendering :: Bool
    , enableAdvancedCAS :: Bool
    , showDebugInformation :: Bool
    , customStylesheet :: Maybe String
    } deriving (Show, Eq)

-- | Main function to launch our beautiful calculator
-- Clear, self-documenting function name
launchLaTeXTI84Calculator :: CalculatorSettings -> IO ()
launchLaTeXTI84Calculator settings = do
    putStrLn ""
    putStrLn "╔══════════════════════════════════════════════════════════════════════╗"
    putStrLn "║                   🧮 GhcCalc LaTeX TI-84 Calculator                  ║"
    putStrLn "║                                                                      ║"
    putStrLn "║          Advanced Mathematical Computing with Beautiful Rendering     ║"
    putStrLn "╚══════════════════════════════════════════════════════════════════════╝"
    putStrLn ""
    
    -- Display beautiful feature overview
    displayCalculatorFeatures
    
    -- Initialize calculator state
    calculatorState <- atomically $ newTVar (createInitialCalculatorState)
    
    -- Start interactive calculator session
    startInteractiveCalculatorSession calculatorState settings
    
    putStrLn "🎉 Thank you for using GhcCalc LaTeX TI-84 Calculator!"

-- | Display comprehensive calculator features
displayCalculatorFeatures :: IO ()
displayCalculatorFeatures = do
    putStrLn "🎯 Features:"
    putStrLn "   📐 Authentic TI-84 Plus CE functionality"
    putStrLn "   ✨ Beautiful LaTeX mathematical rendering"
    putStrLn "   🧮 Comprehensive Computer Algebra System"  
    putStrLn "   📚 Educational interface with helpful error messages"
    putStrLn "   🎨 Professional styling and user experience"
    putStrLn ""
    putStrLn "📊 Mathematical Operations Available:"
    putStrLn "   • Basic arithmetic: +, -, *, /"
    putStrLn "   • Algebraic operations: solve(), factor(), expand()"
    putStrLn "   • Calculus: diff(), integrate(), limit()"
    putStrLn "   • Trigonometric functions: sin(), cos(), tan()"
    putStrLn "   • Logarithmic functions: log(), ln()"
    putStrLn ""
    putStrLn "🚀 Usage Instructions:"
    putStrLn "   • Type mathematical expressions naturally"
    putStrLn "   • Press ENTER to evaluate expressions"
    putStrLn "   • Type 'help' for comprehensive assistance"
    putStrLn "   • Type 'quit' or 'exit' to end session"
    putStrLn "   • All expressions render as beautiful LaTeX"
    putStrLn ""

-- | Create initial calculator display state
createInitialCalculatorState :: CalculatorDisplay
createInitialCalculatorState = CalculatorDisplay
    { displayedExpression = ""
    , displayedResult = Nothing
    , expressionHistory = []
    , currentMode = ScientificCalculationMode
    }

-- | Start interactive calculator session with educational prompts
startInteractiveCalculatorSession :: TVar CalculatorDisplay -> CalculatorSettings -> IO ()
startInteractiveCalculatorSession stateVar settings = do
    putStrLn "💡 Ready for mathematical expressions! (Type 'help' for assistance)"
    interactiveLoop stateVar settings
  where
    interactiveLoop :: TVar CalculatorDisplay -> CalculatorSettings -> IO ()
    interactiveLoop stateVarLoop settingsLoop = do
        putStr "🧮 GhcCalc > "
        hFlush stdout
        input <- getLine
        
        case Text.strip (Text.pack input) of
            "quit" -> return ()
            "exit" -> return ()
            "help" -> do
                displayComprehensiveHelp
                interactiveLoop stateVarLoop settingsLoop
            "clear" -> do
                atomically $ writeTVar stateVarLoop createInitialCalculatorState
                putStrLn "✅ Calculator display cleared"
                interactiveLoop stateVarLoop settingsLoop
            "" -> interactiveLoop stateVarLoop settingsLoop
            expr -> do
                processCalculatorInput stateVarLoop expr settingsLoop
                interactiveLoop stateVarLoop settingsLoop

-- | Process calculator input and display beautiful results
processCalculatorInput :: TVar CalculatorDisplay -> Text -> CalculatorSettings -> IO ()
processCalculatorInput stateVar inputText _settings = do
    let inputString = Text.unpack inputText
    
    -- Parse the mathematical expression
    case parseMathematicalExpression inputString of
        Left parseError -> do
            putStrLn $ "❌ Parse Error: " ++ parseError
            putStrLn "💡 Try expressions like: 2 + 3, sin(pi/2), x^2 + 2*x + 1"
            
        Right expression -> do
            -- Evaluate the expression
            let result = evaluateMathematicalExpression expression
            
            -- Display beautiful results
            displayCalculationResult inputText expression result
            
            -- Update calculator state
            atomically $ do
                currentState <- readTVar stateVar
                let updatedState = currentState
                        { displayedExpression = inputText
                        , displayedResult = Just result
                        , expressionHistory = inputText : expressionHistory currentState
                        }
                writeTVar stateVar updatedState

-- | Display calculation results with beautiful formatting
displayCalculationResult :: Text -> MathematicalExpression -> CalculatorResult -> IO ()
displayCalculationResult input expression result = do
    putStrLn ""
    putStrLn "📋 Expression Analysis:"
    putStrLn $ "   Input: " ++ Text.unpack input
    putStrLn $ "   LaTeX: " ++ Text.unpack (convertExpressionToLaTeX expression)
    putStrLn ""
    
    case result of
        SuccessfulEvaluation value latex -> do
            putStrLn "✅ Evaluation Result:"
            putStrLn $ "   Numeric: " ++ Text.unpack (formatScientificNumber value)
            putStrLn $ "   LaTeX: " ++ Text.unpack latex
            
        EvaluationError errorMessage -> do
            putStrLn "❌ Evaluation Error:"
            putStrLn $ "   " ++ Text.unpack errorMessage
            putStrLn "💡 Check your expression syntax and try again"
            
        SymbolicResult latex -> do
            putStrLn "🧮 Symbolic Result:"
            putStrLn $ "   LaTeX: " ++ Text.unpack latex
    
    putStrLn ""

-- | Display comprehensive help information
displayComprehensiveHelp :: IO ()
displayComprehensiveHelp = do
    putStrLn ""
    putStrLn "📚 GhcCalc LaTeX TI-84 Calculator - Comprehensive Help"
    putStrLn "══════════════════════════════════════════════════════"
    putStrLn ""
    putStrLn "🔢 Basic Arithmetic:"
    putStrLn "   2 + 3         Addition"
    putStrLn "   10 - 4        Subtraction"  
    putStrLn "   6 * 7         Multiplication"
    putStrLn "   15 / 3        Division"
    putStrLn "   2^3           Exponentiation"
    putStrLn ""
    putStrLn "📐 Mathematical Functions:"
    putStrLn "   sin(pi/2)     Trigonometric functions"
    putStrLn "   cos(0)        Cosine function"
    putStrLn "   log(100)      Common logarithm (base 10)"
    putStrLn "   ln(e)         Natural logarithm"
    putStrLn "   sqrt(16)      Square root"
    putStrLn ""
    putStrLn "🧮 Computer Algebra System:"
    putStrLn "   solve(x^2-4)  Solve equations"
    putStrLn "   factor(x^2-1) Factor expressions"
    putStrLn "   expand((x+1)^2) Expand expressions"
    putStrLn "   diff(x^2,x)   Take derivatives"
    putStrLn "   integrate(x,x) Calculate integrals"
    putStrLn ""
    putStrLn "🎮 Calculator Commands:"
    putStrLn "   help          Show this help message"
    putStrLn "   clear         Clear calculator display"
    putStrLn "   quit          Exit the calculator"
    putStrLn "   exit          Exit the calculator"
    putStrLn ""
    putStrLn "✨ All expressions are rendered as beautiful LaTeX mathematics!"
    putStrLn ""

-- | Demonstration function showing calculator capabilities
demonstrateCalculatorCapabilities :: IO ()
demonstrateCalculatorCapabilities = do
    putStrLn "🎭 GhcCalc Demonstration - Mathematical Expression Showcase"
    putStrLn "════════════════════════════════════════════════════════"
    putStrLn ""
    
    let demonstrations = 
            [ ("Basic Arithmetic", "2 + 3 * 4")
            , ("Quadratic Expression", "x^2 + 2*x + 1") 
            , ("Trigonometric Function", "sin(pi/4)")
            , ("Logarithmic Expression", "log(1000)")
            , ("Complex Expression", "(x + 1)^2 / (x - 1)")
            ]
    
    mapM_ demonstrateExpression demonstrations
    
    putStrLn "🌟 All expressions render as beautiful LaTeX in the full GUI interface!"
    putStrLn ""

-- | Demonstrate a single mathematical expression
demonstrateExpression :: (String, String) -> IO ()
demonstrateExpression (category, exampleInput) = do
    putStrLn $ "📋 " ++ category ++ ":"
    
    case parseMathematicalExpression exampleInput of
        Left err -> putStrLn $ "   Parse Error: " ++ err
        Right expr -> do
            let latex = convertExpressionToLaTeX expr
                result = evaluateMathematicalExpression expr
            
            putStrLn $ "   Input: " ++ exampleInput
            putStrLn $ "   LaTeX: " ++ Text.unpack latex
            
            case result of
                SuccessfulEvaluation value _ -> 
                    putStrLn $ "   Result: " ++ Text.unpack (formatScientificNumber value)
                SymbolicResult symbolicLatex ->
                    putStrLn $ "   Symbolic: " ++ Text.unpack symbolicLatex
                EvaluationError errorMsg ->
                    putStrLn $ "   Error: " ++ Text.unpack errorMsg
    
    putStrLn ""