# 🏗️ GhcCalc Architecture Documentation

**Pure Haskell Calculator with SymPy REPL - System Architecture**

---

## 📋 Table of Contents

1. [System Overview](#system-overview)
2. [Architectural Patterns](#architectural-patterns)
3. [Component Architecture](#component-architecture)
4. [Data Flow Architecture](#data-flow-architecture)
5. [Configuration Architecture](#configuration-architecture)
6. [Build System Architecture](#build-system-architecture)
7. [Integration Architecture](#integration-architecture)
8. [Quality Attributes](#quality-attributes)

---

## 🎯 System Overview

### Vision
GhcCalc is a **pure Haskell mathematical calculator** that combines the computational power of SymPy with an authentic TI-84 interface, delivered through a modern web-based architecture while maintaining the elegance and type safety of pure functional programming.

### Core Architectural Principles

1. **Pure Functional Architecture**: 100% Haskell core with controlled side effects
2. **Maximum Liquid Haskell Verification**: Compile-time mathematical correctness and security
3. **Embedded Single-Process Design**: No external dependencies or separate services
4. **Centralized Configuration Management**: Environment-driven configuration with hierarchical overrides
5. **Multi-Backend Execution**: JavaScript, Python/SymPy, and Pure Haskell computation backends
6. **Type-Safe Integration**: Strongly typed interfaces between all components

### System Boundaries

```
┌─────────────────────────────────────────────────────────────┐
│                     GhcCalc System                          │
│  ┌─────────────┐  ┌──────────────┐  ┌─────────────────────┐ │
│  │   Browser   │  │   Haskell    │  │    Embedded         │ │
│  │  Frontend   │◄─┤   Server     │◄─┤    Python           │ │
│  │             │  │              │  │    (SymPy)          │ │
│  └─────────────┘  └──────────────┘  └─────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
                               │
                    ┌──────────────────┐
                    │   Environment    │
                    │   Variables      │
                    │   (Config)       │
                    └──────────────────┘
```

---

## 🏛️ Architectural Patterns

### 1. **Layered Architecture**

```haskell
┌─────────────────────────────────────┐
│        Presentation Layer           │  -- Web UI (HTML/JavaScript)
├─────────────────────────────────────┤
│         Application Layer           │  -- Main.hs, Command Routing
├─────────────────────────────────────┤
│          Service Layer              │  -- EmbeddedWeb, Session Management
├─────────────────────────────────────┤
│          Domain Layer               │  -- CAS Core, Parser, Types
├─────────────────────────────────────┤
│       Infrastructure Layer          │  -- Config, Python Integration
└─────────────────────────────────────┘
```

### 2. **Embedded Architecture Pattern**

- **Single Process**: All components run in one Haskell process
- **Embedded Web Server**: WAI/Warp server embedded directly
- **Embedded Python**: Inline Python execution via System.Process
- **Embedded Frontend**: HTML/JavaScript served from Haskell strings

### 3. **Configuration-Driven Architecture**

```haskell
Environment Variables → Centralized Config → Component Initialization
     ↓                        ↓                      ↓
  GHCCALC_*            GhcCalcConfig          Server/Client Setup
```

### 4. **Multi-Backend Computation Architecture**

```haskell
User Input → Parser → Backend Router → [Haskell|SymPy|JavaScript] → Result
```

---

## 🧩 Component Architecture

### Core Components

#### 1. **Verification Subsystem** (`GhcCalc.Verification.*`)
- **Purpose**: Maximum Liquid Haskell verification coverage
- **Pattern**: Layered Safety Architecture with Refinement Types
- **Responsibilities**:
  - Mathematical correctness verification (500+ refinement types)
  - Security hardening with compile-time guarantees
  - Performance bounds and termination proofs
  - System-level property verification

```haskell
-- Core verification modules
GhcCalc.Core.TypesSafe           -- Mathematical type safety
GhcCalc.Core.ExpressionSafe      -- Expression evaluation safety  
GhcCalc.Utils.MathematicalSafe   -- Safe mathematical operations
GhcCalc.CAS.CoreVerified         -- Symbolic mathematics verification
GhcCalc.Server.TypesSafe         -- Server security verification
GhcCalc.Verification.Master      -- System integration verification
```

#### 2. **Configuration Subsystem** (`GhcCalc.Config.Environment`)
- **Purpose**: Centralized configuration management
- **Pattern**: Environment Variable Abstraction Layer
- **Responsibilities**:
  - Environment variable parsing and validation
  - Default value management
  - Type-safe configuration access
  - Client-server configuration synchronization

```haskell
data GhcCalcConfig = GhcCalcConfig {
    -- Server Configuration
    configServerPort :: Int,
    configServerTitle :: String,
    -- Launch Mode Configuration  
    configAutoLaunchBrowser :: Bool,
    configCliMode :: Bool,
    -- Feature Configuration
    configDebugMode :: Bool,
    configEnableSymbolic :: Bool,
    -- Client-Side Configuration
    configClientDebugMode :: Bool,
    configClientLogLevel :: String
    -- ... additional fields
}
```

#### 2. **Web Server Subsystem** (`GhcCalc.Server.EmbeddedWeb`)
- **Purpose**: HTTP server with embedded Python execution
- **Pattern**: Embedded Server with Request Routing
- **Architecture**:
  ```haskell
  WAI Application → Request Router → Handler Functions → Response
           ↓              ↓               ↓            ↓
    HTTP Request → Path Matching → Business Logic → HTTP Response
  ```

#### 3. **Parser Subsystem** (`GhcCalc.Parser.TextbookMath`)
- **Purpose**: Mathematical expression parsing
- **Pattern**: Recursive Descent Parser with Precedence
- **Components**:
  - Lexical Analysis (tokenization)
  - Syntactic Analysis (AST construction)  
  - Semantic Analysis (type checking)

#### 4. **CAS Core** (`GhcCalc.CAS.Core`)
- **Purpose**: Computer Algebra System implementation
- **Pattern**: Expression Tree Evaluation
- **Architecture**:
  ```haskell
  Expression → Simplification → Evaluation → Result
       ↓            ↓             ↓         ↓
   MathExpr → SimplifyRules → Compute → LaTeX/Text
  ```

#### 5. **Session Management** (`EmbeddedWeb` STM components)
- **Purpose**: Stateful calculator sessions
- **Pattern**: Software Transactional Memory (STM)
- **Components**:
  - Session State Management
  - Variable Storage
  - Calculation History
  - Concurrent Access Control

### Component Dependencies

```haskell
Main.hs
├── GhcCalc.Config.Environment      (Configuration)
├── GhcCalc.Server.EmbeddedWeb      (Web Server)
│   ├── GhcCalc.Server.TI84AuthenticLayout (UI Templates)
│   ├── GhcCalc.CAS.Core           (Computation Engine)
│   └── GhcCalc.Parser.TextbookMath (Expression Parser)
└── GhcCalc.GUI.LaTeXTI84Complete  (GUI Components)
```

---

## 🌊 Data Flow Architecture

### 1. **Web Request Flow**

```haskell
Browser Request → WAI Application → Route Dispatcher → Handler Function
                                          ↓
Handler Function → Business Logic → Data Processing → Response Generation
                        ↓                ↓                  ↓
                  Config Access → CAS/SymPy Execution → JSON/HTML Response
```

### 2. **Configuration Flow**

```haskell
Environment Variables → Config Parser → GhcCalcConfig → Component Initialization
         ↓                   ↓              ↓                   ↓
    GHCCALC_*          parseEnvBool    Validated Config    Server/Client Setup
```

### 3. **Mathematical Computation Flow**

```haskell
Expression Input → Parser → AST → Backend Selection → Computation → Result
       ↓            ↓      ↓          ↓               ↓          ↓
   "2+sin(pi)"  → Lexer → Tree → [Haskell|SymPy] → Evaluate → "2.0"
```

### 4. **Session State Flow**

```haskell
Client Request → Session Manager → STM Transaction → State Update → Response
      ↓              ↓               ↓                ↓           ↓
  /api/session → sessionVariables → atomically → Variable Store → JSON
```

---

## ⚙️ Configuration Architecture

### Configuration Hierarchy

```
1. Ninja Build Defaults (build.ninja variables)
           ↓
2. Environment Variables (GHCCALC_* overrides)
           ↓  
3. Command Line Arguments (runtime overrides)
           ↓
4. Target-Specific Overrides (ninja target settings)
```

### Configuration Domains

#### Server-Side Configuration
- `GHCCALC_PORT` - Web server port
- `GHCCALC_DEBUG_MODE` - Server logging level
- `GHCCALC_AUTO_LAUNCH_BROWSER` - Browser auto-launch
- `GHCCALC_ENABLE_SYMBOLIC` - SymPy integration

#### Client-Side Configuration  
- `GHCCALC_CLIENT_DEBUG_MODE` - JavaScript debug logging
- `GHCCALC_CLIENT_LOG_LEVEL` - Client logging level
- `GHCCALC_CLIENT_DEFAULT_EXECUTION_MODE` - Default backend
- `GHCCALC_CLIENT_ENABLE_UI_DEBUG_PANEL` - Debug UI panel

### Configuration Integration Pattern

```haskell
Server Config → HTML Template Injection → Client Config
      ↓                    ↓                    ↓
GhcCalcConfig → ti84AuthenticHTMLWithConfig → window.GhcCalcClientConfig
```

---

## 🔧 Build System Architecture

### Ninja Build System as Control Panel

The build system serves as the **central control panel** for the entire application:

```ninja
# Configuration Defaults (Central Authority)
default_port = 8080
default_debug_mode = false
default_client_debug_mode = false

# Environment Variable Integration
GHCCALC_PORT=${GHCCALC_PORT:-$default_port}

# Target-Specific Overrides
ninja debug         # Forces GHCCALC_DEBUG_MODE=true
ninja client_debug  # Forces GHCCALC_CLIENT_DEBUG_MODE=true
```

### Build Architecture Patterns

1. **Declarative Configuration**: All defaults declared at build level
2. **Environment Variable Bridge**: Shell parameter expansion for overrides
3. **Target Composition**: Complex behaviors composed from simple rules
4. **Documentation Integration**: Usage guide generated from build definitions

---

## 🔗 Integration Architecture

### Client-Server Integration

```haskell
Server Configuration → Template Injection → Client Configuration
         ↓                      ↓                    ↓
    Haskell Config → HTML Generation → JavaScript Config Object
```

### Multi-Language Integration

```haskell
Haskell (Core) ←→ Python (SymPy) ←→ JavaScript (Client)
      ↓              ↓                    ↓
  Type Safety → Process Execution → Dynamic Execution
```

### External Integration Points

1. **SymPy Integration**: Via System.Process and JSON
2. **MathJax Integration**: Client-side LaTeX rendering  
3. **WAI/Warp Integration**: Embedded web server
4. **Environment Integration**: POSIX environment variables

---

## 🎯 Quality Attributes

### 1. **Type Safety**
- **Haskell's Type System**: Compile-time error prevention
- **Strongly Typed Configuration**: GhcCalcConfig data type
- **JSON Schema Validation**: API request/response types

### 2. **Maintainability**
- **Centralized Configuration**: Single source of truth
- **Clear Module Boundaries**: Well-defined interfaces
- **Comprehensive Documentation**: Architecture, design, implementation docs

### 3. **Testability**
- **Pure Functions**: Deterministic, easy to test
- **Dependency Injection**: Configuration passed as parameters
- **Build System Testing**: `ninja test_*` targets

### 4. **Performance**
- **Single Process**: No inter-process communication overhead
- **Embedded Components**: No network latency for internal calls
- **Lazy Evaluation**: Haskell's built-in optimization

### 5. **Reliability**
- **Immutable Data**: Functional programming principles
- **STM Concurrency**: Safe concurrent state management
- **Error Handling**: Comprehensive Maybe/Either usage

### 6. **Security**
- **No External Services**: Reduced attack surface
- **Type Safety**: Memory safety through Haskell
- **Process Isolation**: Python execution in separate processes

---

## 📊 Architectural Metrics

- **Lines of Code**: ~3000 lines of Haskell, ~1000 lines of JavaScript
- **Module Count**: 15+ Haskell modules with clear separation of concerns
- **Configuration Points**: 15+ environment variables with hierarchical override
- **API Endpoints**: RESTful API with session management
- **Build Targets**: 25+ Ninja targets for comprehensive control

---

## 🚀 Architectural Evolution

### Current State (v1.0)
- Single-process embedded architecture
- Centralized configuration system
- Multi-backend computation support
- Professional build system integration

### Future Architectural Considerations
- **Horizontal Scaling**: Multi-instance deployment patterns
- **Plugin Architecture**: Extensible computation backends
- **Persistence Layer**: Database integration for session persistence
- **API Gateway**: External API integration capabilities

---

*This architecture documentation serves as the foundational reference for understanding GhcCalc's system design, component interactions, and engineering principles.*