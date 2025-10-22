{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Core.Expression
Description : 🧮 Mathematical Expression Operations  
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Beautiful expression evaluation following our covenant principles.
Every function name is self-documenting.
-}

module GhcCalc.Core.Expression (
    -- * Expression Evaluation
    evaluateMathematicalExpression,
    simplifyMathematicalExpression,
    
    -- * Expression Construction
    createNumberExpression,
    createBinaryOperation,
    createFunctionCall,
    
    -- * Display Conversion
    convertExpressionToLaTeX,
    convertExpressionToText
) where

import GhcCalc.Core.Types
import Data.Scientific (Scientific, fromFloatDigits, toRealFloat)
import Data.Text (Text)
import qualified Data.Text as Text

-- | Evaluate a mathematical expression to get a result
-- Clear, educational function name
evaluateMathematicalExpression :: MathematicalExpression -> CalculatorResult
evaluateMathematicalExpression (NumberLiteral value) =
    SuccessfulEvaluation value (Text.pack $ show value)

evaluateMathematicalExpression (BinaryOperation Addition left right) = do
    case (evaluateMathematicalExpression left, evaluateMathematicalExpression right) of
        (SuccessfulEvaluation leftVal _, SuccessfulEvaluation rightVal _) ->
            let result = leftVal + rightVal
                latex = convertExpressionToLaTeX (BinaryOperation Addition left right) <> " = " <> Text.pack (show result)
            in SuccessfulEvaluation result latex
        _ -> EvaluationError "Cannot add these expressions"

evaluateMathematicalExpression (BinaryOperation Subtraction left right) =
    case (evaluateMathematicalExpression left, evaluateMathematicalExpression right) of
        (SuccessfulEvaluation leftVal _, SuccessfulEvaluation rightVal _) ->
            let result = leftVal - rightVal
                latex = convertExpressionToLaTeX (BinaryOperation Subtraction left right) <> " = " <> Text.pack (show result)
            in SuccessfulEvaluation result latex
        _ -> EvaluationError "Cannot subtract these expressions"

evaluateMathematicalExpression (BinaryOperation Multiplication left right) =
    case (evaluateMathematicalExpression left, evaluateMathematicalExpression right) of
        (SuccessfulEvaluation leftVal _, SuccessfulEvaluation rightVal _) ->
            let result = leftVal * rightVal
                latex = convertExpressionToLaTeX (BinaryOperation Multiplication left right) <> " = " <> Text.pack (show result)
            in SuccessfulEvaluation result latex
        _ -> EvaluationError "Cannot multiply these expressions"

evaluateMathematicalExpression (BinaryOperation Division left right) =
    case (evaluateMathematicalExpression left, evaluateMathematicalExpression right) of
        (SuccessfulEvaluation leftVal _, SuccessfulEvaluation rightVal _) ->
            if rightVal == 0
                then EvaluationError "Division by zero is undefined"
                else let result = leftVal / rightVal
                         latex = convertExpressionToLaTeX (BinaryOperation Division left right) <> " = " <> Text.pack (show result)
                     in SuccessfulEvaluation result latex
        _ -> EvaluationError "Cannot divide these expressions"

evaluateMathematicalExpression expr =
    SymbolicResult (convertExpressionToLaTeX expr)

-- | Simplify a mathematical expression
-- Following our clear naming convention
simplifyMathematicalExpression :: MathematicalExpression -> MathematicalExpression
simplifyMathematicalExpression expr = expr  -- Placeholder implementation

-- | Create a number expression from a scientific value
createNumberExpression :: Scientific -> MathematicalExpression
createNumberExpression = NumberLiteral

-- | Create a binary operation expression
createBinaryOperation :: CalculatorOperation -> MathematicalExpression -> MathematicalExpression -> MathematicalExpression
createBinaryOperation = BinaryOperation

-- | Create a function call expression
createFunctionCall :: Text -> [MathematicalExpression] -> MathematicalExpression
createFunctionCall = FunctionCall

-- | Convert expression to beautiful LaTeX representation
-- No escape character hell here!
convertExpressionToLaTeX :: MathematicalExpression -> Text
convertExpressionToLaTeX (NumberLiteral value) = Text.pack $ show value
convertExpressionToLaTeX (VariableReference var) = var
convertExpressionToLaTeX (BinaryOperation Addition left right) =
    convertExpressionToLaTeX left <> " + " <> convertExpressionToLaTeX right
convertExpressionToLaTeX (BinaryOperation Subtraction left right) =
    convertExpressionToLaTeX left <> " - " <> convertExpressionToLaTeX right  
convertExpressionToLaTeX (BinaryOperation Multiplication left right) =
    convertExpressionToLaTeX left <> " \\cdot " <> convertExpressionToLaTeX right
convertExpressionToLaTeX (BinaryOperation Division left right) =
    "\\frac{" <> convertExpressionToLaTeX left <> "}{" <> convertExpressionToLaTeX right <> "}"
convertExpressionToLaTeX (BinaryOperation Exponentiation base exponent) =
    convertExpressionToLaTeX base <> "^{" <> convertExpressionToLaTeX exponent <> "}"
convertExpressionToLaTeX (UnaryOperation SquareRoot expr) =
    "\\sqrt{" <> convertExpressionToLaTeX expr <> "}"
convertExpressionToLaTeX (UnaryOperation SineFunction expr) =
    "\\sin(" <> convertExpressionToLaTeX expr <> ")"
convertExpressionToLaTeX (UnaryOperation CosineFunction expr) =
    "\\cos(" <> convertExpressionToLaTeX expr <> ")"
convertExpressionToLaTeX (FunctionCall funcName args) =
    funcName <> "(" <> Text.intercalate ", " (map convertExpressionToLaTeX args) <> ")"
convertExpressionToLaTeX _ = "\\text{Unknown Expression}"

-- | Convert expression to plain text representation  
convertExpressionToText :: MathematicalExpression -> Text
convertExpressionToText (NumberLiteral value) = Text.pack $ show value
convertExpressionToText (VariableReference var) = var
convertExpressionToText (BinaryOperation Addition left right) =
    convertExpressionToText left <> " + " <> convertExpressionToText right
convertExpressionToText (BinaryOperation Subtraction left right) =
    convertExpressionToText left <> " - " <> convertExpressionToText right
convertExpressionToText (BinaryOperation Multiplication left right) =
    convertExpressionToText left <> " * " <> convertExpressionToText right
convertExpressionToText (BinaryOperation Division left right) =
    convertExpressionToText left <> " / " <> convertExpressionToText right
convertExpressionToText (FunctionCall funcName args) =
    funcName <> "(" <> Text.intercalate ", " (map convertExpressionToText args) <> ")"
convertExpressionToText _ = "Unknown Expression"