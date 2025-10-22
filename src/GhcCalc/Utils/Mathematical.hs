{-# LANGUAGE QuasiQuotes #-}
{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Utils.Mathematical
Description : 🧮 Mathematical Utility Functions
Copyright   : (c) GhcCalc Project, 2024
License     : MIT
Maintainer  : ghccalc@example.com

Beautiful mathematical utilities following our covenant.
-}

module GhcCalc.Utils.Mathematical (
    -- * Number Formatting
    formatScientificNumber,
    formatForDisplay,
    
    -- * Mathematical Constants  
    mathematicalPi,
    mathematicalE,
    
    -- * Utility Functions
    isInteger,
    roundToDecimalPlaces
) where

import Data.Scientific (Scientific, fromFloatDigits, toRealFloat)
import Data.Text (Text)
import qualified Data.Text as Text

-- | Format scientific numbers for display
formatScientificNumber :: Scientific -> Text
formatScientificNumber sci = Text.pack $ show sci

-- | Format numbers for calculator display
formatForDisplay :: Scientific -> Text  
formatForDisplay = formatScientificNumber

-- | Mathematical constant π
mathematicalPi :: Scientific
mathematicalPi = fromFloatDigits (pi :: Double)

-- | Mathematical constant e
mathematicalE :: Scientific
mathematicalE = fromFloatDigits (exp 1 :: Double)

-- | Check if a scientific number represents an integer
isInteger :: Scientific -> Bool
isInteger sci = 
    let realVal = toRealFloat sci :: Double
        intVal = fromIntegral (round realVal :: Integer)
    in abs (realVal - intVal) < 1e-10

-- | Round to specified decimal places
roundToDecimalPlaces :: Int -> Scientific -> Scientific
roundToDecimalPlaces places sci =
    let realVal = toRealFloat sci :: Double
        multiplier = 10.0 ^ places
        rounded = fromIntegral (round (realVal * multiplier) :: Integer) / multiplier
    in fromFloatDigits rounded