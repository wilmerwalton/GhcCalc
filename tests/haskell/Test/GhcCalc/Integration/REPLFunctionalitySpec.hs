{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE LambdaCase #-}
{-# LANGUAGE ScopedTypeVariables #-}

{-|
Module      : Test.GhcCalc.Integration.REPLFunctionalitySpec
Description : Comprehensive REPL functionality tests
Copyright   : (c) 2024 GhcCalc Project  
License     : MIT

This module tests the complete REPL functionality including:
- Basic arithmetic operations
- Symbolic algebra (expand, factor, simplify)  
- Calculus operations (differentiation, integration, limits)
- Equation solving (linear, quadratic, systems)
- Trigonometric functions and identities
- Matrix operations
- All with proper LaTeX rendering verification

These tests ensure the complete mathematical capabilities work correctly
across all backends (JavaScript, Python/SymPy, Haskell).
-}

module Test.GhcCalc.Integration.REPLFunctionalitySpec (spec) where

import Prelude hiding (error)
import Test.Hspec
import Test.Hspec.QuickCheck
import Network.HTTP.Req
import Data.Aeson
import Data.Aeson.Types
import qualified Data.Text as T
import qualified Data.ByteString.Lazy.Char8 as L8
import Control.Concurrent (threadDelay, forkIO, killThread)
import Control.Concurrent.MVar
import Control.Exception (bracket, try, SomeException)
import Network.Socket (withSocketsDo)
import System.Process (readCreateProcess, shell)
import System.Timeout (timeout)
import Data.Time (UTCTime, getCurrentTime, diffUTCTime)

import GhcCalc.Server.EmbeddedWeb (launchSingleProcessCalculator, defaultEmbeddedConfig, EmbeddedServerConfig(..))

-- ============================================================================
-- Test Data Types
-- ============================================================================

data REPLTestCase = REPLTestCase
  { testName :: String
  , inputCode :: T.Text
  , expectedResult :: Maybe T.Text  -- Nothing means just check success
  , expectedLatex :: Maybe T.Text   -- Nothing means just check LaTeX exists
  , testCategory :: TestCategory
  } deriving (Show, Eq)

data TestCategory 
  = BasicArithmetic
  | SymbolicAlgebra  
  | CalculusOperations
  | EquationSolving
  | TrigonometricFunctions
  | MatrixOperations
  deriving (Show, Eq)

data SymPyResponse = SymPyResponse
  { success :: Bool
  , result :: Maybe T.Text
  , latex :: Maybe T.Text
  , output :: Maybe T.Text
  , error :: Maybe T.Text
  } deriving (Show, Eq)

instance FromJSON SymPyResponse where
  parseJSON = withObject "SymPyResponse" $ \o -> SymPyResponse
    <$> o .: "success"
    <*> o .:? "result"
    <*> o .:? "latex"
    <*> o .:? "output"  
    <*> o .:? "error"

-- ============================================================================
-- Test Server Management  
-- ============================================================================

-- | Start test server on a specific port
startTestServer :: Int -> IO (IO ())
startTestServer port = do
  config <- defaultEmbeddedConfig
  let testConfig = config 
        { serverPort = port
        , autoLaunchBrowser = False
        , enableDebug = True
        }
  
  -- Start server in background thread
  serverMVar <- newEmptyMVar
  serverThreadId <- forkIO $ do
    launchSingleProcessCalculator testConfig
    putMVar serverMVar ()
  
  -- Wait a moment for server to start
  threadDelay 2000000  -- 2 seconds
  
  -- Return cleanup action
  return $ do
    killThread serverThreadId
    threadDelay 500000  -- 0.5 seconds cleanup delay

-- | Test SymPy API call
testSymPyAPI :: Int -> T.Text -> IO (Either String SymPyResponse)
testSymPyAPI portNum code = do
  result <- try $ runReq defaultHttpConfig $ do
    let url = http "localhost" /: "api" /: "sympy" /: "eval"
    let requestObject = object ["code" .= code]
    req POST url (ReqBodyJson requestObject) jsonResponse (port portNum)
  case result of
    Left (e :: SomeException) -> return $ Left $ "Network error: " ++ show e
    Right response -> return $ Right $ responseBody response

-- ============================================================================
-- Test Data Definitions
-- ============================================================================

basicArithmeticTests :: [REPLTestCase]
basicArithmeticTests =
  [ REPLTestCase "Addition" "2+3" (Just "5") Nothing BasicArithmetic
  , REPLTestCase "Multiplication" "7*8" (Just "56") Nothing BasicArithmetic
  , REPLTestCase "Complex arithmetic" "(15+25)/(4*2)" (Just "5.0") Nothing BasicArithmetic
  , REPLTestCase "Power operation" "2**10" (Just "1024") Nothing BasicArithmetic
  , REPLTestCase "Square root" "sqrt(16)" (Just "4") Nothing BasicArithmetic
  ]

symbolicAlgebraTests :: [REPLTestCase]  
symbolicAlgebraTests =
  [ REPLTestCase "Expansion" "expand((x+2)*(x+3))" (Just "x**2 + 5*x + 6") (Just "x^{2} + 5 x + 6") SymbolicAlgebra
  , REPLTestCase "Factorization" "factor(x**2 + 5*x + 6)" (Just "(x + 2)*(x + 3)") Nothing SymbolicAlgebra
  , REPLTestCase "Simplification" "simplify((x**2 + 2*x + 1)/(x + 1))" (Just "x + 1") Nothing SymbolicAlgebra
  , REPLTestCase "Algebraic expansion" "expand((a+b)**3)" Nothing Nothing SymbolicAlgebra
  ]

calculusTests :: [REPLTestCase]
calculusTests =
  [ REPLTestCase "Differentiation" "diff(x**3 + 2*x**2 + x, x)" (Just "3*x**2 + 4*x + 1") Nothing CalculusOperations
  , REPLTestCase "Integration" "integrate(3*x**2 + 4*x + 1, x)" (Just "x**3 + 2*x**2 + x") Nothing CalculusOperations  
  , REPLTestCase "Definite integration" "integrate(x**2, (x, 0, 2))" (Just "8/3") Nothing CalculusOperations
  , REPLTestCase "Limit calculation" "limit(sin(x)/x, x, 0)" (Just "1") Nothing CalculusOperations
  , REPLTestCase "Second derivative" "diff(x**4, x, 2)" (Just "12*x**2") Nothing CalculusOperations
  ]

equationSolvingTests :: [REPLTestCase]
equationSolvingTests =
  [ REPLTestCase "Quadratic equation" "solve(x**2 - 4, x)" (Just "[-2, 2]") Nothing EquationSolving
  , REPLTestCase "Linear equation" "solve(2*x + 3 - 7, x)" (Just "[2]") Nothing EquationSolving
  , REPLTestCase "System of equations" "solve([x + y - 5, x - y - 1], [x, y])" (Just "{x: 3, y: 2}") Nothing EquationSolving
  , REPLTestCase "Cubic equation" "solve(x**3 - 8, x)" Nothing Nothing EquationSolving
  ]

trigonometricTests :: [REPLTestCase]
trigonometricTests =
  [ REPLTestCase "Sine of pi/6" "sin(pi/6)" (Just "1/2") (Just "\\frac{1}{2}") TrigonometricFunctions
  , REPLTestCase "Cosine of pi/3" "cos(pi/3)" (Just "1/2") Nothing TrigonometricFunctions
  , REPLTestCase "Pythagorean identity" "simplify(sin(x)**2 + cos(x)**2)" (Just "1") Nothing TrigonometricFunctions
  , REPLTestCase "Tangent identity" "simplify(tan(x)*cos(x))" (Just "sin(x)") Nothing TrigonometricFunctions
  ]

matrixTests :: [REPLTestCase]
matrixTests =
  [ REPLTestCase "Matrix determinant" "Matrix([[1, 2], [3, 4]]).det()" (Just "-2") Nothing MatrixOperations
  , REPLTestCase "Matrix multiplication" "Matrix([[1, 2], [3, 4]]) * Matrix([[5, 6], [7, 8]])" Nothing Nothing MatrixOperations
  , REPLTestCase "Identity matrix" "eye(3)" Nothing Nothing MatrixOperations
  ]

allTests :: [REPLTestCase]
allTests = concat 
  [ basicArithmeticTests
  , symbolicAlgebraTests
  , calculusTests  
  , equationSolvingTests
  , trigonometricTests
  , matrixTests
  ]

-- ============================================================================
-- Test Execution Functions
-- ============================================================================

-- | Run a single REPL test case
runREPLTest :: Int -> REPLTestCase -> IO (Either String String)
runREPLTest port testCase = do
  result <- testSymPyAPI port (inputCode testCase)
  case result of
    Left err -> return $ Left err
    Right response -> 
      if success response
        then validateTestResponse testCase response
        else return $ Left $ "SymPy execution failed: " ++ show (error response)

-- | Validate test response against expected values
validateTestResponse :: REPLTestCase -> SymPyResponse -> IO (Either String String)
validateTestResponse testCase response = do
  let actualResult = result response
  
  -- Check result if expected
  case expectedResult testCase of
    Just expected -> 
      case actualResult of
        Just actual -> 
          if T.strip expected == T.strip actual
            then checkLatex
            else return $ Left $ "Result mismatch. Expected: " ++ T.unpack expected ++ ", Got: " ++ T.unpack actual
        Nothing -> return $ Left "Expected result but got Nothing"
    Nothing -> checkLatex
  
  where
    actualLatex = latex response
    checkLatex = case expectedLatex testCase of
      Just expectedLtx -> 
        case actualLatex of
          Just actualLtx -> 
            if T.strip expectedLtx == T.strip actualLtx
              then return $ Right "Test passed"
              else return $ Left $ "LaTeX mismatch. Expected: " ++ T.unpack expectedLtx ++ ", Got: " ++ T.unpack actualLtx
          Nothing -> return $ Left "Expected LaTeX but got Nothing"
      Nothing -> 
        case actualLatex of
          Just _ -> return $ Right "Test passed"
          Nothing -> return $ Left "No LaTeX output generated"

-- ============================================================================
-- Hspec Test Specifications
-- ============================================================================

spec :: Spec
spec = describe "REPL Functionality Tests" $ do
  
  describe "Server Integration Tests" $ do
    it "should start test server successfully" $ do
      bracket (startTestServer 18080) id $ \cleanup -> do
        -- Test basic server connectivity
        result <- timeout 5000000 $ testSymPyAPI 18080 "1+1"  -- 5 second timeout
        cleanup
        result `shouldSatisfy` \case
          Just (Right resp) -> success resp
          _ -> False

  describe "Basic Arithmetic Operations" $ 
    mapM_ (createTestSpec 18081) basicArithmeticTests
  
  describe "Symbolic Algebra Operations" $ 
    mapM_ (createTestSpec 18082) symbolicAlgebraTests
    
  describe "Calculus Operations" $
    mapM_ (createTestSpec 18083) calculusTests
    
  describe "Equation Solving" $  
    mapM_ (createTestSpec 18084) equationSolvingTests
    
  describe "Trigonometric Functions" $
    mapM_ (createTestSpec 18085) trigonometricTests
    
  describe "Matrix Operations" $
    mapM_ (createTestSpec 18086) matrixTests

  describe "Comprehensive REPL Test Suite" $ do
    it "should run all test categories successfully" $ do
      bracket (startTestServer 18087) id $ \cleanup -> do
        results <- mapM (runREPLTest 18087) (take 15 allTests)  -- Test first 15 for performance
        cleanup
        let failures = [r | Left r <- results]
        length failures `shouldBe` 0

-- | Create individual test specification  
createTestSpec :: Int -> REPLTestCase -> Spec
createTestSpec port testCase = 
  it ("should handle " ++ testName testCase) $ do
    bracket (startTestServer port) id $ \cleanup -> do
      result <- timeout 10000000 $ runREPLTest port testCase  -- 10 second timeout
      cleanup
      case result of
        Just (Right _) -> return ()
        Just (Left err) -> expectationFailure err
        Nothing -> expectationFailure "Test timed out"

-- ============================================================================
-- Performance and Load Testing
-- ============================================================================

-- | Performance test for rapid API calls
performanceSpec :: Spec  
performanceSpec = describe "REPL Performance Tests" $ do
  it "should handle rapid sequential calculations" $ do
    bracket (startTestServer 18088) id $ \cleanup -> do
      let rapidTests = take 10 basicArithmeticTests
      start <- getCurrentTimeForTest  
      results <- mapM (runREPLTest 18088) rapidTests
      end <- getCurrentTimeForTest
      cleanup
      
      let duration = diffUTCTime end start
      let failures = [r | Left r <- results]
      
      length failures `shouldBe` 0
      duration `shouldSatisfy` (< 30)  -- Should complete in under 30 seconds

-- Helper function for timing
getCurrentTimeForTest :: IO UTCTime
getCurrentTimeForTest = getCurrentTime

-- ============================================================================
-- Export for Test Suite Integration
-- ============================================================================

-- | All REPL functionality tests combined
replFunctionalitySpecs :: Spec
replFunctionalitySpecs = do
  spec
  performanceSpec