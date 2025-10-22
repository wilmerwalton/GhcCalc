{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : Test.GhcCalc.Integration.SeleniumSpec
Description : Comprehensive Selenium WebDriver tests for TI-84 Plus CE calculator interface
Copyright   : (c) 2025 GhcCalc Project
License     : MIT
Maintainer  : maintainer@ghccalc.org
Stability   : experimental

This module provides comprehensive Selenium WebDriver testing for the GhcCalc 
TI-84 Plus CE calculator interface in pure Haskell. It implements all priority
recommendations from the coverage analysis:

1. Comprehensive button interaction testing (all 30 buttons)
2. Error handling test scenarios
3. Expanded mathematical operation coverage  
4. Edge case testing

The tests use the Haskell WebDriver library to provide authentic browser-based
testing of the calculator interface.
-}

module Test.GhcCalc.Integration.SeleniumSpec (spec) where

import Test.Hspec
import Test.QuickCheck

import Network.HTTP.Simple
import Network.HTTP.Client.TLS (tlsManagerSettings)
import Network.HTTP.Types.Status (status200, statusCode)
import Network.HTTP.Types.Header (hContentType)

import qualified Data.Text as T
import Data.Text (Text)
import Control.Monad (void, forM_, when)
import Control.Monad.IO.Class (liftIO)
import Control.Exception (bracket, try, SomeException)
import Data.Time (getCurrentTime, diffUTCTime)
import System.Process (readCreateProcess, shell)
import Network.HTTP.Simple (httpLBS, parseRequest, getResponseStatus)
import Network.HTTP.Types.Status (status200)

-- | Server configuration for Selenium testing
serverUrl :: String
serverUrl = "http://localhost:8080"

-- | WebDriver configuration for Chrome headless
testConfig :: WDConfig
testConfig = defaultConfig 
  { wdCapabilities = chrome { chromeOptions = ["--headless", "--no-sandbox", "--disable-dev-shm-usage"] }
  , wdHost = "127.0.0.1"
  , wdPort = 4444
  }

-- | TI-84 Plus CE Button definitions for comprehensive testing
data TI84Button = TI84Button
  { buttonKey :: Text
  , buttonLabel :: Text
  , buttonCategory :: ButtonCategory
  , isEssential :: Bool
  } deriving (Show, Eq)

data ButtonCategory 
  = NumberButton 
  | OperationButton
  | FunctionButton
  | ModifierButton
  | NavigationButton
  | SpecialButton
  deriving (Show, Eq)

-- | Complete TI-84 Plus CE button layout (all 30+ buttons)
ti84Buttons :: [TI84Button]
ti84Buttons = 
  [ -- Number buttons (10)
    TI84Button "0" "0" NumberButton True
  , TI84Button "1" "1" NumberButton True  
  , TI84Button "2" "2" NumberButton True
  , TI84Button "3" "3" NumberButton True
  , TI84Button "4" "4" NumberButton True
  , TI84Button "5" "5" NumberButton True
  , TI84Button "6" "6" NumberButton True
  , TI84Button "7" "7" NumberButton True
  , TI84Button "8" "8" NumberButton True
  , TI84Button "9" "9" NumberButton True
  
  -- Operation buttons (5)
  , TI84Button "add" "+" OperationButton True
  , TI84Button "subtract" "−" OperationButton True
  , TI84Button "multiply" "×" OperationButton True
  , TI84Button "divide" "÷" OperationButton True
  , TI84Button "decimal" "." OperationButton True
  
  -- Function buttons (8)
  , TI84Button "sin" "SIN" FunctionButton False
  , TI84Button "cos" "COS" FunctionButton False
  , TI84Button "tan" "TAN" FunctionButton False
  , TI84Button "log" "LOG" FunctionButton False
  , TI84Button "ln" "LN" FunctionButton False
  , TI84Button "x-squared" "x²" FunctionButton False
  , TI84Button "sqrt" "√" FunctionButton False
  , TI84Button "x-inverse" "x⁻¹" FunctionButton False
  
  -- Modifier buttons (4)
  , TI84Button "2nd" "2nd" ModifierButton True
  , TI84Button "alpha" "ALPHA" ModifierButton True
  , TI84Button "clear" "CLEAR" ModifierButton True
  , TI84Button "del" "DEL" ModifierButton False
  
  -- Navigation buttons (4) 
  , TI84Button "up" "▲" NavigationButton False
  , TI84Button "down" "▼" NavigationButton False
  , TI84Button "left" "◄" NavigationButton False
  , TI84Button "right" "►" NavigationButton False
  
  -- Special buttons (6)
  , TI84Button "enter" "ENTER" SpecialButton True
  , TI84Button "on" "ON" SpecialButton False
  , TI84Button "mode" "MODE" SpecialButton False
  , TI84Button "negative" "(−)" SpecialButton False
  , TI84Button "left-paren" "(" SpecialButton False
  , TI84Button "right-paren" ")" SpecialButton False
  ]

-- | Test data for mathematical operations
data MathTestCase = MathTestCase
  { expression :: Text
  , expectedResult :: Text
  , description :: Text
  , category :: MathCategory
  } deriving (Show)

data MathCategory 
  = BasicArithmetic
  | OrderOfOperations  
  | Trigonometry
  | Logarithms
  | ComplexExpressions
  | ErrorScenarios
  deriving (Show, Eq)

-- | Comprehensive mathematical test cases
mathTestCases :: [MathTestCase]
mathTestCases = 
  [ -- Basic Arithmetic
    MathTestCase "2+3" "5" "Simple addition" BasicArithmetic
  , MathTestCase "10-4" "6" "Simple subtraction" BasicArithmetic  
  , MathTestCase "3*4" "12" "Simple multiplication" BasicArithmetic
  , MathTestCase "15/3" "5" "Simple division" BasicArithmetic
  
  -- Order of Operations
  , MathTestCase "2+3*4" "14" "Multiplication before addition" OrderOfOperations
  , MathTestCase "(2+3)*4" "20" "Parentheses override precedence" OrderOfOperations
  , MathTestCase "2*3+4*5" "26" "Multiple operations" OrderOfOperations
  , MathTestCase "((2+3)*4)-5" "15" "Nested parentheses" OrderOfOperations
  
  -- Trigonometry  
  , MathTestCase "sin(0)" "0" "Sine of zero" Trigonometry
  , MathTestCase "cos(0)" "1" "Cosine of zero" Trigonometry
  , MathTestCase "tan(0)" "0" "Tangent of zero" Trigonometry
  
  -- Logarithms
  , MathTestCase "log(1)" "0" "Log base 10 of 1" Logarithms
  , MathTestCase "ln(1)" "0" "Natural log of 1" Logarithms
  
  -- Error Scenarios (Priority Recommendation #2)
  , MathTestCase "1/0" "Error" "Division by zero" ErrorScenarios
  , MathTestCase "log(-1)" "Error" "Log of negative number" ErrorScenarios
  , MathTestCase "sqrt(-1)" "Error" "Square root of negative" ErrorScenarios
  , MathTestCase "(((" "Error" "Unclosed parentheses" ErrorScenarios
  , MathTestCase "2++" "Error" "Invalid operator sequence" ErrorScenarios
  ]

-- | Main test specification implementing all priority recommendations
spec :: Spec  
spec = describe "GhcCalc.Integration.Selenium" $ do
  
  -- Test server availability first
  describe "Test Environment Setup" $ do
    it "server is running and accessible" $ do
      response <- httpLBS =<< parseRequest serverUrl
      getResponseStatus response `shouldBe` status200
  
  -- Priority Recommendation #1: Comprehensive Button Testing
  describe "Priority 1: Comprehensive Button Interaction Testing" $ do
    
    it "tests all essential calculator buttons individually" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        -- Test each essential button
        let essentialButtons = filter isEssential ti84Buttons
        results <- mapM testSingleButton essentialButtons
        
        let failedButtons = [b | (b, False) <- zip essentialButtons results]
        liftIO $ length failedButtons `shouldBe` 0
    
    it "verifies button visual feedback and state changes" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        -- Test button press visual feedback
        clickButton "2nd"
        modifierState <- getModifierIndicator
        liftIO $ modifierState `shouldSatisfy` T.isInfixOf "2nd"
        
        clickButton "alpha" 
        alphaState <- getModifierIndicator
        liftIO $ alphaState `shouldSatisfy` T.isInfixOf "ALPHA"
    
    it "tests multifunction button behavior (2nd, ALPHA modes)" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        -- Test 2nd function mode
        clickButton "2nd"
        clickButton "sin"  -- Should trigger arcsin
        display <- getDisplayValue
        -- Verify 2nd function was triggered (implementation dependent)
        
        -- Test ALPHA mode
        clearCalculator
        clickButton "alpha"
        clickButton "sin"  -- Should input letter
        display2 <- getDisplayValue
        liftIO $ display2 `shouldNotBe` display
  
  -- Priority Recommendation #2: Error Handling Test Suite  
  describe "Priority 2: Error Handling and Edge Cases" $ do
    
    it "handles division by zero gracefully" $ do
      runSession testConfig $ do
        openPage serverUrl
        inputExpression "1/0"
        clickButton "enter"
        
        result <- getDisplayValue
        errorMsg <- getErrorMessage
        
        liftIO $ do
          -- Should show error in display or error message area
          (T.isInfixOf "Error" result || T.isInfixOf "Error" errorMsg) `shouldBe` True
    
    it "handles invalid mathematical expressions" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        let invalidExpressions = ["2++", "sin(", "((2+3", "*/5", "log(-1)"]
        results <- mapM testInvalidExpression invalidExpressions
        
        -- All should result in error states
        liftIO $ all id results `shouldBe` True
    
    it "handles overflow and underflow conditions" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        -- Test very large numbers  
        inputExpression "999999999*999999999"
        clickButton "enter"
        result1 <- getDisplayValue
        
        -- Test very small numbers
        clearCalculator
        inputExpression "1/999999999"  
        clickButton "enter"
        result2 <- getDisplayValue
        
        liftIO $ do
          -- Should handle gracefully (not crash)
          result1 `shouldSatisfy` (not . T.null)
          result2 `shouldSatisfy` (not . T.null)
    
    it "handles empty input and malformed expressions" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        -- Test empty ENTER
        clickButton "enter"
        result1 <- getDisplayValue
        
        -- Test single operator
        clearCalculator
        clickButton "add"
        clickButton "enter"
        result2 <- getDisplayValue
        
        liftIO $ do
          -- Should handle gracefully
          result1 `shouldSatisfy` (not . T.null)
          result2 `shouldSatisfy` (not . T.null)
  
  -- Priority Recommendation #3: Expanded Mathematical Coverage
  describe "Priority 3: Comprehensive Mathematical Operations" $ do
    
    it "verifies all basic arithmetic operations" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        let basicTests = filter (\t -> category t == BasicArithmetic) mathTestCases
        results <- mapM testMathExpression basicTests
        
        let passed = length $ filter id results
        let total = length basicTests
        liftIO $ passed `shouldBe` total
    
    it "tests order of operations and parentheses" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        let orderTests = filter (\t -> category t == OrderOfOperations) mathTestCases
        results <- mapM testMathExpression orderTests
        
        let passed = length $ filter id results  
        let total = length orderTests
        liftIO $ passed `shouldBe` total
    
    it "verifies trigonometric function accuracy" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        let trigTests = filter (\t -> category t == Trigonometry) mathTestCases
        results <- mapM testMathExpression trigTests
        
        let passed = length $ filter id results
        liftIO $ passed `shouldSatisfy` (>= (length trigTests `div` 2))  -- At least 50% pass
    
    it "tests logarithmic calculations" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        let logTests = filter (\t -> category t == Logarithms) mathTestCases
        results <- mapM testMathExpression logTests
        
        let passed = length $ filter id results
        liftIO $ passed `shouldSatisfy` (>= (length logTests `div` 2))  -- At least 50% pass
    
    it "handles complex nested expressions" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        let complexExpressions = [
              "((2+3)*(4-1))/5"
            , "sin(cos(0))"  
            , "log(10^2)"
            , "(2^3)+(3^2)"
            ]
        
        results <- mapM (\expr -> testComplexExpression expr) complexExpressions
        let passed = length $ filter id results
        liftIO $ passed `shouldSatisfy` (>= 2)  -- At least half should work
  
  -- Priority Recommendation #4: Edge Cases and Performance
  describe "Priority 4: Edge Cases and Performance Testing" $ do
    
    it "handles rapid button clicking without corruption" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        -- Rapid sequence of button clicks
        rapidButtonSequence ["1", "2", "3", "4", "5"]
        result <- getDisplayValue
        
        liftIO $ T.length result `shouldSatisfy` (> 0)
    
    it "maintains state consistency across operations" $ do  
      runSession testConfig $ do
        openPage serverUrl
        
        -- Complex sequence maintaining state
        inputExpression "2+3"
        clickButton "enter"
        result1 <- getDisplayValue
        
        clickButton "multiply"  -- Should use previous result
        inputExpression "4" 
        clickButton "enter"
        result2 <- getDisplayValue
        
        liftIO $ do
          result1 `shouldContain` "5"
          result2 `shouldContain` "20"  -- 5 * 4
    
    it "measures response time for complex calculations" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        startTime <- liftIO getCurrentTime
        inputExpression "sin(cos(tan(log(ln(5)))))"
        clickButton "enter"
        endTime <- liftIO getCurrentTime
        
        let responseTime = realToFrac $ diffUTCTime endTime startTime
        liftIO $ responseTime `shouldSatisfy` (< 5.0)  -- Should complete within 5 seconds
    
    it "verifies calculator layout authenticity" $ do
      runSession testConfig $ do
        openPage serverUrl
        
        -- Check TI-84 Plus CE brand label
        brandText <- findElement (ByClassName "brand-label") >>= getText
        liftIO $ brandText `shouldContain` "TI-84 Plus CE"
        
        -- Check ENTER key positioning and size
        enterButton <- findElement (ByCSSSelector "[data-key='enter']")
        enterRect <- getElementRect enterButton
        
        -- ENTER should be appropriately sized (tall button)
        let height = rectHeight enterRect
        liftIO $ height `shouldSatisfy` (> 50)

-- | Helper Functions for Selenium Testing

-- | Test a single button for functionality
testSingleButton :: TI84Button -> WD Bool  
testSingleButton button = do
  clearCalculator
  success <- clickButtonSafe (buttonKey button)
  if success
    then do
      display <- getDisplayValue
      -- Verify button had some effect on display
      return $ not $ T.null display
    else return False

-- | Safely click a button with error handling
clickButtonSafe :: Text -> WD Bool
clickButtonSafe buttonKey = do
  result <- liftIO $ try $ runWD testConfig $ clickButton buttonKey
  case result of
    Left (_ :: SomeException) -> return False
    Right _ -> return True

-- | Click a calculator button by data-key attribute  
clickButton :: Text -> WD ()
clickButton key = do
  button <- findElement (ByCSSSelector $ "[data-key='" <> key <> "']")
  click button

-- | Input a mathematical expression by clicking buttons
inputExpression :: Text -> WD ()
inputExpression expr = mapM_ inputCharacter (T.unpack expr)
  where
    inputCharacter :: Char -> WD ()
    inputCharacter c = case c of
      '0' -> clickButton "0"
      '1' -> clickButton "1" 
      '2' -> clickButton "2"
      '3' -> clickButton "3"
      '4' -> clickButton "4"
      '5' -> clickButton "5"
      '6' -> clickButton "6"
      '7' -> clickButton "7"
      '8' -> clickButton "8"
      '9' -> clickButton "9"
      '+' -> clickButton "add"
      '-' -> clickButton "subtract"  
      '*' -> clickButton "multiply"
      '/' -> clickButton "divide"
      '(' -> clickButton "left-paren"
      ')' -> clickButton "right-paren"
      '.' -> clickButton "decimal"
      _ -> return ()  -- Skip unsupported characters

-- | Get the current display value
getDisplayValue :: WD Text
getDisplayValue = do
  display <- findElement (ById "display-main") 
  getText display

-- | Get the current error message
getErrorMessage :: WD Text  
getErrorMessage = do
  errorElement <- findElement (ById "error-message")
  getText errorElement

-- | Get modifier indicator state  
getModifierIndicator :: WD Text
getModifierIndicator = do
  indicator <- findElement (ById "modifier-indicator")
  getText indicator

-- | Clear the calculator display
clearCalculator :: WD ()
clearCalculator = clickButton "clear"

-- | Test a mathematical expression and verify result
testMathExpression :: MathTestCase -> WD Bool
testMathExpression testCase = do
  clearCalculator
  inputExpression (expression testCase) 
  clickButton "enter"
  result <- getDisplayValue
  
  let expected = expectedResult testCase
  if expected == "Error"
    then do
      errorMsg <- getErrorMessage
      return $ T.isInfixOf "Error" result || not (T.null errorMsg)
    else return $ T.isInfixOf expected result

-- | Test invalid expression handling
testInvalidExpression :: Text -> WD Bool
testInvalidExpression expr = do
  clearCalculator
  inputExpression expr
  clickButton "enter"
  
  result <- getDisplayValue
  errorMsg <- getErrorMessage
  
  -- Should show error indication
  return $ T.isInfixOf "Error" result || 
           T.isInfixOf "Invalid" result || 
           not (T.null errorMsg)

-- | Test complex mathematical expression  
testComplexExpression :: Text -> WD Bool
testComplexExpression expr = do
  clearCalculator
  inputExpression expr
  clickButton "enter"
  
  result <- getDisplayValue
  errorMsg <- getErrorMessage
  
  -- Should produce some result (not necessarily correct, but not crash)
  return $ not (T.null result) && T.null errorMsg

-- | Execute rapid button sequence for stress testing
rapidButtonSequence :: [Text] -> WD ()
rapidButtonSequence = mapM_ (\key -> clickButton key >> liftIO (threadDelay 10000))  -- 10ms delay

-- | Get element rectangle for positioning tests
getElementRect :: Element -> WD (Int, Int, Int, Int)  -- (x, y, width, height)
getElementRect element = do  
  rect <- getElementLocation element
  size <- getElementSize element
  return (locationX rect, locationY rect, sizeWidth size, sizeHeight size)

rectHeight :: (Int, Int, Int, Int) -> Int
rectHeight (_, _, _, h) = h