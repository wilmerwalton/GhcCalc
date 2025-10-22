{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : Test.GhcCalc.Integration.SeleniumHelpers  
Description : Selenium WebDriver helper functions for TI-84 Plus CE testing
Copyright   : (c) 2025 GhcCalc Project
License     : MIT
Maintainer  : maintainer@ghccalc.org
Stability   : experimental

This module provides comprehensive helper functions for Selenium WebDriver testing
of the GhcCalc TI-84 Plus CE calculator interface. It includes utilities for:

* Button interaction and validation
* Display state verification  
* Error condition testing
* Performance measurement
* Test data management

These helpers support the comprehensive testing implemented in SeleniumSpec.
-}

module Test.GhcCalc.Integration.SeleniumHelpers
    ( -- * WebDriver Configuration
      testConfigHeadless
    , testConfigVisible
    , withCalculatorSession
      -- * Button Interaction
    , CalculatorButton(..)
    , ButtonPress(..)
    , pressButton  
    , pressButtonSequence
    , verifyButtonResponse
      -- * Display Management
    , DisplayState(..)
    , getCalculatorState
    , verifyDisplayContains
    , verifyErrorState
    , clearDisplay
      -- * Mathematical Testing
    , MathTest(..)
    , runMathTest
    , verifyMathResult
    , testCalculationAccuracy
      -- * Performance Testing
    , measureResponseTime
    , stressTestButtons
    , verifyPerformanceThresholds
      -- * Layout Verification
    , verifyTI84Layout
    , verifyButtonPositions
    , verifyAuthenticity
      -- * Error Testing Utilities
    , ErrorTest(..)
    , runErrorTest
    , verifyErrorHandling
    ) where

import Test.WebDriver
import Test.WebDriver.Chrome (chromeConfig)  
import Test.WebDriver.Config (WebDriverConfig(..), defaultConfig)
import Test.WebDriver.Capabilities (Capabilities, defaultCaps, chrome)
import Test.WebDriver.Commands.Wait (waitUntil, timeout)

import qualified Data.Text as T
import Data.Text (Text)
import Control.Monad (void, forM_, when, forM)
import Control.Monad.IO.Class (liftIO)
import Control.Exception (bracket, try, SomeException)
import Data.Time (getCurrentTime, diffUTCTime, NominalDiffTime)
import Data.Scientific (Scientific, fromFloatDigits)

-- | WebDriver Configurations

-- | Headless Chrome configuration for CI/automated testing
testConfigHeadless :: WDConfig  
testConfigHeadless = defaultConfig
  { wdCapabilities = chrome 
    { chromeOptions = [ "--headless"
                      , "--no-sandbox" 
                      , "--disable-dev-shm-usage"
                      , "--disable-gpu"
                      , "--window-size=1920,1080"
                      ]
    }
  , wdHost = "127.0.0.1"
  , wdPort = 4444
  }

-- | Visible Chrome configuration for interactive debugging
testConfigVisible :: WDConfig
testConfigVisible = defaultConfig
  { wdCapabilities = chrome 
    { chromeOptions = [ "--no-sandbox"
                      , "--disable-dev-shm-usage"  
                      , "--window-size=1920,1080"
                      ]
    }
  , wdHost = "127.0.0.1"
  , wdPort = 4444
  }

-- | Run a test session with automatic setup and cleanup
withCalculatorSession :: WDConfig -> WD a -> IO a
withCalculatorSession config action = runSession config $ do
  openPage "http://localhost:8080"
  waitForPageLoad
  action

-- | Wait for calculator page to fully load
waitForPageLoad :: WD ()
waitForPageLoad = do
  waitUntil 10 $ do
    calculator <- findElements (ByClassName "calculator")
    return $ not $ null calculator

-- | Button Interaction Types and Functions

-- | Represents a TI-84 Plus CE calculator button
data CalculatorButton = CalculatorButton
  { btnKey :: Text           -- data-key attribute value
  , btnLabel :: Text         -- Display label  
  , btnType :: ButtonType    -- Button category
  , btnRow :: Int           -- Physical row on calculator
  , btnCol :: Int           -- Physical column on calculator
  } deriving (Show, Eq)

data ButtonType 
  = NumericButton
  | ArithmeticButton  
  | FunctionButton
  | ModifierButton
  | NavigationButton
  | ControlButton
  deriving (Show, Eq)

-- | Represents a button press with timing and validation
data ButtonPress = ButtonPress
  { pressButton :: CalculatorButton
  , pressDelay :: Int                -- Milliseconds to wait after press
  , expectResponse :: Bool           -- Whether to expect display change
  , validationFn :: Text -> Bool    -- Function to validate response
  } deriving (Show)

-- | Press a calculator button and verify response
pressButton :: Text -> WD Bool
pressButton buttonKey = do
  result <- liftIO $ try $ do
    button <- runWD testConfigHeadless $ findElement (ByCSSSelector $ "[data-key='" <> buttonKey <> "']")
    runWD testConfigHeadless $ click button
  case result of
    Left (_ :: SomeException) -> return False
    Right _ -> return True

-- | Press a sequence of buttons with timing control
pressButtonSequence :: [ButtonPress] -> WD [Bool]
pressButtonSequence presses = forM presses $ \press -> do
  success <- pressButton (btnKey $ pressButton press)
  liftIO $ threadDelay (pressDelay press * 1000) -- Convert ms to microseconds
  
  when (expectResponse press) $ do
    display <- getDisplayText
    let isValid = validationFn press display
    when (not isValid) $ liftIO $ putStrLn $ "Validation failed for button: " ++ show (pressButton press)
  
  return success

-- | Verify button gives expected response
verifyButtonResponse :: Text -> (Text -> Bool) -> WD Bool  
verifyButtonResponse buttonKey validator = do
  initialDisplay <- getDisplayText
  success <- pressButton buttonKey
  if success
    then do
      newDisplay <- getDisplayText  
      return $ validator newDisplay || newDisplay /= initialDisplay
    else return False

-- | Display State Management

-- | Represents the complete calculator display state
data DisplayState = DisplayState
  { mainDisplay :: Text        -- Primary display content
  , resultDisplay :: Text      -- Result area content
  , historyDisplay :: Text     -- History area content  
  , errorMessage :: Text       -- Error message if any
  , modifierState :: Text      -- 2nd, ALPHA, etc. indicators
  } deriving (Show, Eq)

-- | Get complete calculator state
getCalculatorState :: WD DisplayState
getCalculatorState = do
  main <- getElementTextSafe (ById "display-main")
  result <- getElementTextSafe (ById "display-result")  
  history <- getElementTextSafe (ById "display-history")
  error <- getElementTextSafe (ById "error-message")
  modifier <- getElementTextSafe (ById "modifier-indicator")
  
  return $ DisplayState main result history error modifier

-- | Safely get element text (returns empty if not found)
getElementTextSafe :: Selector -> WD Text
getElementTextSafe selector = do
  result <- liftIO $ try $ runWD testConfigHeadless $ do
    element <- findElement selector
    getText element
  case result of
    Left (_ :: SomeException) -> return ""
    Right text -> return text

-- | Get main display text  
getDisplayText :: WD Text
getDisplayText = getElementTextSafe (ById "display-main")

-- | Verify display contains expected text
verifyDisplayContains :: Text -> WD Bool
verifyDisplayContains expected = do
  display <- getDisplayText
  return $ expected `T.isInfixOf` display

-- | Verify calculator is in error state
verifyErrorState :: WD Bool
verifyErrorState = do
  state <- getCalculatorState
  return $ not (T.null $ errorMessage state) || 
           "Error" `T.isInfixOf` mainDisplay state ||
           "Invalid" `T.isInfixOf` mainDisplay state

-- | Clear calculator display
clearDisplay :: WD ()
clearDisplay = void $ pressButton "clear"

-- | Mathematical Testing Types and Functions

-- | Represents a mathematical test case
data MathTest = MathTest  
  { testExpression :: Text      -- Mathematical expression to input
  , expectedResult :: Either Text Scientific  -- Expected result or error  
  , testDescription :: Text    -- Human-readable description
  , testCategory :: MathCategory  -- Test category
  , tolerancePercent :: Double -- Acceptable error percentage for floating point
  } deriving (Show)

data MathCategory
  = BasicArithmetic
  | AlgebraicOperations
  | TrigonometricFunctions  
  , LogarithmicFunctions
  | StatisticalFunctions
  | ErrorConditions
  deriving (Show, Eq)

-- | Run a single mathematical test
runMathTest :: MathTest -> WD Bool
runMathTest test = do
  clearDisplay
  inputMathExpression (testExpression test)
  pressButton "enter"
  
  state <- getCalculatorState
  
  case expectedResult test of
    Left errorMsg -> 
      -- Expecting an error
      return $ errorMsg `T.isInfixOf` mainDisplay state ||
               not (T.null $ errorMessage state)
    Right expected ->
      -- Expecting numeric result
      verifyNumericResult (mainDisplay state) expected (tolerancePercent test)

-- | Input a mathematical expression character by character  
inputMathExpression :: Text -> WD ()
inputMathExpression expr = mapM_ inputCharacter (T.unpack expr)
  where
    inputCharacter :: Char -> WD ()
    inputCharacter c = case c of
      d | d >= '0' && d <= '9' -> void $ pressButton (T.singleton d)
      '+' -> void $ pressButton "add"
      '-' -> void $ pressButton "subtract"
      '*' -> void $ pressButton "multiply"  
      '/' -> void $ pressButton "divide"
      '(' -> void $ pressButton "left-paren"
      ')' -> void $ pressButton "right-paren"
      '.' -> void $ pressButton "decimal"
      _ -> return () -- Skip unsupported characters

-- | Verify numeric result within tolerance
verifyNumericResult :: Text -> Scientific -> Double -> WD Bool  
verifyNumericResult displayText expected tolerance = do
  case readMaybe (T.unpack displayText) of
    Nothing -> return False
    Just actual -> do
      let expectedFloat = realToFrac expected :: Double
      let actualFloat = realToFrac actual :: Double
      let percentError = abs (actualFloat - expectedFloat) / abs expectedFloat * 100
      return $ percentError <= tolerance

-- | Verify mathematical result accuracy
verifyMathResult :: Text -> Text -> WD Bool
verifyMathResult expected actual = return $ expected `T.isInfixOf` actual

-- | Test calculation accuracy with multiple test cases
testCalculationAccuracy :: [MathTest] -> WD (Int, Int)  -- (passed, total)
testCalculationAccuracy tests = do
  results <- mapM runMathTest tests
  let passed = length $ filter id results
  let total = length tests
  return (passed, total)

-- | Performance Testing Functions

-- | Measure response time for an operation
measureResponseTime :: WD a -> WD (a, NominalDiffTime)
measureResponseTime operation = do
  startTime <- liftIO getCurrentTime
  result <- operation  
  endTime <- liftIO getCurrentTime
  let responseTime = diffUTCTime endTime startTime
  return (result, responseTime)

-- | Stress test button responsiveness
stressTestButtons :: [Text] -> Int -> WD Bool
stressTestButtons buttons iterations = do
  results <- forM [1..iterations] $ \_ -> do
    forM buttons $ \btn -> do
      (success, time) <- measureResponseTime $ pressButton btn
      return (success, time < 0.1) -- Should respond within 100ms
  
  let allResults = concat results
  let successCount = length $ filter (\(s, t) -> s && t) allResults
  let totalCount = length allResults
  
  return $ fromIntegral successCount / fromIntegral totalCount >= 0.95  -- 95% success rate

-- | Verify performance meets thresholds  
verifyPerformanceThresholds :: WD Bool
verifyPerformanceThresholds = do
  -- Test basic operation response time
  (_, responseTime) <- measureResponseTime $ do
    pressButton "2"
    pressButton "add"  
    pressButton "3"
    pressButton "enter"
  
  -- Should complete within 500ms
  return $ responseTime < 0.5

-- | Layout Verification Functions

-- | Verify authentic TI-84 Plus CE layout
verifyTI84Layout :: WD Bool
verifyTI84Layout = do  
  -- Check brand label
  brandCorrect <- do
    brandText <- getElementTextSafe (ByClassName "brand-label")
    return $ "TI-84 Plus CE" `T.isInfixOf` brandText
  
  -- Check essential buttons exist
  essentialButtons <- mapM buttonExists 
    [ "0", "1", "2", "3", "4", "5", "6", "7", "8", "9"
    , "add", "subtract", "multiply", "divide"  
    , "enter", "clear", "2nd", "alpha"
    ]
  
  let buttonsExist = and essentialButtons
  
  return $ brandCorrect && buttonsExist

-- | Check if button exists  
buttonExists :: Text -> WD Bool
buttonExists buttonKey = do
  elements <- findElements (ByCSSSelector $ "[data-key='" <> buttonKey <> "']")
  return $ not $ null elements

-- | Verify button positions match TI-84 layout
verifyButtonPositions :: WD Bool  
verifyButtonPositions = do
  -- Verify ENTER button is on the right side and tall
  enterElements <- findElements (ByCSSSelector "[data-key='enter']")
  case enterElements of
    [] -> return False
    (enterBtn:_) -> do
      rect <- getElementLocation enterBtn
      size <- getElementSize enterBtn
      
      -- ENTER should be on right side (x position > 300) and tall (height > 50)
      return $ locationX rect > 300 && sizeHeight size > 50

-- | Verify overall calculator authenticity  
verifyAuthenticity :: WD Bool
verifyAuthenticity = do
  layoutOk <- verifyTI84Layout
  positionOk <- verifyButtonPositions  
  return $ layoutOk && positionOk

-- | Error Testing Functions

-- | Represents an error test scenario
data ErrorTest = ErrorTest
  { errorInput :: Text           -- Input that should cause error
  , errorType :: ErrorType       -- Type of error expected
  , errorDescription :: Text     -- Description of test
  } deriving (Show)

data ErrorType
  = MathematicalError     -- Division by zero, invalid function input
  | SyntaxError          -- Malformed expression  
  | OverflowError        -- Number too large
  | UnderflowError       -- Number too small
  deriving (Show, Eq)

-- | Run an error test  
runErrorTest :: ErrorTest -> WD Bool
runErrorTest test = do
  clearDisplay
  inputMathExpression (errorInput test)
  pressButton "enter"
  
  -- Should result in error state
  verifyErrorState

-- | Verify error handling across multiple scenarios
verifyErrorHandling :: [ErrorTest] -> WD (Int, Int)  -- (passed, total)  
verifyErrorHandling tests = do
  results <- mapM runErrorTest tests
  let passed = length $ filter id results
  let total = length tests  
  return (passed, total)

-- | Utility Functions

-- | Safe read function
readMaybe :: Read a => String -> Maybe a
readMaybe s = case reads s of
  [(x, "")] -> Just x
  _ -> Nothing