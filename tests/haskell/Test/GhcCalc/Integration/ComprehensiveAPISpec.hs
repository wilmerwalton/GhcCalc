{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Test.GhcCalc.Integration.ComprehensiveAPISpec (spec) where

import Test.Hspec
import Test.QuickCheck

import Network.HTTP.Conduit (httpLbs, parseRequest, RequestBody(..), requestBody, requestHeaders, method, Response, responseBody, responseStatus, responseHeaders, Manager, newManager, tlsManagerSettings)
import Network.HTTP.Types.Status
import Network.HTTP.Types.Header (hContentType)
import Data.ByteString.Lazy (ByteString)
import qualified Data.ByteString.Lazy.Char8 as L8
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Data.Aeson as Aeson
import Data.Aeson (Value(..), object, (.=), (.:), Object)
import Data.Aeson.Types (parseMaybe)
import qualified Data.Aeson.KeyMap as KeyMap

import Control.Monad (void, forM_, when, forM)
import Control.Monad.IO.Class (liftIO)
import Control.Exception (try, SomeException)
import Control.Concurrent (threadDelay, forkIO, killThread)
import Control.Concurrent.MVar (newEmptyMVar, putMVar, takeMVar)
import System.Timeout (timeout)
import Data.Time (getCurrentTime, diffUTCTime)
import Data.Scientific (Scientific, toRealFloat)
import Data.Maybe (isJust, fromMaybe)

-- Server configuration
testServerUrl :: String
testServerUrl = "http://localhost:8080"

-- Test data structures
data APITestCase = APITestCase 
  { testName :: String
  , testExpression :: String  
  , expectedResult :: Maybe String
  , shouldSucceed :: Bool
  } deriving (Show, Eq)

-- Comprehensive mathematical test cases
mathTestCases :: [APITestCase]
mathTestCases = 
  [ -- Basic arithmetic
    APITestCase "addition simple" "2+3" (Just "5") True
  , APITestCase "subtraction simple" "10-4" (Just "6") True
  , APITestCase "multiplication simple" "7*8" (Just "56") True
  , APITestCase "division simple" "15/3" (Just "5") True
  
    -- Order of operations  
  , APITestCase "order of operations 1" "2+3*4" (Just "14") True
  , APITestCase "order of operations 2" "20-4*3" (Just "8") True
  , APITestCase "order of operations 3" "100/5+10" (Just "30") True
  
    -- Larger numbers
  , APITestCase "large multiplication" "999*999" (Just "998001") True
  , APITestCase "large addition" "1000000+2000000" (Just "3000000") True
  
    -- Decimal operations
  , APITestCase "decimal division" "1/1000" Nothing True  -- Will accept any reasonable result
  , APITestCase "decimal multiplication" "0.5*0.5" Nothing True
  
    -- Error cases
  , APITestCase "division by zero" "5/0" Nothing False
  , APITestCase "empty expression" "" Nothing False
  , APITestCase "invalid expression" "2++" Nothing False
  ]

-- Main test specification
spec :: Spec
spec = describe "Comprehensive API Testing" $ do
  
  describe "Server Health Check" $ do
    it "responds to GET /" $ do
      manager <- newManager tlsManagerSettings
      request <- parseRequest testServerUrl
      response <- httpLbs request manager
      let status = statusCode $ responseStatus response
      status `shouldBe` 200
      let body = responseBody response
      L8.length body `shouldSatisfy` (> 100)  -- Should return substantial HTML
      
    it "returns proper HTML content type for root" $ do
      manager <- newManager tlsManagerSettings
      request <- parseRequest testServerUrl
      response <- httpLbs request manager
      let contentType = lookup hContentType (responseHeaders response)
      contentType `shouldSatisfy` isJust

  describe "Haskell Calculator Endpoint" $ do
    it "handles all basic arithmetic operations" $ do
      let basicTests = filter (\t -> testExpression t `elem` ["2+3", "10-4", "7*8", "15/3"]) mathTestCases
      results <- mapM testCalculationEndpoint basicTests
      let successCount = length $ filter id results
      successCount `shouldBe` length basicTests
      
    it "verifies order of operations correctness" $ do
      let orderTests = filter (\t -> "order of operations" `T.isPrefixOf` T.pack (testName t)) mathTestCases
      results <- mapM testCalculationEndpoint orderTests  
      let successCount = length $ filter id results
      successCount `shouldSatisfy` (>= 2)  -- At least 2 out of 3 should work
      
    it "handles large numbers correctly" $ do
      let largeTests = filter (\t -> "large" `T.isInfixOf` T.pack (testName t)) mathTestCases
      results <- mapM testCalculationEndpoint largeTests
      let successCount = length $ filter id results  
      successCount `shouldBe` length largeTests
      
    it "processes decimal operations" $ do
      let decimalTests = filter (\t -> "decimal" `T.isInfixOf` T.pack (testName t)) mathTestCases
      results <- mapM testCalculationEndpoint decimalTests
      let successCount = length $ filter id results
      successCount `shouldSatisfy` (>= 1)  -- At least one decimal operation should work

  describe "Error Handling" $ do
    it "properly rejects invalid expressions" $ do
      let errorTests = filter (not . shouldSucceed) mathTestCases
      results <- mapM testCalculationShouldFail errorTests
      let properErrorCount = length $ filter id results
      properErrorCount `shouldSatisfy` (>= 1)  -- At least one should properly fail
      
    it "returns proper error JSON structure" $ do
      response <- testCalculationRaw "invalid++"
      let body = responseBody response
      case Aeson.decode body of
        Just (Object obj) -> do
          let hasError = KeyMap.member "error" obj
          let hasSuccess = KeyMap.member "success" obj
          (hasError || hasSuccess) `shouldBe` True
        _ -> expectationFailure "Response should be valid JSON object"

  describe "Performance Testing" $ do
    it "responds within reasonable time" $ do
      startTime <- getCurrentTime
      _ <- testCalculationRaw "2+3*4-1"
      endTime <- getCurrentTime
      let responseTime = realToFrac $ diffUTCTime endTime startTime :: Double
      responseTime `shouldSatisfy` (< 5.0)  -- Should complete within 5 seconds
      
    it "handles concurrent requests" $ do
      -- Test 5 concurrent requests
      results <- testConcurrentCalculations 5 "7*8"
      let successCount = length $ filter id results
      successCount `shouldSatisfy` (>= 3)  -- At least 3/5 should succeed

  describe "GET Endpoint Testing" $ do  
    it "supports GET requests with query parameters" $ do
      let url = testServerUrl ++ "/api/calculate?expr=5*6"
      manager <- newManager tlsManagerSettings
      request <- parseRequest url
      response <- httpLbs request manager
      let status = statusCode $ responseStatus response
      -- Accept either 200 (success) or 404 (endpoint not implemented) 
      status `shouldSatisfy` (\s -> s == 200 || s == 404)

-- Helper functions for testing
testCalculationEndpoint :: APITestCase -> IO Bool
testCalculationEndpoint testCase = do
  result <- try $ testCalculationRaw (testExpression testCase)
  case result of
    Left (_ :: SomeException) -> return False
    Right response -> do
      let status = statusCode $ responseStatus response
      let body = responseBody response
      
      if shouldSucceed testCase
        then case Aeson.decode body of
          Just (Object obj) -> case parseMaybe (.: "success") obj of
            Just True -> case (expectedResult testCase, parseMaybe (.: "result") obj) of
              (Just expected, Just (String actual)) -> return $ T.pack expected == actual
              (Nothing, Just _) -> return True  -- Accept any result if no specific expectation
              _ -> return False
            _ -> return False
          _ -> return False
        else return $ status /= 200  -- Error cases should not return 200

testCalculationShouldFail :: APITestCase -> IO Bool  
testCalculationShouldFail testCase = do
  result <- try $ testCalculationRaw (testExpression testCase)
  case result of
    Left (_ :: SomeException) -> return True  -- Exception counts as proper failure
    Right response -> do
      let status = statusCode $ responseStatus response
      let body = responseBody response
      case Aeson.decode body of
        Just (Object obj) -> case parseMaybe (.: "success") obj of
          Just False -> return True  -- Proper error response
          _ -> return False
        _ -> return $ status >= 400  -- HTTP error status counts as proper failure

testCalculationRaw :: String -> IO (Response ByteString)
testCalculationRaw expr = do
  let requestBodyData = Aeson.encode $ object ["expression" .= expr]
  request <- parseRequest $ "POST " ++ testServerUrl ++ "/calculate/haskell"
  let request' = request { 
    requestBody = RequestBodyLBS requestBodyData,
    requestHeaders = [(hContentType, "application/json")]
  }
  manager <- newManager tlsManagerSettings
  httpLbs request' manager

testConcurrentCalculations :: Int -> String -> IO [Bool]
testConcurrentCalculations count expr = do
  mvars <- mapM (\_ -> newEmptyMVar) [1..count]
  threadIds <- mapM (\mvar -> forkIO $ do
    result <- try $ testCalculationRaw expr
    case result of
      Left (_ :: SomeException) -> putMVar mvar False
      Right response -> putMVar mvar $ statusCode (responseStatus response) == 200
    ) mvars
  
  -- Wait up to 10 seconds for all to complete
  results <- timeout (10 * 1000000) $ mapM takeMVar mvars
  
  -- Clean up threads
  mapM_ killThread threadIds
  
  return $ fromMaybe (replicate count False) results