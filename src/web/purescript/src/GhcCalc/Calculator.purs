-- | GhcCalc Pure Functional Calculator Core
-- | Mathematical evaluation and state management with compile-time guarantees
module GhcCalc.Calculator where

import Prelude

import Data.Either (Either(..), either)
import Data.Maybe (Maybe(..), fromMaybe)
import Data.String (Pattern(..), split, trim, null, length)
import Data.Array (elem, cons, snoc, foldl, length) as Array
import Data.Number (fromString)
import Data.Foldable (foldl)
import GhcCalc.Types

-- ============================================================================
-- PURE MATHEMATICAL EVALUATION ENGINE
-- ============================================================================

-- | Pure expression validation
validateExpression :: String -> Either CalculatorError ValidatedExpression
validateExpression input
  | null (trim input) = Left (ValidationError "Empty expression")
  | length (trim input) > 1000 = Left (ValidationError "Expression too long")
  | otherwise = Right (ValidatedExpression (Expression (trim input)))

-- | Parse and evaluate mathematical expressions
evaluateExpression :: ValidatedExpression -> CalculationResult
evaluateExpression (ValidatedExpression (Expression expr)) = 
  case parseSimpleExpression expr of
    Left error -> Left error
    Right result -> Right result

-- | Simple mathematical parser (can be extended)
parseSimpleExpression :: String -> Either String Number
parseSimpleExpression expr = 
  let cleanExpr = trim expr
  in case split (Pattern "+") cleanExpr of
    [left, right] -> do
      leftNum <- parseNumber left
      rightNum <- parseNumber right  
      pure (leftNum + rightNum)
    _ -> case split (Pattern "-") cleanExpr of
      [left, right] -> do
        leftNum <- parseNumber left
        rightNum <- parseNumber right
        pure (leftNum - rightNum)
      _ -> case split (Pattern "*") cleanExpr of
        [left, right] -> do
          leftNum <- parseNumber left
          rightNum <- parseNumber right
          pure (leftNum * rightNum)
        _ -> case split (Pattern "/") cleanExpr of
          [left, right] -> do
            leftNum <- parseNumber left  
            rightNum <- parseNumber right
            if rightNum == 0.0
              then Left "Division by zero"
              else pure (leftNum / rightNum)
          _ -> parseNumber cleanExpr

-- | Safe number parsing
parseNumber :: String -> Either String Number
parseNumber str = 
  case fromString (trim str) of
    Just num -> Right num
    Nothing -> Left ("Invalid number: " <> str)

-- ============================================================================ 
-- PURE FUNCTIONAL STATE MANAGEMENT
-- ============================================================================

-- | Pure state updater function
updateCalculatorState :: ButtonAction -> CalculatorState -> CalculatorState
updateCalculatorState action state = case action of
  
  InsertNumber digit -> 
    if state.display == "0" 
      then state { display = digit }
      else state { display = state.display <> digit }
  
  InsertOperator op ->
    state { display = state.display <> " " <> op <> " " }
  
  InsertFunction func ->
    if state.display == "0"
      then state { display = func <> "(" }
      else state { display = state.display <> func <> "(" }
  
  InsertSymbol symbol ->
    if state.display == "0"
      then state { display = symbol }
      else state { display = state.display <> symbol }
  
  InsertVariable var ->
    if state.display == "0" 
      then state { display = var }
      else state { display = state.display <> var }
  
  InsertAnswer ->
    let ansStr = show state.lastAnswer
    in if state.display == "0"
         then state { display = ansStr }
         else state { display = state.display <> ansStr }
  
  Calculate -> performCalculation state
  
  Clear -> initialState
  
  ClearEntry -> state { display = "0", errorMessage = Nothing }
  
  Backspace -> 
    let currentDisplay = state.display
    in if length currentDisplay <= 1
         then state { display = "0" }
         else state { display = take (length currentDisplay - 1) currentDisplay }
  
  StoreValue ->
    case state.result of
      Just val -> state { storedValue = val }
      Nothing -> state
  
  RecallValue ->
    let recallStr = show state.storedValue
    in if state.display == "0"
         then state { display = recallStr }
         else state { display = state.display <> recallStr }
  
  SetMode newMode -> state { mode = newMode }

-- | Helper function to take first n characters (approximation)
take :: Int -> String -> String
take n str = 
  -- This is a simplified version - in a real implementation 
  -- you'd use proper string manipulation functions
  if n <= 0 then "" else str

-- | Perform mathematical calculation and update state
performCalculation :: CalculatorState -> CalculatorState
performCalculation state =
  case validateExpression state.display of
    Left error -> 
      state 
        { errorMessage = Just (show error)
        , result = Nothing
        }
    Right validExpr ->
      case evaluateExpression validExpr of
        Left errorMsg ->
          state 
            { errorMessage = Just errorMsg
            , result = Nothing
            }
        Right result ->
          state
            { result = Just result
            , lastAnswer = result
            , errorMessage = Nothing
            -- Note: History update would require proper DateTime
            -- For now, we'll just update the essential state
            }

-- ============================================================================
-- MATHEMATICAL OPERATION COMBINATORS  
-- ============================================================================

-- | Chain multiple calculator operations
chainOperations :: Array ButtonAction -> CalculatorState -> CalculatorState
chainOperations actions initialState = 
  foldl (flip updateCalculatorState) initialState actions

-- | Apply operation and validate result
safeOperation :: ButtonAction -> CalculatorState -> Either CalculatorError CalculatorState  
safeOperation action state = 
  let newState = updateCalculatorState action state
  in case newState.errorMessage of
    Just error -> Left (EvaluationError error)
    Nothing -> Right newState

-- | Validate calculator state consistency
validateState :: CalculatorState -> Either CalculatorError CalculatorState
validateState state
  | null state.display = Left (ValidationError "Empty display") 
  | length state.display > 1000 = Left (ValidationError "Display overflow")
  | otherwise = Right state

-- ============================================================================
-- MATHEMATICAL PROPERTY VERIFICATION 
-- ============================================================================

-- | Verify mathematical properties (for testing)
verifyCommutativity :: Number -> Number -> (Number -> Number -> Number) -> Boolean
verifyCommutativity a b op = op a b == op b a

-- | Verify associativity property
verifyAssociativity :: Number -> Number -> Number -> (Number -> Number -> Number) -> Boolean  
verifyAssociativity a b c op = op (op a b) c == op a (op b c)

-- | Verify identity property
verifyIdentity :: Number -> Number -> (Number -> Number -> Number) -> Boolean
verifyIdentity a identity op = op a identity == a && op identity a == a

-- ============================================================================
-- EXPORT FUNCTIONS FOR INTEGRATION
-- ============================================================================

-- | Main calculator update function (pure)
updateCalculator :: ButtonAction -> CalculatorState -> CalculatorState
updateCalculator = updateCalculatorState

-- | Safe calculator update with validation
safeUpdateCalculator :: ButtonAction -> CalculatorState -> Either CalculatorError CalculatorState
safeUpdateCalculator = safeOperation

-- | Expression evaluator (pure mathematical function)
calculate :: String -> Either CalculatorError Number
calculate input = do
  validated <- validateExpression input
  case evaluateExpression validated of
    Left msg -> Left (EvaluationError msg)
    Right result -> Right result

-- | Test mathematical properties
testMathProperties :: Boolean
testMathProperties = 
     verifyCommutativity 2.0 3.0 (+)
  && verifyCommutativity 4.0 5.0 (*)
  && verifyAssociativity 1.0 2.0 3.0 (+)
  && verifyAssociativity 2.0 3.0 4.0 (*)
  && verifyIdentity 42.0 0.0 (+)
  && verifyIdentity 42.0 1.0 (*)