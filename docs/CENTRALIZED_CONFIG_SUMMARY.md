# 🔧 GhcCalc Centralized Configuration Summary

## **Complete Mode Flags and Configuration Analysis**

This document summarizes all the mode flags and configuration options found throughout the GhcCalc codebase that are now centralized in `GhcCalc.Config.Environment`.

### **✅ Centralized Environment Variables**

All configuration is now controlled through environment variables with sensible defaults:

| Environment Variable | Default | Description |
|---------------------|---------|-------------|
| `GHCCALC_PORT` | `8080` | Server port number |
| `GHCCALC_AUTO_LAUNCH_BROWSER` | `true` | Auto-launch browser window |
| `GHCCALC_CLI_MODE` | `false` | Enable CLI mode |
| `GHCCALC_WEB_MODE` | `true` | Enable web mode (default) |
| `GHCCALC_DEBUG_MODE` | `false` | Enable debug logging |
| `GHCCALC_ENABLE_SYMBOLIC` | `true` | Enable SymPy integration |
| `GHCCALC_HEADLESS_MODE` | `false` | Headless mode (no browser + debug) |
| `GHCCALC_CALCULATOR_WIDTH` | `420` | Browser window width |
| `GHCCALC_CALCULATOR_HEIGHT` | `520` | Browser window height |
| `GHCCALC_CALCULATOR_TITLE` | `"🧮 GhcCalc - Pure Haskell Calculator with SymPy REPL"` | Application title |
| `GHCCALC_ENABLE_LATEX` | `true` | LaTeX rendering enabled |
| `GHCCALC_ENABLE_ADVANCED_CAS` | `true` | Advanced CAS features |
| `GHCCALC_CUSTOM_STYLESHEET` | `None` | Custom CSS stylesheet path |

### **📋 Previous Scattered Configuration (Now Centralized)**

#### **1. Main.hs Command Line Flags:**
- `--cli` → `GHCCALC_CLI_MODE=true`
- `--web` → `GHCCALC_WEB_MODE=true` 
- `--debug` → `GHCCALC_DEBUG_MODE=true`
- `--test` → Sets debug mode and launches test suite
- `--port <N>` → `GHCCALC_PORT=<N>`
- `--title "<title>"` → `GHCCALC_CALCULATOR_TITLE="<title>"`
- `--help` → Shows usage instructions

#### **2. MainSingleProcess.hs Command Line Flags:**
- `--port <N>` → `GHCCALC_PORT=<N>`
- `--no-symbolic` → `GHCCALC_ENABLE_SYMBOLIC=false`
- `--debug` → `GHCCALC_DEBUG_MODE=true`
- `--no-browser` → `GHCCALC_AUTO_LAUNCH_BROWSER=false`
- `--headless` → `GHCCALC_HEADLESS_MODE=true`

#### **3. Build System (build.ninja) Targets:**
- `server_headless` → Sets headless mode via `--headless` flag
- `standalone` → Uses auto-launch browser configuration
- `server` → Standard server with browser

#### **4. EmbeddedServerConfig Settings:**
```haskell
data EmbeddedServerConfig = EmbeddedServerConfig {
    serverPort :: Int,                    -- GHCCALC_PORT
    serverTitle :: Text,                  -- GHCCALC_CALCULATOR_TITLE
    enableSymbolic :: Bool,               -- GHCCALC_ENABLE_SYMBOLIC
    enableDebug :: Bool,                  -- GHCCALC_DEBUG_MODE
    autoLaunchBrowser :: Bool,            -- GHCCALC_AUTO_LAUNCH_BROWSER
    calculatorWidth :: Int,               -- GHCCALC_CALCULATOR_WIDTH
    calculatorHeight :: Int,              -- GHCCALC_CALCULATOR_HEIGHT
    sessionStore :: SessionStore
}
```

#### **5. CalculatorSettings Configuration:**
```haskell
data CalculatorSettings = CalculatorSettings {
    calculatorPort :: PortNumber,         -- GHCCALC_PORT
    calculatorTitle :: String,            -- GHCCALC_CALCULATOR_TITLE
    enableLatexRendering :: Bool,         -- GHCCALC_ENABLE_LATEX
    enableAdvancedCAS :: Bool,            -- GHCCALC_ENABLE_ADVANCED_CAS
    showDebugInformation :: Bool,         -- GHCCALC_DEBUG_MODE
    customStylesheet :: Maybe String      -- GHCCALC_CUSTOM_STYLESHEET
}
```

### **🔄 How It Works**

#### **1. Centralized Access Functions:**
```haskell
-- Get complete configuration
getGhcCalcConfig :: IO GhcCalcConfig

-- Individual getters
getServerPort :: IO Int
getAutoLaunchBrowser :: IO Bool
getDebugMode :: IO Bool
-- ... etc
```

#### **2. Integration Points:**
- **EmbeddedWeb.hs**: `defaultEmbeddedConfig` reads environment variables
- **Main.hs**: `defaultCalculatorSettings` uses centralized config
- **MainSingleProcess.hs**: Uses centralized config with CLI overrides

#### **3. Command Line Override Logic:**
Command line arguments still work but now override environment variables:
1. Read environment variables as defaults
2. Apply command line overrides 
3. Use final configuration

### **🚀 Usage Examples**

#### **Environment Variable Configuration:**
```bash
# Debug mode on port 8081
export GHCCALC_PORT=8081
export GHCCALC_DEBUG_MODE=true
cabal run ghc-calc

# Headless API server
export GHCCALC_HEADLESS_MODE=true
ninja headless

# Large window mode
export GHCCALC_CALCULATOR_WIDTH=800
export GHCCALC_CALCULATOR_HEIGHT=600
ninja standalone

# CLI mode
export GHCCALC_CLI_MODE=true
cabal run ghc-calc
```

#### **Command Line Overrides (still work):**
```bash
# Override environment settings
cabal run ghc-calc -- --port 9000 --debug
cabal run ghc-calc-single -- --headless
```

### **✅ Benefits of Centralization**

1. **🔧 Single Source of Truth**: All configuration in one module
2. **🌍 Environment Variable Support**: Easy deployment configuration
3. **📝 Self-Documenting**: Clear variable names and descriptions
4. **🔄 Backward Compatible**: Command line flags still work
5. **🧹 Clean Code**: No scattered configuration throughout codebase
6. **🎛️ Flexible**: Easy to add new configuration options
7. **🐳 Container Friendly**: Perfect for Docker/Kubernetes deployments

### **📁 Files Modified**

- **NEW**: `src/GhcCalc/Config/Environment.hs` - Centralized configuration system
- **UPDATED**: `src/GhcCalc/Server/EmbeddedWeb.hs` - Uses centralized config
- **UPDATED**: `src/Main.hs` - Uses centralized config with CLI overrides
- **UPDATED**: `ghc-calc.cabal` - Added new module to build system
- **CREATED**: `config_demo.sh` - Demonstrates environment variable usage

The configuration system is now complete and provides a clean, centralized way to manage all application settings!