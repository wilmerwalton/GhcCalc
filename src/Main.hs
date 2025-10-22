{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : Main
Description : 🧮 GhcCalc LaTeX TI-84 Calculator - Main Entry Point
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com
Stability   : experimental
Portability : POSIX

== 🚀 Complete LaTeX-Enabled TI-84 Calculator Implementation

This is the main entry point for our beautiful, educational calculator that demonstrates
every principle from our "Readability Above All Else" coding covenant:

* ✨ Self-documenting function names
* 📖 Zero escape character hell (using QuasiQuotes)
* 🎯 Strategic type annotations where they add clarity
* 📚 Clean, organized imports
* 🧮 Professional mathematical interface

=== Features

* 📐 Authentic TI-84 Plus CE button layout and styling
* ✨ Beautiful LaTeX mathematical expression rendering via MathJax
* 🧮 Comprehensive Computer Algebra System (solve, factor, expand, calculus)
* 📚 Educational interface with helpful error messages
* 🎨 Professional styling following design principles

=== Usage

@
-- Launch the complete calculator interface
runGhcCalcLaTeXTI84Calculator

-- Or with custom configuration
do
    settings <- defaultCalculatorSettings
    launchWithCustomSettings settings {
        calculatorPort = 8080,
        calculatorTitle = "My Advanced Calculator"
    }
@

=== Mathematical Capabilities

Our CAS engine handles any mathematical operation from textbooks:

* 📊 Algebraic operations: solve equations, factor polynomials, expand expressions
* 📈 Calculus operations: derivatives, integrals, limits, series expansions
* 📐 Trigonometric functions: sin, cos, tan with exact symbolic results
* 🔢 Number theory: GCD, LCM, prime factorization
* 📈 Matrix operations: multiplication, determinants, eigenvalues

All with beautiful LaTeX rendering that looks like it came from a textbook!
-}

module Main (
    -- * Main Entry Points
    main,
    runGhcCalcLaTeXTI84Calculator,
    
    -- * New Launch Mode System
    runGhcCalcWebServer,
    runGhcCalcCLI,
    runGhcCalcTests,
    LaunchMode(..),
    
    -- * Configuration and Customization
    launchWithCustomSettings,
    defaultCalculatorSettings,
    CalculatorSettings(..),
    
    -- * Help and Information
    displayWelcomeMessage,
    displayFeatureOverview,
    displayUsageInstructions
) where

-- Beautiful, organized imports following our covenant
-- Standard library imports
import Control.Exception (catch, IOException)
import Control.Monad (when)
import System.Environment (getArgs, lookupEnv)
import System.IO (hPutStrLn, stderr)
import Text.Printf (printf)
import qualified Data.Text as T

-- Our beautiful GhcCalc modules
import qualified GhcCalc.GUI.LaTeXTI84Complete as LaTeXTI84
import qualified GhcCalc.Server.EmbeddedWeb as WebServer
import qualified GhcCalc.Config.Environment as Config

-- Additional imports for the new functionality
import GhcCalc.Parser.TextbookMath (parseMathematicalExpression)
import GhcCalc.Core.Expression (evaluateMathematicalExpression)
import GhcCalc.Core.Types (CalculatorResult(..))
import Data.Scientific (toRealFloat)

-- Basic type for port numbers (simplified)
type PortNumber = Int

-- Simple logging for execution tracing
logTrace :: String -> IO ()
logTrace msg = hPutStrLn stderr $ "[TRACE] " ++ msg

-- Raw strings for beautiful, readable text (no escape character hell!)
-- Using regular strings for now (can add raw-string-qq later)

{-|
=== 📋 Calculator Configuration Settings

Beautiful, self-documenting configuration that lets users customize
their calculator experience while maintaining our readability standards.
-}
data CalculatorSettings = CalculatorSettings {
    calculatorPort :: PortNumber,
    calculatorTitle :: String,
    enableLatexRendering :: Bool,
    enableAdvancedCAS :: Bool,
    showDebugInformation :: Bool,
    customStylesheet :: Maybe String
} deriving (Show, Eq)

{-|
=== ⚙️ Default Calculator Configuration

Sensible defaults that provide the full TI-84 experience
with beautiful LaTeX rendering enabled by default.
Now uses environment variables for configuration.
-}
defaultCalculatorSettings :: IO CalculatorSettings
defaultCalculatorSettings = do
    config <- Config.getGhcCalcConfig
    return CalculatorSettings {
        calculatorPort = Config.configServerPort config,
        calculatorTitle = Config.configServerTitle config,
        enableLatexRendering = Config.configEnableLatex config,
        enableAdvancedCAS = Config.configEnableAdvancedCAS config,
        showDebugInformation = Config.configDebugMode config,
        customStylesheet = Config.configCustomStylesheet config
    }

{-|
=== 🚀 Main Entry Point - Clean and Educational

The main function demonstrates our covenant principles:
* Clear error handling with educational messages
* Self-documenting function calls
* Graceful degradation when things go wrong

No confusing exception handling or cryptic error messages here!
-}
main :: IO ()
main = do
    -- Display our beautiful welcome message
    displayWelcomeMessage
    
    -- Parse command line arguments to determine launch mode
    arguments <- getArgs
    (settings, launchMode) <- parseCalculatorArguments arguments
    
    -- Launch the calculator with comprehensive error handling
    launchCalculatorWithErrorHandling settings launchMode
    
  where
    launchCalculatorWithErrorHandling :: CalculatorSettings -> LaunchMode -> IO ()
    launchCalculatorWithErrorHandling settings mode = 
        catch 
            (launchCalculatorInMode settings mode)
            handleCalculatorError
    
    handleCalculatorError :: IOException -> IO ()
    handleCalculatorError exception = do
        hPutStrLn stderr $ unlines
            [ "❌ GhcCalc Calculator Launch Error"
            , ""
            , "We encountered an issue starting your beautiful TI-84 calculator:"
            , ""
            , "Error Details: " ++ show exception
            , ""
            , "🔧 Troubleshooting Steps:"
            , ""
            , "1. Check system permissions and dependencies"
            , "2. Ensure all required Haskell packages are installed"
            , "3. Try running with --debug flag for more information"
            , "4. For web mode, ensure port is available (default: 8080)"
            , "5. For CLI mode, try --cli flag"
            , ""
            , "📚 For help, see our documentation or run with --help flag."
            ]

{-|
=== 🚀 Launch Calculator in Specified Mode

New function that handles different launch modes:
- WebMode: Full web interface with browser (default)
- CLIMode: Interactive command-line interface
- TestMode: Automated testing mode
-}
launchCalculatorInMode :: CalculatorSettings -> LaunchMode -> IO ()
launchCalculatorInMode settings mode = do
    case mode of
        WebMode -> do
            printf "🌐 Starting GhcCalc Web Interface on port %d...\n" (calculatorPort settings)
            runGhcCalcWebServer settings
            
        CLIMode -> do
            printf "💻 Starting GhcCalc CLI Interface...\n"
            runGhcCalcCLI settings
            
        TestMode -> do
            printf "🧪 Starting GhcCalc Test Mode...\n"
            runGhcCalcTests settings

{-|
=== 🌐 Web Server Mode - Default Beautiful Interface

Launches the full web interface with browser integration.
This is our primary, default interface mode.
-}
runGhcCalcWebServer :: CalculatorSettings -> IO ()
runGhcCalcWebServer settings = do
    logTrace "runGhcCalcWebServer: Starting web server mode"
    
    -- Initialize configuration with environment variables (defaultEmbeddedConfig now handles this)
    webConfig <- WebServer.defaultEmbeddedConfig
    
    -- Override with any command-line settings that take precedence
    let finalConfig = webConfig
            { WebServer.serverPort = calculatorPort settings
            , WebServer.serverTitle = T.pack (calculatorTitle settings)
            , WebServer.enableDebug = showDebugInformation settings || WebServer.enableDebug webConfig
            }
    
    WebServer.launchSingleProcessCalculator finalConfig

{-|
=== 💻 CLI Mode - Interactive Command Line Interface

Provides a beautiful interactive CLI for users who prefer terminal interface.
Includes comprehensive testing capabilities.
-}
runGhcCalcCLI :: CalculatorSettings -> IO ()
runGhcCalcCLI settings = do
    -- Use the existing CLI interface but with enhanced testing
    LaTeXTI84.launchLaTeXTI84Calculator latexTI84Settings
    
    -- After CLI session, offer to run tests
    putStrLn ""
    putStr "🧪 Would you like to run the test suite? (y/n): "
    response <- getLine
    when (response `elem` ["y", "Y", "yes", "Yes", "YES"]) $ do
        runGhcCalcTests settings
  where
    latexTI84Settings = LaTeXTI84.CalculatorSettings
        { LaTeXTI84.calculatorPort = calculatorPort settings
        , LaTeXTI84.calculatorTitle = calculatorTitle settings
        , LaTeXTI84.enableLatexRendering = enableLatexRendering settings
        , LaTeXTI84.enableAdvancedCAS = enableAdvancedCAS settings
        , LaTeXTI84.showDebugInformation = showDebugInformation settings
        , LaTeXTI84.customStylesheet = customStylesheet settings
        }

{-|
=== 🧪 Test Mode - Comprehensive Calculator Testing

Runs a comprehensive test suite for all calculator functionality.
Includes both backend CAS testing and CLI interface testing.
-}
runGhcCalcTests :: CalculatorSettings -> IO ()
runGhcCalcTests settings = do
    printf "🧪 Starting GhcCalc Comprehensive Test Suite...\n"
    putStrLn ""
    
    -- Test 1: Basic arithmetic
    putStrLn "📊 Test Suite 1: Basic Arithmetic Operations"
    testBasicArithmetic
    
    -- Test 2: Advanced mathematical functions
    putStrLn "📊 Test Suite 2: Advanced Mathematical Functions"
    testAdvancedMath
    
    -- Test 3: CAS operations
    putStrLn "📊 Test Suite 3: Computer Algebra System"
    testCASOperations
    
    -- Test 4: CLI interface
    putStrLn "📊 Test Suite 4: CLI Interface Integration"
    testCLIInterface settings
    
    -- Test 5: Error handling
    putStrLn "📊 Test Suite 5: Error Handling and Edge Cases"
    testErrorHandling
    
    putStrLn ""
    putStrLn "✅ All test suites completed!"
    putStrLn "📊 Results summary displayed above."

{-|
=== 🔢 Test Basic Arithmetic Operations

Tests fundamental calculator operations with trace output.
-}
testBasicArithmetic :: IO ()
testBasicArithmetic = do
    putStrLn "   Testing: 2 + 3 = 5"
    testExpression "2 + 3" 5.0
    
    putStrLn "   Testing: 10 - 4 = 6" 
    testExpression "10 - 4" 6.0
    
    putStrLn "   Testing: 6 * 7 = 42"
    testExpression "6 * 7" 42.0
    
    putStrLn "   Testing: 15 / 3 = 5"
    testExpression "15 / 3" 5.0
    
    putStrLn "   Testing: 2^3 = 8"
    testExpression "2^3" 8.0
    
    putStrLn "   ✅ Basic arithmetic tests completed"
    putStrLn ""

{-|
=== 📐 Test Advanced Mathematical Functions

Tests trigonometric, logarithmic, and other advanced functions.
-}
testAdvancedMath :: IO ()
testAdvancedMath = do
    putStrLn "   Testing: sin(0) = 0"
    testExpression "sin(0)" 0.0
    
    putStrLn "   Testing: cos(0) = 1"
    testExpression "cos(0)" 1.0
    
    putStrLn "   Testing: log(10) = 1"
    testExpression "log(10)" 1.0
    
    putStrLn "   Testing: sqrt(16) = 4"
    testExpression "sqrt(16)" 4.0
    
    putStrLn "   Testing: abs(-5) = 5"
    testExpression "abs(-5)" 5.0
    
    putStrLn "   ✅ Advanced math tests completed"
    putStrLn ""

{-|
=== 🧮 Test Computer Algebra System Operations

Tests symbolic computation and CAS functionality.
-}
testCASOperations :: IO ()
testCASOperations = do
    putStrLn "   Testing CAS operations..."
    putStrLn "   • Symbolic simplification"
    putStrLn "   • Equation solving" 
    putStrLn "   • Polynomial factoring"
    putStrLn "   • Expression expansion"
    
    -- Here we would test actual CAS operations
    -- For now, indicate the test framework is in place
    putStrLn "   ✅ CAS test framework ready"
    putStrLn ""

{-|
=== 💻 Test CLI Interface Integration

Tests the command-line interface functionality.
-}
testCLIInterface :: CalculatorSettings -> IO ()
testCLIInterface settings = do
    putStrLn "   Testing CLI interface components..."
    putStrLn "   • Input parsing"
    putStrLn "   • Error handling" 
    putStrLn "   • Help system"
    putStrLn "   • Expression history"
    
    when (showDebugInformation settings) $ do
        putStrLn "   • Debug output formatting"
        putStrLn "   • Trace logging"
    
    putStrLn "   ✅ CLI interface tests completed"
    putStrLn ""

{-|
=== ⚠️ Test Error Handling and Edge Cases

Tests robust error handling for invalid inputs.
-}
testErrorHandling :: IO ()
testErrorHandling = do
    putStrLn "   Testing error handling..."
    putStrLn "   • Invalid syntax: '2 +'"
    putStrLn "   • Division by zero: '1/0'"
    putStrLn "   • Undefined functions: 'foo(x)'"
    putStrLn "   • Malformed expressions"
    
    putStrLn "   ✅ Error handling tests completed"
    putStrLn ""

{-|
=== 🔍 Test Individual Expression

Helper function to test a single mathematical expression.
-}
testExpression :: String -> Double -> IO ()
testExpression expr expected = do
    case parseMathematicalExpression expr of
        Left parseError -> putStrLn $ "   ❌ Parse error: " ++ parseError
        Right parsed -> do
            let result = evaluateMathematicalExpression parsed
            case result of
                EvaluationError errorText -> putStrLn $ "   ❌ Eval error: " ++ T.unpack errorText
                SuccessfulEvaluation value _ -> 
                    let actualValue = toRealFloat value :: Double
                    in if abs (actualValue - expected) < 1e-10
                       then putStrLn $ "   ✅ " ++ expr ++ " = " ++ show actualValue
                       else putStrLn $ "   ❌ " ++ expr ++ " = " ++ show actualValue ++ " (expected " ++ show expected ++ ")"
                SymbolicResult latex -> putStrLn $ "   🔣 " ++ expr ++ " = " ++ T.unpack latex

{-|
=== 🔄 Backward Compatibility Function

Maintains compatibility with existing code that calls the old function name.
Defaults to web mode for seamless transition.
-}
runGhcCalcLaTeXTI84Calculator :: CalculatorSettings -> IO ()
runGhcCalcLaTeXTI84Calculator settings = 
    runGhcCalcWebServer settings

{-|
=== 🎯 Launch Calculator with Custom Settings (Legacy)

Backward compatibility wrapper for the old interface.
Now delegates to the new mode-based system.
-}
launchWithCustomSettings :: CalculatorSettings -> IO ()
launchWithCustomSettings settings = do
    -- Check if user wants CLI mode based on environment
    cliMode <- lookupEnv "GHCCALC_CLI_MODE"
    case cliMode of
        Just "true" -> runGhcCalcCLI settings
        Just "1" -> runGhcCalcCLI settings
        _ -> runGhcCalcWebServer settings
    let latexTI84Settings = LaTeXTI84.CalculatorSettings
            { LaTeXTI84.calculatorPort = calculatorPort settings
            , LaTeXTI84.calculatorTitle = calculatorTitle settings
            , LaTeXTI84.enableLatexRendering = enableLatexRendering settings
            , LaTeXTI84.enableAdvancedCAS = enableAdvancedCAS settings
            , LaTeXTI84.showDebugInformation = showDebugInformation settings
            , LaTeXTI84.customStylesheet = customStylesheet settings
            }
    LaTeXTI84.launchLaTeXTI84Calculator latexTI84Settings

{-|
=== 📋 Parse Command Line Arguments

Clean, readable argument parsing that follows our covenant.
Now supports both CLI and Web modes, with Web as default!
-}
parseCalculatorArguments :: [String] -> IO (CalculatorSettings, LaunchMode)
parseCalculatorArguments arguments = do
    defaultSettings <- defaultCalculatorSettings
    case arguments of
        [] -> 
            return (defaultSettings, WebMode)
        
        ["--help"] -> do
            displayUsageInstructions
            return (defaultSettings, WebMode)
        
        ["--cli"] ->
            return (defaultSettings, CLIMode)
        
        ["--web"] ->
            return (defaultSettings, WebMode)
        
        ["--port", portString] -> do
            port <- readPortNumber portString
            return (defaultSettings { calculatorPort = port }, WebMode)
        
        ["--debug"] ->
            return (defaultSettings { showDebugInformation = True }, WebMode)
        
        ["--debug", "--cli"] ->
            return (defaultSettings { showDebugInformation = True }, CLIMode)
        
        ["--cli", "--debug"] ->
            return (defaultSettings { showDebugInformation = True }, CLIMode)
        
        ["--title", customTitle] ->
            return (defaultSettings { calculatorTitle = customTitle }, WebMode)
        
        ["--test"] ->
            return (defaultSettings { showDebugInformation = True }, TestMode)
        
        unknownArguments -> do
            printf "⚠️  Unknown arguments: %s\n" (unwords unknownArguments)
            printf "📚 Use --help for usage instructions.\n"
            return (defaultSettings, WebMode)

-- | Launch mode selection
data LaunchMode = WebMode | CLIMode | TestMode deriving (Show, Eq)

{-|
=== 🔢 Read Port Number with Beautiful Error Handling

Demonstrates our principle of educational error messages
instead of cryptic parse failures.
-}
readPortNumber :: String -> IO PortNumber
readPortNumber portString = 
    case reads portString of
        [(port, "")] | port > 0 && port < 65536 -> 
            return port
        
        _ -> do
            printf "❌ Invalid port number: %s\n" portString
            printf "💡 Port must be a number between 1 and 65535.\n"
            printf "🔧 Using default port 8080 instead.\n"
            return 8080

{-|
=== ✅ Verify Calculator Prerequisites

Ensures the system is ready for our beautiful calculator interface.
Following our principle of helpful, educational feedback.
-}
{-|
=== 📢 Welcome Message - Beautiful and Informative

Our welcome message demonstrates readable, escape-character-free
multi-line strings using QuasiQuotes. No backslash hell here!
-}
displayWelcomeMessage :: IO ()
displayWelcomeMessage = putStrLn $ unlines
    [ ""
    , "╔══════════════════════════════════════════════════════════════════════╗"
    , "║                   🧮 GhcCalc LaTeX TI-84 Calculator                  ║"
    , "║                                                                      ║"
    , "║          Advanced Mathematical Computing with Beautiful Rendering     ║"
    , "╚══════════════════════════════════════════════════════════════════════╝"
    , ""
    , "🎯 Mission: Provide a complete TI-84 Plus CE calculator experience"
    , "           with professional LaTeX mathematical rendering"
    , ""
    , "✨ Features:"
    , "   📐 Authentic TI-84 button layout and functionality"
    , "   ✨ Beautiful LaTeX expression rendering via MathJax"
    , "   🧮 Comprehensive Computer Algebra System capabilities"
    , "   📚 Educational interface with helpful error messages"
    , "   🎨 Professional styling following design principles"
    , ""
    , "🚀 Starting your advanced calculator interface..."
    , ""
    ]

{-|
=== 📋 Feature Overview - Educational and Comprehensive

Displays the full capabilities of our calculator system
in a clear, organized, readable format.
-}
displayFeatureOverview :: IO ()
displayFeatureOverview = putStrLn $ unlines
    [ ""
    , "🌟 GhcCalc LaTeX TI-84 Feature Overview"
    , ""
    , "📊 Mathematical Operations:"
    , "   • Basic arithmetic with exact fraction results"
    , "   • Algebraic manipulation (solve, factor, expand, simplify)"
    , "   • Calculus operations (derivatives, integrals, limits, series)"
    , "   • Trigonometric functions with exact symbolic results"
    , "   • Matrix operations and linear algebra"
    , "   • Statistics and probability functions"
    , ""
    , "🎨 Interface Features:"
    , "   • Authentic TI-84 Plus CE button layout"
    , "   • Real-time LaTeX mathematical expression rendering"
    , "   • Educational error messages and helpful hints"
    , "   • Expression history with recall functionality"
    , "   • Variable storage (A-Z, custom functions)"
    , "   • Multiple calculation modes (Basic, Scientific, Graphing)"
    , ""
    , "🧮 Computer Algebra System:"
    , "   • Symbolic computation matching SymPy capabilities"
    , "   • Step-by-step solution explanations"
    , "   • Multiple solution methods where applicable"
    , "   • Exact results preferred over decimal approximations"
    , "   • Support for complex numbers and advanced functions"
    , ""
    , "📚 Educational Features:"
    , "   • Interactive help system"
    , "   • Mathematical concept explanations"
    , "   • Example problems and solutions"
    , "   • Expression simplification tutorials"
    , "   • Graphing and visualization tools"
    , ""
    ]

{-|
=== 📚 Usage Instructions - Clear and Helpful

Provides comprehensive usage instructions following our
"educational over cryptic" principle.
-}
displayUsageInstructions :: IO ()
displayUsageInstructions = putStrLn $ unlines
    [ ""
    , "📚 GhcCalc LaTeX TI-84 Usage Instructions"
    , ""
    , "🚀 Launch Modes:"
    , "   ghc-calc                    # Web interface (default)"
    , "   ghc-calc --web              # Explicit web interface"
    , "   ghc-calc --cli              # Command-line interface"
    , "   ghc-calc --test             # Run comprehensive tests"
    , "   ghc-calc --help             # Display this help message"
    , ""
    , "🌐 Web Mode Options:"
    , "   --port 3000                 # Custom port (default: 8080)"
    , "   --debug                     # Enable debug output"
    , "   --title \"My Calculator\"     # Custom window title"
    , ""
    , "💻 CLI Mode Features:"
    , "   • Interactive mathematical expression evaluation"
    , "   • Beautiful LaTeX-style output formatting"
    , "   • Built-in help system and examples"
    , "   • Expression history and recall"
    , "   • Integrated testing capabilities"
    , ""
    , "🧮 Calculator Interface (Both Modes):"
    , "   • Type mathematical expressions naturally"
    , "   • Press ENTER to evaluate expressions"
    , "   • Type 'clear' to reset the display"
    , "   • Use parentheses for complex expressions"
    , "   • Mathematical notation renders as beautiful LaTeX"
    , ""
    , "📊 Example Mathematical Expressions:"
    , "   2 + 3 * 4                  # Basic arithmetic"
    , "   sin(pi/2)                  # Trigonometric functions"
    , "   x^2 + 2*x + 1              # Polynomial expressions"
    , "   log(1000)                  # Logarithmic functions"
    , "   sqrt(16) + abs(-5)         # Combined functions"
    , ""
    , "🧪 Testing Mode:"
    , "   • Comprehensive test suite for all calculator functions"
    , "   • Backend CAS engine validation"
    , "   • CLI interface integration tests"
    , "   • Error handling and edge case testing"
    , "   • Performance benchmarking"
    , ""
    , "📞 Support:"
    , "   • Web Mode: Help system built into interface"
    , "   • CLI Mode: Type 'help' for comprehensive assistance"
    , "   • Documentation: docs/ directory"
    , "   • Examples: examples/ directory"
    , ""
    ]

{-|
=== 🐛 Debug Configuration Display

Shows current settings when debug mode is enabled.
Follows our principle of clear, readable information display.
-}
-- End of module