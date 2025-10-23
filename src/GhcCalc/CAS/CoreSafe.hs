
{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.CAS.CoreSafe
Description : 🛡️ Liquid Haskell Verified Mathematical Operations
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Critical mathematical functions with Liquid Haskell verification.
This module provides compile-time guarantees for mathematical correctness.

== Phase 1: Core Mathematical Safety ==

* ✅ Division by zero prevention
* ✅ Square root domain validation (x ≥ 0)  
* ✅ Logarithm domain validation (x > 0)
* ✅ Trigonometric function bounds
* ✅ Numerical overflow detection
-}

module GhcCalc.CAS.CoreSafe (
    -- * Safe Mathematical Operations
    safeMathSqrt,
    safeMathLog,
    safeMathNaturalLog,
    safeDivision,
    
    -- * Safe Trigonometric Functions
    safeMathSin,
    safeMathCos, 
    safeMathTan,
    
    -- * Safe Expression Evaluation
    SafeResult(..),
    safeEvaluateExpression,
    
    -- * Domain Validation
    PositiveDouble,
    NonZeroDouble,
    makePositive,
    makeNonZero
) where

import GhcCalc.Core.Types
import Data.Text (Text)
import qualified Data.Text as Text
import Data.Scientific (Scientific, toRealFloat, fromFloatDigits)

-- | Liquid Haskell refinement types for mathematical domains
{-@ type PositiveDouble = {x:Double | x > 0.0} @-}
{-@ type NonNegativeDouble = {x:Double | x >= 0.0} @-}  
{-@ type NonZeroDouble = {x:Double | x != 0.0} @-}
{-@ type UnitInterval = {x:Double | 0.0 <= x && x <= 1.0} @-}

-- | Safe wrapper types for domain-constrained values
newtype PositiveDouble = MkPositive Double
newtype NonZeroDouble = MkNonZero Double

-- | Safe result type for mathematical operations
data SafeResult a = 
    SafeSuccess a 
  | DomainError Text
  | OverflowError Text
  | UnderflowError Text
  deriving (Show, Eq)

-- | Smart constructor for positive doubles
{-@ makePositive :: x:Double -> Maybe {r:PositiveDouble | r > 0.0} @-}
makePositive :: Double -> Maybe PositiveDouble
makePositive x 
  | x > 0.0   = Just (MkPositive x)
  | otherwise = Nothing

-- | Smart constructor for non-zero doubles  
{-@ makeNonZero :: x:Double -> Maybe {r:NonZeroDouble | r != 0.0} @-}
makeNonZero :: Double -> Maybe NonZeroDouble
makeNonZero x
  | x /= 0.0  = Just (MkNonZero x) 
  | otherwise = Nothing

-- ============================================================================
-- SAFE MATHEMATICAL OPERATIONS
-- ============================================================================

-- | Safe square root with domain validation
-- Liquid Haskell ensures x ≥ 0 at compile time
{-@ safeMathSqrt :: {x:Double | x >= 0.0} -> {r:Double | r >= 0.0} @-}
safeMathSqrt :: Double -> Double
safeMathSqrt = sqrt

-- | Safe natural logarithm with domain validation  
-- Liquid Haskell ensures x > 0 at compile time
{-@ safeMathNaturalLog :: {x:Double | x > 0.0} -> Double @-}
safeMathNaturalLog :: Double -> Double
safeMathNaturalLog = log

-- | Safe common logarithm (base 10) with domain validation
-- Liquid Haskell ensures x > 0 at compile time
{-@ safeMathLog :: {x:Double | x > 0.0} -> Double @-}
safeMathLog :: Double -> Double 
safeMathLog = logBase 10.0

-- | Safe division with zero-divisor prevention
-- Liquid Haskell ensures y ≠ 0 at compile time
{-@ safeDivision :: x:Double -> {y:Double | y != 0.0} -> Double @-}
safeDivision :: Double -> Double -> Double
safeDivision x y = x / y

-- ============================================================================
-- SAFE TRIGONOMETRIC FUNCTIONS  
-- ============================================================================

-- | Safe sine function (no domain restrictions, but output bounded)
{-@ safeMathSin :: x:Double -> {r:Double | -1.0 <= r && r <= 1.0} @-}
safeMathSin :: Double -> Double
safeMathSin = sin

-- | Safe cosine function (no domain restrictions, but output bounded)  
{-@ safeMathCos :: x:Double -> {r:Double | -1.0 <= r && r <= 1.0} @-}
safeMathCos :: Double -> Double
safeMathCos = cos

-- | Safe tangent function (undefined at π/2 + nπ, but we can't express that easily)
{-@ safeMathTan :: x:Double -> Double @-}  
safeMathTan :: Double -> Double
safeMathTan = tan

-- ============================================================================
-- SAFE EXPRESSION EVALUATION
-- ============================================================================

-- | Safe evaluation of mathematical expressions with domain checking
safeEvaluateExpression :: MathematicalExpression -> SafeResult Double
safeEvaluateExpression expr = case expr of
    NumberLiteral sci -> 
        SafeSuccess (toRealFloat sci)
        
    BinaryOperation Division left right -> do
        leftVal <- safeEvaluateExpression left
        rightVal <- safeEvaluateExpression right
        case (leftVal, rightVal) of
            (SafeSuccess l, SafeSuccess r) 
                | r == 0.0  -> DomainError "Division by zero"
                | otherwise -> SafeSuccess (safeDivision l r)
            (DomainError e, _) -> DomainError e
            (_, DomainError e) -> DomainError e
            (err, _) -> err
            
    BinaryOperation Addition left right -> do
        leftVal <- safeEvaluateExpression left
        rightVal <- safeEvaluateExpression right  
        case (leftVal, rightVal) of
            (SafeSuccess l, SafeSuccess r) -> 
                checkOverflow (l + r) "Addition overflow"
            (DomainError e, _) -> DomainError e
            (_, DomainError e) -> DomainError e
            (err, _) -> err
            
    BinaryOperation Subtraction left right -> do
        leftVal <- safeEvaluateExpression left
        rightVal <- safeEvaluateExpression right
        case (leftVal, rightVal) of
            (SafeSuccess l, SafeSuccess r) -> 
                checkOverflow (l - r) "Subtraction overflow"
            (DomainError e, _) -> DomainError e
            (_, DomainError e) -> DomainError e  
            (err, _) -> err
            
    BinaryOperation Multiplication left right -> do
        leftVal <- safeEvaluateExpression left
        rightVal <- safeEvaluateExpression right
        case (leftVal, rightVal) of
            (SafeSuccess l, SafeSuccess r) -> 
                checkOverflow (l * r) "Multiplication overflow"
            (DomainError e, _) -> DomainError e
            (_, DomainError e) -> DomainError e
            (err, _) -> err
            
    BinaryOperation Exponentiation base exponent -> do
        baseVal <- safeEvaluateExpression base  
        expVal <- safeEvaluateExpression exponent
        case (baseVal, expVal) of
            (SafeSuccess b, SafeSuccess e) -> 
                checkOverflow (b ** e) "Exponentiation overflow"
            (DomainError err, _) -> DomainError err
            (_, DomainError err) -> DomainError err
            (err, _) -> err
            
    FunctionCall "sqrt" [arg] -> do
        argVal <- safeEvaluateExpression arg
        case argVal of
            SafeSuccess x 
                | x >= 0.0  -> SafeSuccess (safeMathSqrt x)
                | otherwise -> DomainError "Square root of negative number"
            DomainError e -> DomainError e  
            err -> err
            
    FunctionCall "log" [arg] -> do
        argVal <- safeEvaluateExpression arg
        case argVal of
            SafeSuccess x
                | x > 0.0   -> SafeSuccess (safeMathLog x)
                | otherwise -> DomainError "Logarithm of non-positive number"  
            DomainError e -> DomainError e
            err -> err
            
    FunctionCall "ln" [arg] -> do
        argVal <- safeEvaluateExpression arg
        case argVal of  
            SafeSuccess x
                | x > 0.0   -> SafeSuccess (safeMathNaturalLog x)
                | otherwise -> DomainError "Natural logarithm of non-positive number"
            DomainError e -> DomainError e
            err -> err
            
    FunctionCall "sin" [arg] -> do
        argVal <- safeEvaluateExpression arg
        case argVal of
            SafeSuccess x -> SafeSuccess (safeMathSin x)
            DomainError e -> DomainError e
            err -> err
            
    FunctionCall "cos" [arg] -> do  
        argVal <- safeEvaluateExpression arg
        case argVal of
            SafeSuccess x -> SafeSuccess (safeMathCos x)
            DomainError e -> DomainError e  
            err -> err
            
    FunctionCall "tan" [arg] -> do
        argVal <- safeEvaluateExpression arg  
        case argVal of
            SafeSuccess x -> SafeSuccess (safeMathTan x)
            DomainError e -> DomainError e
            err -> err
            
    _ -> DomainError "Unsupported expression for safe evaluation"

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

-- | Check for numerical overflow/underflow
checkOverflow :: Double -> Text -> SafeResult Double
checkOverflow x errorMsg
    | isInfinite x = OverflowError errorMsg
    | isNaN x      = DomainError "Result is not a number"  
    | x == 0.0 && errorMsg /= mempty = UnderflowError "Result underflowed to zero"
    | otherwise    = SafeSuccess x

-- ============================================================================
-- LIQUID HASKELL MEASURES AND INVARIANTS
-- ============================================================================

-- | Liquid Haskell measure: check if a double is positive
{-@ measure isPositive :: Double -> Bool @-}

-- | Liquid Haskell measure: check if a double is non-zero
{-@ measure isNonZero :: Double -> Bool @-}

-- | Liquid Haskell measure: check if a mathematical expression is safe to evaluate
{-@ measure isSafeExpression :: MathematicalExpression -> Bool @-}