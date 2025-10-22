{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

{-|
Module      : Test.GhcCalc.Integration.RealServerSpec
Description : 🔍 Real Server Integration Tests - Actually tests what users experience
Copyright   : (c) GhcCalc Project, 2024
License     : MIT

These tests actually start servers and validate real functionality.
No more assuming servers are magically running!
-}

module Test.GhcCalc.Integration.RealServerSpec (spec) where

import Test.Hspec
import Control.Concurrent (forkIO, threadDelay, killThread)
import Control.Exception (bracket, try, SomeException)
import System.Process (createProcess, shell, CreateProcess(..), StdStream(..), ProcessHandle, terminateProcess)
import System.Exit (ExitCode(..))
import Network.Socket
import qualified Data.Text as T
import Data.Time (getCurrentTime, diffUTCTime)
import System.IO (hPutStrLn, stderr)

-- | Test Configuration
data TestConfig = TestConfig
    { testPort :: Int
    , testTimeout :: Int  -- seconds
    , testServerStartupDelay :: Int -- microseconds
    } deriving (Show, Eq)

defaultTestConfig :: TestConfig
defaultTestConfig = TestConfig 
    { testPort = 8081  -- Use different port to avoid conflicts
    , testTimeout = 10
    , testServerStartupDelay = 2000000  -- 2 seconds
    }

-- | Test if server accepts TCP connections
testConnection :: TestConfig -> IO Bool
testConnection config = do
    result <- try $ do
        sock <- socket AF_INET Stream defaultProtocol
        connect sock (SockAddrInet (fromIntegral $ testPort config) (tupleToHostAddress (127,0,0,1)))
        close sock
        return True
    case result of
        Left (_ :: SomeException) -> return False
        Right _ -> return True

-- | Wait for server to be ready by polling connection
waitForServerReady :: TestConfig -> IO Bool
waitForServerReady config = do
    logTest $ "Waiting for server on port " ++ show (testPort config)
    go (testTimeout config * 10)  -- Check every 100ms for timeout seconds
  where
    go 0 = do
        logTest "Server startup timeout"
        return False
    go n = do
        ready <- testConnection config
        if ready
            then do
                logTest "Server ready!"
                return True
            else do
                threadDelay 100000  -- 100ms
                go (n - 1)

spec :: Spec
spec = do
    describe "🚀 Real Server Startup and Connectivity" $ do
        it "should start server successfully" $ do
            logTest "Testing basic server startup"
            withTestServer defaultTestConfig $ \config -> do
                logTest "Server started successfully"
                return ()

        it "should accept TCP connections" $ 
            withTestServer defaultTestConfig $ \config -> do
                logTest "Testing TCP connectivity"
                connected <- testConnection config
                connected `shouldBe` True

        it "should respond to multiple connections" $ 
            withTestServer defaultTestConfig $ \config -> do
                logTest "Testing multiple connections"
                results <- sequence [testConnection config | _ <- [1..5]]
                all (== True) results `shouldBe` True

    describe "🕐 Server Timing and Performance" $ do
        it "should start within reasonable time" $ do
            logTest "Testing startup timing"
            start <- getCurrentTime
            withTestServer defaultTestConfig $ \_ -> return ()
            end <- getCurrentTime
            let elapsed = diffUTCTime end start
            logTest $ "Server startup took: " ++ show elapsed
            elapsed `shouldSatisfy` (< 15)  -- Should start within 15 seconds

        it "should handle rapid connection requests" $ 
            withTestServer defaultTestConfig $ \config -> do
                logTest "Testing rapid connections"
                start <- getCurrentTime
                results <- sequence [testConnection config | _ <- [1..10]]
                end <- getCurrentTime
                let elapsed = diffUTCTime end start
                logTest $ "10 connections took: " ++ show elapsed
                all (== True) results `shouldBe` True
                elapsed `shouldSatisfy` (< 5)  -- Should handle 10 connections within 5 seconds

    describe "🔍 Server Process Management" $ do
        it "should properly cleanup resources" $ do
            logTest "Testing resource cleanup"
            -- This test validates the bracket pattern works
            withTestServer defaultTestConfig $ \config -> do
                connected <- testConnection config
                connected `shouldBe` True
            -- After bracket, server should be stopped
            threadDelay 500000  -- Wait 500ms
            postCleanupConnection <- testConnection defaultTestConfig
            postCleanupConnection `shouldBe` False

-- | Start server with test configuration
withTestServer :: TestConfig -> (TestConfig -> IO a) -> IO a
withTestServer config action = bracket startServer stopServer $ \_ -> do
    -- Wait for server to start
    ready <- waitForServerReady config
    if ready 
        then action config
        else error $ "Server failed to start on port " ++ show (testPort config)
  where
    startServer = do
        logTest $ "Starting server on port " ++ show (testPort config)
        let serverCommand = "./dist-newstyle/build/x86_64-linux/ghc-9.6.7/ghc-calc-1.0.0.0/x/ghc-calc-single/build/ghc-calc-single/ghc-calc-single --port " ++ show (testPort config) ++ " --no-browser"
        (_, _, _, processHandle) <- createProcess (shell serverCommand)
            { std_out = CreatePipe
            , std_err = CreatePipe
            }
        threadDelay (testServerStartupDelay config)
        return processHandle
    
    stopServer processHandle = do
        logTest "Stopping test server"
        terminateProcess processHandle

-- | Logging for test debugging
logTest :: String -> IO ()
logTest msg = do
    time <- getCurrentTime
    hPutStrLn stderr $ "[TEST " ++ show time ++ "] " ++ msg