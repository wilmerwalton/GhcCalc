{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Server.TI84Styling
Description : CSS styling for authentic TI-84 Plus CE calculator interface
Copyright   : (c) 2025 GhcCalc Project
License     : MIT
Maintainer  : maintainer@ghccalc.org
Stability   : experimental

This module provides all CSS styling for the TI-84 Plus CE calculator interface.
Separated from the main interface module for better maintainability and 
single responsibility principle.

Key Features:
* Authentic TI-84 Plus CE visual appearance
* Multifunction key label styling  
* Interactive button states and animations
* Screen display styling
* Status bar and controls styling
-}

module GhcCalc.Server.TI84Styling 
    ( -- * Main CSS Generation
      ti84MultifunctionCSS
    , -- * CSS Component Sections  
      calculatorBodyCSS
    , screenDisplayCSS
    , buttonGridCSS
    , multifunctionLabelCSS
    , interactiveStatesCSS
    , statusBarCSS
    ) where

import qualified Data.Text as T
import Data.Text (Text)

{-|
Generate complete CSS styling for the TI-84 Plus CE calculator interface.

Creates comprehensive CSS that replicates the physical calculator appearance:
* Calculator body styling and perspective effects
* Button grid layout and spacing  
* Multifunction label positioning and colors
* Screen display styling  
* Interactive state styling (hover, active)
* Status bar and indicator styling

The CSS maintains pixel-accurate spacing and colors to match
the authentic TI-84 Plus CE design.

Returns: Complete CSS stylesheet as Text
-}
ti84MultifunctionCSS :: Text
ti84MultifunctionCSS = T.pack $ unlines $ 
    -- Calculator body and container styling
    calculatorBodyCSS ++
    -- Screen and display styling  
    screenDisplayCSS ++
    -- Button grid and layout styling
    buttonGridCSS ++
    -- Multifunction key label styling
    multifunctionLabelCSS ++
    -- Interactive states and animations
    interactiveStatesCSS ++
    -- Status bar and controls styling
    statusBarCSS

{-|
Generate CSS for calculator body, container, and perspective effects.

Creates the main calculator shell styling including:
* 3D perspective and shadow effects
* Calculator body colors and borders  
* Container positioning and layout
* Background gradients and visual effects

Returns: CSS rules for calculator body styling
-}
calculatorBodyCSS :: [String]
calculatorBodyCSS = [
    "/* TI-84 Plus CE Calculator Body - Authentic Design */",
    "body {",
    "    margin: 0;",
    "    padding: 10px;",
    "    font-family: 'Arial', sans-serif;",
    "    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);",
    "    min-height: 100vh;",
    "    display: flex;",
    "    justify-content: center;",
    "    align-items: flex-start;",  -- Align to top instead of center
    "}",
    "",
    "/* Compact layout optimizations */",
    ".compact {",
    "    zoom: 0.9;",  -- Make everything 10% smaller
    "}",
    "",
    ".calculator-container {",
    "    perspective: 1000px;",
    "}",
    "",
    ".calculator {",
    "    width: 380px;",
    "    background: #2c3e50;",
    "    border-radius: 15px;",
    "    padding: 15px;",
    "    box-shadow: 0 15px 30px rgba(0,0,0,0.2);",
    "    border: 2px solid #34495e;",
    "    transform: rotateX(3deg);",  -- Reduce 3D tilt for compactness
    "    margin-top: 10px;",
    "}",
    ""
    ]

{-|
Generate CSS for screen display area and content.

Creates the LCD screen styling including:
* Screen container and borders
* Display content areas (history, main, result)
* Text colors and fonts
* Error message styling

Returns: CSS rules for screen display styling
-}
screenDisplayCSS :: [String]
screenDisplayCSS = [
    "/* Screen Section */",
    ".screen-section {",
    "    margin-bottom: 15px;",
    "}",
    "",
    ".brand-label {",
    "    text-align: center;",
    "    color: #ecf0f1;",
    "    font-size: 14px;",
    "    font-weight: bold;",
    "    margin-bottom: 10px;",
    "    letter-spacing: 2px;",
    "}",
    "",
    ".screen {",
    "    background: #0f3460;",
    "    border: 3px solid #1e3a5f;",
    "    border-radius: 8px;",
    "    padding: 12px;",
    "    min-height: 100px;",
    "    position: relative;",
    "}",
    "",
    ".screen-content {",
    "    color: #00ff41;",
    "    font-family: 'Courier New', monospace;",
    "}",
    "",
    "#display-history {",
    "    font-size: 10px;",
    "    color: #7fb3d3;",
    "    min-height: 40px;",
    "    border-bottom: 1px solid #1e3a5f;",
    "    padding-bottom: 5px;",
    "    margin-bottom: 10px;",
    "    overflow-y: auto;",
    "}",
    "",
    "#display-main {",
    "    font-size: 24px;",
    "    font-weight: bold;",
    "    min-height: 30px;",
    "    text-align: right;",
    "    padding: 5px 0;",
    "}",
    "",
    "#display-result {",
    "    font-size: 18px;",
    "    color: #7fb3d3;",
    "    text-align: right;",
    "    min-height: 25px;",
    "    border-top: 1px solid #1e3a5f;",
    "    padding-top: 5px;",
    "}",
    "",
    "#error-message {",
    "    color: #ff6b6b;",
    "    font-size: 12px;",
    "    text-align: center;",
    "    margin-top: 5px;",
    "}",
    "",
    ".error-hidden {",
    "    display: none;",
    "}",
    ""
    ]

{-|
Generate CSS for button grid layout and positioning.

Creates the button grid styling including:
* Grid layout and spacing
* Arrow pad container and layout
* Button row organization
* Special button sizing (ENTER, zero key)

Returns: CSS rules for button grid layout
-}
buttonGridCSS :: [String]
buttonGridCSS = [
    "/* Button Grid - Authentic TI-84 Layout */",
    ".button-grid {",
    "    display: flex;",
    "    flex-direction: column;",
    "    gap: 4px;",
    "    margin-top: 10px;",
    "}",
    "",
    ".button-row {",
    "    display: flex;",
    "    justify-content: center;",
    "    gap: 4px;",
    "}",
    "",
    "/* Arrow Pad Container */",
    ".arrow-pad-container {",
    "    display: flex;",
    "    align-items: center;",
    "    justify-content: space-between;",
    "    margin: 8px 0;",
    "}",
    "",
    ".arrow-pad {",
    "    display: grid;",
    "    grid-template-columns: repeat(3, 1fr);",
    "    grid-template-rows: repeat(3, 1fr);",
    "    gap: 2px;",
    "    width: 80px;",
    "    height: 80px;",
    "}",
    "",
    ".arrow-pad .btn {",
    "    min-height: 24px;",
    "    min-width: 24px;",
    "    font-size: 12px;",
    "}",
    "",
    ".arrow-pad .btn.center {",
    "    grid-column: 2;",
    "    grid-row: 2;",
    "    border-radius: 50%;",
    "    background: linear-gradient(145deg, #34495e, #2c3e50);",
    "}",
    "",
    ".arrow-pad .btn.up {",
    "    grid-column: 2;",
    "    grid-row: 1;",
    "}",
    "",
    ".arrow-pad .btn.down {",
    "    grid-column: 2;",
    "    grid-row: 3;",
    "}",
    "",
    ".arrow-pad .btn.left {",
    "    grid-column: 1;",
    "    grid-row: 2;",
    "}",
    "",
    ".arrow-pad .btn.right {",
    "    grid-column: 3;",
    "    grid-row: 2;",
    "}",
    "",
    "/* Base Button Styling */",
    ".btn {",
    "    min-height: 45px;",
    "    border: none;",
    "    border-radius: 8px;",
    "    cursor: pointer;",
    "    font-weight: bold;",
    "    position: relative;",
    "    transition: all 0.1s ease;",
    "    box-shadow: 0 4px 8px rgba(0,0,0,0.2);",
    "    display: flex;",
    "    flex-direction: column;",
    "    justify-content: center;",
    "    align-items: center;",
    "    padding: 4px;",
    "}",
    "",
    ".btn:active {",
    "    transform: translateY(2px);",
    "    box-shadow: 0 2px 4px rgba(0,0,0,0.3);",
    "}",
    "",
    "/* Special Button Sizes */",
    ".btn.enter {",
    "    grid-row: span 2;",
    "    min-height: 98px;",
    "}",
    "",
    ".btn.zero {",
    "    grid-column: span 2;",
    "    min-width: 98px;",
    "}",
    ""
    ]

{-|
Generate CSS for multifunction key label styling.

Creates the multifunction label styling including:
* Primary, secondary, and alpha label positioning
* Label colors (white, yellow, blue)
* Text shadows and visual hierarchy
* Modifier button highlighting

Returns: CSS rules for multifunction label styling
-}
multifunctionLabelCSS :: [String]
multifunctionLabelCSS = [
    "/* Multifunction Label Styling */",
    ".second-label {",
    "    font-size: 8px;",
    "    color: #FFD700;",
    "    font-weight: normal;",
    "    position: absolute;",
    "    top: 2px;",
    "    left: 4px;",
    "    text-shadow: 0 1px 2px rgba(0,0,0,0.5);",
    "}",
    "",
    ".primary-label {",
    "    font-size: 11px;",
    "    font-weight: bold;",
    "    color: white;",
    "    text-shadow: 0 1px 2px rgba(0,0,0,0.5);",
    "}",
    "",
    ".alpha-label {",
    "    font-size: 8px;",
    "    color: #00BFFF;",
    "    font-weight: normal;",
    "    position: absolute;",
    "    top: 2px;",
    "    right: 4px;",
    "    text-shadow: 0 1px 2px rgba(0,0,0,0.5);",
    "}",
    "",
    "/* Modifier Button Highlighting */",
    ".btn.modifier.active {",
    "    box-shadow: 0 0 10px #FFD700, inset 0 0 10px rgba(255,215,0,0.3);",
    "}",
    "",
    ".btn.second.active {",
    "    background: linear-gradient(145deg, #FFD700, #FFA500);",
    "}",
    "",
    ".btn.alpha.active {",
    "    background: linear-gradient(145deg, #00BFFF, #0080FF);",
    "}",
    ""
    ]

{-|
Generate CSS for interactive button states and type-specific styling.

Creates button interaction styling including:
* Hover and active states
* Type-specific button colors (func, number, op, etc.)
* Gradient backgrounds and transitions
* Visual feedback for user interactions

Returns: CSS rules for interactive button states
-}
interactiveStatesCSS :: [String]
interactiveStatesCSS = [
    "/* Button Type Specific Styling */",
    ".btn.func {",
    "    background: linear-gradient(145deg, #34495e, #2c3e50);",
    "    color: white;",
    "}",
    "",
    ".btn.func:hover {",
    "    background: linear-gradient(145deg, #3c5770, #334155);",
    "}",
    "",
    ".btn.number {",
    "    background: linear-gradient(145deg, #4a5568, #2d3748);",
    "    color: white;",
    "}",
    "",
    ".btn.number:hover {",
    "    background: linear-gradient(145deg, #5a6578, #374151);",
    "}",
    "",
    ".btn.op {",
    "    background: linear-gradient(145deg, #e67e22, #d35400);",
    "    color: white;",
    "}",
    "",
    ".btn.op:hover {",
    "    background: linear-gradient(145deg, #f39c12, #e67e22);",
    "}",
    "",
    ".btn.action {",
    "    background: linear-gradient(145deg, #27ae60, #229954);",
    "    color: white;",
    "}",
    "",
    ".btn.action:hover {",
    "    background: linear-gradient(145deg, #2ecc71, #27ae60);",
    "}",
    "",
    ".btn.modifier {",
    "    background: linear-gradient(145deg, #8e44ad, #7d3c98);",
    "    color: white;",
    "}",
    "",
    ".btn.modifier:hover {",
    "    background: linear-gradient(145deg, #9b59b6, #8e44ad);",
    "}",
    "",
    ".btn.variable {",
    "    background: linear-gradient(145deg, #16a085, #138d75);",
    "    color: white;",
    "}",
    "",
    ".btn.variable:hover {",
    "    background: linear-gradient(145deg, #1abc9c, #16a085);",
    "}",
    "",
    ".btn.power {",
    "    background: linear-gradient(145deg, #c0392b, #a93226);",
    "    color: white;",
    "}",
    "",
    ".btn.power:hover {",
    "    background: linear-gradient(145deg, #e74c3c, #c0392b);",
    "}",
    ""
    ]

{-|
Generate CSS for status bar and control elements.

Creates the status bar styling including:
* Status bar layout and positioning  
* Mode indicator styling
* Modifier indicator appearance
* Engine toggle button styling

Returns: CSS rules for status bar styling
-}
statusBarCSS :: [String]
statusBarCSS = [
    "/* Status Bar */",
    ".status-bar {",
    "    display: flex;",
    "    justify-content: space-between;",
    "    align-items: center;",
    "    margin-top: 15px;",
    "    padding: 10px;",
    "    background: rgba(0,0,0,0.2);",
    "    border-radius: 8px;",
    "}",
    "",
    ".status-left {",
    "    display: flex;",
    "    gap: 10px;",
    "    color: #ecf0f1;",
    "    font-size: 10px;",
    "}",
    "",
    "#mode-indicator {",
    "    background: #2c3e50;",
    "    padding: 2px 6px;",
    "    border-radius: 4px;",
    "    border: 1px solid #34495e;",
    "}",
    "",
    "#modifier-indicator {",
    "    background: #8e44ad;",
    "    color: white;",
    "    padding: 2px 6px;",
    "    border-radius: 4px;",
    "    font-weight: bold;",
    "}",
    "",
    ".modifier-hidden {",
    "    display: none;",
    "}",
    "",
    ".btn-small {",
    "    background: #34495e;",
    "    color: #ecf0f1;",
    "    border: 1px solid #4a5568;",
    "    border-radius: 4px;",
    "    padding: 4px 8px;",
    "    font-size: 10px;",
    "    cursor: pointer;",
    "}",
    "",
    ".btn-small:hover {",
    "    background: #4a5568;",
    "}"
    ]