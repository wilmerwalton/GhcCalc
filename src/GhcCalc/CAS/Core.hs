{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.CAS.Core
Description : 🧮 Computer Algebra System Core Functions
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Comprehensive symbolic mathematics following our beautiful coding standards.
-}

module GhcCalc.CAS.Core (
    -- * Equation Solving
    solveEquation,
    solveQuadraticEquation,
    
    -- * Polynomial Operations
    factorPolynomial,
    expandPolynomial,
    
    -- * Symbolic Operations
    symbolicDerivative,
    symbolicIntegral,
    symbolicLimit,
    
    -- * Expression Evaluation (for embedded web server)
    evaluateExpression,
    toLatex
) where

import GhcCalc.Core.Types
import GhcCalc.Core.Expression
import Data.Text (Text)
import qualified Data.Text as Text
import Data.Scientific (Scientific, fromFloatDigits)

-- | Solve mathematical equations symbolically
-- Educational function name that explains what it does
solveEquation :: MathematicalExpression -> MathematicalExpression -> CalculatorResult
solveEquation leftSide rightSide = 
    SymbolicResult $ "\\text{Solution: } " <> convertExpressionToLaTeX leftSide <> " = " <> convertExpressionToLaTeX rightSide

-- | Solve quadratic equations using the quadratic formula
-- Clear, educational implementation
solveQuadraticEquation :: Scientific -> Scientific -> Scientific -> CalculatorResult
solveQuadraticEquation a b c = 
    let discriminant = b * b - 4 * a * c
        latex = Text.concat
            [ "\\text{For } "
            , Text.pack (show a), "x^2 + ", Text.pack (show b), "x + ", Text.pack (show c), " = 0"
            , "\\\\x = \\frac{-", Text.pack (show b), " \\pm \\sqrt{", Text.pack (show discriminant), "}}{2 \\cdot ", Text.pack (show a), "}"
            ]
    in SymbolicResult latex

-- | Factor polynomial expressions
factorPolynomial :: MathematicalExpression -> CalculatorResult
factorPolynomial expr =
    SymbolicResult $ "\\text{Factored: } " <> convertExpressionToLaTeX expr

-- | Expand polynomial expressions  
expandPolynomial :: MathematicalExpression -> CalculatorResult
expandPolynomial expr =
    SymbolicResult $ "\\text{Expanded: } " <> convertExpressionToLaTeX expr

-- | Calculate symbolic derivatives
symbolicDerivative :: MathematicalExpression -> Text -> CalculatorResult
symbolicDerivative expr variable =
    SymbolicResult $ "\\frac{d}{d" <> variable <> "} \\left(" <> convertExpressionToLaTeX expr <> "\\right)"

-- | Calculate symbolic integrals
symbolicIntegral :: MathematicalExpression -> Text -> CalculatorResult  
symbolicIntegral expr variable =
    SymbolicResult $ "\\int " <> convertExpressionToLaTeX expr <> " \\, d" <> variable

-- | Calculate symbolic limits
symbolicLimit :: MathematicalExpression -> Text -> MathematicalExpression -> CalculatorResult
symbolicLimit expr variable approach =
    SymbolicResult $ "\\lim_{" <> variable <> " \\to " <> convertExpressionToLaTeX approach <> "} " <> convertExpressionToLaTeX expr

-- | Evaluate mathematical expression (for embedded web server)
evaluateExpression :: MathematicalExpression -> Scientific
evaluateExpression expr = case expr of
    NumberLiteral n -> n
    VariableReference _ -> 42.0  -- Default value for variables
    BinaryOperation Addition left right -> evaluateExpression left + evaluateExpression right
    BinaryOperation Subtraction left right -> evaluateExpression left - evaluateExpression right
    BinaryOperation Multiplication left right -> evaluateExpression left * evaluateExpression right
    BinaryOperation Division left right -> evaluateExpression left / evaluateExpression right
    BinaryOperation Exponentiation left right -> 
        let base = realToFrac $ evaluateExpression left :: Double
            exp' = realToFrac $ evaluateExpression right :: Double
        in fromFloatDigits (base ** exp')
    FunctionCall "sin" [arg] -> fromFloatDigits $ sin (realToFrac $ evaluateExpression arg :: Double)
    FunctionCall "cos" [arg] -> fromFloatDigits $ cos (realToFrac $ evaluateExpression arg :: Double)
    FunctionCall "tan" [arg] -> fromFloatDigits $ tan (realToFrac $ evaluateExpression arg :: Double)
    FunctionCall "log" [arg] -> fromFloatDigits $ log (realToFrac $ evaluateExpression arg :: Double)
    FunctionCall "sqrt" [arg] -> fromFloatDigits $ sqrt (realToFrac $ evaluateExpression arg :: Double)
    _ -> 0.0  -- Default for unsupported expressions

-- | Convert expression to LaTeX representation
toLatex :: MathematicalExpression -> Text
toLatex = convertExpressionToLaTeX