{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Core.Types
Description : 🧮 Core Type Definitions for Mathematical Expressions
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Beautiful, self-documenting type definitions following our
"Readability Above All Else" covenant. Every type name tells
you exactly what it represents. Fast incremental builds!
-}

module GhcCalc.Core.Types (
    -- * Mathematical Expression Types
    MathematicalExpression(..),
    CalculatorOperation(..),
    CalculatorResult(..),
    
    -- * Display and Interface Types
    CalculatorDisplay(..),
    ButtonPress(..),
    CalculatorMode(..)
) where

import Data.Scientific (Scientific)
import Data.Text (Text)

-- | Mathematical expressions that can be evaluated
-- Self-documenting constructors with clear names
data MathematicalExpression
    = NumberLiteral Scientific
    | VariableReference Text
    | BinaryOperation CalculatorOperation MathematicalExpression MathematicalExpression
    | UnaryOperation CalculatorOperation MathematicalExpression
    | FunctionCall Text [MathematicalExpression]
    deriving (Show, Eq)

-- | All mathematical operations our calculator supports
-- Following TI-84 Plus CE functionality
data CalculatorOperation
    = Addition
    | Subtraction  
    | Multiplication
    | Division
    | Exponentiation
    | SquareRoot
    | NaturalLogarithm
    | CommonLogarithm
    | SineFunction
    | CosineFunction
    | TangentFunction
    deriving (Show, Eq)

-- | Results from mathematical evaluation
-- Clear success/error distinction
data CalculatorResult
    = SuccessfulEvaluation Scientific Text  -- Value and LaTeX representation
    | EvaluationError Text                  -- Educational error message
    | SymbolicResult Text                   -- LaTeX symbolic result
    deriving (Show, Eq)

-- | Calculator display state
-- Everything needed to render the interface
data CalculatorDisplay = CalculatorDisplay
    { displayedExpression :: Text
    , displayedResult :: Maybe CalculatorResult
    , expressionHistory :: [Text]
    , currentMode :: CalculatorMode
    } deriving (Show, Eq)

-- | Button presses from the TI-84 interface
-- Self-explanatory button identifiers
data ButtonPress
    = NumberButton Int                    -- 0-9
    | OperationButton CalculatorOperation -- +, -, *, /, etc.
    | FunctionButton Text                 -- sin, cos, log, etc.
    | SpecialButton Text                  -- ENTER, CLEAR, etc.
    deriving (Show, Eq)

-- | Calculator modes matching TI-84 functionality
data CalculatorMode
    = BasicCalculationMode
    | ScientificCalculationMode  
    | GraphingMode
    | ProgrammingMode
    deriving (Show, Eq)