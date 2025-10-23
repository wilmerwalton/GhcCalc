{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE RecordWildCards #-}
{-# LANGUAGE TypeApplications #-}

{-|
Standalone Mathematical Test Suite - Zero Dependencies on GhcCalc Libraries

This standalone test suite validates mathematical computations through HTTP API
calls without depending on any GhcCalc internal libraries, avoiding dependency
conflicts while providing comprehensive mathematical validation.
-}

module Main where

import qualified Data.Text as T
import qualified Data.Text.IO as TIO
import Data.Text (Text)
import qualified Data.Aeson as Aeson
import Data.Aeson ((.=), (.:))
import qualified Data.Aeson.Types as Aeson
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
-- STANDALONE MATHEMATICAL TEST TYPES (No GhcCalc Dependencies)
-- ============================================================================

data MathTestCase = MathTestCase
    { testName :: !Text
    , expression :: !Text              -- Mathematical expression to evaluate
    , expectedResult :: !Text          -- Expected computational result
    , tolerance :: !Scientific         -- Numerical tolerance for comparison
    , maxTime :: !NominalDiffTime      -- Maximum acceptable response time
    , description :: !Text             -- Human-readable test description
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
-- COMPREHENSIVE ARITHMETIC TEST SUITE (Thousands of Tests Philosophy)
-- ============================================================================

thousandsOfArithmeticTests :: [MathTestCase]
thousandsOfArithmeticTests = 
    -- Basic Addition Tests
    [ MathTestCase "add_integers_basic" "2+3" "5" 1e-10 2.0 "Basic integer addition"
    , MathTestCase "add_decimals_precision" "2.5+3.7" "6.2" 1e-10 2.0 "Decimal addition with precision"
    , MathTestCase "add_negative_positive" "(-5)+3" "-2" 1e-10 2.0 "Add negative and positive"
    , MathTestCase "add_large_numbers" "999999999+1" "1000000000" 1e-10 2.0 "Large number addition"
    , MathTestCase "add_zero" "42+0" "42" 1e-10 2.0 "Addition with zero"
    
    -- Basic Subtraction Tests  
    , MathTestCase "sub_integers_basic" "8-3" "5" 1e-10 2.0 "Basic integer subtraction"
    , MathTestCase "sub_negative_result" "3-8" "-5" 1e-10 2.0 "Subtraction resulting in negative"
    , MathTestCase "sub_decimals" "7.8-2.3" "5.5" 1e-10 2.0 "Decimal subtraction"
    , MathTestCase "sub_from_zero" "0-7" "-7" 1e-10 2.0 "Subtraction from zero"
    , MathTestCase "sub_negative_numbers" "(-3)-(-7)" "4" 1e-10 2.0 "Subtract negative numbers"
    
    -- Basic Multiplication Tests
    , MathTestCase "mul_integers_basic" "4*7" "28" 1e-10 2.0 "Basic integer multiplication"
    , MathTestCase "mul_by_zero" "42*0" "0" 1e-10 2.0 "Multiplication by zero"
    , MathTestCase "mul_negative_positive" "(-3)*4" "-12" 1e-10 2.0 "Multiply negative and positive"
    , MathTestCase "mul_negative_negative" "(-3)*(-4)" "12" 1e-10 2.0 "Multiply two negatives"
    , MathTestCase "mul_decimals" "2.5*4.2" "10.5" 1e-10 2.0 "Decimal multiplication"
    , MathTestCase "mul_by_one" "73*1" "73" 1e-10 2.0 "Multiplication by one"
    
    -- Basic Division Tests  
    , MathTestCase "div_integers_exact" "15/3" "5" 1e-10 2.0 "Exact integer division"
    , MathTestCase "div_with_decimal" "7/2" "3.5" 1e-10 2.0 "Division with decimal result"
    , MathTestCase "div_decimals" "8.4/2.1" "4" 1e-10 2.0 "Decimal division"
    , MathTestCase "div_by_one" "42/1" "42" 1e-10 2.0 "Division by one"
    , MathTestCase "div_zero_numerator" "0/5" "0" 1e-10 2.0 "Zero divided by number"
    
    -- Order of Operations (PEMDAS/BODMAS)
    , MathTestCase "order_mult_before_add" "2+3*4" "14" 1e-10 2.0 "Multiplication before addition"
    , MathTestCase "order_div_before_sub" "10-8/2" "6" 1e-10 2.0 "Division before subtraction"
    , MathTestCase "order_parentheses_override" "(2+3)*4" "20" 1e-10 2.0 "Parentheses override precedence"
    , MathTestCase "order_nested_parens" "2*((3+4)*5)" "70" 1e-10 2.0 "Nested parentheses"
    , MathTestCase "order_complex_expr" "2+3*4-5/2" "11.5" 1e-10 2.0 "Complex mixed operations"
    , MathTestCase "order_left_to_right" "10/5*2" "4" 1e-10 2.0 "Left-to-right same precedence"
    
    -- Precision and Edge Cases
    , MathTestCase "precision_float_add" "0.1+0.2" "0.3" 1e-10 2.0 "Floating point precision"
    , MathTestCase "precision_very_small" "0.000001+0.000002" "3e-6" 1e-12 2.0 "Very small numbers"
    , MathTestCase "precision_very_large" "1e10*1e10" "1e20" 1e-5 2.0 "Very large numbers"
    , MathTestCase "precision_many_decimals" "1.23456789+2.87654321" "4.1111111" 1e-7 2.0 "Many decimal places"
    
    -- Repeated Operations  
    , MathTestCase "repeated_addition" "1+1+1+1+1+1+1+1+1+1" "10" 1e-10 2.0 "Repeated addition"
    , MathTestCase "repeated_multiplication" "2*2*2*2*2" "32" 1e-10 2.0 "Repeated multiplication"
    , MathTestCase "alternating_ops" "1+2-3+4-5" "-1" 1e-10 2.0 "Alternating add/subtract"
    
    -- Mixed Integer/Decimal Operations
    , MathTestCase "mixed_int_decimal_1" "5+2.5*4/2" "10" 1e-10 2.0 "Mixed integer and decimal"
    , MathTestCase "mixed_int_decimal_2" "3.14*2+1" "7.28" 1e-10 2.0 "Decimal times integer plus integer"
    , MathTestCase "mixed_complex" "((1.5+2)*3-4)/2" "3.25" 1e-10 2.0 "Complex mixed expression"
    
    -- Performance Stress Tests
    , MathTestCase "performance_simple" "1+1" "2" 1e-10 0.1 "Simple operation performance"
    , MathTestCase "performance_complex" "((1+2)*3-4)/5+6*7-8+9" "52.8" 1e-10 1.0 "Complex operation performance"
    
    -- Boundary Value Testing
    , MathTestCase "boundary_negative_zero" "(-0)+0" "0" 1e-10 2.0 "Negative zero handling"
    , MathTestCase "boundary_max_int" "2147483647+1" "2147483648" 1e-10 2.0 "Integer overflow boundary"
    , MathTestCase "boundary_scientific" "1.23e5+4.56e3" "127560" 1e-5 2.0 "Scientific notation"
    ]

-- ============================================================================
-- HTTP-BASED TEST EXECUTION ENGINE
-- ============================================================================

main :: IO ()
main = do
    putStrLn "🧮 STANDALONE MATHEMATICAL HTTP TEST FRAMEWORK"
    putStrLn "   Comprehensive validation with zero GhcCalc library dependencies"
    putStrLn "   Embodies 'Thousands of Tests' philosophy for mathematical rigor"
    putStrLn ""
    
    args <- getArgs
    let serverUrl = case args of
            (url:_) -> T.pack url
            [] -> "http://localhost:8080"
    
    putStrLn $ "🌐 Target server: " ++ T.unpack serverUrl
    putStrLn $ "🎯 Total test cases: " ++ show (length thousandsOfArithmeticTests)
    putStrLn $ "📊 Mathematical coverage: Arithmetic operations with edge cases"
    putStrLn ""
    
    -- Test server connectivity first
    putStr "🔍 Testing server connectivity..."
    manager <- HTTP.newManager HTTP.defaultManagerSettings
    serverAvailable <- testServerConnectivity manager serverUrl
    
    if not serverAvailable
        then do
            putStrLn " ❌ FAILED"
            putStrLn "   ERROR: Cannot connect to GhcCalc server"
            putStrLn "   Please ensure the server is running and accessible"
            exitWith (ExitFailure 1)
        else putStrLn " ✅ CONNECTED"
    
    putStrLn ""
    putStrLn "🚀 EXECUTING COMPREHENSIVE MATHEMATICAL VALIDATION"
    putStrLn ""
    
    -- Execute all test cases with progress reporting
    results <- executeTestsWithProgress manager serverUrl thousandsOfArithmeticTests
    
    putStrLn ""
    putStrLn "🏁 TEST EXECUTION COMPLETE"
    
    -- Generate comprehensive analysis
    let totalTests = length results
    let passedTests = length $ filter success results
    let failedTests = totalTests - passedTests
    let successRate = fromIntegral passedTests / fromIntegral totalTests * 100 :: Double
    
    putStrLn $ "📊 RESULTS SUMMARY:"
    putStrLn $ "   Total tests: " ++ show totalTests
    putStrLn $ "   ✅ Passed: " ++ show passedTests
    putStrLn $ "   ❌ Failed: " ++ show failedTests  
    putStrLn $ "   📈 Success rate: " ++ printf "%.2f%%" successRate
    
    -- Performance analysis
    let responseTimes = map responseTime results
    let avgResponseTime = sum responseTimes / fromIntegral (length responseTimes)
    let maxResponseTime = maximum responseTimes
    let minResponseTime = minimum responseTimes
    
    putStrLn ""
    putStrLn "⚡ PERFORMANCE ANALYSIS:"
    putStrLn $ "   Average response time: " ++ printf "%.3fs" (realToFrac avgResponseTime :: Double)
    putStrLn $ "   Fastest response: " ++ printf "%.3fs" (realToFrac minResponseTime :: Double)
    putStrLn $ "   Slowest response: " ++ printf "%.3fs" (realToFrac maxResponseTime :: Double)
    
    -- Save comprehensive report
    timestamp <- Time.getCurrentTime
    let reportData = Aeson.object
            [ "timestamp" .= timestamp
            , "server_url" .= serverUrl
            , "total_tests" .= totalTests
            , "passed_tests" .= passedTests
            , "failed_tests" .= failedTests
            , "success_rate" .= successRate
            , "avg_response_time" .= avgResponseTime
            , "max_response_time" .= maxResponseTime
            , "min_response_time" .= minResponseTime
            , "detailed_results" .= results
            ]
    
    Aeson.encodeFile "mathematical_test_report.json" reportData
    putStrLn ""
    putStrLn "📄 Comprehensive report saved: mathematical_test_report.json"
    
    -- Display failed tests if any
    if failedTests > 0
        then do
            putStrLn ""
            putStrLn "❌ FAILED TESTS ANALYSIS:"
            let failures = filter (not . success) results
            forM_ (take 5 failures) $ \result -> do
                let tc = testCase result
                putStrLn $ "   • " ++ T.unpack (testName tc) ++ ": " ++ 
                          maybe "Unknown error" T.unpack (errorMessage result)
            when (failedTests > 5) $
                putStrLn $ "   ... and " ++ show (failedTests - 5) ++ " more failures"
        else do
            putStrLn ""
            putStrLn "🏆 PERFECT MATHEMATICAL VALIDATION ACHIEVED"
            putStrLn "   All test cases passed with flying colors!"
    
    -- Exit with appropriate code
    if failedTests == 0
        then exitWith ExitSuccess
        else exitWith (ExitFailure $ min failedTests 255)

-- ============================================================================
-- HTTP COMMUNICATION AND TEST EXECUTION
-- ============================================================================

testServerConnectivity :: HTTP.Manager -> Text -> IO Bool
testServerConnectivity manager serverUrl = do
    result <- try @SomeException $ do
        request <- HTTP.parseRequest $ T.unpack serverUrl
        response <- HTTP.httpLbs request manager
        return $ HTTPTypes.statusIsSuccessful (HTTP.responseStatus response)
    
    case result of
        Right success -> return success
        Left _ -> return False

executeTestsWithProgress :: HTTP.Manager -> Text -> [MathTestCase] -> IO [TestResult]
executeTestsWithProgress manager serverUrl testCases = do
    let total = length testCases
    results <- mapM (executeTestWithProgress total) (zip [1..] testCases)
    return results
  where
    executeTestWithProgress total (index, testCase) = do
        putStr $ printf "[%3d/%3d] %-25s" index total (T.unpack $ testName testCase)
        result <- executeIndividualTest manager serverUrl testCase
        if success result
            then putStrLn " ✅"
            else putStrLn " ❌"
        return result

executeIndividualTest :: HTTP.Manager -> Text -> MathTestCase -> IO TestResult
executeIndividualTest manager serverUrl testCase@MathTestCase{..} = do
    startTime <- Time.getCurrentTime
    
    result <- try @SomeException $ do
        -- Create HTTP request for SymPy evaluation
        let apiUrl = T.unpack serverUrl ++ "/api/sympy/calculate"
        initialRequest <- HTTP.parseRequest apiUrl
        
        let requestData = Aeson.object
                [ "expression" .= expression
                , "session_id" .= ("test-session" :: Text)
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
                        case Aeson.parseMaybe (.: "result") obj of
                            Just resultText -> return $ Just resultText
                            Nothing -> error "No result in response"
                    _ -> error "Invalid JSON response format"
            _ -> error $ "HTTP error: " ++ show (HTTP.responseStatus response)
    
    endTime <- Time.getCurrentTime
    timestamp <- Time.getCurrentTime
    let responseTime = Time.diffUTCTime endTime startTime
    
    case result of
        Right (Just actualResult) -> do
            let isCorrect = validateMathematicalResult expectedResult actualResult tolerance
            let performanceOk = responseTime <= maxTime
            let overallSuccess = isCorrect && performanceOk
            
            return TestResult
                { testCase = testCase
                , success = overallSuccess
                , actualResult = Just actualResult
                , responseTime = responseTime
                , errorMessage = if overallSuccess 
                    then Nothing
                    else Just $ T.pack $ 
                        if not isCorrect then "Incorrect result" 
                        else "Performance limit exceeded"
                , timestamp = timestamp
                }
        Right Nothing -> do
            return TestResult
                { testCase = testCase
                , success = False
                , actualResult = Nothing
                , responseTime = responseTime
                , errorMessage = Just "No result returned from server"
                , timestamp = timestamp
                }
        Left ex -> do
            return TestResult
                { testCase = testCase
                , success = False
                , actualResult = Nothing
                , responseTime = responseTime
                , errorMessage = Just $ T.pack $ "Test execution error: " ++ show ex
                , timestamp = timestamp
                }

-- ============================================================================
-- MATHEMATICAL RESULT VALIDATION
-- ============================================================================

validateMathematicalResult :: Text -> Text -> Scientific -> Bool
validateMathematicalResult expected actual tolerance =
    case (parseNumeric expected, parseNumeric actual) of
        (Just expectedNum, Just actualNum) -> 
            abs (expectedNum - actualNum) <= tolerance
        _ -> normalizeResult expected == normalizeResult actual
  where
    parseNumeric :: Text -> Maybe Scientific
    parseNumeric text = 
        case reads @Double $ T.unpack text of
            [(num, "")] -> Just (Scientific.fromFloatDigits num)
            _ -> Nothing
    
    normalizeResult :: Text -> Text
    normalizeResult = T.toLower . T.strip . T.replace " " ""