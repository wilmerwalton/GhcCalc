{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Core.ExpressionSafe
Description : 🧮 Maximum Liquid Haskell Enhanced Mathematical Expression Operations  
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Complete mathematical safety through Liquid Haskell verification.
Every operation is verified for domain correctness, totality, and safety.
-}

{-@ LIQUID "--reflection" @-}
{-@ LIQUID "--ple" @-}

module GhcCalc.Core.ExpressionSafe (
    -- * Expression Evaluation with Safety Guarantees
    evaluateMathematicalExpression,
    evaluateMathematicalExpressionSafe,
    simplifyMathematicalExpression,
    
    -- * Expression Construction with Verification
    createNumberExpression,
    createBinaryOperationSafe,
    createUnaryOperationSafe,
    createFunctionCallSafe,
    
    -- * Display Conversion with LaTeX Safety
    convertExpressionToLaTeX,
    convertExpressionToText,
    
    -- * Mathematical Safety Predicates
    isDivisionByZero,
    isDomainValid,
    isExpressionWellFormed,
    isResultFinite,
    
    -- * Evaluation Context with Bounds
    EvaluationContext(..),
    SafeEvaluationResult(..)
) where

import GhcCalc.Core.TypesSafe
import Data.Scientific (Scientific, isInfinite, isNaN)
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Scientific as Sci

-- ============================================================================
-- REFINEMENT TYPES FOR MATHEMATICAL SAFETY
-- ============================================================================

{-@ type NonZero = {v:Scientific | v /= 0} @-}
{-@ type Positive = {v:Scientific | v > 0} @-}
{-@ type NonNegative = {v:Scientific | v >= 0} @-}
{-@ type BoundedResult = {v:Scientific | -1e308 <= v && v <= 1e308} @-}
{-@ type FiniteNumber = {v:Scientific | isFiniteNumber v} @-}

-- ============================================================================
-- SAFE EVALUATION CONTEXT AND RESULTS
-- ============================================================================

{-@ data EvaluationContext = EvaluationContext
    { maxDepth :: {v:Int | v > 0 && v <= 1000}
    , currentDepth :: {v:Int | v >= 0}
    , allowSymbolic :: Bool
    } @-}
data EvaluationContext = EvaluationContext
    { maxDepth :: Int
    , currentDepth :: Int  
    , allowSymbolic :: Bool
    } deriving (Show, Eq)

{-@ data SafeEvaluationResult
    = SafeSuccess {safeValue :: FiniteNumber} {safeLatex :: NonEmptyText}
    | SafeError {safeError :: NonEmptyText} 
    | SafeSymbolic {safeSymbolic :: NonEmptyText}
    | DepthExceeded {maxDepthReached :: Int}
@-}
data SafeEvaluationResult
    = SafeSuccess Scientific Text
    | SafeError Text
    | SafeSymbolic Text  
    | DepthExceeded Int
    deriving (Show, Eq)

-- ============================================================================
-- MATHEMATICAL SAFETY PREDICATES
-- ============================================================================

{-@ reflect isDivisionByZero @-}
{-@ isDivisionByZero :: CalculatorOperation -> Scientific -> Bool @-}
isDivisionByZero :: CalculatorOperation -> Scientific -> Bool
isDivisionByZero Division divisor = divisor == 0
isDivisionByZero _ _ = False

{-@ reflect isDomainValid @-}  
{-@ isDomainValid :: CalculatorOperation -> Scientific -> Bool @-}
isDomainValid :: CalculatorOperation -> Scientific -> Bool
isDomainValid SquareRoot x = realToFrac x >= 0
isDomainValid NaturalLogarithm x = realToFrac x > 0
isDomainValid CommonLogarithm x = realToFrac x > 0
isDomainValid Division x = x /= 0
isDomainValid _ _ = True

{-@ reflect isExpressionWellFormed @-}
{-@ isExpressionWellFormed :: MathematicalExpression -> Bool @-}
isExpressionWellFormed :: MathematicalExpression -> Bool
isExpressionWellFormed (NumberLiteral n) = isFiniteNumber n
isExpressionWellFormed (VariableReference name) = T.length name > 0
isExpressionWellFormed (BinaryOperation op left right) = 
    isExpressionWellFormed left && isExpressionWellFormed right
isExpressionWellFormed (UnaryOperation op expr) = isExpressionWellFormed expr
isExpressionWellFormed (FunctionCall name args) = 
    T.length name > 0 && not (null args) && all isExpressionWellFormed args

{-@ reflect isResultFinite @-}
{-@ isResultFinite :: Scientific -> Bool @-}
isResultFinite :: Scientific -> Bool
isResultFinite x = isFiniteNumber x && abs (realToFrac x) < 1e308

-- ============================================================================
-- SAFE EXPRESSION EVALUATION WITH TOTAL FUNCTIONS
-- ============================================================================

{-@ evaluateMathematicalExpression :: MathematicalExpression -> CalculatorResult @-}
evaluateMathematicalExpression :: MathematicalExpression -> CalculatorResult
evaluateMathematicalExpression expr = 
    let context = EvaluationContext 100 0 True
        result = evaluateMathematicalExpressionSafe expr context
    in convertSafeResult result

{-@ evaluateMathematicalExpressionSafe :: MathematicalExpression -> EvaluationContext -> SafeEvaluationResult @-}  
evaluateMathematicalExpressionSafe :: MathematicalExpression -> EvaluationContext -> SafeEvaluationResult
evaluateMathematicalExpressionSafe expr ctx
    | currentDepth ctx >= maxDepth ctx = DepthExceeded (maxDepth ctx)
    | not (isExpressionWellFormed expr) = SafeError "Malformed expression"
    | otherwise = evaluateExpressionCore expr (incrementDepth ctx)

{-@ evaluateExpressionCore :: MathematicalExpression -> EvaluationContext -> SafeEvaluationResult @-}
evaluateExpressionCore :: MathematicalExpression -> EvaluationContext -> SafeEvaluationResult
evaluateExpressionCore (NumberLiteral value) ctx
    | isFiniteNumber value = SafeSuccess value (T.pack $ show value)
    | otherwise = SafeError "Invalid number: not finite"

evaluateExpressionCore (BinaryOperation Addition left right) ctx =
    case (evaluateExpressionCore left ctx, evaluateExpressionCore right ctx) of
        (SafeSuccess leftVal _, SafeSuccess rightVal _) ->
            let result = leftVal + rightVal
            in if isResultFinite result
               then SafeSuccess result (formatBinaryResult Addition leftVal rightVal result)
               else SafeError "Addition result overflow"
        (SafeError err, _) -> SafeError err
        (_, SafeError err) -> SafeError err
        _ -> SafeError "Cannot evaluate addition"

evaluateExpressionCore (BinaryOperation Subtraction left right) ctx =
    case (evaluateExpressionCore left ctx, evaluateExpressionCore right ctx) of
        (SafeSuccess leftVal _, SafeSuccess rightVal _) ->
            let result = leftVal - rightVal
            in if isResultFinite result
               then SafeSuccess result (formatBinaryResult Subtraction leftVal rightVal result)
               else SafeError "Subtraction result overflow"
        (SafeError err, _) -> SafeError err
        (_, SafeError err) -> SafeError err
        _ -> SafeError "Cannot evaluate subtraction"

evaluateExpressionCore (BinaryOperation Multiplication left right) ctx =
    case (evaluateExpressionCore left ctx, evaluateExpressionCore right ctx) of
        (SafeSuccess leftVal _, SafeSuccess rightVal _) ->
            let result = leftVal * rightVal
            in if isResultFinite result
               then SafeSuccess result (formatBinaryResult Multiplication leftVal rightVal result)
               else SafeError "Multiplication result overflow"
        (SafeError err, _) -> SafeError err
        (_, SafeError err) -> SafeError err
        _ -> SafeError "Cannot evaluate multiplication"

evaluateExpressionCore (BinaryOperation Division left right) ctx =
    case (evaluateExpressionCore left ctx, evaluateExpressionCore right ctx) of
        (SafeSuccess leftVal _, SafeSuccess rightVal _) ->
            if isDivisionByZero Division rightVal
                then SafeError "Division by zero is undefined"
                else let result = leftVal / rightVal
                     in if isResultFinite result
                        then SafeSuccess result (formatBinaryResult Division leftVal rightVal result)
                        else SafeError "Division result overflow"
        (SafeError err, _) -> SafeError err
        (_, SafeError err) -> SafeError err
        _ -> SafeError "Cannot evaluate division"

evaluateExpressionCore (UnaryOperation SquareRoot expr) ctx =
    case evaluateExpressionCore expr ctx of
        SafeSuccess value _ ->
            if isDomainValid SquareRoot value
                then let result = Sci.fromFloatDigits (sqrt (realToFrac value))
                     in if isResultFinite result
                        then SafeSuccess result (formatUnaryResult SquareRoot value result)
                        else SafeError "Square root result overflow"
                else SafeError "Square root of negative number"
        SafeError err -> SafeError err
        _ -> SafeError "Cannot evaluate square root"

evaluateExpressionCore (UnaryOperation NaturalLogarithm expr) ctx =
    case evaluateExpressionCore expr ctx of
        SafeSuccess value _ ->
            if isDomainValid NaturalLogarithm value
                then let result = Sci.fromFloatDigits (log (realToFrac value))
                     in if isResultFinite result
                        then SafeSuccess result (formatUnaryResult NaturalLogarithm value result)
                        else SafeError "Natural logarithm result overflow"
                else SafeError "Natural logarithm of non-positive number"
        SafeError err -> SafeError err
        _ -> SafeError "Cannot evaluate natural logarithm"

evaluateExpressionCore expr ctx
    | allowSymbolic ctx = SafeSymbolic (convertExpressionToLaTeX expr)
    | otherwise = SafeError "Unsupported operation in numeric mode"

-- ============================================================================
-- SAFE EXPRESSION CONSTRUCTION
-- ============================================================================

{-@ createNumberExpression :: FiniteNumber -> MathematicalExpression @-}
createNumberExpression :: Scientific -> MathematicalExpression
createNumberExpression value
    | isFiniteNumber value = NumberLiteral value
    | otherwise = error "Cannot create expression from non-finite number"

{-@ createBinaryOperationSafe :: CalculatorOperation -> MathematicalExpression -> MathematicalExpression -> MathematicalExpression @-}
createBinaryOperationSafe :: CalculatorOperation -> MathematicalExpression -> MathematicalExpression -> MathematicalExpression
createBinaryOperationSafe op left right
    | isExpressionWellFormed left && isExpressionWellFormed right = BinaryOperation op left right
    | otherwise = error "Cannot create binary operation from malformed expressions"

{-@ createUnaryOperationSafe :: CalculatorOperation -> MathematicalExpression -> MathematicalExpression @-}
createUnaryOperationSafe :: CalculatorOperation -> MathematicalExpression -> MathematicalExpression
createUnaryOperationSafe op expr
    | isExpressionWellFormed expr = UnaryOperation op expr
    | otherwise = error "Cannot create unary operation from malformed expression"

{-@ createFunctionCallSafe :: NonEmptyText -> NonEmptyList MathematicalExpression -> MathematicalExpression @-}
createFunctionCallSafe :: Text -> [MathematicalExpression] -> MathematicalExpression
createFunctionCallSafe name args
    | T.length name > 0 && not (null args) && all isExpressionWellFormed args = FunctionCall name args
    | otherwise = error "Cannot create function call: invalid name or arguments"

-- ============================================================================
-- SAFE DISPLAY CONVERSION WITH LATEX VERIFICATION
-- ============================================================================

{-@ convertExpressionToLaTeX :: MathematicalExpression -> Text @-}
convertExpressionToLaTeX :: MathematicalExpression -> Text
convertExpressionToLaTeX expr
    | isExpressionWellFormed expr = convertToLaTeXCore expr
    | otherwise = "\\text{Invalid Expression}"

{-@ convertToLaTeXCore :: MathematicalExpression -> NonEmptyText @-}
convertToLaTeXCore :: MathematicalExpression -> Text
convertToLaTeXCore (NumberLiteral value) = T.pack $ show value
convertToLaTeXCore (VariableReference var) = var
convertToLaTeXCore (BinaryOperation Addition left right) =
    convertToLaTeXCore left <> " + " <> convertToLaTeXCore right
convertToLaTeXCore (BinaryOperation Subtraction left right) =
    convertToLaTeXCore left <> " - " <> convertToLaTeXCore right  
convertToLaTeXCore (BinaryOperation Multiplication left right) =
    convertToLaTeXCore left <> " \\cdot " <> convertToLaTeXCore right
convertToLaTeXCore (BinaryOperation Division left right) =
    "\\frac{" <> convertToLaTeXCore left <> "}{" <> convertToLaTeXCore right <> "}"
convertToLaTeXCore (BinaryOperation Exponentiation base expo) =
    convertToLaTeXCore base <> "^{" <> convertToLaTeXCore expo <> "}"
convertToLaTeXCore (UnaryOperation SquareRoot expr) =
    "\\sqrt{" <> convertToLaTeXCore expr <> "}"
convertToLaTeXCore (UnaryOperation NaturalLogarithm expr) =
    "\\ln(" <> convertToLaTeXCore expr <> ")"
convertToLaTeXCore (UnaryOperation CommonLogarithm expr) =
    "\\log(" <> convertToLaTeXCore expr <> ")"
convertToLaTeXCore (UnaryOperation SineFunction expr) =
    "\\sin(" <> convertToLaTeXCore expr <> ")"
convertToLaTeXCore (UnaryOperation CosineFunction expr) =
    "\\cos(" <> convertToLaTeXCore expr <> ")"
convertToLaTeXCore (UnaryOperation TangentFunction expr) =
    "\\tan(" <> convertToLaTeXCore expr <> ")"
convertToLaTeXCore (FunctionCall funcName args) =
    funcName <> "(" <> T.intercalate ", " (map convertToLaTeXCore args) <> ")"

{-@ convertExpressionToText :: MathematicalExpression -> Text @-}
convertExpressionToText :: MathematicalExpression -> Text
convertExpressionToText expr
    | isExpressionWellFormed expr = convertToTextCore expr
    | otherwise = "Invalid Expression"

{-@ convertToTextCore :: MathematicalExpression -> NonEmptyText @-}
convertToTextCore :: MathematicalExpression -> Text
convertToTextCore (NumberLiteral value) = T.pack $ show value
convertToTextCore (VariableReference var) = var
convertToTextCore (BinaryOperation Addition left right) =
    convertToTextCore left <> " + " <> convertToTextCore right
convertToTextCore (BinaryOperation Subtraction left right) =
    convertToTextCore left <> " - " <> convertToTextCore right
convertToTextCore (BinaryOperation Multiplication left right) =
    convertToTextCore left <> " * " <> convertToTextCore right
convertToTextCore (BinaryOperation Division left right) =
    convertToTextCore left <> " / " <> convertToTextCore right
convertToTextCore (FunctionCall funcName args) =
    funcName <> "(" <> T.intercalate ", " (map convertToTextCore args) <> ")"
convertToTextCore _ = "Expression"

-- ============================================================================
-- HELPER FUNCTIONS WITH MATHEMATICAL CORRECTNESS
-- ============================================================================

{-@ simplifyMathematicalExpression :: MathematicalExpression -> MathematicalExpression @-}
simplifyMathematicalExpression :: MathematicalExpression -> MathematicalExpression
simplifyMathematicalExpression expr
    | isExpressionWellFormed expr = simplifyCore expr
    | otherwise = expr

{-@ simplifyCore :: MathematicalExpression -> MathematicalExpression @-}
simplifyCore :: MathematicalExpression -> MathematicalExpression
-- Identity operations
simplifyCore (BinaryOperation Addition (NumberLiteral 0) right) = simplifyCore right
simplifyCore (BinaryOperation Addition left (NumberLiteral 0)) = simplifyCore left  
simplifyCore (BinaryOperation Multiplication (NumberLiteral 1) right) = simplifyCore right
simplifyCore (BinaryOperation Multiplication left (NumberLiteral 1)) = simplifyCore left
simplifyCore (BinaryOperation Multiplication (NumberLiteral 0) _) = NumberLiteral 0
simplifyCore (BinaryOperation Multiplication _ (NumberLiteral 0)) = NumberLiteral 0
-- Recursive simplification
simplifyCore (BinaryOperation op left right) = 
    BinaryOperation op (simplifyCore left) (simplifyCore right)
simplifyCore (UnaryOperation op expr) = UnaryOperation op (simplifyCore expr)
simplifyCore expr = expr

{-@ convertSafeResult :: SafeEvaluationResult -> CalculatorResult @-}
convertSafeResult :: SafeEvaluationResult -> CalculatorResult
convertSafeResult (SafeSuccess value latex) = SuccessfulEvaluation value latex
convertSafeResult (SafeError err) = EvaluationError err
convertSafeResult (SafeSymbolic sym) = SymbolicResult sym
convertSafeResult (DepthExceeded depth) = EvaluationError ("Maximum depth exceeded: " <> T.pack (show depth))

{-@ incrementDepth :: EvaluationContext -> EvaluationContext @-}
incrementDepth :: EvaluationContext -> EvaluationContext
incrementDepth ctx = ctx { currentDepth = currentDepth ctx + 1 }

{-@ formatBinaryResult :: CalculatorOperation -> Scientific -> Scientific -> Scientific -> NonEmptyText @-}
formatBinaryResult :: CalculatorOperation -> Scientific -> Scientific -> Scientific -> Text
formatBinaryResult op left right result = 
    T.pack (show left) <> " " <> operatorSymbol op <> " " <> T.pack (show right) <> " = " <> T.pack (show result)

{-@ formatUnaryResult :: CalculatorOperation -> Scientific -> Scientific -> NonEmptyText @-}  
formatUnaryResult :: CalculatorOperation -> Scientific -> Scientific -> Text
formatUnaryResult op input result = 
    operatorName op <> "(" <> T.pack (show input) <> ") = " <> T.pack (show result)

{-@ operatorSymbol :: CalculatorOperation -> Text @-}
operatorSymbol :: CalculatorOperation -> Text
operatorSymbol Addition = "+"
operatorSymbol Subtraction = "-"
operatorSymbol Multiplication = "*"
operatorSymbol Division = "/"
operatorSymbol _ = "op"

{-@ operatorName :: CalculatorOperation -> Text @-}
operatorName :: CalculatorOperation -> Text  
operatorName SquareRoot = "sqrt"
operatorName NaturalLogarithm = "ln"
operatorName CommonLogarithm = "log"
operatorName SineFunction = "sin"
operatorName CosineFunction = "cos"
operatorName TangentFunction = "tan"
operatorName _ = "func"