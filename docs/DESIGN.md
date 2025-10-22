# 🎨 GhcCalc Design Documentation

**Pure Haskell Calculator with SymPy REPL - System Design**

---

## 📋 Table of Contents

1. [Design Philosophy](#design-philosophy)
2. [Design Patterns](#design-patterns)
3. [Module Design](#module-design)
4. [Interface Design](#interface-design)
5. [Configuration Design](#configuration-design)
6. [User Experience Design](#user-experience-design)
7. [API Design](#api-design)
8. [Data Model Design](#data-model-design)

---

## 🎯 Design Philosophy

### Core Design Principles

#### 1. **Pure Functional Design**
- **Immutability First**: All data structures are immutable by default
- **Referential Transparency**: Functions produce the same output for the same input
- **Controlled Side Effects**: IO operations clearly isolated and managed
- **Type-Driven Development**: Let the type system guide design decisions

#### 2. **Embedded Design Philosophy**
- **Single Process Principle**: Everything runs in one cohesive Haskell process
- **Zero External Dependencies**: No databases, message queues, or external services required
- **Self-Contained Deployment**: Single executable with embedded web assets
- **Immediate Availability**: No complex setup or configuration procedures

#### 3. **Configuration-Driven Design**
- **Environment-Centric**: All behavior configurable via environment variables
- **Hierarchical Defaults**: Sensible defaults with systematic override capability
- **Documentation as Code**: Configuration self-documenting through build system
- **Development-Production Parity**: Same configuration system across all environments

#### 4. **Professional Software Engineering**
- **Clean Architecture**: Clear separation of concerns across layers
- **SOLID Principles**: Applied through Haskell's type system and module design
- **Domain-Driven Design**: Mathematical computation as the core domain
- **Test-Driven Development**: Comprehensive testing through build system

---

## 🏗️ Design Patterns

### 1. **Reader Pattern for Configuration**

```haskell
-- Configuration passed implicitly through computation
type ConfiguredCalculation = Reader GhcCalcConfig

runCalculation :: GhcCalcConfig -> ConfiguredCalculation Result -> Result
runCalculation config calc = runReader calc config
```

**Benefits**:
- Eliminates configuration threading through function parameters
- Provides clean access to configuration at any call depth
- Maintains referential transparency

### 2. **Embedded Domain-Specific Language (EDSL)**

```haskell
-- Mathematical expressions as first-class Haskell values
data MathExpr = 
    Var String
  | Const Double  
  | Add MathExpr MathExpr
  | Mul MathExpr MathExpr
  | Apply String [MathExpr]  -- Functions like sin, cos, etc.
```

**Benefits**:
- Type-safe mathematical expressions
- Compile-time validation of mathematical operations
- Natural composition and transformation

### 3. **Template Method Pattern for Backends**

```haskell
class ComputationBackend b where
  evaluate :: b -> MathExpr -> IO (Either Error Result)
  formatOutput :: b -> Result -> OutputFormat -> Text

data HaskellBackend = HaskellBackend
data SymPyBackend = SymPyBackend  
data JavaScriptBackend = JavaScriptBackend
```

**Benefits**:
- Uniform interface across different computation engines
- Easy to add new backends
- Clean separation between computation and formatting

### 4. **Builder Pattern for HTML Generation**

```haskell
-- Server-to-client configuration injection
data ClientConfig = ClientConfig
  { clientDebugMode :: Bool
  , clientLogLevel :: String
  , clientDefaultExecutionMode :: String
  }

ti84AuthenticHTMLWithConfig :: ClientConfig -> Text
```

**Benefits**:
- Dynamic HTML generation with server state
- Type-safe template parameter injection
- Clear separation between static and dynamic content

### 5. **Command Pattern for User Actions**

```haskell
data CalculatorAction = 
    InsertNumber Int
  | InsertOperator Operator
  | InsertFunction Function
  | Calculate
  | Clear
  | StoreResult

handleAction :: CalculatorAction -> CalculatorState -> CalculatorState
```

**Benefits**:
- Uniform handling of user interactions
- Easy to extend with new calculator operations
- Clean separation between UI events and business logic

---

## 🧩 Module Design

### Design Principles for Modules

#### 1. **Single Responsibility Principle**
Each module has one clear, well-defined purpose:

```haskell
-- Configuration management only
module GhcCalc.Config.Environment where

-- Mathematical parsing only  
module GhcCalc.Parser.TextbookMath where

-- Web server functionality only
module GhcCalc.Server.EmbeddedWeb where
```

#### 2. **Interface Segregation**
Modules export only what clients need:

```haskell
module GhcCalc.Config.Environment (
    -- * Configuration Data Types
    GhcCalcConfig(..),
    -- * Environment Variable Accessors  
    getGhcCalcConfig,
    getServerPort,
    getDebugMode,
    -- * No internal implementation details exposed
) where
```

#### 3. **Dependency Inversion**
Higher-level modules don't depend on lower-level implementation details:

```haskell
-- Main.hs depends on interfaces, not implementations
import qualified GhcCalc.Config.Environment as Config
import qualified GhcCalc.Server.EmbeddedWeb as WebServer

main :: IO ()
main = do
    config <- Config.getGhcCalcConfig  -- Interface
    WebServer.launchCalculator config   -- Interface
```

### Module Hierarchy Design

```
GhcCalc/
├── Config/           -- Configuration management
│   └── Environment   -- Environment variable handling
├── Server/           -- Web server components  
│   ├── EmbeddedWeb   -- Main web server
│   └── TI84AuthenticLayout -- UI templates
├── CAS/              -- Computer algebra system
│   └── Core          -- Mathematical computation
├── Parser/           -- Expression parsing
│   └── TextbookMath  -- Mathematical notation parser
├── GUI/              -- User interface components
│   └── LaTeXTI84Complete -- TI-84 calculator interface
└── Core/             -- Fundamental types and utilities
    └── Types         -- Core data type definitions
```

**Design Rationale**:
- **Namespace Organization**: Clear logical grouping
- **Dependency Direction**: Dependencies flow upward and inward
- **Cohesion**: Related functionality grouped together
- **Decoupling**: Minimal interdependencies between modules

---

## 🔌 Interface Design

### 1. **Configuration Interface Design**

```haskell
-- Clean, typed interface for configuration access
class ConfigurationAccess m where
  getConfiguration :: m GhcCalcConfig
  getServerPort :: m Int
  getDebugMode :: m Bool
  
-- Implementation provides environment variable reading
instance ConfigurationAccess IO where
  getConfiguration = Config.getGhcCalcConfig
  getServerPort = Config.getServerPort  
  getDebugMode = Config.getDebugMode
```

**Design Benefits**:
- **Testability**: Easy to mock configuration in tests
- **Flexibility**: Different configuration sources possible
- **Type Safety**: Compile-time verification of configuration types

### 2. **Web API Interface Design**

```haskell
-- RESTful API design with clear resource modeling
GET  /                          -- Calculator UI
POST /api/sympy/eval           -- Evaluate expression
POST /api/sympy/session/new    -- Create session  
GET  /api/sympy/session/{id}   -- Get session state
POST /api/sympy/session/{id}/reset -- Reset session
```

**Design Principles**:
- **RESTful Resources**: Clear noun-based resource identification
- **HTTP Semantics**: Proper use of HTTP methods and status codes
- **Stateless Operations**: Each request contains all necessary information
- **JSON Communication**: Standard, language-agnostic data format

### 3. **Computation Backend Interface**

```haskell
-- Uniform interface for different computation backends
data EvaluationRequest = EvaluationRequest
  { expression :: Text
  , outputFormat :: OutputFormat
  , sessionContext :: Maybe SessionId
  }

data EvaluationResponse = EvaluationResponse  
  { result :: Text
  , latexOutput :: Maybe Text
  , errorMessage :: Maybe Text
  }

evaluateExpression :: EvaluationRequest -> IO EvaluationResponse
```

**Design Benefits**:
- **Backend Abstraction**: Client doesn't need to know which backend is used
- **Extensibility**: Easy to add new computation backends
- **Error Handling**: Structured error communication

---

## ⚙️ Configuration Design

### Centralized Configuration System Design

#### 1. **Configuration Data Model**

```haskell
data GhcCalcConfig = GhcCalcConfig {
    -- Server Configuration
    configServerPort :: Int,
    configServerTitle :: String,
    
    -- Feature Toggle Configuration  
    configDebugMode :: Bool,
    configEnableSymbolic :: Bool,
    configEnableLatex :: Bool,
    
    -- Client-Side Configuration
    configClientDebugMode :: Bool,
    configClientLogLevel :: String,
    configClientDefaultExecutionMode :: String
    
    -- UI Configuration
    configCalculatorWidth :: Int,
    configCalculatorHeight :: Int
} deriving (Show, Eq)
```

#### 2. **Configuration Hierarchy Design**

```
Ninja Build Defaults (Authoritative Source)
         ↓
Environment Variables (Override Layer)  
         ↓
Command Line Arguments (Runtime Override)
         ↓
Target-Specific Settings (Context Override)
         ↓
Final Configuration (Computed Values)
```

#### 3. **Environment Variable Design Convention**

```bash
# Systematic naming convention
GHCCALC_<DOMAIN>_<SETTING>

# Examples:
GHCCALC_SERVER_PORT=8080           # Server domain
GHCCALC_CLIENT_DEBUG_MODE=true     # Client domain  
GHCCALC_FEATURE_SYMBOLIC=false     # Feature domain
```

**Design Benefits**:
- **Namespace Isolation**: No conflicts with other applications
- **Self-Documenting**: Variable names clearly indicate purpose
- **Systematic**: Consistent pattern across all configuration

### Build System Integration Design

```ninja
# Configuration defaults as build-time constants
default_port = 8080
default_debug_mode = false

# Shell parameter expansion for environment override
GHCCALC_PORT=${GHCCALC_PORT:-$default_port}

# Target-specific override composition
ninja debug: run_with_debug_override
  GHCCALC_DEBUG_MODE=true $base_command
```

**Design Principles**:
- **Single Source of Truth**: Ninja build file is authoritative for defaults
- **Documentation Integration**: Configuration documented in usage guide
- **Override Composition**: Complex behaviors built from simple overrides

---

## 🎨 User Experience Design

### 1. **Authentic TI-84 Calculator Interface**

```html
<!-- Authentic button layout matching physical TI-84 -->
<div class="button-grid">
  <button class="calc-button btn-function">
    <span class="key-2nd">CATALOG</span>      <!-- 2nd function -->
    <span class="key-primary">APPS</span>      <!-- Primary function -->  
    <span class="key-alpha">J</span>          <!-- Alpha function -->
  </button>
</div>
```

**Design Decisions**:
- **Visual Fidelity**: Colors, fonts, and layout match physical calculator
- **Functional Authenticity**: Button behaviors mirror TI-84 operations
- **Multi-Function Keys**: Each key shows primary, 2nd, and alpha functions
- **Responsive Design**: Works on desktop and mobile devices

### 2. **Mathematical Expression Input Design**

```javascript
// Intelligent input handling
class MathematicalInputHandler {
  insertFunction(funcName) {
    // Automatically add parentheses for functions
    this.insertText(funcName + "(");
    this.setCursorAfterParenthesis();
  }
  
  insertOperator(operator) {
    // Smart operator insertion with spacing
    this.insertText(` ${operator} `);
  }
}
```

**User Experience Principles**:
- **Natural Mathematical Notation**: Users can type expressions naturally
- **Intelligent Assistance**: Auto-completion and formatting help
- **Error Prevention**: Input validation prevents common mistakes
- **Visual Feedback**: Real-time expression validation and highlighting

### 3. **Multi-Modal Result Display**

```haskell
data ResultDisplayMode = 
    NumericResult Double
  | SymbolicResult MathExpr  
  | LaTeXResult Text
  | GraphicalResult PlotData
```

**Display Strategy**:
- **Multiple Representations**: Show results in most appropriate format
- **LaTeX Rendering**: Beautiful mathematical typography via MathJax
- **Interactive Results**: Click to expand or change representation
- **History Preservation**: All calculations maintained in session history

---

## 🌐 API Design

### RESTful API Design Principles

#### 1. **Resource-Oriented Design**

```haskell
-- Sessions as first-class resources
POST /api/sympy/session/new
  → { "session_id": "uuid", "created": "timestamp" }
  
GET /api/sympy/session/{id}  
  → { "session_id": "uuid", "variables": {...}, "history": [...] }
```

#### 2. **Stateful Session Management**

```haskell
-- Session state encapsulation
data SessionState = SessionState
  { sessionVariables :: Map VariableName VariableValue
  , sessionHistory :: [CalculationEntry]  
  , sessionMode :: CalculationMode
  , sessionCreated :: UTCTime
  }
```

#### 3. **Comprehensive Error Handling**

```json
{
  "success": false,
  "error": {
    "type": "ParseError",
    "message": "Invalid mathematical expression", 
    "details": {
      "position": 15,
      "expected": "number or variable",
      "received": "unexpected symbol '@'"
    }
  }
}
```

### Client-Server Communication Design

```haskell
-- Type-safe JSON communication
data APIRequest = APIRequest
  { expression :: Text
  , outputFormat :: OutputFormat
  , sessionId :: Maybe SessionId
  } deriving (Generic, ToJSON, FromJSON)

data APIResponse = APIResponse
  { result :: Text
  , latex :: Maybe Text  
  , variables :: Map Text Text
  , sessionId :: SessionId
  } deriving (Generic, ToJSON, FromJSON)
```

---

## 📊 Data Model Design

### 1. **Mathematical Expression Model**

```haskell
-- Recursive expression tree structure
data MathExpr = 
    Variable Text                    -- x, y, theta
  | Constant Rational               -- 42, 3.14159, 1/3
  | BinaryOp BinOp MathExpr MathExpr -- addition, multiplication
  | UnaryOp UnOp MathExpr           -- negation, factorial  
  | FunctionCall Text [MathExpr]    -- sin(x), log(x, base)
  | Piecewise [(MathExpr, MathExpr)] -- piecewise functions
  deriving (Show, Eq, Generic)
```

**Design Benefits**:
- **Compositional**: Complex expressions built from simple parts
- **Type-Safe**: Invalid expressions prevented at compile time
- **Transformable**: Easy to implement simplification and evaluation
- **Serializable**: Can be converted to/from JSON for API communication

### 2. **Session State Model**

```haskell
-- Complete calculator session state
data CalculatorSession = CalculatorSession
  { sessionId :: SessionId
  , sessionVariables :: TVar (Map VariableName MathExpr)
  , sessionHistory :: TVar [CalculationEntry] 
  , sessionSettings :: TVar CalculatorSettings
  , sessionCreated :: UTCTime
  , sessionLastAccessed :: TVar UTCTime
  } deriving (Eq)

-- Individual calculation record
data CalculationEntry = CalculationEntry
  { calcExpression :: Text
  , calcResult :: MathExpr
  , calcLatex :: Maybe Text
  , calcTimestamp :: UTCTime
  , calcExecutionTime :: NominalDiffTime
  } deriving (Show, Eq, Generic)
```

**Concurrency Design**:
- **STM Integration**: Software Transactional Memory for safe concurrent access
- **Atomic Operations**: All session updates are atomic transactions
- **Deadlock Prevention**: STM automatically handles transaction conflicts

### 3. **Configuration Model**

```haskell
-- Hierarchical configuration with environment override
data ConfigurationSource = 
    DefaultValue
  | EnvironmentVariable Text
  | CommandLineArgument Text  
  | TargetOverride Text
  deriving (Show, Eq)

data ConfigurationEntry a = ConfigurationEntry
  { configValue :: a
  , configSource :: ConfigurationSource
  , configDocumentation :: Text
  } deriving (Show, Eq, Functor)
```

**Traceability Design**:
- **Source Tracking**: Know where each configuration value originated
- **Documentation Integration**: Self-documenting configuration
- **Override Auditing**: Clear visibility into configuration precedence

---

## 🎛️ Control Flow Design

### 1. **Request Processing Pipeline**

```haskell
processRequest :: GhcCalcConfig -> Request -> IO Response
processRequest config request = do
  -- Authentication & validation
  validateRequest request
  
  -- Route to appropriate handler  
  handler <- selectHandler (requestPath request)
  
  -- Execute with configuration context
  result <- runReaderT (handler request) config
  
  -- Format response
  formatResponse result
```

### 2. **Error Handling Strategy**

```haskell
-- Comprehensive error type hierarchy
data GhcCalcError =
    ParseError Text Position
  | EvaluationError Text  
  | SessionError SessionErrorType
  | ConfigurationError Text
  | NetworkError Text
  deriving (Show, Eq)

-- Error recovery with graceful degradation
handleError :: GhcCalcError -> IO (Either ErrorResponse SuccessResponse)
```

### 3. **Lifecycle Management**

```haskell
-- Application lifecycle with proper cleanup
data AppState = AppState
  { appConfig :: GhcCalcConfig
  , appSessions :: TVar (Map SessionId CalculatorSession)
  , appServer :: Server
  }

initializeApp :: IO AppState
runApp :: AppState -> IO ()
shutdownApp :: AppState -> IO ()
```

---

## 📈 Performance Design Considerations

### 1. **Lazy Evaluation Strategy**
- **On-Demand Computation**: Expensive calculations only performed when needed
- **Memoization**: Cache results of expensive operations
- **Streaming**: Large datasets processed incrementally

### 2. **Memory Management Design**
- **Immutable Data Structures**: Automatic memory management via GC
- **Session Cleanup**: Automatic cleanup of unused sessions
- **Resource Pooling**: Reuse of expensive resources like Python processes

### 3. **Concurrency Design**
- **STM for State**: Safe concurrent access to shared state
- **Async Operations**: Non-blocking I/O operations
- **Process Isolation**: Python execution in separate processes for safety

---

*This design documentation captures the detailed design decisions, patterns, and principles that make GhcCalc a well-engineered, maintainable, and extensible mathematical calculator application.*