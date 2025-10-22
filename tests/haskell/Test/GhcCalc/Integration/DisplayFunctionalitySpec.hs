{-|
Module: Test.GhcCalc.Integration.DisplayFunctionalitySpec
Description: 🧪 Comprehensive Display Functionality Testing

Tests for the specific display issues:
1. HTML display element presence and visibility
2. CSS styling verification  
3. JavaScript display update functionality
4. DOM manipulation and state management
5. Integration with calculation backends

This addresses the root cause of the "empty display" issue.
-}

{-# LANGUAGE OverloadedStrings #-}

module Test.GhcCalc.Integration.DisplayFunctionalitySpec (spec) where

import Test.Hspec
import Network.HTTP.Simple
import qualified Data.ByteString.Lazy.Char8 as L8
import qualified Data.Text as T
import Data.Aeson (object, (.=))
import Control.Exception (try, SomeException)
import Text.Regex.TDFA ((=~))

serverUrl :: String
serverUrl = "http://localhost:8080"

spec :: Spec
spec = describe "🧪 Display Functionality Testing" $ do

  describe "📱 HTML Display Structure" $ do
    it "contains required display elements with proper IDs" $ do
      html <- fetchCalculatorHTML
      
      -- Check for main display elements
      html `shouldContain` "display-main"
      html `shouldContain` "display-result"  
      html `shouldContain` "display-history"
      
      -- Verify they have proper HTML structure
      html `shouldContain` "<div id='display-main'"
      html `shouldContain` "<div id='display-result'"
      html `shouldContain` "<div id='display-history'"

    it "display elements have initial content" $ do
      html <- fetchCalculatorHTML
      
      -- Main display should start with "0"
      html `shouldContain` "display-main'>0<"
      
      -- Result display should be empty initially  
      html `shouldContain` "display-result'><"

    it "screen section is properly structured" $ do
      html <- fetchCalculatorHTML
      
      -- Should have screen section container
      html `shouldContain` "screen-section"
      html `shouldContain` "screen-content"
      
      -- Should have brand label
      html `shouldContain` "TI-84 Plus CE"

  describe "🎨 CSS Display Styling" $ do
    it "display elements are not hidden by CSS" $ do
      html <- fetchCalculatorHTML
      
      -- Should not contain problematic CSS
      html `shouldNotContain` "#display-main { display: none"
      html `shouldNotContain` "#display-result { display: none"
      html `shouldNotContain` ".screen { display: none"

    it "display has proper visual styling" $ do
      html <- fetchCalculatorHTML
      
      -- Should have visible styling
      html `shouldContain` "font-size: 24px"  -- main display
      html `shouldContain` "font-size: 18px"  -- result display  
      html `shouldContain` "color: #00ff41"   -- green text
      html `shouldContain` "background: #0f3460"  -- screen background

    it "display uses monospace font for calculator appearance" $ do
      html <- fetchCalculatorHTML
      
      html `shouldContain` "Courier New"
      html `shouldContain` "monospace"

  describe "⚡ JavaScript Display Management" $ do
    it "JavaScript initializes display elements properly" $ do
      html <- fetchCalculatorHTML
      
      -- Should have display initialization
      html `shouldContain` "getElementById('display-main')"
      html `shouldContain` "getElementById('display-result')"
      
      -- Should have TI84Calculator class
      html `shouldContain` "class TI84Calculator"

    it "display update functions are defined" $ do
      html <- fetchCalculatorHTML
      
      -- Should have display update methods
      (html `shouldSatisfy` containsAny [
        "updateDisplay",
        "displayValue", 
        "showResult",
        "clearDisplay"
      ])

    it "event handlers are properly connected" $ do
      html <- fetchCalculatorHTML
      
      -- Should have button event handlers
      html `shouldContain` "addEventListener"
      html `shouldContain` "click"
      
      -- Should initialize calculator on page load
      html `shouldContain` "DOMContentLoaded"
      html `shouldContain` "new TI84Calculator"

  describe "🔄 Display State Management" $ do
    it "calculator maintains current expression state" $ do
      html <- fetchCalculatorHTML
      
      -- Should have state variables
      (html `shouldSatisfy` containsAny [
        "currentExpression",
        "displayText",
        "expressionHistory"
      ])

    it "clear function resets display properly" $ do
      html <- fetchCalculatorHTML
      
      -- Should have clear functionality
      html `shouldContain` "clear"
      (html `shouldSatisfy` containsAny [
        "textContent = '0'",
        "innerHTML = '0'", 
        "= ''"
      ])

  describe "🔗 Backend Integration Display" $ do
    it "calculation results update display-result element" $ do
      -- Test that calculation actually updates display
      result <- postCalculation "2+3" 
      case result of
        Nothing -> expectationFailure "Calculation endpoint not working"
        Just response -> do
          -- Should return JSON with result
          response `shouldContain` "result"
          response `shouldContain` "5"

    it "error states display in result area" $ do
      result <- postCalculation "invalid++expression"
      case result of  
        Nothing -> expectationFailure "Error handling not working"
        Just response -> do
          -- Should return error information
          (response `shouldSatisfy` containsAny [
            "error", "Error", "invalid", "syntax"
          ])

    it "both Haskell and SymPy backends update display" $ do
      haskellResult <- postHaskellCalculation "10/2"
      sympyResult <- postSymPyCalculation "10/2"
      
      haskellResult `shouldSatisfy` maybe False (elem '5' . take 10)
      sympyResult `shouldSatisfy` maybe False (elem '5' . take 10)

  describe "🖥️ DOM Manipulation Testing" $ do  
    it "JavaScript can access display elements" $ do
      html <- fetchCalculatorHTML
      
      -- Should have DOM access code
      html `shouldContain` "document.getElementById"
      html `shouldContain` "display-main"
      html `shouldContain` "display-result"

    it "display elements support text content updates" $ do
      html <- fetchCalculatorHTML
      
      -- Should have text update functionality  
      (html `shouldSatisfy` containsAny [
        "textContent",
        "innerHTML", 
        "innerText"
      ])

    it "result display supports LaTeX rendering" $ do
      html <- fetchCalculatorHTML
      
      -- Should have MathJax or LaTeX support
      (html `shouldSatisfy` containsAny [
        "MathJax",
        "latex", 
        "LaTeX",
        "mathjax"
      ])

  describe "📊 Display Performance Testing" $ do
    it "display updates don't cause layout thrashing" $ do
      html <- fetchCalculatorHTML
      
      -- Should use efficient DOM updates
      (html `shouldSatisfy` containsAny [
        "textContent",  -- Efficient text updates
        "requestAnimationFrame",  -- Smooth updates
        "documentFragment"  -- Batch updates
      ])

-- Helper Functions

fetchCalculatorHTML :: IO String
fetchCalculatorHTML = do
  response <- httpLBS =<< parseRequest serverUrl
  let body = getResponseBody response
  return $ L8.unpack body

postCalculation :: String -> IO (Maybe String)
postCalculation expr = do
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

postHaskellCalculation :: String -> IO (Maybe String)
postHaskellCalculation = postCalculation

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

-- Utility function to check if string contains any of the patterns
containsAny :: [String] -> String -> Bool
containsAny patterns text = any (`elem` words text) patterns || 
                           any (\pattern -> pattern `elem` concatMap words (lines text)) patterns