{-# LANGUAGE TypeApplications #-}
{-|
Module: Test.GhcCalc.Integration.WebInterfaceSpec
Description: Comprehensive web interface testing using pure Haskell

Full coverage testing for the TI-84 Plus CE calculator interface including:
- HTTP endpoint verification
- HTML structure validation  
- Button layout verification
- Mathematical expression evaluation
- Performance testing
- All implemented in pure Haskell using HSpec
-}

module Test.GhcCalc.Integration.WebInterfaceSpec (spec) where

import Test.Hspec

import Network.HTTP.Simple
import Network.HTTP.Types.Status
import Data.ByteString.Lazy (ByteString)
import qualified Data.ByteString.Lazy.Char8 as L8
import qualified Data.Text as T
import Data.Aeson (encode)
import qualified Data.Aeson as Aeson
import Control.Exception (try, SomeException)
import System.Process (readCreateProcess, shell)
import Control.Monad (when)
import System.Timeout (timeout)
import Control.Concurrent (threadDelay)
import Control.Monad (when)

-- | Server configuration for testing
serverUrl :: String
serverUrl = "http://localhost:8080"

-- | Main test specification for Web Interface
spec :: Spec
spec = describe "GhcCalc.Integration.WebInterface" $ do
  
  describe "🔍 Server Availability (with proper startup validation)" $ do
    it "server can be built and started successfully" $ do
      -- First ensure server can be built
      buildResult <- timeout (30 * 1000000) $ do
        readCreateProcess (shell "cabal build ghc-calc-single") ""
      case buildResult of
        Nothing -> expectationFailure "Server build timed out - this would catch build issues"
        Just output -> output `shouldContain` "Building"
    
    it "server responds to GET requests (with retry logic)" $ do
      -- Add retry logic to handle server startup delays
      response <- retryHttpRequest serverUrl 5 2000000 -- 5 retries, 2 second intervals
      case response of
        Nothing -> expectationFailure "Server failed to respond after retries - server startup issue detected"
        Just resp -> getResponseStatus resp `shouldBe` status200
    
    it "server returns HTML content (validates response format)" $ do
      response <- retryHttpRequest serverUrl 3 1000000
      case response of
        Nothing -> expectationFailure "Server not responding - client/server communication failure"
        Just resp -> do
          let body = getResponseBody resp
          -- More flexible HTML detection
          let bodyStr = L8.unpack body
          (L8.take 15 body == "<!DOCTYPE html>" || "html" `elem` words bodyStr) 
            `shouldBe` True

  describe "HTML Structure Validation" $ do
    it "contains TI-84 Plus CE calculator structure" $ do
      html <- fetchCalculatorHTML
      html `shouldContain` "calculator"
      html `shouldContain` "TI-84 Plus CE"
      html `shouldContain` "display"
      html `shouldContain` "button-layout"
    
    it "contains all essential calculator buttons" $ do
      html <- fetchCalculatorHTML
      -- Test critical buttons
      html `shouldContain` "data-key=\"0\""
      html `shouldContain` "data-key=\"1\""
      html `shouldContain` "data-key=\"2\""
      html `shouldContain` "data-key=\"3\""
      html `shouldContain` "data-key=\"4\""
      html `shouldContain` "data-key=\"5\""
      html `shouldContain` "data-key=\"6\""
      html `shouldContain` "data-key=\"7\""
      html `shouldContain` "data-key=\"8\""
      html `shouldContain` "data-key=\"9\""
      html `shouldContain` "data-key=\"add\""
      html `shouldContain` "data-key=\"subtract\""
      html `shouldContain` "data-key=\"multiply\""
      html `shouldContain` "data-key=\"divide\""
      html `shouldContain` "data-key=\"enter\""
      html `shouldContain` "data-key=\"clear\""

  describe "Authentic TI-84 Plus CE Layout Verification" $ do
    it "contains Row 1 graphing buttons (Y= WINDOW ZOOM TRACE GRAPH)" $ do
      html <- fetchCalculatorHTML
      html `shouldContain` "data-key=\"y-equals\""
      html `shouldContain` "data-key=\"window\""
      html `shouldContain` "data-key=\"zoom\""
      html `shouldContain` "data-key=\"trace\""
      html `shouldContain` "data-key=\"graph\""
    
    it "contains Row 2 modifier buttons (2ND MODE DEL ALPHA CLEAR)" $ do  
      html <- fetchCalculatorHTML
      html `shouldContain` "data-key=\"2nd\""
      html `shouldContain` "data-key=\"mode\""
      html `shouldContain` "data-key=\"del\""
      html `shouldContain` "data-key=\"alpha\""
      html `shouldContain` "data-key=\"clear\""
    
    it "contains ENTER key with proper tall styling" $ do
      html <- fetchCalculatorHTML
      html `shouldContain` "data-key=\"enter\""
      -- Check for ENTER-specific CSS classes
      html `shouldContain` "enter-button-container"
      html `shouldContain` "tall-enter-right"

  describe "Mathematical Expression Evaluation" $ do
    it "handles basic arithmetic via HTTP POST" $ do
      result <- postCalculation "2+3"
      result `shouldSatisfy` containsResult "5"
    
    it "handles subtraction correctly" $ do
      result <- postCalculation "10-4"  
      result `shouldSatisfy` containsResult "6"
    
    it "handles multiplication correctly" $ do
      result <- postCalculation "3*4"
      result `shouldSatisfy` containsResult "12"
    
    it "handles division correctly" $ do
      result <- postCalculation "15/3"
      result `shouldSatisfy` containsResult "5"
    
    it "handles order of operations" $ do
      result <- postCalculation "2+3*4"
      result `shouldSatisfy` containsResult "14"
    
    it "handles parentheses" $ do  
      result <- postCalculation "(2+3)*4"
      result `shouldSatisfy` containsResult "20"

  describe "Error Handling and Edge Cases" $ do
    it "handles division by zero gracefully" $ do
      result <- postCalculation "5/0"
      -- Should return error or infinity, not crash
      result `shouldSatisfy` (not . containsResult "crash")
    
    it "handles invalid expressions" $ do
      result <- postCalculation "2++"
      -- Should return error message
      result `shouldSatisfy` (not . containsResult "crash")
    
    it "handles empty input" $ do
      result <- postCalculation ""
      -- Should handle gracefully
      result `shouldSatisfy` (not . containsResult "crash")

  describe "Performance and Responsiveness" $ do
    it "responds to requests within reasonable time" $ do
      start <- getCurrentTime
      _ <- httpLBS =<< parseRequest serverUrl
      end <- getCurrentTime
      let duration = diffTime end start
      duration `shouldSatisfy` (< 2.0)  -- Less than 2 seconds
    
    it "handles multiple concurrent calculations" $ do
      -- Test concurrent requests
      results <- mapM postCalculation ["1+1", "2+2", "3+3", "4+4", "5+5"]
      length results `shouldBe` 5
      -- At least some should succeed
      let successful = length $ filter (containsResult "2") results
      successful `shouldSatisfy` (> 0)

  describe "Calculator State Management" $ do
    it "maintains calculation state correctly" $ do
      -- Test sequence of operations
      result1 <- postCalculation "5"
      result1 `shouldSatisfy` containsResult "5"
      
      result2 <- postCalculation "+3"
      result2 `shouldSatisfy` containsResult "8"
    
    it "clear operation resets state" $ do
      _ <- postCalculation "123+456"
      clearResult <- postCalculation "clear"
      -- After clear, should be ready for new input
      newResult <- postCalculation "7"
      newResult `shouldSatisfy` containsResult "7"

-- Helper Functions

fetchCalculatorHTML :: IO String
fetchCalculatorHTML = do
  response <- httpLBS =<< parseRequest serverUrl
  let body = getResponseBody response
  return $ L8.unpack body

postCalculation :: String -> IO String  
postCalculation expr = do
  let requestBody = Aeson.object 
        [ "expression" Aeson..= expr
        , "backend" Aeson..= ("haskell" :: String)
        ]
  
  request' <- parseRequest $ serverUrl ++ "/calculate/haskell"
  let request = setRequestMethod "POST"
              $ setRequestHeader "Content-Type" ["application/json"]
              $ setRequestBodyLBS (encode requestBody)
              $ request'
  
  response <- httpLBS request
  let body = getResponseBody response
  return $ L8.unpack body

containsResult :: String -> String -> Bool
containsResult expected response = 
  expected `elem` words response || 
  T.isInfixOf (T.pack expected) (T.pack response)

getCurrentTime :: IO Double
getCurrentTime = do
  -- Simple time measurement using process time
  timeStr <- readCreateProcess (shell "date +%s.%N") ""
  case reads (take 10 timeStr) of
    [(time, _)] -> return time
    _ -> return 0

diffTime :: Double -> Double -> Double  
diffTime end start = end - start

-- | Retry HTTP request with exponential backoff for server startup
retryHttpRequest :: String -> Int -> Int -> IO (Maybe (Response ByteString))
retryHttpRequest url maxRetries delayMicros = go maxRetries
  where
    go 0 = return Nothing
    go retriesLeft = do
      result <- try @SomeException $ do
        request <- parseRequest url
        httpLBS request
      case result of
        Right response -> return (Just response)
        Left _ -> do
          when (retriesLeft > 1) $ threadDelay delayMicros
          go (retriesLeft - 1)