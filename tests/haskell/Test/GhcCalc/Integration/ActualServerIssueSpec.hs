{-|
Module: Test.GhcCalc.Integration.ActualServerIssueSpec  
Description: 🐛 Tests that catch the EXACT server issue you experienced

These tests demonstrate the specific client/server interaction problems
that weren't caught by existing tests, proving the need for better coverage.
-}

module Test.GhcCalc.Integration.ActualServerIssueSpec (spec) where

import Test.Hspec
import Network.HTTP.Simple
import Network.HTTP.Types.Status
import qualified Data.ByteString.Lazy.Char8 as L8
import Control.Exception (try, SomeException)
import System.Process
import System.Timeout (timeout)
import Control.Concurrent (threadDelay)
import System.IO.Silently (capture)

spec :: Spec  
spec = describe "🐛 Actual Server Issue Detection" $ do

  describe "Server Response Content Validation (catches the real issue)" $ do
    it "server returns actual HTML, not just status 200" $ do
      -- This test would catch the exact issue you experienced
      response <- try $ do
        req <- parseRequest "http://localhost:8080"
        httpLBS req
        
      case response of
        Left (_ :: SomeException) -> 
          expectationFailure "❌ CAUGHT: Server not responding (connection refused)"
        Right resp -> do
          let status = getResponseStatus resp
          let body = getResponseBody resp
          let bodyStr = L8.unpack body
          
          -- Check status
          status `shouldBe` status200
          
          -- Check actual content type
          let contentType = lookup "Content-Type" (getResponseHeaders resp)
          case contentType of
            Nothing -> expectationFailure "❌ CAUGHT: No Content-Type header"
            Just ct -> L8.isPrefixOf "text/html" ct `shouldBe` True
          
          -- Check actual HTML content
          if null bodyStr
            then expectationFailure "❌ CAUGHT: Empty response body (server returns nothing)"
            else if not ("html" `elem` words bodyStr || "<!DOCTYPE" `elem` words bodyStr)
              then expectationFailure $ "❌ CAUGHT: Server returns non-HTML content: " ++ take 200 bodyStr
              else return ()

    it "server serves calculator interface elements" $ do
      response <- try $ httpLBS =<< parseRequest "http://localhost:8080"
      case response of
        Left (_ :: SomeException) -> 
          expectationFailure "❌ CAUGHT: Server connection failed"
        Right resp -> do
          let body = L8.unpack $ getResponseBody resp
          
          -- These should be present in a working calculator interface
          let requiredElements = 
                [ "calculator"
                , "button"  
                , "display"
                , "TI-84"
                ]
          
          let missingElements = filter (\elem -> not $ elem `isSubsequenceOf` body) requiredElements
          
          if not (null missingElements)
            then expectationFailure $ "❌ CAUGHT: Missing calculator elements: " ++ show missingElements
            else return ()

  describe "Server Process Behavior Analysis" $ do
    it "server process stays alive and doesn't exit immediately" $ do
      -- Start server and monitor its behavior
      (output, _) <- capture $ do
        process <- spawnProcess "cabal" ["run", "ghc-calc-single"]
        threadDelay (3 * 1000000) -- Wait 3 seconds
        terminateProcess process
        waitForProcess process
        
      -- Check if server exhibited immediate termination patterns
      let outputLines = lines output
      let hasTerminationIssue = any (\line -> 
            "terminated" `isSubsequenceOf` line ||
            "exited" `isSubsequenceOf` line ||
            "Exception" `isSubsequenceOf` line
            ) outputLines
            
      when hasTerminationIssue $
        expectationFailure $ "❌ CAUGHT: Server process termination issue detected in output: " ++ show outputLines

    it "server actually binds to port and accepts connections" $ do  
      -- This would catch the specific issue where server appears to start
      -- but doesn't actually bind to the port properly
      
      connectionResult <- timeout (10 * 1000000) $ do
        -- Try multiple connection attempts
        results <- mapM (\_ -> do
          threadDelay 1000000
          try $ httpLBS =<< parseRequest "http://localhost:8080"
        ) [1..5]
        
        return $ length $ filter isRight results
        
      case connectionResult of
        Nothing -> expectationFailure "❌ CAUGHT: Server connection timeout"
        Just successful -> 
          if successful == 0
            then expectationFailure "❌ CAUGHT: Server not accepting connections"
            else successful `shouldSatisfy` (> 0)

-- Helper function
isSubsequenceOf :: Eq a => [a] -> [a] -> Bool
isSubsequenceOf [] _ = True
isSubsequenceOf _ [] = False  
isSubsequenceOf (x:xs) (y:ys)
  | x == y    = isSubsequenceOf xs ys
  | otherwise = isSubsequenceOf (x:xs) ys

isRight :: Either a b -> Bool
isRight (Right _) = True
isRight (Left _) = False