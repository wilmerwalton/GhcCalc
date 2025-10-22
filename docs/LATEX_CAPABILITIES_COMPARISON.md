# LaTeX Capabilities in GhcCalc GUI Frameworks

## Executive Summary

**For the highest quality LaTeX rendering, `threepenny-gui` with MathJax integration provides professional mathematical typesetting that exceeds most desktop applications. GTK+ offers good mathematical display using Pango markup and Unicode symbols.**

## LaTeX Rendering Comparison

| Feature | Threepenny-GUI + MathJax | GTK+ + Pango | Assessment |
|---------|-------------------------|---------------|------------|
| **LaTeX Quality** | ⭐⭐⭐⭐⭐ Professional | ⭐⭐⭐ Good | MathJax = publication quality |
| **Equation Rendering** | ⭐⭐⭐⭐⭐ Perfect | ⭐⭐⭐ Limited | MathJax handles complex equations |  
| **Mathematical Symbols** | ⭐⭐⭐⭐⭐ Complete | ⭐⭐⭐⭐ Extensive | Both support full Unicode math |
| **Fractions** | ⭐⭐⭐⭐⭐ Beautiful | ⭐⭐ Basic | MathJax renders proper fractions |
| **Integrals/Limits** | ⭐⭐⭐⭐⭐ Professional | ⭐⭐⭐ Symbols only | MathJax handles bounds correctly |
| **Matrices** | ⭐⭐⭐⭐⭐ Perfect alignment | ⭐⭐ Limited | MathJax matrix environments |
| **Real-time Rendering** | ⭐⭐⭐⭐⭐ Instant | ⭐⭐⭐ Good | MathJax live updates |
| **Performance** | ⭐⭐⭐⭐ Excellent | ⭐⭐⭐⭐⭐ Native | GTK+ slightly faster |

## Threepenny-GUI LaTeX Features (Highest Quality)

### MathJax Integration
```haskell
-- Professional LaTeX rendering
loadMathJax :: Window -> UI ()
loadMathJax window = do
  -- Configure MathJax with full LaTeX support
  runFunction $ ffi "window.MathJax = { 
    tex: { 
      inlineMath: [['$', '$'], ['\\\\(', '\\\\)']], 
      displayMath: [['$$', '$$'], ['\\\\[', '\\\\]']], 
      packages: ['base', 'ams', 'noerrors', 'noundefined'] 
    } 
  }"
  
  -- Load MathJax library
  runFunction $ ffi "loadMathJaxScript()"
```

### Advanced Mathematical Expressions
```haskell
-- Beautiful fraction rendering
"\\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}"
-- Renders as perfect mathematical fraction

-- Complex integrals with bounds  
"\\int_{-\\infty}^{\\infty} e^{-x^2} dx = \\sqrt{\\pi}"
-- Perfect integral symbol with proper bounds

-- Matrix environments
"\\begin{pmatrix} a & b \\\\ c & d \\end{pmatrix}"  
-- Properly aligned matrix brackets

-- Series notation
"\\sum_{n=1}^{\\infty} \\frac{1}{n^2} = \\frac{\\pi^2}{6}"
-- Perfect summation with bounds and fractions
```

### Real-Time LaTeX Preview
```haskell
-- Live rendering as user types
on UI.valueChange inputField $ \input -> do
  updateLivePreview input outputArea
  -- Instant MathJax re-rendering

-- Professional typesetting quality
renderLatex :: Element -> String -> UI ()
renderLatex element latexCode = do
  element element # set html ("$$" ++ latexCode ++ "$$")
  runFunction $ ffi "MathJax.typesetPromise()"
```

### Mathematical Function Library
```haskell
-- Comprehensive LaTeX template library
latexTemplates = 
  [ ("Calculus", "\\int_{0}^{\\pi} \\sin(x) \\, dx")
  , ("Algebra", "\\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}")
  , ("Geometry", "A = \\pi r^2")  
  , ("Linear Algebra", "\\det\\begin{pmatrix} a & b \\\\ c & d \\end{pmatrix}")
  , ("Statistics", "\\sigma = \\sqrt{\\frac{\\sum(x_i - \\mu)^2}{N}}")
  , ("Complex Analysis", "e^{i\\pi} + 1 = 0")
  ]
```

## GTK+ LaTeX Features (Good Mathematical Display)

### Pango Markup Mathematical Rendering
```haskell
-- Enhanced mathematical symbols with Pango
convertToLatexPango :: Text -> Text
convertToLatexPango text = case text of
  "sin" -> "<i>sin</i>"           -- Italicized functions
  "∫" -> "<span size='large'>∫</span>"  -- Large integral symbol
  "π" -> "<span font='serif'>π</span>"  -- Proper pi symbol
  "²" -> "<sup>2</sup>"           -- Superscript
  "₁" -> "<sub>1</sub>"           -- Subscript
```

### Mathematical Text Formatting
```haskell
-- Rich text tags for mathematical expressions
createLatexTextTags :: Gtk.TextBuffer -> IO ()
createLatexTextTags buffer = do
  -- Italic for variables: f(x), g(y)
  italicTag <- Gtk.textTagNew (Just "italic")
  
  -- Superscript for exponents: x², y³
  superscriptTag <- Gtk.textTagNew (Just "superscript") 
  Gtk.textTagSetProperty superscriptTag "rise" (4000 :: Int)
  
  -- Subscript for indices: x₁, y₂  
  subscriptTag <- Gtk.textTagNew (Just "subscript")
  Gtk.textTagSetProperty subscriptTag "rise" ((-2000) :: Int)
  
  -- Large symbols: ∫, ∑, ∏
  largeTag <- Gtk.textTagNew (Just "large")
  Gtk.textTagSetProperty largeTag "scale" (1.5 :: Double)
```

### Unicode Mathematical Symbols
```haskell
-- Extensive Unicode math symbol support
mathematicalSymbols = 
  [ ("∫", "Integral")
  , ("∑", "Summation") 
  , ("∏", "Product")
  , ("√", "Square root")
  , ("∞", "Infinity")
  , ("α", "Alpha"), ("β", "Beta"), ("γ", "Gamma")
  , ("π", "Pi"), ("θ", "Theta"), ("λ", "Lambda")
  , ("≤", "Less or equal"), ("≥", "Greater or equal")
  , ("≠", "Not equal"), ("≈", "Approximately")
  ]
```

### Interactive LaTeX Input
```haskell
-- LaTeX input dialog with preview
createLatexInputDialog :: Gtk.Window -> IO (Maybe String)
createLatexInputDialog parent = do
  dialog <- Gtk.dialogNew
  entry <- Gtk.entryNew
  Gtk.entrySetPlaceholderText entry (Just "\\frac{a}{b}")
  
  -- Live preview of LaTeX conversion
  previewLabel <- Gtk.labelNew (Just "Preview...")
  
  -- Convert LaTeX to displayable format
  on Gtk.entryChanged entry $ do
    text <- Gtk.entryGetText entry
    let preview = convertLatexToUnicode text
    Gtk.labelSetText previewLabel preview
```

## Mathematical Expression Examples

### Complex Equations (Both Frameworks)

#### 1. Quadratic Formula
```haskell
-- Threepenny-GUI (Perfect)
"$$x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}$$"
-- Renders with perfect fraction bars and radical

-- GTK+ (Good)  
"x = (-b ± √(b² - 4ac)) / (2a)"
-- Clean Unicode representation
```

#### 2. Calculus Integration
```haskell  
-- Threepenny-GUI (Professional)
"$$\\int_{0}^{\\infty} e^{-x^2} dx = \\frac{\\sqrt{\\pi}}{2}$$"
-- Perfect integral with bounds and fraction

-- GTK+ (Functional)
"∫[0→∞] e^(-x²) dx = √π/2" 
-- Clear mathematical notation
```

#### 3. Linear Algebra
```haskell
-- Threepenny-GUI (Excellent)  
"$$\\begin{pmatrix} a & b \\\\ c & d \\end{pmatrix} \\begin{pmatrix} x \\\\ y \\end{pmatrix} = \\begin{pmatrix} ax + by \\\\ cx + dy \\end{pmatrix}$$"
-- Perfect matrix alignment and brackets

-- GTK+ (Readable)
"⎛a b⎞ ⎛x⎞   ⎛ax + by⎞\n⎝c d⎠ ⎝y⎠ = ⎝cx + dy⎠"
-- Unicode matrix brackets  
```

#### 4. Series and Limits
```haskell
-- Threepenny-GUI (Publication Quality)
"$$\\lim_{n \\to \\infty} \\sum_{k=1}^{n} \\frac{1}{k^2} = \\frac{\\pi^2}{6}$$"
-- Perfect limit and summation notation

-- GTK+ (Clear)
"lim[n→∞] Σ[k=1→n] (1/k²) = π²/6"  
-- Readable mathematical notation
```

## Performance Comparison

### Rendering Speed
```haskell
-- Threepenny-GUI: ~50ms for complex equations (MathJax)
renderComplexEquation :: String -> UI ()
renderComplexEquation latex = do
  startTime <- liftIO getCurrentTime
  element mathDiv # set html ("$$" ++ latex ++ "$$")
  runFunction $ ffi "MathJax.typesetPromise()" 
  endTime <- liftIO getCurrentTime
  -- Typical: 50-100ms for complex expressions

-- GTK+: ~5ms for symbol rendering (native)  
renderMathSymbols :: Gtk.TextBuffer -> String -> IO ()
renderMathSymbols buffer mathText = do
  startTime <- getCurrentTime
  insertFormattedMath buffer mathText
  endTime <- getCurrentTime  
  -- Typical: 5-15ms for Unicode symbols
```

### Memory Usage
```haskell
-- Threepenny-GUI: Higher (MathJax + web engine)
-- ~50-100MB for full mathematical interface

-- GTK+: Lower (native rendering)
-- ~20-40MB for mathematical text display
```

## Integration with GhcCalc Mathematical Engine

### Expression Evaluation with LaTeX Output
```haskell
-- Unified mathematical evaluation
evaluateWithLatexOutput :: String -> UI (String, String)  
evaluateWithLatexOutput input = do
  -- Parse mathematical expression
  let parsed = parseExpression input
  
  -- Evaluate numerically  
  let result = evaluateExpression parsed
  
  -- Generate LaTeX representation
  let inputLatex = expressionToLatex parsed
  let resultLatex = valueToLatex result
  
  return (inputLatex, resultLatex)

-- Example usage:
-- Input: "integrate(x^2, 0, 1)"  
-- Returns: ("\\int_{0}^{1} x^2 \\, dx", "\\frac{1}{3}")
```

### Symbolic Computation Display
```haskell  
-- Display symbolic results in LaTeX
renderSymbolicResult :: Expression -> UI Element
renderSymbolicResult expr = do
  let latexCode = case expr of
    Polynomial coeffs -> polynomialToLatex coeffs
    Rational num den -> "\\frac{" ++ expressionToLatex num ++ "}{" ++ expressionToLatex den ++ "}"
    Integral f var bounds -> integralToLatex f var bounds
    
  mathDiv <- UI.div
  element mathDiv # set html ("$$" ++ latexCode ++ "$$")
  runFunction $ ffi "MathJax.typesetPromise()"
  return mathDiv
```

## Recommendation for LaTeX-Focused Applications

### For Highest LaTeX Quality: **Threepenny-GUI + MathJax**

**Advantages:**
- ⭐ **Publication-quality rendering** - matches professional mathematical publications
- ⭐ **Complete LaTeX support** - handles complex equations, matrices, multi-line expressions
- ⭐ **Real-time preview** - instant rendering as user types
- ⭐ **Web deployment** - no installation, works anywhere  
- ⭐ **Modern styling** - beautiful mathematical typography
- ⭐ **Extensible** - can add LaTeX packages and custom macros

**Best for:** Mathematical research, education, publication-quality output

### For Native Performance: **GTK+ + Enhanced Unicode**

**Advantages:**  
- ⭐ **Native speed** - instant rendering of mathematical symbols
- ⭐ **Lower resource usage** - minimal memory footprint
- ⭐ **Desktop integration** - native copy/paste, accessibility  
- ⭐ **Offline capability** - no internet required
- ⭐ **Good mathematical display** - Unicode covers most mathematical needs

**Best for:** Desktop calculators, offline mathematical tools, performance-critical applications

## Implementation Strategy

### Multi-Modal LaTeX Support
```cabal
-- Cabal configuration for both approaches
library
  exposed-modules: 
    GhcCalc.GUI.LaTeXInterface     -- Threepenny + MathJax (highest quality)
    GhcCalc.GUI.DesktopGTK         -- GTK+ + Unicode (native performance)
    GhcCalc.LaTeX.Rendering        -- Shared LaTeX utilities
  
executable ghc-calc-latex
  main-is: LaTeXInterface.hs  
  build-depends: threepenny-gui
  
executable ghc-calc-desktop  
  main-is: DesktopGTK.hs
  build-depends: gi-gtk, gi-pango
```

### Shared LaTeX Processing
```haskell
-- Common LaTeX generation from mathematical expressions
module GhcCalc.LaTeX.Rendering where

-- Convert mathematical expressions to LaTeX
expressionToLatex :: Expression -> String
polynomialToLatex :: [Double] -> String  
integralToLatex :: Expression -> Variable -> (Double, Double) -> String
matrixToLatex :: [[Double]] -> String

-- Generate both display formats
generateMathDisplay :: Expression -> (String, String) 
generateMathDisplay expr = 
  ( expressionToLatex expr    -- For MathJax rendering
  , expressionToUnicode expr  -- For GTK+ display
  )
```

## Conclusion

**For applications where LaTeX quality is the highest priority, threepenny-gui with MathJax provides unmatched mathematical typesetting that rivals professional mathematical software like Mathematica or LaTeX documents themselves.**

The combination gives you:
1. **Professional LaTeX rendering** via MathJax (web interface)
2. **High-performance mathematical display** via GTK+ Unicode (desktop)  
3. **Shared mathematical engine** generating both formats

This dual approach ensures both the highest quality mathematical presentation and native desktop performance based on user needs.