-- | Foreign Function Interface for DOM manipulation
-- | Connects pure PureScript functions with JavaScript/DOM
module GhcCalc.FFI where

import Prelude
import Effect (Effect)
import Data.Maybe (Maybe(..), maybe)
import Data.Function.Uncurried (Fn2, Fn3, runFn2, runFn3)

-- ============================================================================
-- DOM ELEMENT FFI DECLARATIONS
-- ============================================================================

-- | Foreign type for DOM elements
foreign import data DOMElement :: Type

-- | Get DOM element by selector
foreign import getElementById :: String -> Effect (Maybe DOMElement)

-- | Get DOM element by test ID
foreign import getElementByTestId :: String -> Effect (Maybe DOMElement)

-- | Set text content of element
foreign import setTextContent :: DOMElement -> String -> Effect Unit

-- | Get text content of element
foreign import getTextContent :: DOMElement -> Effect String

-- | Add event listener to element
foreign import addEventListener :: String -> (Effect Unit) -> DOMElement -> Effect Unit

-- ============================================================================
-- HTTP API FFI DECLARATIONS  
-- ============================================================================

-- | Foreign type for HTTP response
foreign import data HTTPResponse :: Type

-- | Make HTTP POST request
foreign import httpPost :: Fn3 String String (HTTPResponse -> Effect Unit) (Effect Unit)

-- | Parse JSON response
foreign import parseJSONResponse :: HTTPResponse -> Effect String

-- ============================================================================
-- CONSOLE AND LOGGING FFI
-- ============================================================================

-- | Console.log wrapper
foreign import consoleLog :: String -> Effect Unit

-- | Console.error wrapper  
foreign import consoleError :: String -> Effect Unit

-- | Get current timestamp
foreign import getCurrentTimestamp :: Effect String

-- ============================================================================
-- MATHJS INTEGRATION FFI (If needed for complex expressions)
-- ============================================================================

-- | Evaluate mathematical expression using Math.js
foreign import evaluateMathJS :: String -> Effect String

-- ============================================================================
-- CONVENIENT WRAPPERS
-- ============================================================================

-- | Safe DOM element getter with default behavior
getCalculatorDisplay :: Effect (Maybe DOMElement)
getCalculatorDisplay = getElementByTestId "calculator-display"

-- | Safe result display getter
getResultDisplay :: Effect (Maybe DOMElement)
getResultDisplay = getElementByTestId "calculator-result"

-- | Safe LaTeX display getter
getLatexDisplay :: Effect (Maybe DOMElement)
getLatexDisplay = getElementByTestId "latex-display"

-- | Update display safely
updateDisplay :: String -> Effect Unit
updateDisplay text = do
  maybeDisplay <- getCalculatorDisplay
  case maybeDisplay of
    Just element -> setTextContent element text
    Nothing -> consoleError "Calculator display element not found"

-- | Update result safely
updateResult :: String -> Effect Unit
updateResult text = do
  maybeResult <- getResultDisplay  
  case maybeResult of
    Just element -> setTextContent element text
    Nothing -> consoleError "Result display element not found"

-- | Update LaTeX safely
updateLatex :: String -> Effect Unit
updateLatex text = do
  maybeLatex <- getLatexDisplay
  case maybeLatex of
    Just element -> setTextContent element text
    Nothing -> consoleError "LaTeX display element not found"

-- | Make calculator API request
makeCalculationRequest :: String -> String -> Effect Unit
makeCalculationRequest endpoint payload = 
  runFn3 httpPost endpoint payload handleResponse
  where
    handleResponse :: HTTPResponse -> Effect Unit
    handleResponse response = do
      result <- parseJSONResponse response
      consoleLog ("API Response: " <> result)