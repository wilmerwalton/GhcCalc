{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Server.TI84Components
Description : HTML component generation for TI-84 Plus CE calculator interface
Copyright   : (c) 2025 GhcCalc Project
License     : MIT
Maintainer  : maintainer@ghccalc.org
Stability   : experimental

This module provides HTML component generation for the TI-84 Plus CE calculator.
Separated from the main interface module for better maintainability and 
single responsibility principle.

Key Features:
* Screen section generation (LCD display area)
* Button generation with multifunction labels
* Complete button grid with authentic TI-84 layout
* Status bar with mode indicators
* Reusable component functions for consistent markup
-}

module GhcCalc.Server.TI84Components 
    ( -- * Main Component Generation
      generateScreenSection
    , generateButtonGrid  
    , generateStatusBar
    , -- * Button Generation Utilities
      generateButton
    , generateMultifunctionButton
    , generateArrowPad
    , -- * Layout Helpers
      generateButtonRow
    , generateSpecialButtons
    ) where

import qualified Data.Text as T
import Data.Text (Text)

{-|
Generate the screen section HTML for the TI-84 calculator.

Creates the LCD display area including:
* Brand label (TI-84 Plus CE)
* History display for previous calculations  
* Main display for current input
* Result display for live evaluation
* Error message area

Returns: HTML for the calculator screen section
-}
generateScreenSection :: Text
generateScreenSection = T.pack $ unlines [
    "        <!-- Screen Section -->",
    "        <div class='screen-section'>",
    "            <div class='brand-label'>TI-84 Plus CE</div>",
    "            <div class='screen'>",
    "                <div class='screen-content'>",
    "                    <div id='display-history'></div>",
    "                    <div id='display-main'>0</div>",
    "                    <div id='display-result'></div>",
    "                    <div id='error-message' class='error-hidden'></div>",
    "                </div>",
    "            </div>",
    "        </div>"
    ]

{-|
Generate a single calculator button with multifunction labels.

Creates an HTML button element with:
* Primary function label (main operation)
* Secondary function label (2nd key operation)
* Alpha function label (alpha key operation)  
* Appropriate CSS classes for styling
* Data attributes for JavaScript interaction

Parameters:
* cssClass: CSS class for button styling and behavior
* key: Data key identifier for JavaScript
* primary: Main function label  
* secondary: 2nd function label (optional)
* alpha: Alpha function label (optional)

Returns: HTML button element with all labels and attributes
-}
generateButton :: String -> String -> String -> String -> String -> Text
generateButton cssClass key primary secondary alpha = T.pack $ unlines [
    "                <button class='" ++ cssClass ++ "' data-key='" ++ key ++ "' " ++
    "data-primary='" ++ primary ++ "' data-second='" ++ secondary ++ "' data-alpha='" ++ alpha ++ "'>",
    "                    <span class='second-label'>" ++ secondary ++ "</span>",
    "                    <span class='primary-label'>" ++ primary ++ "</span>",
    "                    <span class='alpha-label'>" ++ alpha ++ "</span>",
    "                </button>"
    ]

{-|
Generate a multifunction button with all three labels visible.

Convenience function for creating buttons with complete multifunction labeling.
All three function levels are displayed with proper positioning and styling.

Parameters:
* cssClass: CSS class for button appearance
* key: JavaScript data key
* primary: Main function (center, white)
* secondary: 2nd function (top-left, yellow)  
* alpha: Alpha function (top-right, blue)

Returns: Complete multifunction button HTML
-}
generateMultifunctionButton :: String -> String -> String -> String -> String -> Text
generateMultifunctionButton = generateButton

{-|
Generate the arrow navigation pad for the TI-84.

Creates the 5-button navigation cluster including:
* Up, Down, Left, Right directional buttons
* Center button (typically 2nd function)
* Proper grid layout matching TI-84 physical arrangement

Returns: HTML for the arrow pad navigation cluster
-}
generateArrowPad :: Text
generateArrowPad = T.pack $ unlines [
    "                <div class='arrow-pad'>",
    "                    <button class='btn func up' data-key='up' data-primary='▲'>▲</button>",
    "                    <button class='btn func left' data-key='left' data-primary='◄'>◄</button>",
    "                    <button class='btn func center' data-key='center' data-primary='2nd'>2nd</button>", 
    "                    <button class='btn func right' data-key='right' data-primary='►'>►</button>",
    "                    <button class='btn func down' data-key='down' data-primary='▼'>▼</button>",
    "                </div>"
    ]

{-|
Generate a row of buttons with consistent spacing.

Creates a horizontal row of buttons with proper CSS classes and spacing.
Used for organizing the calculator layout into logical rows.

Parameters:
* buttons: List of button HTML elements to include in the row

Returns: HTML button row container with all buttons
-}
generateButtonRow :: [Text] -> Text
generateButtonRow buttons = T.pack $ unlines $
    ["                <div class='button-row'>"] ++
    map T.unpack buttons ++
    ["                </div>"]

{-|
Generate special function buttons (ENTER, 0, etc.) with custom sizing.

Creates buttons that require special styling or behavior:
* ENTER key (tall, spans 2 rows)
* Zero key (wide, spans 2 columns)  
* Other special function keys

Returns: HTML for special-sized buttons
-}
generateSpecialButtons :: Text
generateSpecialButtons = T.pack $ unlines [
    T.unpack $ generateButton "btn action enter" "enter" "ENTER" "ENTRY" "SOLVE",
    T.unpack $ generateButton "btn number zero" "0" "0" "CATALOG" "SPACE"
    ]

{-|
Generate the complete button grid for the TI-84 calculator.

Creates the authentic TI-84 Plus CE button layout including:
* Function buttons (Y=, WINDOW, ZOOM, etc.)
* Arrow pad with navigation controls
* Mathematical operation buttons  
* Number pad (0-9)
* Special keys (ENTER, CLEAR, etc.)
* Multifunction labels for each button

The layout maintains exact spacing and positioning to match
the physical calculator.

Returns: HTML for the complete button grid
-}
generateButtonGrid :: Text
generateButtonGrid = T.pack $ unlines [
    "            <!-- Button Grid -->",
    "            <div class='button-grid'>",
    "                <!-- Top Row: Y= through ALPHA -->",
    T.unpack $ generateButton "btn func" "y-equals" "Y=" "STAT PLOT" "F1",
    T.unpack $ generateButton "btn func" "window" "WINDOW" "TBLSET" "F2", 
    T.unpack $ generateButton "btn func" "zoom" "ZOOM" "FORMAT" "F3",
    T.unpack $ generateButton "btn func" "trace" "TRACE" "CALC" "F4",
    T.unpack $ generateButton "btn func" "graph" "GRAPH" "TABLE" "F5",
    "",
    "                <!-- Second Row: 2nd through DEL -->",
    T.unpack $ generateButton "btn modifier" "2nd" "2nd" "" "",
    T.unpack $ generateButton "btn func" "mode" "MODE" "QUIT" "∞",
    T.unpack $ generateButton "btn action" "del" "DEL" "INS" "G",
    T.unpack $ generateButton "btn modifier alpha" "alpha" "ALPHA" "A-LOCK" "α",
    "",
    "                <!-- Navigation Section -->",
    "                <div class='arrow-pad-container'>",
    T.unpack generateArrowPad,
    T.unpack $ generateButton "btn func" "x-var" "X,T,θ,n" "LINK" "∠",
    T.unpack $ generateButton "btn func" "stat" "STAT" "LIST" "C",
    "                </div>",
    "",
    "                <!-- Mathematical Functions Row -->",
    T.unpack $ generateButton "btn func" "math" "MATH" "TEST" "D",
    T.unpack $ generateButton "btn func" "apps" "APPS" "ANGLE" "A", 
    T.unpack $ generateButton "btn func" "prgm" "PRGM" "DRAW" "B",
    T.unpack $ generateButton "btn func" "vars" "VARS" "DISTR" "",
    T.unpack $ generateButton "btn action" "clear" "CLEAR" "" "",
    "",
    "                <!-- Numbers and Operations -->",
    "                <div class='button-row'>",
    T.unpack $ generateButton "btn op" "divide" "÷" "e" "E",
    T.unpack $ generateButton "btn number" "7" "7" "u" "U",
    T.unpack $ generateButton "btn number" "8" "8" "v" "V", 
    T.unpack $ generateButton "btn number" "9" "9" "w" "W",
    T.unpack $ generateButton "btn op multiply" "multiply" "×" "[" "{",
    "                </div>",
    "",
    "                <div class='button-row'>",
    T.unpack $ generateButton "btn func" "x-squared" "x²" "√" "I",
    T.unpack $ generateButton "btn number" "4" "4" "L4" "Y₄",
    T.unpack $ generateButton "btn number" "5" "5" "L5" "Y₅",
    T.unpack $ generateButton "btn number" "6" "6" "L6" "Y₆", 
    T.unpack $ generateButton "btn op subtract" "subtract" "−" "]" "\"",
    "                </div>",
    "",
    "                <div class='button-row'>", 
    T.unpack $ generateButton "btn func" "sto" "STO►" "RCL" "′",
    T.unpack $ generateButton "btn number" "1" "1" "L1" "Y₁",
    T.unpack $ generateButton "btn number" "2" "2" "L2" "Y₂",
    T.unpack $ generateButton "btn number" "3" "3" "L3" "Y₃",
    T.unpack $ generateButton "btn op add" "add" "+" "MEM" "?",
    "                </div>",
    "",
    "                <div class='button-row'>",
    T.unpack $ generateButton "btn power on" "on" "ON" "OFF" "",
    T.unpack $ generateButton "btn number zero" "0" "0" "CATALOG" "SPACE",
    T.unpack $ generateButton "btn decimal" "decimal" "." "i" ":",
    T.unpack $ generateButton "btn op negative" "negative" "(−)" "ANS" "=",
    T.unpack $ generateButton "btn action enter" "enter" "ENTER" "ENTRY" "SOLVE",
    "                </div>",
    "            </div>"
    ]

{-|
Generate the status bar section for the calculator.

Creates the bottom status area including:
* Mode indicator (NORMAL, ALPHA, etc.)  
* Modifier state indicator (2nd, ALPHA)
* Battery indicator
* Engine toggle button (Haskell/Python)

Returns: HTML for the status bar section
-}
generateStatusBar :: Text  
generateStatusBar = T.pack $ unlines [
    "            <!-- Status Bar -->",
    "            <div class='status-bar'>",
    "                <div class='status-left'>",
    "                    <span id='mode-indicator'>NORMAL</span>",
    "                    <span id='modifier-indicator' class='modifier-hidden'></span>", 
    "                    <span id='battery-indicator'>🔋</span>",
    "                </div>",
    "                <div class='status-right'>",
    "                    <button class='btn-small' onclick='toggleEngine()'>",
    "                        <span id='engine-mode'>Haskell</span>",
    "                    </button>",
    "                </div>", 
    "            </div>"
    ]