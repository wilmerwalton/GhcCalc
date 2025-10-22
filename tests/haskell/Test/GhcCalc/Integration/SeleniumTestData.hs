{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : Test.GhcCalc.Integration.SeleniumTestData
Description : Comprehensive test data for Selenium WebDriver testing  
Copyright   : (c) 2025 GhcCalc Project
License     : MIT
Maintainer  : maintainer@ghccalc.org
Stability   : experimental

This module provides comprehensive test data for Selenium WebDriver testing of the
GhcCalc TI-84 Plus CE calculator interface. It includes:

* Complete button definitions for all TI-84 Plus CE buttons
* Mathematical test cases covering all calculator functions  
* Error scenario test cases
* Performance test scenarios
* Layout verification test data

This supports comprehensive testing as recommended in the coverage analysis.
-}

module Test.GhcCalc.Integration.SeleniumTestData
    ( -- * Button Definitions  
      ti84ButtonsComplete
    , essentialButtons
    , numberButtons
    , operationButtons
    , functionButtons
      -- * Mathematical Test Cases
    , basicArithmeticTests
    , orderOfOperationsTests  
    , trigonometricTests
    , logarithmicTests
    , complexExpressionTests
      -- * Error Test Cases
    , mathErrorTests
    , syntaxErrorTests
    , inputErrorTests
      -- * Performance Test Cases
    , performanceTests
    , stressTestScenarios
      -- * Layout Test Data
    , expectedLayoutElements
    , buttonPositionTests
    ) where

import Test.GhcCalc.Integration.SeleniumHelpers
import qualified Data.Text as T
import Data.Text (Text)
import Data.Scientific (fromFloatDigits)

-- | Complete TI-84 Plus CE Button Layout (38 buttons total)

ti84ButtonsComplete :: [CalculatorButton]
ti84ButtonsComplete = 
  [ -- Row 1: Function buttons  
    CalculatorButton "y-equals" "Y=" FunctionButton 1 1
  , CalculatorButton "window" "WINDOW" FunctionButton 1 2
  , CalculatorButton "zoom" "ZOOM" FunctionButton 1 3
  , CalculatorButton "trace" "TRACE" FunctionButton 1 4
  , CalculatorButton "graph" "GRAPH" FunctionButton 1 5
  
  -- Row 2: Modifier and control buttons
  , CalculatorButton "2nd" "2nd" ModifierButton 2 1  
  , CalculatorButton "mode" "MODE" ControlButton 2 2
  , CalculatorButton "del" "DEL" ControlButton 2 3
  , CalculatorButton "alpha" "ALPHA" ModifierButton 2 4
  , CalculatorButton "clear" "CLEAR" ControlButton 2 5
  
  -- Row 3: Advanced functions
  , CalculatorButton "x-inverse" "x⁻¹" FunctionButton 3 1
  , CalculatorButton "sin" "SIN" FunctionButton 3 2
  , CalculatorButton "cos" "COS" FunctionButton 3 3  
  , CalculatorButton "tan" "TAN" FunctionButton 3 4
  , CalculatorButton "enter" "ENTER" ControlButton 3 5
  
  -- Row 4: Mathematical functions
  , CalculatorButton "x-squared" "x²" FunctionButton 4 1
  , CalculatorButton "comma" "," ControlButton 4 2
  , CalculatorButton "left-paren" "(" ControlButton 4 3
  , CalculatorButton "right-paren" ")" ControlButton 4 4
  , CalculatorButton "divide" "÷" ArithmeticButton 4 5
  
  -- Row 5: Logarithmic functions  
  , CalculatorButton "log" "LOG" FunctionButton 5 1
  , CalculatorButton "7" "7" NumericButton 5 2
  , CalculatorButton "8" "8" NumericButton 5 3
  , CalculatorButton "9" "9" NumericButton 5 4
  , CalculatorButton "multiply" "×" ArithmeticButton 5 5
  
  -- Row 6: Natural log and numbers
  , CalculatorButton "ln" "LN" FunctionButton 6 1
  , CalculatorButton "4" "4" NumericButton 6 2  
  , CalculatorButton "5" "5" NumericButton 6 3
  , CalculatorButton "6" "6" NumericButton 6 4
  , CalculatorButton "subtract" "−" ArithmeticButton 6 5
  
  -- Row 7: Storage and numbers  
  , CalculatorButton "sto" "STO►" FunctionButton 7 1
  , CalculatorButton "1" "1" NumericButton 7 2
  , CalculatorButton "2" "2" NumericButton 7 3
  , CalculatorButton "3" "3" NumericButton 7 4
  , CalculatorButton "add" "+" ArithmeticButton 7 5
  
  -- Row 8: Control and numbers
  , CalculatorButton "on" "ON" ControlButton 8 1
  , CalculatorButton "0" "0" NumericButton 8 2
  , CalculatorButton "decimal" "." NumericButton 8 3
  , CalculatorButton "negative" "(−)" ArithmeticButton 8 4
  ]

-- | Essential buttons for basic calculator functionality  
essentialButtons :: [CalculatorButton]
essentialButtons = filter isEssential ti84ButtonsComplete
  where
    isEssential btn = btnKey btn `elem` 
      [ "0", "1", "2", "3", "4", "5", "6", "7", "8", "9"
      , "add", "subtract", "multiply", "divide", "decimal"
      , "enter", "clear", "2nd", "alpha"
      ]

-- | Number buttons (0-9)
numberButtons :: [CalculatorButton]  
numberButtons = filter (\btn -> btnType btn == NumericButton) ti84ButtonsComplete

-- | Arithmetic operation buttons
operationButtons :: [CalculatorButton]
operationButtons = filter (\btn -> btnType btn == ArithmeticButton) ti84ButtonsComplete

-- | Mathematical function buttons  
functionButtons :: [CalculatorButton]
functionButtons = filter (\btn -> btnType btn == FunctionButton) ti84ButtonsComplete

-- | Mathematical Test Cases

-- | Basic arithmetic test cases (Priority Recommendation #3)
basicArithmeticTests :: [MathTest]
basicArithmeticTests =
  [ MathTest "2+3" (Right $ fromFloatDigits 5.0) "Simple addition" BasicArithmetic 0.001
  , MathTest "10-4" (Right $ fromFloatDigits 6.0) "Simple subtraction" BasicArithmetic 0.001  
  , MathTest "3*4" (Right $ fromFloatDigits 12.0) "Simple multiplication" BasicArithmetic 0.001
  , MathTest "15/3" (Right $ fromFloatDigits 5.0) "Simple division" BasicArithmetic 0.001
  , MathTest "7.5+2.5" (Right $ fromFloatDigits 10.0) "Decimal addition" BasicArithmetic 0.001
  , MathTest "9.8-3.2" (Right $ fromFloatDigits 6.6) "Decimal subtraction" BasicArithmetic 0.01
  , MathTest "2.5*4" (Right $ fromFloatDigits 10.0) "Decimal multiplication" BasicArithmetic 0.001  
  , MathTest "12.6/3" (Right $ fromFloatDigits 4.2) "Decimal division" BasicArithmetic 0.01
  , MathTest "0+5" (Right $ fromFloatDigits 5.0) "Addition with zero" BasicArithmetic 0.001
  , MathTest "8-0" (Right $ fromFloatDigits 8.0) "Subtraction with zero" BasicArithmetic 0.001
  , MathTest "6*1" (Right $ fromFloatDigits 6.0) "Multiplication by one" BasicArithmetic 0.001
  , MathTest "15/1" (Right $ fromFloatDigits 15.0) "Division by one" BasicArithmetic 0.001
  ]

-- | Order of operations test cases (Priority Recommendation #3)
orderOfOperationsTests :: [MathTest] 
orderOfOperationsTests =
  [ MathTest "2+3*4" (Right $ fromFloatDigits 14.0) "Multiplication before addition" AlgebraicOperations 0.001
  , MathTest "10-2*3" (Right $ fromFloatDigits 4.0) "Multiplication before subtraction" AlgebraicOperations 0.001
  , MathTest "(2+3)*4" (Right $ fromFloatDigits 20.0) "Parentheses override precedence" AlgebraicOperations 0.001
  , MathTest "2*(3+4)" (Right $ fromFloatDigits 14.0) "Parentheses in multiplication" AlgebraicOperations 0.001
  , MathTest "20/4/2" (Right $ fromFloatDigits 2.5) "Left-to-right division" AlgebraicOperations 0.01
  , MathTest "2*3+4*5" (Right $ fromFloatDigits 26.0) "Multiple operations same precedence" AlgebraicOperations 0.001
  , MathTest "((2+3)*4)-5" (Right $ fromFloatDigits 15.0) "Nested parentheses" AlgebraicOperations 0.001
  , MathTest "(2+3)*(4-1)" (Right $ fromFloatDigits 15.0) "Multiple parentheses" AlgebraicOperations 0.001
  , MathTest "1+2*3-4/2" (Right $ fromFloatDigits 5.0) "Mixed operations" AlgebraicOperations 0.001
  , MathTest "(1+2)*(3-4)" (Right $ fromFloatDigits (-3.0)) "Negative result" AlgebraicOperations 0.001
  ]

-- | Trigonometric function test cases (Priority Recommendation #3)  
trigonometricTests :: [MathTest]
trigonometricTests =
  [ MathTest "sin(0)" (Right $ fromFloatDigits 0.0) "Sine of zero" TrigonometricFunctions 0.001
  , MathTest "cos(0)" (Right $ fromFloatDigits 1.0) "Cosine of zero" TrigonometricFunctions 0.001
  , MathTest "tan(0)" (Right $ fromFloatDigits 0.0) "Tangent of zero" TrigonometricFunctions 0.001
  , MathTest "sin(90)" (Right $ fromFloatDigits 1.0) "Sine of 90 degrees" TrigonometricFunctions 1.0  -- Allow 1% error
  , MathTest "cos(90)" (Right $ fromFloatDigits 0.0) "Cosine of 90 degrees" TrigonometricFunctions 1.0
  , MathTest "sin(30)" (Right $ fromFloatDigits 0.5) "Sine of 30 degrees" TrigonometricFunctions 1.0
  , MathTest "cos(60)" (Right $ fromFloatDigits 0.5) "Cosine of 60 degrees" TrigonometricFunctions 1.0
  , MathTest "tan(45)" (Right $ fromFloatDigits 1.0) "Tangent of 45 degrees" TrigonometricFunctions 1.0
  ]

-- | Logarithmic function test cases (Priority Recommendation #3)
logarithmicTests :: [MathTest]
logarithmicTests = 
  [ MathTest "log(1)" (Right $ fromFloatDigits 0.0) "Log base 10 of 1" LogarithmicFunctions 0.001
  , MathTest "log(10)" (Right $ fromFloatDigits 1.0) "Log base 10 of 10" LogarithmicFunctions 0.001
  , MathTest "log(100)" (Right $ fromFloatDigits 2.0) "Log base 10 of 100" LogarithmicFunctions 0.001
  , MathTest "ln(1)" (Right $ fromFloatDigits 0.0) "Natural log of 1" LogarithmicFunctions 0.001
  , MathTest "ln(2.718)" (Right $ fromFloatDigits 1.0) "Natural log of e (approx)" LogarithmicFunctions 5.0  -- 5% tolerance
  , MathTest "log(1000)" (Right $ fromFloatDigits 3.0) "Log base 10 of 1000" LogarithmicFunctions 0.001
  ]

-- | Complex expression test cases (Priority Recommendation #3)
complexExpressionTests :: [MathTest]
complexExpressionTests =
  [ MathTest "sin(cos(0))" (Right $ fromFloatDigits 0.841) "Nested trig functions" TrigonometricFunctions 5.0
  , MathTest "log(10^2)" (Right $ fromFloatDigits 2.0) "Log of power" LogarithmicFunctions 1.0  
  , MathTest "(2^3)+(3^2)" (Right $ fromFloatDigits 17.0) "Multiple exponentiation" AlgebraicOperations 0.001
  , MathTest "sqrt(sin(90)^2+cos(90)^2)" (Right $ fromFloatDigits 1.0) "Pythagorean identity" TrigonometricFunctions 1.0
  , MathTest "((2+3)*4-5)/3" (Right $ fromFloatDigits 5.0) "Complex nested operations" AlgebraicOperations 0.001
  ]

-- | Error Test Cases (Priority Recommendation #2)

-- | Mathematical error test cases  
mathErrorTests :: [ErrorTest]
mathErrorTests = 
  [ ErrorTest "1/0" MathematicalError "Division by zero"
  , ErrorTest "log(-1)" MathematicalError "Logarithm of negative number"
  , ErrorTest "log(0)" MathematicalError "Logarithm of zero"
  , ErrorTest "sqrt(-1)" MathematicalError "Square root of negative number"  
  , ErrorTest "ln(-5)" MathematicalError "Natural log of negative number"
  , ErrorTest "ln(0)" MathematicalError "Natural log of zero"
  , ErrorTest "tan(90)" MathematicalError "Tangent of 90 degrees (undefined)"
  , ErrorTest "0/0" MathematicalError "Indeterminate form"
  ]

-- | Syntax error test cases
syntaxErrorTests :: [ErrorTest]
syntaxErrorTests =
  [ ErrorTest "2++" SyntaxError "Double operator"
  , ErrorTest "++2" SyntaxError "Leading double operator" 
  , ErrorTest "2+-*3" SyntaxError "Multiple consecutive operators"
  , ErrorTest "(((" SyntaxError "Unclosed parentheses"
  , ErrorTest ")))" SyntaxError "Unmatched closing parentheses"
  , ErrorTest "(2+3" SyntaxError "Missing closing parenthesis"
  , ErrorTest "2+3)" SyntaxError "Missing opening parenthesis"
  , ErrorTest "sin(" SyntaxError "Incomplete function call"
  , ErrorTest "log)" SyntaxError "Function without opening parenthesis"
  , ErrorTest ".." SyntaxError "Double decimal point"
  , ErrorTest "2..3" SyntaxError "Invalid decimal notation"
  ]

-- | Input error test cases
inputErrorTests :: [ErrorTest]
inputErrorTests =
  [ ErrorTest "" SyntaxError "Empty input"
  , ErrorTest "   " SyntaxError "Whitespace only input"
  , ErrorTest "*" SyntaxError "Single operator"
  , ErrorTest "/" SyntaxError "Single division operator"  
  , ErrorTest "+" SyntaxError "Single addition operator"
  , ErrorTest "-" SyntaxError "Single subtraction operator"
  ]

-- | Performance Test Cases (Priority Recommendation #4)

-- | Performance test scenarios
performanceTests :: [Text]
performanceTests = 
  [ "Simple calculation: 2+2"
  , "Complex calculation: sin(cos(tan(log(5))))"
  , "Large number: 999999999*999999999"
  , "Many operations: 1+2+3+4+5+6+7+8+9+10"
  , "Nested functions: log(sin(cos(tan(45))))"
  ]

-- | Stress test scenarios for button responsiveness
stressTestScenarios :: [(Text, [Text])]  -- (description, button sequence)
stressTestScenarios = 
  [ ("Rapid number entry", ["1", "2", "3", "4", "5", "6", "7", "8", "9", "0"])
  , ("Rapid operations", ["add", "subtract", "multiply", "divide"])
  , ("Modifier sequence", ["2nd", "alpha", "clear", "2nd", "alpha"])
  , ("Mixed rapid input", ["1", "add", "2", "multiply", "3", "subtract", "4"])
  , ("Function sequence", ["sin", "cos", "tan", "log", "ln"])
  ]

-- | Layout Test Data

-- | Expected layout elements for authenticity verification
expectedLayoutElements :: [Text]
expectedLayoutElements = 
  [ "calculator"           -- Main calculator container
  , "screen"              -- Display screen  
  , "button-grid"         -- Button layout area
  , "brand-label"         -- TI-84 Plus CE branding
  , "display-main"        -- Primary display
  , "display-result"      -- Result area
  , "display-history"     -- History area
  , "error-message"       -- Error message area
  , "modifier-indicator"  -- 2nd/ALPHA indicator
  , "status-bar"          -- Status bar
  ]

-- | Button position test cases for layout verification
buttonPositionTests :: [(Text, (Int, Int, Int, Int))]  -- (button, expected bounds)
buttonPositionTests = 
  [ ("enter", (400, 200, 80, 120))    -- ENTER: right side, tall
  , ("0", (200, 350, 60, 40))         -- 0: bottom row, wide  
  , ("clear", (350, 100, 60, 40))     -- CLEAR: top right area
  , ("2nd", (50, 100, 60, 40))        -- 2ND: top left area
  , ("alpha", (250, 100, 60, 40))     -- ALPHA: near 2ND
  ]