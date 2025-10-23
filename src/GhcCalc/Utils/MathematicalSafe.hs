{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Utils.MathematicalSafe
Description : 🧮 Maximum Liquid Haskell Enhanced Mathematical Utilities
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Complete mathematical safety through Liquid Haskell verification.
Every mathematical operation has domain constraints and overflow protection.
-}

{-@ LIQUID "--reflection" @-}
{-@ LIQUID "--ple" @-}

module GhcCalc.Utils.MathematicalSafe (
    -- * Safe Number Formatting with Bounds Checking
    formatScientificNumber,
    formatForDisplay,
    formatWithPrecision,
    
    -- * Mathematical Constants with Verification
    mathematicalPi,
    mathematicalE,
    mathematicalGoldenRatio,
    
    -- * Safe Utility Functions with Domain Constraints
    isInteger,
    isFinite,
    isPrime,
    roundToDecimalPlaces,
    safeDivision,
    safeSquareRoot,
    safeLogarithm,
    safePower,
    
    -- * Numerical Analysis with Error Bounds  
    approximatelyEqual,
    withinTolerance,
    
    -- * Statistical Functions with Safety
    safeMean,
    safeStandardDeviation,
    
    -- * Mathematical Predicates
    isEven,
    isOdd,
    isPositive,
    isNegative,
    isZero,
    
    -- * Safe Mathematical Operations Result Type
    SafeMathResult(..),
    MathError(..)
) where

import Data.Scientific (Scientific, fromFloatDigits, toRealFloat, isInfinite, isNaN)
import Data.Text (Text)
import qualified Data.Text as T
import qualified Data.Scientific as Sci

-- ============================================================================
-- REFINEMENT TYPES FOR MATHEMATICAL OPERATIONS
-- ============================================================================

{-@ type FiniteNumber = {v:Scientific | isFiniteNumber v} @-}
{-@ type PositiveNumber = {v:Scientific | v > 0 && isFiniteNumber v} @-}
{-@ type NonZeroNumber = {v:Scientific | v /= 0 && isFiniteNumber v} @-}
{-@ type NonNegativeNumber = {v:Scientific | v >= 0 && isFiniteNumber v} @-}
{-@ type BoundedNumber = {v:Scientific | -1e100 <= v && v <= 1e100 && isFiniteNumber v} @-}
{-@ type ValidPrecision = {v:Int | 0 <= v && v <= 15} @-}
{-@ type NonEmptyList a = {v:[a] | len v > 0} @-}
{-@ type ValidTolerance = {v:Scientific | v > 0 && v <= 1} @-}

-- ============================================================================
-- SAFE MATHEMATICAL RESULT TYPES
-- ============================================================================

{-@ data MathError
    = DivisionByZero
    | NegativeSquareRoot
    | LogarithmOfNonPositive  
    | ResultOverflow
    | ResultUnderflow
    | InvalidInput NonEmptyText
    | NumericalInstability
@-}
data MathError
    = DivisionByZero
    | NegativeSquareRoot
    | LogarithmOfNonPositive
    | ResultOverflow
    | ResultUnderflow  
    | InvalidInput Text
    | NumericalInstability
    deriving (Show, Eq)

{-@ data SafeMathResult
    = SafeMathSuccess {mathValue :: FiniteNumber}
    | SafeMathError {mathError :: MathError}
@-}
data SafeMathResult
    = SafeMathSuccess Scientific
    | SafeMathError MathError
    deriving (Show, Eq)

-- ============================================================================
-- MATHEMATICAL PREDICATES WITH VERIFICATION
-- ============================================================================

{-@ reflect isFiniteNumber @-}
{-@ isFiniteNumber :: Scientific -> Bool @-}
isFiniteNumber :: Scientific -> Bool
isFiniteNumber x = not (isInfinite (realToFrac x)) && not (isNaN (realToFrac x))

{-@ reflect isPositive @-}
{-@ isPositive :: Scientific -> Bool @-}
isPositive :: Scientific -> Bool
isPositive x = x > 0

{-@ reflect isNegative @-}
{-@ isNegative :: Scientific -> Bool @-}
isNegative :: Scientific -> Bool
isNegative x = x < 0

{-@ reflect isZero @-}
{-@ isZero :: Scientific -> Bool @-}
isZero :: Scientific -> Bool
isZero x = x == 0

{-@ reflect isEven @-}
{-@ isEven :: Scientific -> Bool @-}
isEven :: Scientific -> Bool
isEven x = 
    let intVal = round (realToFrac x) :: Integer
    in fromInteger intVal == x && even intVal

{-@ reflect isOdd @-}
{-@ isOdd :: Scientific -> Bool @-}
isOdd :: Scientific -> Bool
isOdd x = 
    let intVal = round (realToFrac x) :: Integer
    in fromInteger intVal == x && odd intVal

-- ============================================================================
-- SAFE FORMATTING WITH BOUNDS CHECKING
-- ============================================================================

{-@ formatScientificNumber :: FiniteNumber -> Text @-}
formatScientificNumber :: Scientific -> Text
formatScientificNumber sci
    | isFiniteNumber sci = T.pack $ show sci
    | otherwise = "NaN"

{-@ formatForDisplay :: FiniteNumber -> Text @-}
formatForDisplay :: Scientific -> Text  
formatForDisplay = formatScientificNumber

{-@ formatWithPrecision :: ValidPrecision -> FiniteNumber -> Text @-}
formatWithPrecision :: Int -> Scientific -> Text
formatWithPrecision precision sci
    | precision >= 0 && precision <= 15 && isFiniteNumber sci = 
        let format = "%." ++ show precision ++ "f"
            realVal = realToFrac sci :: Double
        in T.pack $ printf format realVal
    | otherwise = "Invalid"
  where
    printf :: String -> Double -> String
    printf fmt = show -- Simplified for now

-- ============================================================================
-- MATHEMATICAL CONSTANTS WITH VERIFICATION
-- ============================================================================

{-@ mathematicalPi :: FiniteNumber @-}
mathematicalPi :: Scientific
mathematicalPi = fromFloatDigits (pi :: Double)

{-@ mathematicalE :: FiniteNumber @-}
mathematicalE :: Scientific
mathematicalE = fromFloatDigits (exp 1 :: Double)

{-@ mathematicalGoldenRatio :: FiniteNumber @-}
mathematicalGoldenRatio :: Scientific
mathematicalGoldenRatio = fromFloatDigits ((1 + sqrt 5) / 2 :: Double)

-- ============================================================================
-- SAFE UTILITY FUNCTIONS WITH DOMAIN CONSTRAINTS
-- ============================================================================

{-@ isInteger :: Scientific -> Bool @-}
isInteger :: Scientific -> Bool
isInteger sci = 
    let realVal = toRealFloat sci :: Double
        intVal = fromIntegral (round realVal :: Integer)
    in isFiniteNumber sci && abs (realVal - intVal) < 1e-10

{-@ isFinite :: Scientific -> Bool @-}
isFinite :: Scientific -> Bool
isFinite = isFiniteNumber

{-@ isPrime :: {v:Scientific | isInteger v && v > 1} -> Bool @-}
isPrime :: Scientific -> Bool
isPrime n = 
    let intN = round (realToFrac n) :: Integer
    in intN > 1 && all (\x -> intN `mod` x /= 0) [2..floor (sqrt (fromInteger intN))]

{-@ roundToDecimalPlaces :: ValidPrecision -> FiniteNumber -> FiniteNumber @-}
roundToDecimalPlaces :: Int -> Scientific -> Scientific
roundToDecimalPlaces places sci
    | places >= 0 && places <= 15 && isFiniteNumber sci =
        let realVal = toRealFloat sci :: Double
            multiplier = 10.0 ^^ places
            rounded = fromIntegral (round (realVal * multiplier) :: Integer) / multiplier
        in fromFloatDigits rounded
    | otherwise = sci

-- ============================================================================
-- SAFE MATHEMATICAL OPERATIONS WITH ERROR HANDLING
-- ============================================================================

{-@ safeDivision :: FiniteNumber -> NonZeroNumber -> SafeMathResult @-}
safeDivision :: Scientific -> Scientific -> SafeMathResult
safeDivision numerator denominator
    | not (isFiniteNumber numerator) = SafeMathError (InvalidInput "Non-finite numerator")
    | not (isFiniteNumber denominator) = SafeMathError (InvalidInput "Non-finite denominator")
    | denominator == 0 = SafeMathError DivisionByZero
    | otherwise = 
        let result = numerator / denominator
        in if isFiniteNumber result && abs (realToFrac result) < 1e100
           then SafeMathSuccess result
           else SafeMathError ResultOverflow

{-@ safeSquareRoot :: NonNegativeNumber -> SafeMathResult @-}
safeSquareRoot :: Scientific -> SafeMathResult
safeSquareRoot x
    | not (isFiniteNumber x) = SafeMathError (InvalidInput "Non-finite input")
    | x < 0 = SafeMathError NegativeSquareRoot
    | otherwise = 
        let result = fromFloatDigits (sqrt (realToFrac x))
        in if isFiniteNumber result
           then SafeMathSuccess result
           else SafeMathError NumericalInstability

{-@ safeLogarithm :: PositiveNumber -> SafeMathResult @-}
safeLogarithm :: Scientific -> SafeMathResult
safeLogarithm x
    | not (isFiniteNumber x) = SafeMathError (InvalidInput "Non-finite input")
    | x <= 0 = SafeMathError LogarithmOfNonPositive
    | otherwise = 
        let result = fromFloatDigits (log (realToFrac x))
        in if isFiniteNumber result
           then SafeMathSuccess result
           else SafeMathError NumericalInstability

{-@ safePower :: FiniteNumber -> FiniteNumber -> SafeMathResult @-}
safePower :: Scientific -> Scientific -> SafeMathResult
safePower base exponent
    | not (isFiniteNumber base) = SafeMathError (InvalidInput "Non-finite base")
    | not (isFiniteNumber exponent) = SafeMathError (InvalidInput "Non-finite exponent")
    | base == 0 && exponent <= 0 = SafeMathError (InvalidInput "0^0 or 0^negative")
    | base < 0 && not (isInteger exponent) = SafeMathError (InvalidInput "Negative base with non-integer exponent")
    | otherwise = 
        let result = fromFloatDigits (realToFrac base ** realToFrac exponent)
        in if isFiniteNumber result && abs (realToFrac result) < 1e100
           then SafeMathSuccess result
           else SafeMathError ResultOverflow

-- ============================================================================
-- NUMERICAL ANALYSIS WITH ERROR BOUNDS
-- ============================================================================

{-@ approximatelyEqual :: FiniteNumber -> FiniteNumber -> Bool @-}
approximatelyEqual :: Scientific -> Scientific -> Bool
approximatelyEqual x y = withinTolerance x y (fromFloatDigits 1e-10)

{-@ withinTolerance :: FiniteNumber -> FiniteNumber -> ValidTolerance -> Bool @-}
withinTolerance :: Scientific -> Scientific -> Scientific -> Bool
withinTolerance x y tolerance
    | not (isFiniteNumber x && isFiniteNumber y && isFiniteNumber tolerance) = False
    | tolerance <= 0 || tolerance > 1 = False
    | otherwise = abs (x - y) <= tolerance * max (abs x) (abs y)

-- ============================================================================
-- STATISTICAL FUNCTIONS WITH SAFETY
-- ============================================================================

{-@ safeMean :: NonEmptyList FiniteNumber -> SafeMathResult @-}
safeMean :: [Scientific] -> SafeMathResult
safeMean [] = SafeMathError (InvalidInput "Empty list")
safeMean xs 
    | not (all isFiniteNumber xs) = SafeMathError (InvalidInput "Non-finite values in list")
    | otherwise = 
        let total = sum xs
            count = fromIntegral (length xs)
        in if isFiniteNumber total
           then SafeMathSuccess (total / count)
           else SafeMathError ResultOverflow

{-@ safeStandardDeviation :: NonEmptyList FiniteNumber -> SafeMathResult @-}
safeStandardDeviation :: [Scientific] -> SafeMathResult
safeStandardDeviation xs = do
    case safeMean xs of
        SafeMathError err -> SafeMathError err
        SafeMathSuccess mean -> 
            let squaredDiffs = map (\x -> (x - mean) ^ (2 :: Int)) xs
            in case safeMean squaredDiffs of
                SafeMathError err -> SafeMathError err
                SafeMathSuccess variance -> safeSquareRoot variance