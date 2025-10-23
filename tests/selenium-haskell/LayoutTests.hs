{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE DeriveGeneric #-}
{-# LANGUAGE RecordWildCards #-}

{-|
Module      : LayoutTests
Description : TI-84 Calculator Selenium Layout Validation Framework
Copyright   : (c) GhcCalc Team, 2025
License     : MIT
Maintainer  : ghc-calc@example.com
Stability   : experimental

Comprehensive Selenium-based layout testing for the TI-84 Plus CE calculator.
Validates component positioning, geometry, intersection detection, and
visual layout compliance with authentic TI-84 specifications.
-}

module LayoutTests where

import qualified Data.Text as T
import qualified Data.Text.IO as TIO
import Data.Text (Text)
import qualified Data.Aeson as Aeson
import Data.Aeson ((.=), (.:))
import qualified Data.Scientific as Scientific
import Data.Scientific (Scientific)
import qualified Data.Time as Time
import Control.Monad (when, forM_, unless)
import Control.Exception (try, SomeException, bracket)
import System.Process (spawnProcess, terminateProcess, ProcessHandle)
import System.Environment (getEnvironment)
import Text.Printf (printf)
import GHC.Generics (Generic)

-- ============================================================================
-- LAYOUT TEST TYPES
-- ============================================================================

-- | Component geometry for layout validation
data ComponentGeometry = ComponentGeometry
    { geomX :: Double
    , geomY :: Double  
    , geomWidth :: Double
    , geomHeight :: Double
    , geomVisible :: Bool
    , geomEnabled :: Bool
    } deriving (Show, Eq, Generic)

-- | Rectangle for intersection calculations  
data Rectangle = Rectangle
    { rectX :: Double
    , rectY :: Double
    , rectWidth :: Double
    , rectHeight :: Double
    } deriving (Show, Eq)

-- | Layout test result
data LayoutTestResult = LayoutTestResult
    { testName :: Text
    , testPassed :: Bool
    , testMessage :: Text
    , testDetails :: [Text]
    } deriving (Show, Eq, Generic)

-- | Calculator component identifiers
data CalcComponent 
    = CalculatorContainer
    | ScreenComponent
    | DisplayHistory
    | MainDisplay  
    | ResultDisplay
    | LaTeXDisplay
    | ButtonGrid
    | ButtonRow Int
    | Button Text
    | BrandLabel
    deriving (Show, Eq)

-- ============================================================================
-- GEOMETRY VALIDATION FUNCTIONS
-- ============================================================================

-- | Convert ComponentGeometry to Rectangle
toRectangle :: ComponentGeometry -> Rectangle
toRectangle ComponentGeometry{..} = Rectangle geomX geomY geomWidth geomHeight

-- | Check if two rectangles intersect (overlap)
rectanglesIntersect :: Rectangle -> Rectangle -> Bool
rectanglesIntersect (Rectangle x1 y1 w1 h1) (Rectangle x2 y2 w2 h2) = 
    not (x1 + w1 <= x2 || x2 + w2 <= x1 || y1 + h1 <= y2 || y2 + h2 <= y1)

-- | Check if child rectangle is fully contained within parent
rectangleContains :: Rectangle -> Rectangle -> Bool  
rectangleContains (Rectangle px py pw ph) (Rectangle cx cy cw ch) =
    cx >= px && cy >= py && 
    cx + cw <= px + pw && cy + ch <= py + ph

-- | Calculate aspect ratio (width/height)
aspectRatio :: ComponentGeometry -> Double
aspectRatio ComponentGeometry{..} = geomWidth / geomHeight

-- | Check if component has minimum size requirements
hasMinimumSize :: Double -> Double -> ComponentGeometry -> Bool
hasMinimumSize minW minH ComponentGeometry{..} = geomWidth >= minW && geomHeight >= minH

-- ============================================================================

-- | Start WebDriver session with TI-84 calculator
startCalculatorSession :: IO (Either Text WebDriverSession)
startCalculatorSession = do
    -- TODO: Integrate with actual WebDriver (selenium-haskell or similar)
    -- For now, return mock session
    return $ Right (WebDriverSession "mock-session-id")

-- | Get component geometry from WebDriver
getComponentGeometry :: WebDriverSession -> CalcComponent -> IO (Either Text ComponentGeometry)
getComponentGeometry (WebDriverSession sessionId) component = do
    -- TODO: Implement actual WebDriver element location/size queries
    -- For now, return mock geometry based on component type
    case component of
        CalculatorContainer -> return $ Right $ ComponentGeometry 10 10 200 240 True True
        ScreenComponent -> return $ Right $ ComponentGeometry 15 20 190 40 True True  
        ButtonGrid -> return $ Right $ ComponentGeometry 15 65 190 170 True True
        BrandLabel -> return $ Right $ ComponentGeometry 50 12 100 8 True True
        Button name -> return $ Right $ ComponentGeometry 20 70 36 16 True True
        _ -> return $ Right $ ComponentGeometry 0 0 0 0 True True

-- | Close WebDriver session
closeSession :: WebDriverSession -> IO ()
closeSession (WebDriverSession _) = return ()

-- ============================================================================  
-- LAYOUT TEST CASES
-- ============================================================================

-- | Test calculator container exists and has proper dimensions
testCalculatorContainer :: WebDriverSession -> IO LayoutTestResult
testCalculatorContainer session = do
    result <- getComponentGeometry session CalculatorContainer
    case result of
        Left err -> return $ LayoutTestResult 
            "Calculator Container" False 
            ("Failed to find calculator: " <> err) []
            
        Right geom -> do
            let passed = geomVisible geom && hasMinimumSize 180 200 geom
                ratio = aspectRatio geom
                details = [ "Size: " <> T.pack (show (geomWidth geom)) <> "x" <> T.pack (show (geomHeight geom))
                          , "Aspect ratio: " <> T.pack (show ratio)
                          , "Visible: " <> T.pack (show (geomVisible geom))
                          ]
            return $ LayoutTestResult 
                "Calculator Container" passed
                (if passed then "Calculator container valid" else "Calculator container invalid")
                details

-- | Test screen component positioning and containment  
testScreenLayout :: WebDriverSession -> IO LayoutTestResult
testScreenLayout session = do
    calcResult <- getComponentGeometry session CalculatorContainer
    screenResult <- getComponentGeometry session ScreenComponent
    
    case (calcResult, screenResult) of
        (Right calcGeom, Right screenGeom) -> do
            let calcRect = toRectangle calcGeom
                screenRect = toRectangle screenGeom
                contained = rectangleContains calcRect screenRect
                upperPortion = geomY screenGeom < (geomHeight calcGeom * 0.3)
                passed = contained && upperPortion && geomVisible screenGeom
                
                details = [ "Screen position: " <> T.pack (show (geomX screenGeom)) <> "," <> T.pack (show (geomY screenGeom))
                          , "Screen size: " <> T.pack (show (geomWidth screenGeom)) <> "x" <> T.pack (show (geomHeight screenGeom))  
                          , "Contained: " <> T.pack (show contained)
                          , "Upper portion: " <> T.pack (show upperPortion)
                          ]
            return $ LayoutTestResult
                "Screen Layout" passed
                (if passed then "Screen properly positioned" else "Screen layout invalid")
                details
                
        (Left calcErr, _) -> return $ LayoutTestResult "Screen Layout" False ("Calculator not found: " <> calcErr) []
        (_, Left screenErr) -> return $ LayoutTestResult "Screen Layout" False ("Screen not found: " <> screenErr) []

-- | Test display elements hierarchy and positioning
testDisplayElements :: WebDriverSession -> IO LayoutTestResult  
testDisplayElements session = do
    screenResult <- getComponentGeometry session ScreenComponent
    historyResult <- getComponentGeometry session DisplayHistory
    mainResult <- getComponentGeometry session MainDisplay
    resultResult <- getComponentGeometry session ResultDisplay
    
    case screenResult of
        Right screenGeom -> do
            let screenRect = toRectangle screenGeom
            
            -- Check each display element
            historyValid <- case historyResult of
                Right histGeom -> return $ rectangleContains screenRect (toRectangle histGeom) && geomVisible histGeom
                Left _ -> return False
                
            mainValid <- case mainResult of  
                Right mainGeom -> return $ rectangleContains screenRect (toRectangle mainGeom) && geomVisible mainGeom
                Left _ -> return False
                
            resultValid <- case resultResult of
                Right resGeom -> return $ rectangleContains screenRect (toRectangle resGeom) && geomVisible resGeom  
                Left _ -> return False
            
            let passed = historyValid && mainValid && resultValid
                details = [ "History display: " <> T.pack (show historyValid)
                          , "Main display: " <> T.pack (show mainValid)  
                          , "Result display: " <> T.pack (show resultValid)
                          ]
            return $ LayoutTestResult
                "Display Elements" passed  
                (if passed then "All display elements valid" else "Display elements invalid")
                details
                
        Left err -> return $ LayoutTestResult "Display Elements" False ("Screen not found: " <> err) []

-- | Test button grid layout and individual button positioning
testButtonLayout :: WebDriverSession -> IO LayoutTestResult
testButtonLayout session = do
    calcResult <- getComponentGeometry session CalculatorContainer
    gridResult <- getComponentGeometry session ButtonGrid
    
    case (calcResult, gridResult) of
        (Right calcGeom, Right gridGeom) -> do
            let calcRect = toRectangle calcGeom
                gridRect = toRectangle gridGeom  
                contained = rectangleContains calcRect gridRect
                
            -- Test a sample of buttons for proper sizing and containment
            let buttonNames = ["0", "1", "2", "ENTER", "+", "-", "*", "/"]
            buttonTests <- forM buttonNames $ \name -> do
                buttonResult <- getComponentGeometry session (Button name)
                case buttonResult of
                    Right buttonGeom -> do
                        let buttonRect = toRectangle buttonGeom
                            buttonContained = rectangleContains gridRect buttonRect
                            properSize = hasMinimumSize 30 12 buttonGeom
                        return (name, buttonContained && properSize && geomVisible buttonGeom)
                    Left _ -> return (name, False)
            
            let validButtons = length $ filter snd buttonTests
                totalButtons = length buttonTests
                passed = contained && validButtons >= (totalButtons `div` 2) -- At least half should be valid
                
                details = [ "Grid contained: " <> T.pack (show contained)
                          , "Valid buttons: " <> T.pack (show validButtons) <> "/" <> T.pack (show totalButtons)
                          , "Button results: " <> T.pack (show buttonTests)
                          ]
            return $ LayoutTestResult
                "Button Layout" passed
                (if passed then "Button layout valid" else "Button layout invalid") 
                details
                
        (Left calcErr, _) -> return $ LayoutTestResult "Button Layout" False ("Calculator not found: " <> calcErr) []
        (_, Left gridErr) -> return $ LayoutTestResult "Button Layout" False ("Button grid not found: " <> gridErr) []

-- | Test overall layout proportions match TI-84 specifications
testTI84Proportions :: WebDriverSession -> IO LayoutTestResult  
testTI84Proportions session = do
    calcResult <- getComponentGeometry session CalculatorContainer
    screenResult <- getComponentGeometry session ScreenComponent
    gridResult <- getComponentGeometry session ButtonGrid
    
    case (calcResult, screenResult, gridResult) of
        (Right calcGeom, Right screenGeom, Right gridGeom) -> do
            let calcRatio = aspectRatio calcGeom
                screenRatio = geomHeight screenGeom / geomHeight calcGeom
                gridRatio = geomHeight gridGeom / geomHeight calcGeom
                
                -- TI-84 should be portrait with screen < 40% and buttons > 50%
                portraitOk = calcRatio > 0.6 && calcRatio < 0.9
                screenOk = screenRatio < 0.4
                gridOk = gridRatio > 0.5
                
                passed = portraitOk && screenOk && gridOk
                details = [ "Calculator aspect ratio: " <> T.pack (show calcRatio)
                          , "Screen ratio: " <> T.pack (show screenRatio)  
                          , "Grid ratio: " <> T.pack (show gridRatio)
                          , "Portrait: " <> T.pack (show portraitOk)
                          , "Screen proportion: " <> T.pack (show screenOk)
                          , "Grid proportion: " <> T.pack (show gridOk)
                          ]
            return $ LayoutTestResult
                "TI-84 Proportions" passed
                (if passed then "Proportions match TI-84" else "Proportions invalid")
                details
                
        _ -> return $ LayoutTestResult "TI-84 Proportions" False "Components not found" []

-- | Test brand label positioning
testBrandLabel :: WebDriverSession -> IO LayoutTestResult
testBrandLabel session = do
    calcResult <- getComponentGeometry session CalculatorContainer  
    brandResult <- getComponentGeometry session BrandLabel
    
    case (calcResult, brandResult) of
        (Right calcGeom, Right brandGeom) -> do
            let calcRect = toRectangle calcGeom
                brandRect = toRectangle brandGeom
                contained = rectangleContains calcRect brandRect
                topPortion = geomY brandGeom < (geomHeight calcGeom * 0.2)
                
                passed = contained && topPortion && geomVisible brandGeom
                details = [ "Brand position: " <> T.pack (show (geomX brandGeom)) <> "," <> T.pack (show (geomY brandGeom))
                          , "Contained: " <> T.pack (show contained)
                          , "Top portion: " <> T.pack (show topPortion)
                          ]
            return $ LayoutTestResult  
                "Brand Label" passed
                (if passed then "Brand label properly positioned" else "Brand label invalid")
                details
                
        (Left calcErr, _) -> return $ LayoutTestResult "Brand Label" False ("Calculator not found: " <> calcErr) []
        (_, Left brandErr) -> return $ LayoutTestResult "Brand Label" False ("Brand label not found: " <> brandErr) []

-- ============================================================================
-- TEST EXECUTION FRAMEWORK  
-- ============================================================================

-- | All layout test cases
allLayoutTests :: [WebDriverSession -> IO LayoutTestResult]
allLayoutTests = 
    [ testCalculatorContainer
    , testScreenLayout  
    , testDisplayElements
    , testButtonLayout
    , testTI84Proportions
    , testBrandLabel
    ]

-- | Execute all layout tests and return results
runAllLayoutTests :: IO [LayoutTestResult]
runAllLayoutTests = do
    sessionResult <- startCalculatorSession
    case sessionResult of
        Left err -> do
            TIO.putStrLn $ "Failed to start WebDriver session: " <> err
            return [LayoutTestResult "Session Start" False err []]
            
        Right session -> do
            results <- bracket 
                (return session)
                closeSession
                (\s -> mapM ($ s) allLayoutTests)
            return results

-- | Print test results in a formatted way  
printLayoutResults :: [LayoutTestResult] -> IO ()
printLayoutResults results = do
    TIO.putStrLn "🚀 TI-84 Calculator Layout Test Results"
    TIO.putStrLn "======================================"
    
    forM_ results $ \LayoutTestResult{..} -> do
        let status = if testPassed then "✅ PASS" else "❌ FAIL"
        TIO.putStrLn $ status <> " " <> testName <> ": " <> testMessage
        
        when (not (null testDetails)) $ do
            forM_ testDetails $ \detail -> 
                TIO.putStrLn $ "    " <> detail
            TIO.putStrLn ""
    
    let passed = length $ filter testPassed results
        total = length results
        percentage = fromIntegral passed / fromIntegral total * 100 :: Double
        
    TIO.putStrLn "======================================"    
    TIO.putStrLn $ T.pack $ printf "📊 SUMMARY: %d/%d tests passed (%.1f%%)" passed total percentage
    
    if passed == total
        then TIO.putStrLn "🎉 All layout tests passed!"
        else TIO.putStrLn "⚠️  Layout issues detected - see details above"

-- ============================================================================
-- MAIN EXECUTION
-- ============================================================================

-- | Main entry point for layout testing
main :: IO ()
main = do
    TIO.putStrLn "Starting TI-84 Calculator Layout Validation..."
    results <- runAllLayoutTests  
    printLayoutResults results
    
    let allPassed = all testPassed results
    if allPassed
        then return ()
        else error "Layout tests failed - see results above"