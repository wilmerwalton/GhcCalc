-- | GhcCalc PureScript Type System
-- | Comprehensive type definitions with compile-time guarantees
-- | Enhanced version of the TypeScript types with functional programming principles
module GhcCalc.Types where

import Prelude

-- Note: Generic imports not needed for basic types
import Data.Maybe (Maybe(..), maybe)
import Data.Either (Either(..))
import Data.DateTime (DateTime)
import Data.Time.Duration (Milliseconds(..))

-- ============================================================================
-- CORE ALGEBRAIC DATA TYPES (Enhanced from TypeScript)
-- ============================================================================

-- | Calculation modes with compile-time verification
data CalculationMode = JavaScript | Python | Haskell

derive instance eqCalculationMode :: Eq CalculationMode
derive instance ordCalculationMode :: Ord CalculationMode

instance showCalculationMode :: Show CalculationMode where
  show JavaScript = "JavaScript"
  show Python = "Python"  
  show Haskell = "Haskell"

-- | Log levels with hierarchical ordering
data LogLevel = TRACE | DEBUG | INFO | WARN | ERROR

derive instance eqLogLevel :: Eq LogLevel
derive instance ordLogLevel :: Ord LogLevel

instance showLogLevel :: Show LogLevel where
  show TRACE = "TRACE"
  show DEBUG = "DEBUG"
  show INFO = "INFO"
  show WARN = "WARN"
  show ERROR = "ERROR"

-- ============================================================================
-- MATHEMATICAL TYPES WITH SAFETY GUARANTEES
-- ============================================================================

-- | Non-empty string type for expressions
newtype Expression = Expression String

derive instance eqExpression :: Eq Expression
derive instance ordExpression :: Ord Expression
derive newtype instance showExpression :: Show Expression

-- | Validated mathematical expression
newtype ValidatedExpression = ValidatedExpression Expression

derive instance eqValidatedExpression :: Eq ValidatedExpression
derive newtype instance showValidatedExpression :: Show ValidatedExpression

-- | Mathematical result with error handling
type CalculationResult = Either String Number

-- | Time measurement with precision
newtype CalculationDuration = CalculationDuration Milliseconds

derive instance eqCalculationDuration :: Eq CalculationDuration
derive instance ordCalculationDuration :: Ord CalculationDuration
derive newtype instance showCalculationDuration :: Show CalculationDuration

-- ============================================================================
-- APPLICATION STATE TYPES
-- ============================================================================

-- | Immutable calculator state
type CalculatorState =
  { display :: String
  , result :: Maybe Number
  , latex :: Maybe String
  , mode :: CalculationMode
  , lastAnswer :: Number
  , storedValue :: Number
  , history :: Array CalculationHistory
  , errorMessage :: Maybe String
  }

-- | Calculation history with metadata
type CalculationHistory =
  { expression :: Expression
  , result :: CalculationResult
  , timestamp :: DateTime
  , duration :: CalculationDuration
  , mode :: CalculationMode
  }

-- | Log entry with structured data
type LogEntry =
  { timestamp :: DateTime
  , level :: LogLevel
  , message :: String
  , context :: Maybe String
  , stack :: Maybe String
  }

-- ============================================================================
-- TESTING AND VERIFICATION TYPES
-- ============================================================================

-- | Test case specification
type TestCase =
  { expression :: Expression
  , expected :: Number
  , tolerance :: Number
  , mode :: Maybe CalculationMode
  , description :: String
  }

-- | Test execution result
type TestResult =
  { testCase :: TestCase
  , actualResult :: CalculationResult
  , passed :: Boolean
  , timestamp :: DateTime
  , duration :: CalculationDuration
  , errorMessage :: Maybe String
  }

-- | Test suite aggregation
type TestSuite =
  { name :: String
  , tests :: Array TestCase
  , timeout :: Maybe CalculationDuration
  }

-- | Test summary statistics
type TestSummary =
  { suiteName :: String
  , total :: Int
  , passed :: Int
  , failed :: Int
  , skipped :: Int
  , passRate :: Number
  , totalDuration :: CalculationDuration
  , results :: Array TestResult
  , timestamp :: DateTime
  }

-- ============================================================================
-- PERFORMANCE MEASUREMENT TYPES
-- ============================================================================

-- | Benchmark configuration
type BenchmarkConfig =
  { expression :: Expression
  , mode :: CalculationMode
  , iterations :: Int
  , warmupIterations :: Int
  }

-- | Performance measurement result
type BenchmarkResult =
  { config :: BenchmarkConfig
  , avgDuration :: CalculationDuration
  , minDuration :: CalculationDuration
  , maxDuration :: CalculationDuration
  , totalDuration :: CalculationDuration
  , result :: CalculationResult
  , consistent :: Boolean
  , timestamp :: DateTime
  , iterations :: Array CalculationDuration
  }

-- ============================================================================
-- USER INTERACTION TYPES
-- ============================================================================

-- | Button actions as algebraic data type
data ButtonAction
  = InsertNumber String
  | InsertOperator String
  | InsertFunction String
  | InsertSymbol String
  | InsertVariable String
  | InsertAnswer
  | Calculate
  | Clear
  | ClearEntry
  | Backspace
  | StoreValue
  | RecallValue
  | SetMode CalculationMode

derive instance eqButtonAction :: Eq ButtonAction

instance showButtonAction :: Show ButtonAction where
  show (InsertNumber n) = "InsertNumber " <> show n
  show (InsertOperator op) = "InsertOperator " <> show op
  show (InsertFunction f) = "InsertFunction " <> show f
  show (InsertSymbol s) = "InsertSymbol " <> show s
  show (InsertVariable v) = "InsertVariable " <> show v
  show InsertAnswer = "InsertAnswer"
  show Calculate = "Calculate"  
  show Clear = "Clear"
  show ClearEntry = "ClearEntry"
  show Backspace = "Backspace"
  show StoreValue = "StoreValue"
  show RecallValue = "RecallValue"
  show (SetMode m) = "SetMode " <> show m

-- | Simulation step for automated testing
data SimulationAction
  = ButtonPress ButtonAction
  | Wait CalculationDuration
  | Verify String

derive instance eqSimulationAction :: Eq SimulationAction

instance showSimulationAction :: Show SimulationAction where
  show (ButtonPress action) = "ButtonPress " <> show action
  show (Wait duration) = "Wait " <> show duration
  show (Verify expected) = "Verify " <> show expected

-- | Simulation execution step
type SimulationStep =
  { action :: SimulationAction
  , stateBefore :: CalculatorState
  , stateAfter :: CalculatorState
  , duration :: CalculationDuration
  , timestamp :: DateTime
  }

-- | Complete simulation result
type SimulationResult =
  { scenario :: String
  , actions :: Array SimulationAction
  , steps :: Array SimulationStep
  , initialState :: CalculatorState
  , finalState :: CalculatorState
  , totalDuration :: CalculationDuration
  , success :: Boolean
  , errorMessage :: Maybe String
  , timestamp :: DateTime
  }

-- ============================================================================
-- API COMMUNICATION TYPES
-- ============================================================================

-- | HTTP API request structure
type CalculationRequest =
  { expression :: Expression
  , mode :: CalculationMode
  , sessionId :: Maybe String
  }

-- | HTTP API response structure  
type CalculationResponse =
  { success :: Boolean
  , result :: Maybe Number
  , latex :: Maybe String
  , error :: Maybe String
  , sessionId :: String
  , duration :: CalculationDuration
  }

-- | Server configuration
type ServerConfig =
  { host :: String
  , port :: Int
  , timeout :: CalculationDuration
  , retryAttempts :: Int
  }

-- ============================================================================
-- ERROR HANDLING TYPES
-- ============================================================================

-- | Comprehensive error types
data CalculatorError
  = ParseError String
  | EvaluationError String
  | NetworkError String
  | TimeoutError CalculationDuration
  | ValidationError String
  | UnknownError String

derive instance eqCalculatorError :: Eq CalculatorError

instance showCalculatorError :: Show CalculatorError where
  show (ParseError msg) = "ParseError: " <> msg
  show (EvaluationError msg) = "EvaluationError: " <> msg
  show (NetworkError msg) = "NetworkError: " <> msg
  show (TimeoutError duration) = "TimeoutError: " <> show duration
  show (ValidationError msg) = "ValidationError: " <> msg
  show (UnknownError msg) = "UnknownError: " <> msg

-- ============================================================================
-- FUNCTIONAL PROGRAMMING UTILITIES
-- ============================================================================

-- | State transition function type
type StateTransition = CalculatorState -> CalculatorState

-- | Action handler function type
type ActionHandler = ButtonAction -> StateTransition

-- | Validation function type
type Validator a = a -> Either CalculatorError a

-- | Pure mathematical evaluation function
type MathEvaluator = ValidatedExpression -> CalculationResult

-- ============================================================================
-- INITIAL STATES AND DEFAULTS
-- ============================================================================

-- | Initial calculator state
initialState :: CalculatorState
initialState =
  { display: "0"
  , result: Nothing
  , latex: Nothing
  , mode: JavaScript
  , lastAnswer: 0.0
  , storedValue: 0.0
  , history: []
  , errorMessage: Nothing
  }

-- | Default server configuration
defaultServerConfig :: ServerConfig
defaultServerConfig =
  { host: "localhost"
  , port: 8080
  , timeout: CalculationDuration (Milliseconds 5000.0)
  , retryAttempts: 3
  }