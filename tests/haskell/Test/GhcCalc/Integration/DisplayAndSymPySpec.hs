{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

{-|
Module: Test.GhcCalc.Integration.DisplayAndSymPySpec
Description: 🐛 Tests for display functionality and SymPy integration issues

This addresses the specific issues you identified:
1. Empty display problems in browser interface
2. SymPy integration testing gaps  
3. JavaScript calculator state management
4. End-to-end calculation workflow testing

These tests focus on the actual user experience and backend integration.
-}

module Test.GhcCalc.Integration.DisplayAndSymPySpec (spec) where

import Test.Hspec
import Test.QuickCheck

import Network.HTTP.Simple
import Network.HTTP.Types.Status
import qualified Data.ByteString.Lazy as L
import qualified Data.ByteString.Lazy.Char8 as L8
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import Data.Aeson (Value(..), decode, encode, object, (.=))
import qualified Data.Aeson as Aeson
import Control.Exception (try, SomeException)
import Control.Concurrent (threadDelay)
import System.Process (readCreateProcess, shell, spawnProcess, terminateProcess)
import System.Timeout (timeout)
import Control.Monad (forM_, when)

-- | Server configuration for testing
serverUrl :: String
serverUrl = "http://localhost:8080"

spec :: Spec
spec = describe "🐛 Display & SymPy Integration Issues" $ do

  describe "🖥️  Calculator Display Functionality" $ do
    it "HTML contains calculator display element" $ do
      html <- fetchCalculatorHTML
      html `shouldContain` "calculator-display"
      html `shouldContain` "display"
      -- Check for common display element patterns
      (any (\pattern -> pattern `L8.isInfixOf` L8.pack html) [
        "display-screen",
        "calculator-screen", 
        "result-display",
        "expression-display"
      ]) `shouldBe` True

    it "display has proper CSS styling to be visible" $ do
      html <- fetchCalculatorHTML
      -- Check that display isn't hidden by CSS
      html `shouldNotContain` "display: none"
      html `shouldNotContain` "visibility: hidden"
      -- Should have visible display styling
      (any (\pattern -> pattern `L8.isInfixOf` L8.pack html) [
        "display-text",
        "font-size", 
        "background",
        "border"
      ]) `shouldBe` True

    it "JavaScript initializes display properly" $ do
      html <- fetchCalculatorHTML
      -- Check for display initialization code
      html `shouldContain` "display"
      html `shouldContain` "calculator"
      -- Should have JavaScript that manages display state
      (any (\pattern -> pattern `L8.isInfixOf` L8.pack html) [
        "updateDisplay",
        "clearDisplay",
        "showResult", 
        "displayValue"
      ]) `shouldBe` True

    it "display shows initial state correctly" $ do
      html <- fetchCalculatorHTML
      -- Should have some initial display content or placeholder
      (any (\pattern -> pattern `L8.isInfixOf` L8.pack html) [
        "placeholder",
        "initial",
        "0",
        "ready"
      ]) `shouldBe` True

  describe "🐍 SymPy Integration Testing" $ do
    it "Python/SymPy endpoint exists and responds" $ do
      result <- try $ do
        request' <- parseRequest $ serverUrl ++ "/calculate/python"
        let requestBody = object 
              [ "expression" .= ("2+3" :: String)
              , "backend" .= ("python" :: String)
              ]
        let request = setRequestMethod "POST"
                    $ setRequestHeader "Content-Type" ["application/json"]
                    $ setRequestBodyJSON requestBody
                    $ request'
        response <- httpJSON request :: IO (Response Value)
        return $ getResponseBody response
        
      case result of
        Left (_ :: SomeException) -> expectationFailure "SymPy endpoint not responding or not implemented"
        Right body -> body `shouldSatisfy` (\v -> v /= Null)

    it "SymPy handles basic arithmetic correctly" $ do
      result <- postSymPyCalculation "2 + 3"
      case result of
        Nothing -> expectationFailure "SymPy calculation failed - integration not working"
        Just response -> do
          response `shouldContain` "5"

    it "SymPy handles algebraic expressions" $ do
      result <- postSymPyCalculation "x**2 + 2*x + 1"
      case result of
        Nothing -> expectationFailure "SymPy algebraic calculation failed"
        Just response -> do
          -- Should return some form of the expression or factorization
          (any (\expected -> expected `L8.isInfixOf` L8.pack response) [
            "x**2", "(x+1)**2", "x^2", "factored"
          ]) `shouldBe` True

    it "SymPy handles trigonometric functions" $ do
      result <- postSymPyCalculation "sin(pi/2)"
      case result of
        Nothing -> expectationFailure "SymPy trigonometric calculation failed"
        Just response -> do
          response `shouldSatisfy` (\r -> "1" `elem` words r || "1.0" `elem` words r)

    it "SymPy handles calculus operations" $ do
      result <- postSymPyCalculation "diff(x**2, x)"
      case result of
        Nothing -> expectationFailure "SymPy calculus operation failed"
        Just response -> do
          response `shouldContain` "2*x"

    it "SymPy integration is properly configured" $ do
      -- Test that SymPy dependencies are available
      pyResult <- try $ readCreateProcess (shell "python3 -c 'import sympy; print(sympy.__version__)'") ""
      case pyResult of
        Left (_ :: SomeException) -> expectationFailure "SymPy not installed or not accessible"
        Right version -> version `shouldSatisfy` (not . null)

  describe "🔗 End-to-End Calculator Workflow" $ do
    it "button click updates display via JavaScript" $ do
      html <- fetchCalculatorHTML
      -- Check for event handlers that update display
      html `shouldContain` "addEventListener"
      html `shouldContain` "click"
      (any (\pattern -> pattern `L8.isInfixOf` L8.pack html) [
        "updateDisplay",
        "buttonClick",
        "handleClick"
      ]) `shouldBe` True

    it "calculation request updates display with result" $ do
      -- This tests the full workflow: button -> calculation -> display update
      result <- postHaskellCalculation "5 + 7"
      case result of  
        Nothing -> expectationFailure "Calculation workflow broken"
        Just response -> do
          response `shouldContain` "12"

    it "error states display properly in interface" $ do
      result <- postHaskellCalculation "1/0"
      case result of
        Nothing -> expectationFailure "Error handling not working"
        Just response -> do
          -- Should return error message, not crash
          (any (\pattern -> pattern `L8.isInfixOf` L8.pack response) [
            "error", "Error", "infinity", "undefined", "invalid"
          ]) `shouldBe` True

  describe "🧪 JavaScript State Management" $ do  
    it "calculator maintains expression history" $ do
      html <- fetchCalculatorHTML
      -- Check for history/memory functionality
      (any (\pattern -> pattern `L8.isInfixOf` L8.pack html) [
        "history",
        "memory", 
        "previous",
        "stack"
      ]) `shouldBe` True

    it "clear button resets display state" $ do
      html <- fetchCalculatorHTML
      -- Should have clear functionality
      html `shouldContain` "clear"
      (any (\pattern -> pattern `L8.isInfixOf` L8.pack html) [
        "clearDisplay",
        "reset",
        "clear"
      ]) `shouldBe` True

    it "display handles long expressions without overflow" $ do
      result <- postHaskellCalculation "1234567890 + 9876543210"  
      case result of
        Nothing -> expectationFailure "Long expression handling failed"
        Just response -> do
          response `shouldSatisfy` (not . null)

  describe "🎯 Integration Testing Gaps" $ do
    it "server provides both Haskell and Python calculation backends" $ do
      haskellResult <- postHaskellCalculation "2 + 2"
      pythonResult <- postSymPyCalculation "2 + 2")
      
      haskellResult `shouldSatisfy` isJust
      pythonResult `shouldSatisfy` isJust
      
    it "both backends return consistent results for basic math" $ do
      haskellResult <- postHaskellCalculation "10 * 5"
      pythonResult <- postSymPyCalculation "10 * 5"
      
      case (haskellResult, pythonResult) of
        (Just hr, Just pr) -> do
          -- Both should contain "50"
          hr `shouldContain` "50"
          pr `shouldContain` "50"
        _ -> expectationFailure "Backend consistency test failed"

    it "error handling is consistent across backends" $ do  
      haskellError <- postHaskellCalculation "invalid expression +"
      pythonError <- postSymPyCalculation "invalid expression +")
      
      -- Both should handle errors gracefully (not crash)
      haskellError `shouldSatisfy` isJust
      pythonError `shouldSatisfy` isJust

-- Helper Functions

fetchCalculatorHTML :: IO String
fetchCalculatorHTML = do
  response <- httpLBS =<< parseRequest serverUrl
  let body = getResponseBody response
  return $ L8.unpack body

postHaskellCalculation :: String -> IO (Maybe String)  
postHaskellCalculation expr = do
  result <- try $ do
    request' <- parseRequest $ serverUrl ++ "/calculate/haskell"
    let requestBody = object 
          [ "expression" .= expr
          , "backend" .= ("haskell" :: String)
          ]
    let request = setRequestMethod "POST"
                $ setRequestHeader "Content-Type" ["application/json"]  
                $ setRequestBodyJSON requestBody
                $ request'
    response <- httpLBS request
    return $ L8.unpack $ getResponseBody response
    
  case result of
    Left (_ :: SomeException) -> return Nothing
    Right body -> return $ Just body

postSymPyCalculation :: String -> IO (Maybe String)
postSymPyCalculation expr = do  
  result <- try $ do
    request' <- parseRequest $ serverUrl ++ "/calculate/python"
    let requestBody = object
          [ "expression" .= expr
          , "backend" .= ("python" :: String)
          ]
    let request = setRequestMethod "POST"
                $ setRequestHeader "Content-Type" ["application/json"]
                $ setRequestBodyJSON requestBody  
                $ request'
    response <- httpLBS request
    return $ L8.unpack $ getResponseBody response
    
  case result of
    Left (_ :: SomeException) -> return Nothing
    Right body -> return $ Just body

isJust :: Maybe a -> Bool
isJust (Just _) = True
isJust Nothing = False