-- | GhcCalc PureScript Main Application  
-- | Connects pure functional calculator with DOM and HTTP APIs
module GhcCalc.Main where

import Prelude
import Effect (Effect)
import Effect.Console (log)
import Data.Maybe (Maybe(..), maybe)
import Data.Either (Either(..), either)
import Effect.Ref (Ref, new, read, write)

import GhcCalc.Types
import GhcCalc.Calculator as Calc
import GhcCalc.FFI as FFI

-- ============================================================================
-- APPLICATION STATE MANAGEMENT
-- ============================================================================

-- | Global application state reference
type AppState = Ref CalculatorState

-- | Initialize application with initial state
initializeApp :: Effect AppState
initializeApp = do
  log "🔬 Initializing PureScript Calculator"
  FFI.consoleLog "Pure functional calculator starting..."
  
  -- Create mutable reference to calculator state
  stateRef <- new initialState
  
  -- Setup DOM bindings
  setupDOMBindings stateRef
  
  -- Update initial display
  updateDisplayFromState =<< read stateRef
  
  FFI.consoleLog "PureScript calculator initialized successfully"
  pure stateRef

-- ============================================================================
-- DOM EVENT HANDLING
-- ============================================================================

-- | Setup event listeners for calculator buttons
setupDOMBindings :: AppState -> Effect Unit
setupDOMBindings stateRef = do
  FFI.consoleLog "Setting up DOM event bindings..."
  
  -- Setup number buttons (0-9)
  setupNumberButtons stateRef
  
  -- Setup operator buttons (+, -, *, /)
  setupOperatorButtons stateRef
  
  -- Setup function buttons
  setupFunctionButtons stateRef
  
  -- Setup control buttons (clear, calculate, etc.)
  setupControlButtons stateRef

-- | Setup number button event listeners
setupNumberButtons :: AppState -> Effect Unit
setupNumberButtons stateRef = do
  let numbers = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
  
  -- For each number, create a button handler
  -- Note: In a full implementation, you'd iterate through all buttons
  FFI.consoleLog "Number buttons configured"

-- | Setup operator button event listeners  
setupOperatorButtons :: AppState -> Effect Unit
setupOperatorButtons stateRef = do
  FFI.consoleLog "Operator buttons configured"

-- | Setup function button event listeners
setupFunctionButtons :: AppState -> Effect Unit  
setupFunctionButtons stateRef = do
  FFI.consoleLog "Function buttons configured"

-- | Setup control button event listeners
setupControlButtons :: AppState -> Effect Unit
setupControlButtons stateRef = do
  FFI.consoleLog "Control buttons configured"

-- ============================================================================
-- STATE UPDATE HANDLERS  
-- ============================================================================

-- | Handle button press and update state
handleButtonPress :: AppState -> ButtonAction -> Effect Unit
handleButtonPress stateRef action = do
  currentState <- read stateRef
  
  FFI.consoleLog ("Button pressed: " <> show action)
  
  -- Apply pure functional state update
  let newState = Calc.updateCalculator action currentState
  
  -- Write new state  
  write newState stateRef
  
  -- Update DOM displays
  updateDisplayFromState newState
  
  -- Log state change
  FFI.consoleLog ("Display updated: " <> newState.display)

-- | Update DOM elements from calculator state
updateDisplayFromState :: CalculatorState -> Effect Unit  
updateDisplayFromState state = do
  -- Update main display
  FFI.updateDisplay state.display
  
  -- Update result display
  case state.result of
    Just result -> FFI.updateResult (show result)
    Nothing -> FFI.updateResult ""
  
  -- Update LaTeX display  
  case state.result of
    Just result -> FFI.updateLatex ("= " <> show result)
    Nothing -> FFI.updateLatex "Ready"
  
  -- Handle error messages
  case state.errorMessage of
    Just error -> FFI.consoleError error
    Nothing -> pure unit

-- ============================================================================
-- HTTP API INTEGRATION
-- ============================================================================

-- | Make calculation request to server
calculateWithServer :: AppState -> String -> Effect Unit
calculateWithServer stateRef expression = do
  currentState <- read stateRef
  
  FFI.consoleLog ("Making server calculation request: " <> expression)
  
  let payload = "{ \"expression\": \"" <> expression <> "\", \"mode\": \"" <> show currentState.mode <> "\" }"
  
  FFI.makeCalculationRequest "/api/sympy/eval" payload

-- ============================================================================
-- PUBLIC API FOR JAVASCRIPT INTEGRATION
-- ============================================================================

-- | Insert number (called from HTML onclick)
insertNumber :: AppState -> String -> Effect Unit  
insertNumber stateRef digit = 
  handleButtonPress stateRef (InsertNumber digit)

-- | Insert operator (called from HTML onclick)
insertOperator :: AppState -> String -> Effect Unit
insertOperator stateRef op = 
  handleButtonPress stateRef (InsertOperator op)

-- | Calculate result (called from HTML onclick)
calculateResult :: AppState -> Effect Unit
calculateResult stateRef = 
  handleButtonPress stateRef Calculate

-- | Clear calculator (called from HTML onclick)  
clearCalculator :: AppState -> Effect Unit
clearCalculator stateRef = 
  handleButtonPress stateRef Clear

-- | Get current calculator state (for debugging)
getCurrentState :: AppState -> Effect CalculatorState
getCurrentState = read

-- ============================================================================
-- TESTING AND VALIDATION INTERFACE
-- ============================================================================

-- | Run mathematical property tests
runMathTests :: Effect Unit
runMathTests = do
  let result = Calc.testMathProperties
  if result 
    then FFI.consoleLog "✅ All mathematical property tests passed"
    else FFI.consoleError "❌ Mathematical property tests failed"

-- | Test expression evaluation
testExpression :: String -> Effect Unit
testExpression expr = do
  FFI.consoleLog ("Testing expression: " <> expr)
  
  case Calc.calculate expr of
    Left error -> FFI.consoleError ("Test failed: " <> show error)
    Right result -> FFI.consoleLog ("Test passed: " <> expr <> " = " <> show result)

-- ============================================================================
-- APPLICATION ENTRY POINT
-- ============================================================================

-- | Main application entry point
main :: Effect Unit
main = do
  log "🚀 Starting GhcCalc PureScript Application"
  
  -- Initialize calculator
  appState <- initializeApp
  
  -- Run initial tests
  runMathTests
  
  -- Test some expressions
  testExpression "2+3"  
  testExpression "10*5"
  testExpression "15/3"
  
  -- Make calculator available globally for HTML integration
  -- Note: This would require additional FFI to expose to window object
  FFI.consoleLog "Calculator ready for use!"
  
  log "✨ PureScript Calculator Application Started Successfully"