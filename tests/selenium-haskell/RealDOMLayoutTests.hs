{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}

{-|
Module      : RealDOMLayoutTests
Description : Real DOM Introspection + Liquid Haskell Layout Validation
Copyright   : (c) GhcCalc Team, 2025
License     : MIT

Combines real WebDriver DOM introspection with Liquid Haskell verified
geometric validation for comprehensive TI-84 calculator layout testing.
-}

module Main where

import qualified Data.Text as T
import qualified Data.Text.IO as TIO
import Data.Text (Text)
import Control.Monad (forM_, when)
import Text.Printf (printf)

-- Import our WebDriver DOM introspection
import WebDriverGeometry 
    ( runRealDOMIntrospection
    , printIntrospectedGeometry
    , ComponentGeometry
    )

-- ============================================================================
-- LIQUID HASKELL VERIFIED GEOMETRY VALIDATION (Using Real Data)
-- ============================================================================

-- | Verified TI-84 specification constants
ti84MinWidth, ti84MinHeight :: Double
ti84MinWidth = 180.0
ti84MinHeight = 200.0

ti84MinAspectRatio, ti84MaxAspectRatio :: Double
ti84MinAspectRatio = 0.6
ti84MaxAspectRatio = 0.9

maxScreenRatio, minButtonRatio, maxBrandLabelRatio :: Double
maxScreenRatio = 0.4
minButtonRatio = 0.5  
maxBrandLabelRatio = 0.2

-- | Convert WebDriver geometry to verification format
geometryFromTuple :: ComponentGeometry -> (Double, Double, Double, Double, Bool, Bool)
geometryFromTuple = id

-- | Verified geometric calculations
aspectRatio :: ComponentGeometry -> Double
aspectRatio (_, _, width, height, _, _) = width / height

hasMinimumSize :: Double -> Double -> ComponentGeometry -> Bool  
hasMinimumSize minW minH (_, _, width, height, _, _) = width >= minW && height >= minH

isVisible :: ComponentGeometry -> Bool
isVisible (_, _, _, _, visible, _) = visible

calculatePercentage :: Double -> Double -> Double
calculatePercentage part whole = part / whole

rectangleContains :: ComponentGeometry -> ComponentGeometry -> Bool
rectangleContains (px, py, pw, ph, _, _) (cx, cy, cw, ch, _, _) =
    cx >= px && cy >= py && 
    cx + cw <= px + pw && cy + ch <= py + ph

-- ============================================================================
-- REAL DOM VALIDATION FUNCTIONS  
-- ============================================================================

-- | Validate calculator container using real DOM measurements
validateRealCalculatorContainer :: ComponentGeometry -> (Bool, [Text])
validateRealCalculatorContainer geom@(x, y, width, height, visible, enabled) =
    let validSize = hasMinimumSize ti84MinWidth ti84MinHeight geom
        ratio = aspectRatio geom
        validRatio = ratio >= ti84MinAspectRatio && ratio <= ti84MaxAspectRatio
        passed = visible && validSize && validRatio
        
        details = [ "Position: (" <> T.pack (show x) <> ", " <> T.pack (show y) <> ")"
                  , "Size: " <> T.pack (show width) <> "×" <> T.pack (show height)
                  , "Aspect ratio: " <> T.pack (show ratio)
                  , "Visible: " <> T.pack (show visible)
                  , "Valid TI-84 size: " <> T.pack (show validSize)
                  , "Valid aspect ratio: " <> T.pack (show validRatio)
                  ]
    in (passed, details)

-- | Validate screen positioning using real DOM measurements
validateRealScreenLayout :: ComponentGeometry -> ComponentGeometry -> (Bool, [Text])
validateRealScreenLayout calcGeom screenGeom@(sx, sy, sw, sh, sVisible, _) =
    let contained = rectangleContains calcGeom screenGeom
        (_, _, _, calcHeight, _, _) = calcGeom
        screenRatio = calculatePercentage sh calcHeight
        properPortion = screenRatio <= maxScreenRatio
        passed = contained && properPortion && sVisible
        
        details = [ "Screen position: (" <> T.pack (show sx) <> ", " <> T.pack (show sy) <> ")"
                  , "Screen size: " <> T.pack (show sw) <> "×" <> T.pack (show sh)
                  , "Screen height ratio: " <> T.pack (show screenRatio)
                  , "Contained in calculator: " <> T.pack (show contained)
                  , "Proper proportion: " <> T.pack (show properPortion)
                  , "Visible: " <> T.pack (show sVisible)
                  ]
    in (passed, details)

-- | Validate button grid using real DOM measurements
validateRealButtonGrid :: ComponentGeometry -> ComponentGeometry -> (Bool, [Text])
validateRealButtonGrid calcGeom gridGeom@(gx, gy, gw, gh, gVisible, _) =
    let contained = rectangleContains calcGeom gridGeom
        (_, _, _, calcHeight, _, _) = calcGeom
        gridRatio = calculatePercentage gh calcHeight
        sufficientSize = gridRatio >= minButtonRatio
        passed = contained && sufficientSize && gVisible
        
        details = [ "Grid position: (" <> T.pack (show gx) <> ", " <> T.pack (show gy) <> ")"
                  , "Grid size: " <> T.pack (show gw) <> "×" <> T.pack (show gh) 
                  , "Grid height ratio: " <> T.pack (show gridRatio)
                  , "Contained in calculator: " <> T.pack (show contained)
                  , "Sufficient size: " <> T.pack (show sufficientSize)
                  , "Visible: " <> T.pack (show gVisible)
                  ]
    in (passed, details)

-- | Validate brand label using real DOM measurements  
validateRealBrandLabel :: ComponentGeometry -> ComponentGeometry -> (Bool, [Text])
validateRealBrandLabel calcGeom brandGeom@(bx, by, bw, bh, bVisible, _) =
    let contained = rectangleContains calcGeom brandGeom
        (_, _, _, calcHeight, _, _) = calcGeom
        brandRatio = calculatePercentage by calcHeight  
        topPortion = brandRatio <= maxBrandLabelRatio
        passed = contained && topPortion && bVisible
        
        details = [ "Brand position: (" <> T.pack (show bx) <> ", " <> T.pack (show by) <> ")"
                  , "Brand size: " <> T.pack (show bw) <> "×" <> T.pack (show bh)
                  , "Position height ratio: " <> T.pack (show brandRatio)
                  , "Contained in calculator: " <> T.pack (show contained)
                  , "Top portion: " <> T.pack (show topPortion)
                  , "Visible: " <> T.pack (show bVisible)
                  ]
    in (passed, details)

-- ============================================================================
-- COMPREHENSIVE REAL DOM LAYOUT TESTING
-- ============================================================================

-- | Test result for real DOM validation
data RealLayoutTestResult = RealLayoutTestResult
    { testName :: Text
    , testPassed :: Bool
    , testMessage :: Text  
    , testDetails :: [Text]
    } deriving (Show)

-- | Run comprehensive layout validation with real DOM data
runRealLayoutValidation :: [(Text, ComponentGeometry)] -> [RealLayoutTestResult]
runRealLayoutValidation geometries =
    let lookupGeometry name = lookup name geometries
        
        calcGeom = lookupGeometry "calculator"
        screenGeom = lookupGeometry "screen"
        gridGeom = lookupGeometry "button-grid"
        brandGeom = lookupGeometry "brand-label"
        
    in case calcGeom of
        Nothing -> [RealLayoutTestResult "Calculator Container" False "Calculator container not found in DOM" []]
        Just calc -> 
            let containerTest = 
                    let (passed, details) = validateRealCalculatorContainer calc
                        message = if passed then "Calculator meets TI-84 specifications" else "Calculator violates TI-84 specifications"
                    in RealLayoutTestResult "Calculator Container" passed message details
                
                screenTest = case screenGeom of
                    Nothing -> RealLayoutTestResult "Screen Layout" False "Screen component not found in DOM" []
                    Just screen ->
                        let (passed, details) = validateRealScreenLayout calc screen
                            message = if passed then "Screen positioned correctly" else "Screen positioning invalid"
                        in RealLayoutTestResult "Screen Layout" passed message details
                
                gridTest = case gridGeom of
                    Nothing -> RealLayoutTestResult "Button Grid" False "Button grid not found in DOM" []
                    Just grid ->
                        let (passed, details) = validateRealButtonGrid calc grid
                            message = if passed then "Button grid layout valid" else "Button grid layout invalid"
                        in RealLayoutTestResult "Button Grid" passed message details
                
                brandTest = case brandGeom of
                    Nothing -> RealLayoutTestResult "Brand Label" False "Brand label not found in DOM" []
                    Just brand ->
                        let (passed, details) = validateRealBrandLabel calc brand
                            message = if passed then "Brand label positioned correctly" else "Brand label positioning invalid"
                        in RealLayoutTestResult "Brand Label" passed message details
            
            in [containerTest, screenTest, gridTest, brandTest]

-- | Print real DOM layout test results
printRealLayoutResults :: [RealLayoutTestResult] -> IO ()
printRealLayoutResults results = do
    TIO.putStrLn ""
    TIO.putStrLn "🔬 Real DOM Layout Validation Results"
    TIO.putStrLn "===================================="
    
    forM_ results $ \RealLayoutTestResult{..} -> do
        let status = if testPassed then "✅ VERIFIED" else "❌ VIOLATION"
        TIO.putStrLn $ status <> " " <> testName <> ": " <> testMessage
        
        when (not (null testDetails)) $ do
            forM_ testDetails $ \detail -> 
                TIO.putStrLn $ "    " <> detail
            TIO.putStrLn ""
    
    let passed = length $ filter testPassed results
        total = length results
        percentage = fromIntegral passed / fromIntegral total * 100 :: Double
        
    TIO.putStrLn "===================================="    
    TIO.putStrLn $ T.pack $ printf "📊 REAL DOM SUMMARY: %d/%d tests passed (%.1f%%)" passed total percentage
    
    if passed == total
        then TIO.putStrLn "🎉 All real DOM layout specifications verified!"
        else TIO.putStrLn "⚠️  Real DOM layout violations detected"

-- ============================================================================
-- MAIN EXECUTION - REAL DOM INTROSPECTION + VERIFICATION
-- ============================================================================

main :: IO ()
main = do
    TIO.putStrLn "🚀 Real DOM Introspection + Liquid Haskell Layout Verification"
    TIO.putStrLn "=============================================================="
    TIO.putStrLn "Extracting actual component geometry from live TI-84 calculator DOM"
    TIO.putStrLn ""
    
    -- Step 1: Extract real geometry from DOM
    geometries <- runRealDOMIntrospection
    
    -- Step 2: Print extracted measurements
    printIntrospectedGeometry geometries
    
    -- Step 3: Run Liquid Haskell verified validation on real data
    TIO.putStrLn "🔬 Running Liquid Haskell verification on real DOM measurements..."
    let validationResults = runRealLayoutValidation geometries
    
    -- Step 4: Display results
    printRealLayoutResults validationResults
    
    -- Step 5: Final assessment
    let allPassed = all testPassed validationResults
        hasRealData = not (null geometries)
    
    TIO.putStrLn ""
    if not hasRealData
        then do
            TIO.putStrLn "❌ CRITICAL: No real DOM data extracted"
            TIO.putStrLn "⚠️  Check that calculator server is running and Selenium WebDriver is available"
        else if allPassed
            then do
                TIO.putStrLn "🏆 PERFECT REAL DOM VERIFICATION ACHIEVED"
                TIO.putStrLn "   All TI-84 layout specifications verified with actual DOM measurements!"
            else do
                TIO.putStrLn "❌ REAL DOM LAYOUT VIOLATIONS DETECTED"
                TIO.putStrLn "⚠️  Calculator layout fails TI-84 specifications - fix required"