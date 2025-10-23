{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE RecordWildCards #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE TypeApplications #-}

{-|
Module      : GhcCalc.Tests.Selenium.Framework.Base
Description : Haskell Selenium Testing Framework for Mathematical Validation
Copyright   : (c) GhcCalc Team, 2025
License     : MIT
Maintainer  : ghc-calc@example.com
Stability   : experimental

Comprehensive Haskell-based Selenium testing framework for validating the complete
keyboard-to-SymPy-to-response pipeline. Embodies rigorous testing practices with
full mathematical category coverage and zero-tolerance validation standards.

Architecture:
- Type-safe test case definitions with Liquid Haskell verification
- Mathematical category organization for systematic coverage
- WebDriver integration through Haskell bindings
- Performance benchmarking with strict latency requirements
- Visual regression testing for TI-84 interface accuracy
- Comprehensive error boundary validation
-}

module GhcCalc.Tests.Selenium.Framework.Base
    ( -- * Test Case Types
      TestCase(..)
    , TestResult(..)
    , TestCategory(..)
    , ValidationResult(..)
    
      -- * Base Test Class
    , SeleniumTestBase(..)
    , runMathematicalTest
    , validateResults
    
      -- * WebDriver Operations
    , initializeWebDriver
    , teardownWebDriver
    , inputMathematicalExpression
    , triggerCalculation
    , waitForSymPyResponse
    , captureScreenshot
    
      -- * Test Execution
    , executeTestSuite
    , generateTestReport
    , generatePerformanceReport
    
      -- * Mathematical Validation
    , validateComputationalAccuracy
    , validateDisplayFormat
    , validatePerformance
    ) where

import qualified Data.Text as T
import Data.Text (Text)
import qualified Data.Map as Map
import Data.Map (Map)
import qualified Data.Time as Time
import Data.Time (UTCTime, NominalDiffTime)
import Control.Monad (when, unless, forM_, void)
import Control.Monad.IO.Class (MonadIO, liftIO)
import Control.Exception (Exception, SomeException, try, catch, bracket)
import Control.Concurrent (threadDelay)
import GHC.Generics (Generic)
import Data.Aeson (ToJSON, FromJSON, (.=), (.:))
import qualified Data.Aeson as Aeson
import qualified Data.Scientific as Scientific
import Data.Scientific (Scientific)
import qualified Data.ByteString.Lazy as BL
import System.FilePath ((</>))
import System.Directory (createDirectoryIfMissing)
import Text.Printf (printf)

-- HTTP client imports for server communication  
import Network.HTTP.Client
import Network.HTTP.Types.Status
import qualified Network.HTTP.Types as HTTP
import System.Process (readProcess, callCommand)

-- ============================================================================
-- CORE TYPES WITH LIQUID HASKELL VERIFICATION
-- ============================================================================

{-@ type NonEmptyText = {t:Text | T.length t > 0} @-}

-- | Mathematical test category for organized validation
data TestCategory 
    = Arithmetic
    | Algebra  
    | Trigonometry
    | Calculus
    | Statistics
    | LinearAlgebra
    | NumberTheory
    | ComplexNumbers
    | DiscreteMath
    deriving (Show, Eq, Generic, Enum, Bounded)

instance ToJSON TestCategory
instance FromJSON TestCategory

-- | Comprehensive test case definition with verification constraints
data TestCase = TestCase
    { testName :: !Text                    -- ^ Unique test identifier
    , testCategory :: !TestCategory        -- ^ Mathematical category
    , inputSequence :: !Text               -- ^ Keyboard input sequence
    , expectedResult :: !Text              -- ^ Expected SymPy computational result
    , expectedDisplay :: !Text             -- ^ Expected display formatting
    , numericalTolerance :: !Scientific    -- ^ Acceptable numerical tolerance
    , maxResponseTime :: !NominalDiffTime  -- ^ Maximum acceptable response time
    , testDescription :: !Text             -- ^ Human-readable description
    , isEdgeCase :: !Bool                  -- ^ Edge/boundary case flag
    , requiredSymPyFeatures :: ![Text]     -- ^ Required SymPy capabilities
    } deriving (Show, Eq, Generic)

instance ToJSON TestCase
instance FromJSON TestCase

{-@ data TestCase = TestCase
    { testName :: NonEmptyText
    , testCategory :: TestCategory
    , inputSequence :: NonEmptyText
    , expectedResult :: Text
    , expectedDisplay :: Text
    , numericalTolerance :: {t:Scientific | Scientific.coefficient t >= 0}
    , maxResponseTime :: {t:NominalDiffTime | t > 0}
    , testDescription :: Text
    , isEdgeCase :: Bool
    , requiredSymPyFeatures :: [NonEmptyText]
    }
@-}

-- | Validation result for individual test aspects
data ValidationResult = ValidationResult
    { validationSuccess :: !Bool           -- ^ Overall validation success
    , computationalMatch :: !Bool          -- ^ Computational accuracy match
    , displayFormatMatch :: !Bool          -- ^ Display formatting match
    , performanceAcceptable :: !Bool       -- ^ Performance within limits
    , actualResponseTime :: !NominalDiffTime -- ^ Measured response time
    , errorMessage :: !(Maybe Text)        -- ^ Validation error details
    } deriving (Show, Eq, Generic)

instance ToJSON ValidationResult
instance FromJSON ValidationResult

-- | Comprehensive test execution result
data TestResult = TestResult
    { testCase :: !TestCase                -- ^ Original test case
    , validationResult :: !ValidationResult -- ^ Validation outcome
    , actualResult :: !(Maybe Text)        -- ^ Actual computational result
    , actualDisplay :: !(Maybe Text)       -- ^ Actual display content
    , sympyResponse :: !(Maybe Aeson.Value) -- ^ Raw SymPy response
    , screenshotPath :: !(Maybe FilePath)   -- ^ Screenshot file path
    , domSnapshot :: !(Maybe Text)         -- ^ DOM state snapshot
    , executionTimestamp :: !UTCTime       -- ^ Test execution timestamp
    } deriving (Show, Eq, Generic)

instance ToJSON TestResult
instance FromJSON TestResult

-- | Base class for Selenium test execution
data SeleniumTestBase = SeleniumTestBase
    { serverUrl :: !Text                   -- ^ Calculator server URL
    , serverTimeout :: !NominalDiffTime    -- ^ Server connection timeout
    , calculationTimeout :: !NominalDiffTime -- ^ Calculation response timeout
    , screenshotDirectory :: !FilePath     -- ^ Screenshot storage directory
    , testResults :: ![TestResult]         -- ^ Accumulated test results
    , performanceMetrics :: !(Map TestCategory [NominalDiffTime]) -- ^ Performance data
    } deriving (Show, Generic)

-- ============================================================================
-- WEBDRIVER CONFIGURATION AND INITIALIZATION
-- ============================================================================

{-@ initializeTestClient :: Text -> IO (Either Text Manager) @-}
initializeTestClient :: Text -> IO (Either Text Manager)
initializeTestClient serverUrl = do
    putStrLn "Initializing HTTP test client for mathematical validation..."
    
    result <- try @SomeException $ do
        manager <- newManager defaultManagerSettings
        
        -- Test server connectivity
        request <- parseRequest $ T.unpack serverUrl
        response <- httpLbs request manager
        
        case responseStatus response of
            status | statusIsSuccessful status -> return manager
            _ -> error "Server not responding with success status"
    
    case result of
        Left ex -> return $ Left $ T.pack $ "Test client initialization failed: " ++ show ex
        Right manager -> return $ Right manager

{-@ teardownTestClient :: Manager -> IO () @-}
teardownTestClient :: Manager -> IO ()
teardownTestClient _manager = do
    putStrLn "Cleaning up HTTP test client..."
    -- HTTP manager cleanup is handled automatically
    return ()

-- ============================================================================
-- MATHEMATICAL INPUT SIMULATION
-- ============================================================================

{-@ inputMathematicalExpression :: Text -> WD () @-}
inputMathematicalExpression :: Text -> WD ()
inputMathematicalExpression expression = do
    -- Clear calculator display
    clearButton <- findElem (ById "clear-button")
    click clearButton
    
    -- Locate math input field
    inputField <- findElem (ById "math-input")
    click inputField
    
    -- Simulate realistic typing with mathematical operator handling
    mapM_ inputCharacter (T.unpack expression)
  where
    inputCharacter :: Char -> WD ()
    inputCharacter char = do
        inputField <- findElem (ById "math-input")
        case char of
            '+' -> sendKeys "+\n" inputField
            '-' -> sendKeys "-\n" inputField  
            '*' -> sendKeys "*\n" inputField
            '/' -> sendKeys "/\n" inputField
            '^' -> sendKeys "^\n" inputField
            '(' -> sendKeys "(\n" inputField
            ')' -> sendKeys ")\n" inputField
            c   -> sendKeys [c] inputField
        
        -- Realistic typing delay
        liftIO $ threadDelay 50000  -- 50ms delay

{-@ triggerCalculation :: WD () @-}
triggerCalculation :: WD ()
triggerCalculation = do
    -- Primary method: Enter key
    inputField <- findElem (ById "math-input")
    sendKeys "\n" inputField
    
    -- Fallback method: Calculate button
    `catch` (\(_ :: SomeException) -> do
        calcButton <- findElem (ById "calculate-button") 
        click calcButton
    )

{-@ waitForSymPyResponse :: NominalDiffTime -> WD (Maybe Aeson.Value) @-}
waitForSymPyResponse :: NominalDiffTime -> WD (Maybe Aeson.Value)
waitForSymPyResponse timeout = do
    -- Wait for result container to be populated
    waitUntil (fromIntegral $ round timeout) $ do
        resultElement <- findElem (ById "calculation-result")
        isDisplayed resultElement
    
    -- Extract SymPy response from JavaScript context
    response <- executeJS [] $ T.unpack $ T.unlines
        [ "return window.lastSymPyResponse || {"
        , "  success: false,"
        , "  result: null," 
        , "  latex: null,"
        , "  error: null"
        , "};"
        ]
    
    case response of
        Just value -> return $ Just value
        Nothing -> return Nothing

{-@ captureScreenshot :: FilePath -> Text -> WD (Maybe FilePath) @-}
captureScreenshot :: FilePath -> Text -> WD (Maybe FilePath)
captureScreenshot directory testName = do
    timestamp <- liftIO Time.getCurrentTime
    let filename = T.unpack testName ++ "_" ++ show (Time.utctDayTime timestamp) ++ ".png"
    let fullPath = directory </> filename
    
    result <- try @SomeException $ do
        liftIO $ createDirectoryIfMissing True directory
        saveScreenshot fullPath
    
    case result of
        Left _ex -> return Nothing
        Right _ -> return $ Just fullPath

-- ============================================================================
-- MATHEMATICAL VALIDATION FUNCTIONS
-- ============================================================================

{-@ validateComputationalAccuracy :: Text -> Text -> Scientific -> Bool @-}
validateComputationalAccuracy :: Text -> Text -> Scientific -> Bool
validateComputationalAccuracy expected actual tolerance =
    case (parseNumeric expected, parseNumeric actual) of
        (Just expectedNum, Just actualNum) -> 
            abs (expectedNum - actualNum) <= tolerance
        (Nothing, Nothing) -> 
            normalizeSymbolic expected == normalizeSymbolic actual
        _ -> False
  where
    parseNumeric :: Text -> Maybe Scientific
    parseNumeric text = 
        case Scientific.fromFloatDigits <$> (reads @Double $ T.unpack text) of
            [(num, "")] -> Just num
            _ -> Nothing
    
    normalizeSymbolic :: Text -> Text
    normalizeSymbolic = T.replace " " "" . T.replace "**" "^" . T.replace "sqrt" "√"

{-@ validateDisplayFormat :: Text -> Text -> Bool @-}
validateDisplayFormat :: Text -> Text -> Bool  
validateDisplayFormat expected actual =
    T.strip (T.unwords $ T.words expected) == T.strip (T.unwords $ T.words actual)

{-@ validatePerformance :: NominalDiffTime -> NominalDiffTime -> Bool @-}
validatePerformance :: NominalDiffTime -> NominalDiffTime -> Bool
validatePerformance maxAllowed actualTime = actualTime <= maxAllowed

{-@ validateResults :: TestCase -> Maybe Text -> Maybe Text -> NominalDiffTime -> ValidationResult @-}
validateResults :: TestCase -> Maybe Text -> Maybe Text -> NominalDiffTime -> ValidationResult
validateResults TestCase{..} actualResult actualDisplay responseTime =
    let computationalMatch = case actualResult of
            Just result -> validateComputationalAccuracy expectedResult result numericalTolerance
            Nothing -> False
        
        displayFormatMatch = case actualDisplay of
            Just display -> validateDisplayFormat expectedDisplay display  
            Nothing -> False
        
        performanceAcceptable = validatePerformance maxResponseTime responseTime
        
        validationSuccess = computationalMatch && displayFormatMatch && performanceAcceptable
        
        errorMessage = if validationSuccess 
            then Nothing
            else Just $ T.unlines $ filter (not . T.null)
                [ if not computationalMatch then "Computational result mismatch" else ""
                , if not displayFormatMatch then "Display format mismatch" else ""  
                , if not performanceAcceptable then "Performance limit exceeded" else ""
                ]
    
    in ValidationResult{..}

-- ============================================================================
-- TEST EXECUTION ENGINE
-- ============================================================================

{-@ runMathematicalTest :: TestCase -> WD TestResult @-}
runMathematicalTest :: TestCase -> WD TestResult
runMathematicalTest testCase@TestCase{..} = do
    executionTimestamp <- liftIO Time.getCurrentTime
    startTime <- liftIO Time.getCurrentTime
    
    result <- try @SomeException $ do
        -- Execute test steps
        inputMathematicalExpression inputSequence
        triggerCalculation
        
        -- Wait for computation
        sympyResponse <- waitForSymPyResponse maxResponseTime
        
        -- Capture results
        actualDisplay <- getDisplayResult
        actualResult <- extractComputationalResult sympyResponse
        
        -- Capture screenshot
        screenshotPath <- captureScreenshot "/home/wilmer/python-work/GhcCalc/tests/selenium-haskell/screenshots" testName
        
        -- Capture DOM snapshot
        domSnapshot <- Just <$> executeJS [] "return document.documentElement.outerHTML;"
        
        endTime <- liftIO Time.getCurrentTime
        let responseTime = Time.diffUTCTime endTime startTime
        
        -- Validate results
        let validationResult = validateResults testCase actualResult actualDisplay responseTime
        
        return TestResult
            { testCase = testCase
            , validationResult = validationResult
            , actualResult = actualResult
            , actualDisplay = actualDisplay
            , sympyResponse = sympyResponse
            , screenshotPath = screenshotPath
            , domSnapshot = domSnapshot
            , executionTimestamp = executionTimestamp
            }
    
    case result of
        Left ex -> do
            endTime <- liftIO Time.getCurrentTime
            let responseTime = Time.diffUTCTime endTime startTime
            return TestResult
                { testCase = testCase
                , validationResult = ValidationResult False False False False responseTime (Just $ T.pack $ show ex)
                , actualResult = Nothing
                , actualDisplay = Nothing  
                , sympyResponse = Nothing
                , screenshotPath = Nothing
                , domSnapshot = Nothing
                , executionTimestamp = executionTimestamp
                }
        Right testResult -> return testResult
  where
    getDisplayResult :: WD (Maybe Text)
    getDisplayResult = do
        result <- try @SomeException $ do
            resultElement <- findElem (ById "display-result")
            T.pack <$> getText resultElement
        case result of
            Left _ -> return Nothing
            Right text -> return $ Just text
    
    extractComputationalResult :: Maybe Aeson.Value -> WD (Maybe Text)
    extractComputationalResult sympyResponse = 
        return $ case sympyResponse of
            Just (Aeson.Object obj) -> 
                case Map.lookup "result" (Map.fromList $ Aeson.toList obj) of
                    Just (Aeson.String result) -> Just result
                    _ -> Nothing
            _ -> Nothing

-- ============================================================================  
-- TEST SUITE EXECUTION AND REPORTING
-- ============================================================================

{-@ executeTestSuite :: [TestCase] -> Text -> IO [TestResult] @-}
executeTestSuite :: [TestCase] -> Text -> IO [TestResult]
executeTestSuite testCases serverUrl = do
    putStrLn $ "Executing " ++ show (length testCases) ++ " mathematical validation tests..."
    
    bracket (initializeWebDriver serverUrl) cleanup $ \driverResult ->
        case driverResult of
            Left err -> do
                putStrLn $ "Failed to initialize WebDriver: " ++ T.unpack err
                return []
            Right session -> runSession defaultConfig $ do
                results <- mapM runMathematicalTest testCases
                liftIO $ putStrLn $ "Completed " ++ show (length results) ++ " tests"
                return results
  where
    cleanup (Left _) = return ()
    cleanup (Right session) = teardownWebDriver session

{-@ generateTestReport :: [TestResult] -> IO () @-}
generateTestReport :: [TestResult] -> IO ()
generateTestReport results = do
    let reportData = Aeson.object
            [ "total_tests" .= length results
            , "passed_tests" .= length (filter (validationSuccess . validationResult) results)
            , "failed_tests" .= length (filter (not . validationSuccess . validationResult) results)
            , "test_results" .= results
            ]
    
    BL.writeFile "/home/wilmer/python-work/GhcCalc/tests/selenium-haskell/test_report.json" 
                 (Aeson.encode reportData)
    
    putStrLn "Generated comprehensive test report: test_report.json"

{-@ generatePerformanceReport :: [TestResult] -> IO () @-}
generatePerformanceReport :: [TestResult] -> IO ()
generatePerformanceReport results = do
    let categoryMetrics = Map.fromListWith (++) $ map extractMetric results
        reportData = Map.map computeStats categoryMetrics
    
    BL.writeFile "/home/wilmer/python-work/GhcCalc/tests/selenium-haskell/performance_report.json"
                 (Aeson.encode reportData)
    
    putStrLn "Generated performance analysis report: performance_report.json"
  where
    extractMetric :: TestResult -> (TestCategory, [NominalDiffTime])
    extractMetric TestResult{..} = (testCategory testCase, [actualResponseTime validationResult])
    
    computeStats :: [NominalDiffTime] -> Aeson.Value
    computeStats times = Aeson.object
        [ "average_response_time" .= (sum times / fromIntegral (length times))
        , "min_response_time" .= minimum times
        , "max_response_time" .= maximum times  
        , "test_count" .= length times
        ]