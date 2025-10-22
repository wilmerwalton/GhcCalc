{-# LANGUAGE OverloadedStrings #-}

{-|
Module      : GhcCalc.Server.TI84InterfaceMultifunction
Description : Main assembly module for TI-84 Plus CE calculator interface
Copyright   : (c) 2025 GhcCalc Project
License     : MIT
Maintainer  : maintainer@ghccalc.org
Stability   : experimental

This module serves as the main assembly point for the TI-84 Plus CE calculator
interface. It imports and combines components from specialized modules to create
a complete, authentic calculator interface.

Architecture:
* Modular design with single responsibility principle
* CSS styling handled by GhcCalc.Server.TI84Styling
* JavaScript functionality in GhcCalc.Server.TI84JavaScript  
* HTML components from GhcCalc.Server.TI84Components
* This module provides final assembly and integration

Benefits of modular approach:
* Improved maintainability through separation of concerns
* Easier testing of individual components
* Better code reuse and organization
* Reduced file size per module
-}

module GhcCalc.Server.TI84InterfaceMultifunction 
    ( -- * Main Interface Generation
      ti84MultifunctionHTML
      -- * Re-exported Components (for backward compatibility)
    , ti84MultifunctionCSS  
    , ti84MultifunctionJS
    , generateScreenSection
    , generateButtonGrid
    , generateStatusBar
    ) where

import qualified Data.Text as T
import Data.Text (Text)

-- Import specialized modules for component assembly
import GhcCalc.Server.TI84Styling (ti84MultifunctionCSS)
import GhcCalc.Server.TI84JavaScript (ti84MultifunctionJS)
import GhcCalc.Server.TI84Components 
    ( generateScreenSection
    , generateButtonGrid
    , generateStatusBar
    )

{-|
Generate the complete TI-84 Plus CE calculator interface HTML.

This function assembles components from specialized modules to create
a fully self-contained HTML document with:
* Authentic TI-84 Plus CE calculator layout and styling  
* Interactive button grid with multifunction key support
* Display screen with history and result areas
* Status bar with mode indicators and engine toggle
* Embedded CSS and JavaScript for complete functionality

The modular approach improves maintainability by separating:
* CSS styling (TI84Styling module)
* JavaScript behavior (TI84JavaScript module)  
* HTML components (TI84Components module)
* Final assembly (this module)

Returns: Complete HTML document as Text
-}
ti84MultifunctionHTML :: Text
ti84MultifunctionHTML = T.pack $ unlines [
    "<!DOCTYPE html>",
    "<html lang='en'>",
    "<head>",
    "    <meta charset='UTF-8'>",
    "    <meta name='viewport' content='width=device-width, initial-scale=1.0'>",
    "    <title>TI-84 Plus CE Calculator - GhcCalc</title>",
    "    <style>",
    T.unpack ti84MultifunctionCSS,
    "    </style>",
    "    <script src='https://polyfill.io/v3/polyfill.min.js?features=es6'></script>",
    "    <script id='MathJax-script' async src='https://cdn.jsdelivr.net/npm/mathjax@3/es5/tex-mml-chtml.js'></script>",
    "    <script>",
    "        // MathJax configuration for mathematical expression rendering",
    "        window.MathJax = {",
    "            tex: { inlineMath: [['$', '$'], ['\\\\(', '\\\\)']] },",
    "            svg: { fontCache: 'global' }",
    "        };",
    "    </script>",
    "</head>",
    "<body>",
    "    <div class='calculator-container'>",
    "        <div class='calculator'>",
    T.unpack generateScreenSection,
    T.unpack generateButtonGrid,
    T.unpack generateStatusBar,
    "        </div>",
    "    </div>",
    "",
    "    <script>",
    T.unpack ti84MultifunctionJS,
    "    </script>",
    "</body>",
    "</html>"
    ]