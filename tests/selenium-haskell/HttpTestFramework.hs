{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE RecordWildCards #-}

{-|
Module      : Main
Description : GhcCalc Mathematical Test Framework - HTTP-Based Validation  
Copyright   : (c) GhcCalc Team, 2025
License     : MIT
Maintainer  : ghc-calc@example.com  
Stability   : experimental

Comprehensive HTTP-based mathematical validation framework for GhcCalc.
Tests the complete computational pipeline through direct HTTP API calls
to validate mathematical accuracy, performance, and correctness.

This framework embodies rigorous testing practices with zero tolerance
for mathematical errors or performance degradation.
-}

module Main where

import qualified Data.Text as T
import qualified Data.Text.IO as TIO
import Data.Text (Text)
import qualified Data.Aeson as Aeson
import Data.Aeson ((.=), (.:))
import qualified Data.Scientific as Scientific
import Data.Scientific (Scientific)
import qualified Data.Time as Time
import Data.Time (UTCTime, NominalDiffTime)
import qualified Network.HTTP.Client as HTTP
import qualified Network.HTTP.Types as HTTPTypes
import Control.Monad (when, forM_)
import Control.Exception (try, SomeException)
import System.Environment (getArgs)
import System.Exit (exitWith, ExitCode(..))
import Text.Printf (printf)
import GHC.Generics (Generic)

-- ============================================================================
-- MATHEMATICAL TEST CASE TYPES
-- ============================================================================

data TestCategory 
    = Arithmetic
    | Algebra  
    | Trigonometry
    | Calculus
    deriving (Show, Eq, Generic, Enum, Bounded)

instance Aeson.ToJSON TestCategory
instance Aeson.FromJSON TestCategory

data MathTestCase = MathTestCase
    { testName :: !Text
    , testCategory :: !TestCategory  
    , expression :: !Text              -- Mathematical expression
    , expectedResult :: !Text          -- Expected computational result
    , tolerance :: !Scientific         -- Numerical tolerance
    , maxTime :: !NominalDiffTime      -- Maximum response time
    , description :: !Text
    } deriving (Show, Eq, Generic)

instance Aeson.ToJSON MathTestCase
instance Aeson.FromJSON MathTestCase

data TestResult = TestResult
    { testCase :: !MathTestCase
    , success :: !Bool
    , actualResult :: !(Maybe Text)
    , responseTime :: !NominalDiffTime
    , errorMessage :: !(Maybe Text)
    , timestamp :: !UTCTime
    } deriving (Show, Eq, Generic)

instance Aeson.ToJSON TestResult
instance Aeson.FromJSON TestResult

-- ============================================================================
-- ARITHMETIC TEST CASES - COMPREHENSIVE COVERAGE
-- ============================================================================

arithmeticTests :: [MathTestCase]
arithmeticTests = 
    [ MathTestCase "basic_addition" Arithmetic "2+3" "5" 1e-10 2.0 "Basic integer addition"
    , MathTestCase "decimal_addition" Arithmetic "2.5+3.7" "6.2" 1e-10 2.0 "Decimal addition"
    , MathTestCase "negative_addition" Arithmetic "(-5)+3" "-2" 1e-10 2.0 "Addition with negative"
    , MathTestCase "basic_subtraction" Arithmetic "8-3" "5" 1e-10 2.0 "Basic subtraction"
    , MathTestCase "negative_result" Arithmetic "3-8" "-5" 1e-10 2.0 "Subtraction to negative"
    , MathTestCase "basic_multiplication" Arithmetic "4*7" "28" 1e-10 2.0 "Basic multiplication"
    , MathTestCase "multiply_by_zero" Arithmetic "42*0" "0" 1e-10 2.0 "Multiplication by zero"
    , MathTestCase "multiply_negative" Arithmetic "(-3)*4" "-12" 1e-10 2.0 "Multiply with negative"
    , MathTestCase "basic_division" Arithmetic "15/3" "5" 1e-10 2.0 "Basic division"
    , MathTestCase "division_decimal" Arithmetic "7/2" "3.5" 1e-10 2.0 "Division with decimal"
    , MathTestCase "order_operations_1" Arithmetic "2+3*4" "14" 1e-10 2.0 "Multiplication before addition"
    , MathTestCase "order_operations_2" Arithmetic "10-8/2" "6" 1e-10 2.0 "Division before subtraction"
    , MathTestCase "parentheses_override" Arithmetic "(2+3)*4" "20" 1e-10 2.0 "Parentheses override precedence"
    , MathTestCase "nested_parentheses" Arithmetic "2*((3+4)*5)" "70" 1e-10 2.0 "Nested parentheses"
    , MathTestCase "complex_expression" Arithmetic "2+3*4-5/2" "11.5" 1e-10 2.0 "Complex mixed operations"
    , MathTestCase "floating_precision" Arithmetic "0.1+0.2" "0.3" 1e-10 2.0 "Floating point precision"
    , MathTestCase "large_numbers" Arithmetic "999999999+1" "1000000000" 1e-10 2.0 "Large number arithmetic"
    , MathTestCase "small_numbers" Arithmetic "0.000001+0.000002" "3e-6" 1e-12 2.0 "Small number precision"
    , MathTestCase "repeated_addition" Arithmetic "1+1+1+1+1+1+1+1+1+1" "10" 1e-10 2.0 "Repeated operations"
    , MathTestCase "mixed_operations" Arithmetic "5+2.5*4/2" "10" 1e-10 2.0 "Mixed integer/decimal"
    ]

-- ============================================================================
-- HTTP-BASED TEST EXECUTION ENGINE
-- ============================================================================

main :: IO ()
main = do
    putStrLn "🧮 GhcCalc Mathematical HTTP Test Framework"
    putStrLn "   Comprehensive validation without WebDriver dependencies"
    putStrLn ""
    
    args <- getArgs
    let serverUrl = case args of
            (url:_) -> T.pack url
            [] -> "http://localhost:8080"
    
    putStrLn $ "🌐 Target server: " ++ T.unpack serverUrl
    putStrLn $ "📊 Total tests: " ++ show (length arithmeticTests)
    putStrLn ""
    
    -- Initialize HTTP client
    manager <- HTTP.newManager HTTP.defaultManagerSettings
    
    -- Execute all test cases
    results <- mapM (executeTest manager serverUrl) arithmeticTests
    
    -- Generate report
    let passed = length $ filter success results
    let failed = length results - passed
    
    putStrLn ""
    putStrLn "🎯 TEST EXECUTION COMPLETE"
    putStrLn $ "✅ Passed: " ++ show passed
    putStrLn $ "❌ Failed: " ++ show failed
    putStrLn $ "📊 Success rate: " ++ printf "%.1f%%" (fromIntegral passed / fromIntegral (length results) * 100 :: Double)
    
    -- Save detailed report
    timestamp <- Time.getCurrentTime
    let reportData = Aeson.object
            [ "timestamp" .= timestamp
            , "server_url" .= serverUrl
            , "total_tests" .= length results
            , "passed_tests" .= passed
            , "failed_tests" .= failed
            , "results" .= results
            ]
    
    Aeson.encodeFile "mathematical_test_report.json" reportData
    putStrLn "📄 Detailed report saved: mathematical_test_report.json"
    
    -- Exit with appropriate code
    if failed == 0
        then exitWith ExitSuccess
        else exitWith (ExitFailure failed)

executeTest :: HTTP.Manager -> Text -> MathTestCase -> IO TestResult
executeTest manager serverUrl testCase@MathTestCase{..} = do
    putStr $ "🔬 " ++ T.unpack testName ++ "..."
    
    startTime <- Time.getCurrentTime
    
    result <- try @SomeException $ do
        -- Create HTTP request for mathematical evaluation
        let requestUrl = T.unpack serverUrl ++ "/api/evaluate"
        initialRequest <- HTTP.parseRequest requestUrl
        
        let requestData = Aeson.object
                [ "expression" .= expression
                , "format" .= ("json" :: Text)
                ]
        
        let request = initialRequest
                { HTTP.method = "POST"
                , HTTP.requestBody = HTTP.RequestBodyLBS (Aeson.encode requestData)
                , HTTP.requestHeaders = 
                    [ ("Content-Type", "application/json")
                    , ("Accept", "application/json")
                    ]
                }
        
        response <- HTTP.httpLbs request manager
        
        case HTTP.responseStatus response of
            status | HTTPTypes.statusIsSuccessful status -> do
                let responseBody = HTTP.responseBody response
                case Aeson.decode responseBody of
                    Just (Aeson.Object obj) -> do
                        let result = case Aeson.parseMaybe (.: "result") obj of
                                Just r -> Just r
                                Nothing -> Nothing
                        return result
                    _ -> error "Invalid JSON response"
            _ -> error $ "HTTP error: " ++ show (HTTP.responseStatus response)
    
    endTime <- Time.getCurrentTime
    timestamp <- Time.getCurrentTime
    let responseTime = Time.diffUTCTime endTime startTime
    
    case result of
        Right (Just actualResult) -> do
            let isCorrect = validateResult expectedResult actualResult tolerance
            if isCorrect && responseTime <= maxTime
                then do
                    putStrLn " ✅ PASS"
                    return TestResult
                        { testCase = testCase
                        , success = True
                        , actualResult = Just actualResult
                        , responseTime = responseTime
                        , errorMessage = Nothing
                        , timestamp = timestamp
                        }
                else do
                    let reason = if not isCorrect 
                            then "Incorrect result" 
                            else "Response time exceeded"
                    putStrLn $ " ❌ FAIL (" ++ reason ++ ")"
                    return TestResult
                        { testCase = testCase
                        , success = False
                        , actualResult = Just actualResult
                        , responseTime = responseTime
                        , errorMessage = Just (T.pack reason)
                        , timestamp = timestamp
                        }
        Right Nothing -> do
            putStrLn " ❌ FAIL (No result)"
            return TestResult
                { testCase = testCase
                , success = False
                , actualResult = Nothing
                , responseTime = responseTime
                , errorMessage = Just "No result returned"
                , timestamp = timestamp
                }
        Left ex -> do
            putStrLn $ " ❌ ERROR (" ++ show ex ++ ")"
            return TestResult
                { testCase = testCase
                , success = False
                , actualResult = Nothing
                , responseTime = responseTime
                , errorMessage = Just (T.pack $ show ex)
                , timestamp = timestamp
                }

validateResult :: Text -> Text -> Scientific -> Bool
validateResult expected actual tolerance =
    case (parseNumeric expected, parseNumeric actual) of
        (Just expectedNum, Just actualNum) -> 
            abs (expectedNum - actualNum) <= tolerance
        _ -> T.strip expected == T.strip actual
  where
    parseNumeric :: Text -> Maybe Scientific
    parseNumeric text = 
        case Scientific.fromFloatDigits <$> (reads @Double $ T.unpack text) of
            [(num, "")] -> Just num
            _ -> Nothing