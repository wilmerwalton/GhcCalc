{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecordWildCards #-}

{-|
Module      : GhcCalc.Tests.Selenium.Categories.Arithmetic
Description : Arithmetic Mathematical Operations - Comprehensive Selenium Validation
Copyright   : (c) GhcCalc Team, 2025
License     : MIT
Maintainer  : ghc-calc@example.com
Stability   : experimental

Comprehensive Haskell Selenium testing for fundamental arithmetic operations
through the complete GhcCalc pipeline: Keyboard → SymPy → Display validation.

Test Coverage:
- Addition, Subtraction, Multiplication, Division with full precision validation
- Order of operations (PEMDAS/BODMAS) with complex nested expressions
- Edge cases: division by zero, overflow, underflow, floating-point precision
- Mixed integer/decimal operations with tolerance validation
- Parenthetical expressions and operator precedence verification
- Performance benchmarking for all arithmetic computations

Embodies rigorous mathematical validation standards with zero tolerance for
computational errors or performance degradation.
-}

module GhcCalc.Tests.Selenium.Categories.Arithmetic
    ( arithmeticTestSuite
    , basicAdditionTests
    , basicSubtractionTests
    , basicMultiplicationTests
    , basicDivisionTests
    , orderOfOperationsTests
    , edgeCaseTests
    , performanceTests
    , runArithmeticValidation
    ) where

import qualified Data.Text as T
import Data.Text (Text)
import qualified Data.Scientific as Scientific
import Data.Scientific (Scientific)
import qualified Data.Time as Time
import Data.Time (NominalDiffTime)

import GhcCalc.Tests.Selenium.Framework.Base

-- ============================================================================
-- COMPREHENSIVE ARITHMETIC TEST SUITE DEFINITION
-- ============================================================================

{-@ arithmeticTestSuite :: [TestCase] @-}
arithmeticTestSuite :: [TestCase]
arithmeticTestSuite = concat
    [ basicAdditionTests
    , basicSubtractionTests  
    , basicMultiplicationTests
    , basicDivisionTests
    , orderOfOperationsTests
    , edgeCaseTests
    , performanceTests
    ]

-- ============================================================================
-- BASIC ADDITION OPERATION TESTS
-- ============================================================================

{-@ basicAdditionTests :: [TestCase] @-}
basicAdditionTests :: [TestCase]
basicAdditionTests = 
    [ TestCase
        { testName = "basic_addition_integers"
        , testCategory = Arithmetic
        , inputSequence = "2+3"
        , expectedResult = "5" 
        , expectedDisplay = "5"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Basic integer addition validation"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["basic_arithmetic"]
        }
    , TestCase
        { testName = "basic_addition_decimals"
        , testCategory = Arithmetic
        , inputSequence = "2.5+3.7"
        , expectedResult = "6.2"
        , expectedDisplay = "6.2" 
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Decimal addition with precision validation"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["decimal_arithmetic"]
        }
    , TestCase  
        { testName = "addition_negative_numbers"
        , testCategory = Arithmetic
        , inputSequence = "(-5)+3"
        , expectedResult = "-2"
        , expectedDisplay = "-2"
        , numericalTolerance = 1e-10  
        , maxResponseTime = 2.0
        , testDescription = "Addition with negative numbers"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["negative_numbers"]
        }
    , TestCase
        { testName = "addition_large_numbers"
        , testCategory = Arithmetic
        , inputSequence = "999999999+1"
        , expectedResult = "1000000000"
        , expectedDisplay = "1000000000"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Large number addition validation"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["large_integers"]
        }
    , TestCase
        { testName = "addition_multiple_terms"
        , testCategory = Arithmetic
        , inputSequence = "1+2+3+4+5"
        , expectedResult = "15"
        , expectedDisplay = "15"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0  
        , testDescription = "Multiple term addition"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["basic_arithmetic"]
        }
    ]

-- ============================================================================
-- BASIC SUBTRACTION OPERATION TESTS  
-- ============================================================================

{-@ basicSubtractionTests :: [TestCase] @-}
basicSubtractionTests :: [TestCase]
basicSubtractionTests =
    [ TestCase
        { testName = "basic_subtraction_integers"
        , testCategory = Arithmetic
        , inputSequence = "8-3"
        , expectedResult = "5"
        , expectedDisplay = "5"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Basic integer subtraction"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["basic_arithmetic"]
        }
    , TestCase
        { testName = "subtraction_resulting_negative"
        , testCategory = Arithmetic
        , inputSequence = "3-8" 
        , expectedResult = "-5"
        , expectedDisplay = "-5"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Subtraction resulting in negative value"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["negative_numbers"]
        }
    , TestCase
        { testName = "subtraction_decimals"
        , testCategory = Arithmetic
        , inputSequence = "7.8-2.3"
        , expectedResult = "5.5"
        , expectedDisplay = "5.5"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Decimal subtraction validation"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["decimal_arithmetic"]
        }
    , TestCase
        { testName = "subtraction_from_zero"
        , testCategory = Arithmetic
        , inputSequence = "0-7"
        , expectedResult = "-7"
        , expectedDisplay = "-7"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Subtraction from zero"
        , isEdgeCase = False  
        , requiredSymPyFeatures = ["negative_numbers"]
        }
    ]

-- ============================================================================
-- BASIC MULTIPLICATION OPERATION TESTS
-- ============================================================================

{-@ basicMultiplicationTests :: [TestCase] @-}
basicMultiplicationTests :: [TestCase]
basicMultiplicationTests =
    [ TestCase
        { testName = "basic_multiplication_integers"
        , testCategory = Arithmetic
        , inputSequence = "4*7"
        , expectedResult = "28"
        , expectedDisplay = "28"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Basic integer multiplication"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["basic_arithmetic"]
        }
    , TestCase
        { testName = "multiplication_by_zero"
        , testCategory = Arithmetic
        , inputSequence = "42*0"
        , expectedResult = "0"
        , expectedDisplay = "0"  
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Multiplication by zero"
        , isEdgeCase = True
        , requiredSymPyFeatures = ["basic_arithmetic"]
        }
    , TestCase
        { testName = "multiplication_negative"
        , testCategory = Arithmetic
        , inputSequence = "(-3)*4"
        , expectedResult = "-12"
        , expectedDisplay = "-12"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Multiplication with negative numbers"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["negative_numbers"]
        }
    , TestCase
        { testName = "multiplication_decimals"
        , testCategory = Arithmetic
        , inputSequence = "2.5*4.2"
        , expectedResult = "10.5"
        , expectedDisplay = "10.5"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Decimal multiplication"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["decimal_arithmetic"]
        }
    ]

-- ============================================================================
-- BASIC DIVISION OPERATION TESTS
-- ============================================================================

{-@ basicDivisionTests :: [TestCase] @-}
basicDivisionTests :: [TestCase]
basicDivisionTests =
    [ TestCase
        { testName = "basic_division_integers"
        , testCategory = Arithmetic  
        , inputSequence = "15/3"
        , expectedResult = "5"
        , expectedDisplay = "5"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Basic integer division"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["basic_arithmetic"]
        }
    , TestCase
        { testName = "division_with_remainder"
        , testCategory = Arithmetic
        , inputSequence = "7/2"
        , expectedResult = "3.5" 
        , expectedDisplay = "3.5"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Division with decimal result"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["decimal_arithmetic"]
        }
    , TestCase
        { testName = "division_by_zero"
        , testCategory = Arithmetic
        , inputSequence = "5/0"
        , expectedResult = "zoo"  -- SymPy complex infinity
        , expectedDisplay = "∞"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Division by zero edge case"
        , isEdgeCase = True
        , requiredSymPyFeatures = ["infinity_handling"]
        }
    , TestCase
        { testName = "division_decimals"
        , testCategory = Arithmetic
        , inputSequence = "8.4/2.1"
        , expectedResult = "4"
        , expectedDisplay = "4" 
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Decimal division"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["decimal_arithmetic"]
        }
    ]

-- ============================================================================  
-- ORDER OF OPERATIONS (PEMDAS/BODMAS) TESTS
-- ============================================================================

{-@ orderOfOperationsTests :: [TestCase] @-}
orderOfOperationsTests :: [TestCase]
orderOfOperationsTests =
    [ TestCase
        { testName = "order_multiplication_before_addition"
        , testCategory = Arithmetic
        , inputSequence = "2+3*4"
        , expectedResult = "14"
        , expectedDisplay = "14"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Multiplication precedence over addition"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["operator_precedence"]
        }
    , TestCase
        { testName = "order_division_before_subtraction"
        , testCategory = Arithmetic
        , inputSequence = "10-8/2"
        , expectedResult = "6"
        , expectedDisplay = "6"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Division precedence over subtraction"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["operator_precedence"]
        }
    , TestCase
        { testName = "order_parentheses_override"
        , testCategory = Arithmetic
        , inputSequence = "(2+3)*4"
        , expectedResult = "20"
        , expectedDisplay = "20"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Parentheses override operator precedence"
        , isEdgeCase = False  
        , requiredSymPyFeatures = ["parentheses_grouping"]
        }
    , TestCase
        { testName = "order_nested_parentheses"
        , testCategory = Arithmetic
        , inputSequence = "2*((3+4)*5)"
        , expectedResult = "70"
        , expectedDisplay = "70"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Nested parentheses evaluation"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["nested_grouping"]
        }
    , TestCase
        { testName = "order_complex_expression"
        , testCategory = Arithmetic
        , inputSequence = "2+3*4-5/2"
        , expectedResult = "11.5"
        , expectedDisplay = "11.5"
        , numericalTolerance = 1e-10  
        , maxResponseTime = 2.0
        , testDescription = "Complex expression with multiple operations"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["complex_expressions"]
        }
    ]

-- ============================================================================
-- EDGE CASES AND PRECISION VALIDATION TESTS  
-- ============================================================================

{-@ edgeCaseTests :: [TestCase] @-}
edgeCaseTests :: [TestCase]
edgeCaseTests =
    [ TestCase
        { testName = "very_small_numbers"
        , testCategory = Arithmetic
        , inputSequence = "0.000001+0.000002"
        , expectedResult = "3e-6"
        , expectedDisplay = "0.000003"
        , numericalTolerance = 1e-12
        , maxResponseTime = 2.0
        , testDescription = "Very small number precision validation"
        , isEdgeCase = True
        , requiredSymPyFeatures = ["scientific_notation"]
        }
    , TestCase
        { testName = "very_large_numbers"
        , testCategory = Arithmetic
        , inputSequence = "1e10*1e10"
        , expectedResult = "1e20"
        , expectedDisplay = "1e+20"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Very large number handling" 
        , isEdgeCase = True
        , requiredSymPyFeatures = ["scientific_notation", "large_numbers"]
        }
    , TestCase
        { testName = "floating_point_precision"
        , testCategory = Arithmetic
        , inputSequence = "0.1+0.2"
        , expectedResult = "0.3"
        , expectedDisplay = "0.3"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Floating-point precision validation"
        , isEdgeCase = True
        , requiredSymPyFeatures = ["exact_arithmetic"]
        }
    , TestCase
        { testName = "repeated_operations"
        , testCategory = Arithmetic
        , inputSequence = "1+1+1+1+1+1+1+1+1+1"
        , expectedResult = "10"
        , expectedDisplay = "10"
        , numericalTolerance = 1e-10
        , maxResponseTime = 2.0
        , testDescription = "Repeated addition operations"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["basic_arithmetic"]
        }
    ]

-- ============================================================================
-- PERFORMANCE VALIDATION TESTS
-- ============================================================================  

{-@ performanceTests :: [TestCase] @-}
performanceTests :: [TestCase]
performanceTests =
    [ TestCase
        { testName = "performance_simple_addition"
        , testCategory = Arithmetic
        , inputSequence = "1+1"
        , expectedResult = "2"
        , expectedDisplay = "2"
        , numericalTolerance = 1e-10
        , maxResponseTime = 0.5  -- Strict performance requirement
        , testDescription = "Simple addition performance benchmark"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["basic_arithmetic"]
        }
    , TestCase
        { testName = "performance_complex_expression"
        , testCategory = Arithmetic  
        , inputSequence = "((1+2)*3-4)/5+6*7-8+9"
        , expectedResult = "52.8"
        , expectedDisplay = "52.8"
        , numericalTolerance = 1e-10
        , maxResponseTime = 1.0  -- Complex expression limit
        , testDescription = "Complex arithmetic expression performance"
        , isEdgeCase = False
        , requiredSymPyFeatures = ["complex_expressions"]
        }
    ]

-- ============================================================================
-- ARITHMETIC TEST EXECUTION FUNCTIONS
-- ============================================================================

{-@ runArithmeticValidation :: Text -> IO [TestResult] @-}
runArithmeticValidation :: Text -> IO [TestResult]
runArithmeticValidation serverUrl = do
    putStrLn "🧮 Executing Comprehensive Arithmetic Validation Suite..."
    putStrLn $ "📊 Total arithmetic tests: " ++ show (length arithmeticTestSuite)
    
    results <- executeTestSuite arithmeticTestSuite serverUrl
    
    let passedTests = length $ filter (validationSuccess . validationResult) results
    let failedTests = length results - passedTests
    
    putStrLn $ "✅ Arithmetic tests passed: " ++ show passedTests
    putStrLn $ "❌ Arithmetic tests failed: " ++ show failedTests
    
    -- Generate category-specific reports
    generateTestReport results
    generatePerformanceReport results
    
    return results