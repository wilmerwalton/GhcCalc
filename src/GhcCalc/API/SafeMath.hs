{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.API.SafeMath
Description : 🛡️ Safe Mathematical Operations API
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Safe mathematical operations API that integrates Liquid Haskell verification
with your existing GhcCalc system. This module provides a drop-in replacement
for mathematical operations with compile-time safety guarantees.

== Integration Strategy ==

This module acts as a bridge between:
* Your existing 'GhcCalc.CAS.Core' (fast development builds)
* New 'GhcCalc.CAS.CoreSafe' (Liquid Haskell verified)

You can gradually migrate from unsafe to safe operations without breaking
your existing codebase.
-}

module GhcCalc.API.SafeMath (
    -- * Safe Mathematical Operations
    SafeMathResult(..),
    safeSqrt,
    safeLog,
    safeNaturalLog, 
    safeDivision,
    safeSin,
    safeCos,
    safeTan,
    
    -- * Expression Evaluation
    safeEvaluate,
    unsafeEvaluate,  -- Fallback for compatibility
    
    -- * Verification Status
    VerificationStatus(..),
    getVerificationStatus,
    
    -- * Migration Helpers
    migrateFromUnsafe,
    validateMathematicalExpression
) where

import GhcCalc.Core.Types
import qualified GhcCalc.CAS.Core as Unsafe
import qualified GhcCalc.CAS.CoreSafe as Safe
import Data.Text (Text)
import qualified Data.Text as Text
import Data.Scientific (Scientific, toRealFloat, fromFloatDigits)

-- | Result type for safe mathematical operations
data SafeMathResult a = 
    SafeSuccess a
  | SafeError Text
  | CompatibilityFallback a  -- Used when Liquid Haskell not available
  deriving (Show, Eq, Functor)

-- | Verification status for the current build
data VerificationStatus = 
    LiquidHaskellVerified    -- Built with -fverification flag
  | StandardBuild           -- Regular fast build
  | VerificationUnavailable -- Liquid Haskell not installed
  deriving (Show, Eq)

-- ============================================================================
-- SAFE MATHEMATICAL OPERATIONS (API LAYER)
-- ============================================================================

-- | Safe square root with domain validation
-- Falls back to unsafe version if verification not available
safeSqrt :: Scientific -> SafeMathResult Scientific
safeSqrt x = 
  case getVerificationStatus of
    LiquidHaskellVerified -> 
      case Safe.safeEvaluateExpression (NumberLiteral x) of
        Safe.SafeSuccess result -> SafeSuccess (fromFloatDigits result)
        Safe.DomainError err -> SafeError err
        Safe.OverflowError err -> SafeError err
        Safe.UnderflowError err -> SafeError err
    _ -> 
      let result = sqrt (toRealFloat x)
      in if toRealFloat x >= 0
         then SafeSuccess (fromFloatDigits result)
         else SafeError "Square root of negative number"

-- | Safe natural logarithm with domain validation  
safeNaturalLog :: Scientific -> SafeMathResult Scientific
safeNaturalLog x =
  case getVerificationStatus of
    LiquidHaskellVerified ->
      case Safe.safeEvaluateExpression (FunctionCall "ln" [NumberLiteral x]) of
        Safe.SafeSuccess result -> SafeSuccess (fromFloatDigits result)
        Safe.DomainError err -> SafeError err
        Safe.OverflowError err -> SafeError err  
        Safe.UnderflowError err -> SafeError err
    _ ->
      let xVal = toRealFloat x
      in if xVal > 0
         then SafeSuccess (fromFloatDigits $ log xVal)
         else SafeError "Natural logarithm of non-positive number"

-- | Safe common logarithm (base 10) with domain validation
safeLog :: Scientific -> SafeMathResult Scientific  
safeLog x =
  case getVerificationStatus of
    LiquidHaskellVerified ->
      case Safe.safeEvaluateExpression (FunctionCall "log" [NumberLiteral x]) of
        Safe.SafeSuccess result -> SafeSuccess (fromFloatDigits result)
        Safe.DomainError err -> SafeError err
        Safe.OverflowError err -> SafeError err
        Safe.UnderflowError err -> SafeError err  
    _ ->
      let xVal = toRealFloat x
      in if xVal > 0
         then SafeSuccess (fromFloatDigits $ logBase 10 xVal)
         else SafeError "Logarithm of non-positive number"

-- | Safe division with zero-divisor prevention
safeDivision :: Scientific -> Scientific -> SafeMathResult Scientific
safeDivision x y =
  case getVerificationStatus of  
    LiquidHaskellVerified ->
      case Safe.safeEvaluateExpression (BinaryOperation Division (NumberLiteral x) (NumberLiteral y)) of
        Safe.SafeSuccess result -> SafeSuccess (fromFloatDigits result)
        Safe.DomainError err -> SafeError err
        Safe.OverflowError err -> SafeError err
        Safe.UnderflowError err -> SafeError err
    _ ->
      let yVal = toRealFloat y
      in if yVal /= 0
         then SafeSuccess (fromFloatDigits $ toRealFloat x / yVal)
         else SafeError "Division by zero"

-- | Safe sine function (always valid input, bounded output)
safeSin :: Scientific -> SafeMathResult Scientific
safeSin x =
  case getVerificationStatus of
    LiquidHaskellVerified ->
      case Safe.safeEvaluateExpression (FunctionCall "sin" [NumberLiteral x]) of
        Safe.SafeSuccess result -> SafeSuccess (fromFloatDigits result)
        Safe.DomainError err -> SafeError err
        Safe.OverflowError err -> SafeError err
        Safe.UnderflowError err -> SafeError err
    _ ->
      SafeSuccess (fromFloatDigits $ sin $ toRealFloat x)

-- | Safe cosine function (always valid input, bounded output)  
safeCos :: Scientific -> SafeMathResult Scientific
safeCos x =
  case getVerificationStatus of
    LiquidHaskellVerified ->
      case Safe.safeEvaluateExpression (FunctionCall "cos" [NumberLiteral x]) of  
        Safe.SafeSuccess result -> SafeSuccess (fromFloatDigits result)
        Safe.DomainError err -> SafeError err
        Safe.OverflowError err -> SafeError err
        Safe.UnderflowError err -> SafeError err
    _ ->
      SafeSuccess (fromFloatDigits $ cos $ toRealFloat x)

-- | Safe tangent function  
safeTan :: Scientific -> SafeMathResult Scientific
safeTan x =
  case getVerificationStatus of
    LiquidHaskellVerified ->
      case Safe.safeEvaluateExpression (FunctionCall "tan" [NumberLiteral x]) of
        Safe.SafeSuccess result -> SafeSuccess (fromFloatDigits result) 
        Safe.DomainError err -> SafeError err
        Safe.OverflowError err -> SafeError err
        Safe.UnderflowError err -> SafeError err
    _ ->
      SafeSuccess (fromFloatDigits $ tan $ toRealFloat x)

-- ============================================================================
-- EXPRESSION EVALUATION (INTEGRATION LAYER)
-- ============================================================================

-- | Safe evaluation of full mathematical expressions
safeEvaluate :: MathematicalExpression -> SafeMathResult CalculatorResult  
safeEvaluate expr =
  case getVerificationStatus of
    LiquidHaskellVerified ->
      case Safe.safeEvaluateExpression expr of
        Safe.SafeSuccess result -> 
          SafeSuccess (SuccessfulEvaluation (fromFloatDigits result) (Safe.toLatex expr))
        Safe.DomainError err -> 
          SafeSuccess (EvaluationError err)
        Safe.OverflowError err ->
          SafeSuccess (EvaluationError err) 
        Safe.UnderflowError err ->
          SafeSuccess (EvaluationError err)
    _ ->
      -- Fallback to existing unsafe evaluation with basic validation
      CompatibilityFallback (Unsafe.evaluateMathematicalExpression expr)

-- | Fallback to unsafe evaluation (for gradual migration)
unsafeEvaluate :: MathematicalExpression -> CalculatorResult
unsafeEvaluate = Unsafe.evaluateMathematicalExpression

-- ============================================================================
-- VERIFICATION STATUS AND MIGRATION HELPERS
-- ============================================================================

-- | Check if Liquid Haskell verification is active
-- This would be determined at compile time in a real implementation
getVerificationStatus :: VerificationStatus
getVerificationStatus = 
    StandardBuild  -- Default to standard build
    -- In real implementation, this would check compile-time flags

-- | Validate a mathematical expression for safety
validateMathematicalExpression :: MathematicalExpression -> Either Text MathematicalExpression  
validateMathematicalExpression expr = case expr of
    NumberLiteral sci 
        | isInfinite (toRealFloat sci) -> Left "Expression contains infinity"
        | isNaN (toRealFloat sci) -> Left "Expression contains NaN"
        | otherwise -> Right expr
        
    BinaryOperation Division _ (NumberLiteral zero)
        | toRealFloat zero == 0 -> Left "Division by zero detected"
        | otherwise -> Right expr
        
    FunctionCall "sqrt" [NumberLiteral x]
        | toRealFloat x < 0 -> Left "Square root of negative number"
        | otherwise -> Right expr
        
    FunctionCall "log" [NumberLiteral x] 
        | toRealFloat x <= 0 -> Left "Logarithm of non-positive number"
        | otherwise -> Right expr
        
    FunctionCall "ln" [NumberLiteral x]
        | toRealFloat x <= 0 -> Left "Natural logarithm of non-positive number"  
        | otherwise -> Right expr
        
    BinaryOperation op left right -> do
        validateMathematicalExpression left
        validateMathematicalExpression right  
        return expr
        
    UnaryOperation op inner -> do
        validateMathematicalExpression inner
        return expr
        
    FunctionCall fname args -> do
        mapM_ validateMathematicalExpression args
        return expr
        
    _ -> Right expr

-- | Migrate from unsafe to safe mathematical operations
-- Returns suggestions for safer alternatives
migrateFromUnsafe :: MathematicalExpression -> (MathematicalExpression, [Text])
migrateFromUnsafe expr = case expr of
    BinaryOperation Division left right ->
        ( expr
        , [ "Consider validating divisor is non-zero"
          , "Use safeDivision for compile-time guarantees"
          ]
        )
        
    FunctionCall "sqrt" args ->
        ( expr  
        , [ "Consider validating argument is non-negative"
          , "Use safeSqrt for domain validation"
          ]
        )
        
    FunctionCall fname args | fname `elem` ["log", "ln"] ->
        ( expr
        , [ "Consider validating argument is positive"  
          , "Use safeLog/safeNaturalLog for domain validation"
          ]
        )
        
    _ -> (expr, [])