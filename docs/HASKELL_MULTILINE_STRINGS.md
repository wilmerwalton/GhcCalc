# Haskell Multi-line String Techniques - From Awful to Beautiful

## The Problem: Embedded CSS/HTML in Haskell

When you need to embed multi-line text (CSS, HTML, SQL, etc.) in Haskell, you have several options ranging from terrible to excellent.

## ❌ **TERRIBLE: Escape Character Hell**

```haskell
-- DON'T DO THIS - Visual noise nightmare
let css = "\\
  \.class { \\
  \  property: value; \\
  \  color: red; \\
  \}"
```

**Problems:**
- Unreadable due to escape characters
- Error-prone (easy to miss backslashes)
- No syntax highlighting in editors
- Painful to maintain and edit

## ⚠️ **OKAY: List with `unlines`**

```haskell
-- Better but still quote-heavy
let css = unlines
  [ ".class {"
  , "  property: value;"
  , "  color: red;"
  , "}"
  ]
```

**Better because:**
- No escape characters
- Each line is a proper string
- Easy to add/remove lines

**But still has:**
- Lots of quote noise
- Comma syntax overhead

## ✅ **EXCELLENT: QuasiQuotes with Raw Strings**

```haskell
{-# LANGUAGE QuasiQuotes #-}
import Text.RawString.QQ (r)

-- Beautiful, clean, readable
let css = [r|
.class {
  property: value;
  color: red;
}
|]
```

**Perfect because:**
- ✅ **Zero visual noise** - looks exactly like the target format
- ✅ **Editor support** - syntax highlighting works
- ✅ **Copy-paste friendly** - can copy CSS directly from web
- ✅ **Maintainable** - easy to edit without fighting syntax
- ✅ **No escaping needed** - quotes, backslashes work naturally

## 📊 **Comparison Matrix**

| Technique | Readability | Maintainability | Editor Support | Performance |
|-----------|-------------|-----------------|----------------|-------------|
| Escape Hell | ❌ Terrible | ❌ Terrible | ❌ None | ✅ Good |
| `unlines` | ⚠️ Okay | ⚠️ Okay | ⚠️ Limited | ✅ Good |
| QuasiQuotes | ✅ Perfect | ✅ Perfect | ✅ Excellent | ✅ Good |

## 🎯 **Real-World Examples**

### **CSS Styling (Our TI-84 Calculator)**

**Before (Quote Hell):**
```haskell
let css = unlines
  [ ".ti84-calculator {"
  , "  width: 400px;"
  , "  background: linear-gradient(145deg, #2c3e50, #34495e);"
  , "}"
  ]
```

**After (Clean QuasiQuotes):**
```haskell
let css = [r|
.ti84-calculator {
  width: 400px;
  background: linear-gradient(145deg, #2c3e50, #34495e);
}
|]
```

### **HTML Templates**

```haskell
let htmlTemplate = [r|
<!DOCTYPE html>
<html>
  <head>
    <title>GhcCalc Calculator</title>
    <style>
      body { font-family: 'Computer Modern', serif; }
      .calculator { background: #2c3e50; }
    </style>
  </head>
  <body>
    <div class="calculator">
      <div class="display">{{expression}}</div>
    </div>
  </body>
</html>
|]
```

### **SQL Queries**

```haskell
let query = [r|
SELECT u.name, u.email, p.title
FROM users u
JOIN posts p ON u.id = p.author_id  
WHERE u.active = TRUE
  AND p.published_at > ?
  AND p.category IN ('math', 'science')
ORDER BY p.published_at DESC
LIMIT 50
|]
```

### **LaTeX Documents**

```haskell
let latexDoc = [r|
\documentclass{article}
\usepackage{amsmath}
\usepackage{amssymb}

\begin{document}
\title{Mathematical Calculations}
\author{GhcCalc}
\maketitle

\section{Quadratic Formula}
The solutions to $ax^2 + bx + c = 0$ are:
$$x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}$$

\end{document}
|]
```

### **JSON Templates**

```haskell
let jsonConfig = [r|
{
  "calculator": {
    "mode": "scientific",
    "precision": 15,
    "angleMode": "radians"
  },
  "display": {
    "theme": "dark",
    "fontSize": 14,
    "showHistory": true
  },
  "features": [
    "symbolic_computation",
    "graphing", 
    "programming"
  ]
}
|]
```

## 🔧 **Setup Instructions**

### **1. Add to Cabal File**
```cabal
build-depends:
  base >= 4.14,
  raw-strings-qq >= 1.1,
  -- ... other dependencies
```

### **2. Enable Language Extension**
```haskell
{-# LANGUAGE QuasiQuotes #-}
```

### **3. Import the QuasiQuoter**
```haskell
import Text.RawString.QQ (r)
```

### **4. Use Raw Strings**
```haskell
let content = [r|
Your multi-line content here
No escaping needed!
Quotes "work" fine
Backslashes \ work too
|]
```

## 🚀 **Advanced QuasiQuote Techniques**

### **String Interpolation (with `interpolate` package)**

```haskell
{-# LANGUAGE QuasiQuotes #-}
import Data.String.Interpolate (i)

let userName = "Alice"
let css = [i|
.welcome-${userName} {
  content: "Hello, ${userName}!";
  color: ${if userName == "Alice" then "blue" else "red"};
}
|]
```

### **Custom QuasiQuoters for Domain-Specific Languages**

```haskell
-- Define custom CSS QuasiQuoter with validation
{-# LANGUAGE QuasiQuotes #-}
import Text.CSS.QQ (css)  -- Hypothetical package

let styles = [css|
.calculator {
  width: 400px;
  /* QuasiQuoter can validate CSS syntax at compile time */
}
|]
```

## 🎨 **Editor Support**

### **VS Code**
- Install "Haskell" extension
- QuasiQuotes get proper syntax highlighting
- CSS/HTML/SQL in `[r|...|]` blocks are highlighted correctly

### **Vim/NeoVim**
- Use `haskell-vim` plugin
- Add syntax highlighting for QuasiQuotes

### **Emacs**
- Use `haskell-mode`
- Configure multi-mode for QuasiQuote content

## ✨ **Benefits for GhcCalc**

Our TI-84 calculator interfaces now have:

1. **Readable CSS** - Easy to tweak button styles and layouts
2. **Maintainable HTML** - Can copy examples from CodePen/CSS frameworks
3. **Professional presentation** - Clean code that's easy to show to others
4. **Developer-friendly** - No more fighting with escape characters

## 🏆 **Conclusion**

**QuasiQuotes with raw strings are the Python `"""` equivalent for Haskell**, but actually better because:

- ✅ **Compile-time validation** possible with custom QuasiQuoters
- ✅ **Type-safe string interpolation** available
- ✅ **Editor integration** with proper syntax highlighting
- ✅ **Zero runtime overhead** - strings are compiled into the binary

**Bottom line**: If you're embedding multi-line text in Haskell and not using QuasiQuotes, you're making your life unnecessarily difficult!

```haskell
-- This is the way ✨
let beautifulCode = [r|
No more escape character nightmares!
Clean, readable, maintainable.
Your future self will thank you.
|]
```