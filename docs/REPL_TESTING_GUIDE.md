# 🧮 REPL Functionality Testing Suite

## Overview

The REPL Functionality Testing Suite provides comprehensive automated testing of all mathematical operations supported by the GhcCalc calculator. These tests ensure that basic arithmetic, symbolic algebra, calculus, equation solving, and other mathematical capabilities work correctly across all backends (JavaScript, Python/SymPy, Haskell).

## Test Categories

### 🧮 Basic Arithmetic Operations
Tests fundamental arithmetic operations that form the foundation of calculator functionality:
- Addition, subtraction, multiplication, division
- Power operations and roots
- Complex arithmetic expressions
- Numerical precision and accuracy

**Example Tests:**
- `2+3` → `5`
- `7*8*9` → `504`  
- `(15+25)/(4*2)` → `5.0`
- `2**10` → `1024`
- `sqrt(16)` → `4`

### 🔣 Symbolic Algebra Operations  
Tests computer algebra system capabilities for symbolic mathematics:
- Polynomial expansion and factorization
- Expression simplification
- Algebraic manipulation
- Variable handling

**Example Tests:**
- `expand((x+2)*(x+3))` → `x**2 + 5*x + 6`
- `factor(x**2 + 5*x + 6)` → `(x + 2)*(x + 3)`
- `simplify((x**2 + 2*x + 1)/(x + 1))` → `x + 1`

### 📐 Calculus Operations
Tests differential and integral calculus functionality:
- Differentiation of polynomials, trigonometric, and exponential functions
- Integration (indefinite and definite)
- Limit calculations
- Higher-order derivatives

**Example Tests:**
- `diff(x**3 + 2*x**2 + x, x)` → `3*x**2 + 4*x + 1`
- `integrate(3*x**2 + 4*x + 1, x)` → `x**3 + 2*x**2 + x`
- `limit(sin(x)/x, x, 0)` → `1`

### ⚖️ Equation Solving
Tests equation solving capabilities:
- Linear equations
- Quadratic and polynomial equations  
- Systems of equations
- Trigonometric equations

**Example Tests:**
- `solve(x**2 - 4, x)` → `[-2, 2]`
- `solve([x + y - 5, x - y - 1], [x, y])` → `{x: 3, y: 2}`

### 📊 Trigonometric Functions
Tests trigonometric and inverse trigonometric functions:
- Standard trigonometric functions (sin, cos, tan)
- Inverse functions (arcsin, arccos, arctan)
- Trigonometric identities
- Exact values for special angles

**Example Tests:**
- `sin(pi/6)` → `1/2`
- `simplify(sin(x)**2 + cos(x)**2)` → `1`

### 🔢 Matrix Operations
Tests linear algebra and matrix functionality:
- Matrix creation and manipulation
- Determinants and inverses
- Matrix multiplication
- Identity and special matrices

**Example Tests:**
- `Matrix([[1, 2], [3, 4]]).det()` → `-2`
- `eye(3)` → Identity matrix

## Running Tests

### Command-Line Usage

#### Run All REPL Tests
```bash
ninja test_repl
```

#### Run Specific Categories
```bash
ninja test_repl_basic      # Basic arithmetic only
ninja test_repl_algebra    # Symbolic algebra only
ninja test_repl_calculus   # Calculus operations only  
ninja test_repl_equations  # Equation solving only
ninja test_repl_performance # Performance tests only
```

#### Standard Test Suite Integration
```bash
cabal test                 # Run all tests (includes REPL tests)
ninja test                # Run all tests via Ninja
```

### Advanced Test Options

#### Run with Detailed Output
```bash
cabal test --test-show-details=always --test-options="--match 'REPL Functionality'"
```

#### Run Specific Test Pattern
```bash
cabal test --test-options="--match 'Basic Arithmetic Operations'"
cabal test --test-options="--match 'should handle Addition'"
```

## Test Architecture

### Test Server Management
- Each test category runs on isolated ports (18081-18087) to prevent interference
- Automatic server startup and cleanup using Haskell's `bracket` function
- Configurable timeouts to prevent hanging tests
- Proper resource management and cleanup

### API Testing Framework
- HTTP-based testing using `http-simple` library
- JSON request/response validation using `aeson`
- Comprehensive error handling and reporting
- LaTeX output verification alongside numerical results

### Performance Testing
- Rapid sequential calculation testing
- Timeout handling for long-running operations  
- Performance benchmarking and regression detection
- Resource usage monitoring

## Test Data Structure

### REPLTestCase Definition
```haskell
data REPLTestCase = REPLTestCase
  { testName :: String              -- Human-readable test name
  , inputCode :: T.Text            -- SymPy/mathematical expression
  , expectedResult :: Maybe T.Text  -- Expected numerical/symbolic result
  , expectedLatex :: Maybe T.Text   -- Expected LaTeX formatting
  , testCategory :: TestCategory   -- Test classification
  }
```

### Response Validation
- **Success Verification**: Ensures SymPy execution succeeds
- **Result Matching**: Compares actual vs. expected results
- **LaTeX Validation**: Verifies mathematical formatting
- **Error Reporting**: Detailed failure information with context

## Integration with Build System

### Ninja Integration
The REPL functionality tests are fully integrated into the Ninja build system:

```ninja  
# Individual test categories
build test_repl_basic: test_repl_basic
build test_repl_algebra: test_repl_algebra
build test_repl_calculus: test_repl_calculus

# Comprehensive testing
build test_repl: test_repl_functionality
```

### Cabal Integration
Tests are integrated into the standard Haskell test suite:

```cabal
test-suite ghc-calc-tests
  main-is: TestSuite.hs
  other-modules: Test.GhcCalc.Integration.REPLFunctionalitySpec
  build-depends: hspec, http-simple, aeson, time
```

## Error Handling and Debugging

### Test Failure Analysis
- **Network Errors**: Server connectivity issues
- **Timeout Errors**: Long-running calculations  
- **Result Mismatches**: Incorrect mathematical results
- **LaTeX Formatting**: Rendering validation failures

### Debugging Commands
```bash
# Run with verbose output
ninja test_repl 2>&1 | tee repl_test_log.txt

# Test specific functionality
curl -X POST http://localhost:8082/api/sympy/eval \
  -H "Content-Type: application/json" \
  -d '{"code":"expand((x+1)**2)"}'
```

### Common Issues
- **Port Conflicts**: Tests use ports 18081-18087
- **SymPy Dependencies**: Requires Python with SymPy installed
- **Timeout Issues**: Increase timeout for complex calculations
- **LaTeX Rendering**: Ensure MathJax/LaTeX libraries available

## Performance Characteristics

### Expected Performance
- **Basic Arithmetic**: < 1 second per operation
- **Symbolic Algebra**: 1-3 seconds per operation
- **Calculus Operations**: 2-5 seconds per operation  
- **Complex Equations**: 3-10 seconds per operation

### Performance Testing
```bash
ninja test_repl_performance  # Run performance benchmark suite
```

## Extending the Test Suite

### Adding New Test Categories
1. Define new `TestCategory` in `REPLFunctionalitySpec.hs`
2. Create test cases following existing patterns
3. Add to `allTests` collection
4. Update Ninja build rules for new category

### Adding Individual Tests
```haskell
newTest = REPLTestCase 
  "Test Name" 
  "mathematical_expression" 
  (Just "expected_result")
  (Just "expected_latex")
  TestCategory
```

### Custom Test Validation
Extend `validateTestResponse` function for specialized validation logic.

---

## Integration Status

✅ **Fully Integrated**: REPL functionality tests are now part of the automated test suite  
✅ **Ninja Commands**: All test categories accessible via ninja commands  
✅ **Cabal Integration**: Tests run with standard `cabal test` command  
✅ **CI/CD Ready**: Tests suitable for continuous integration pipelines  
✅ **Documentation**: Comprehensive testing documentation available

**Status**: The REPL functionality testing suite provides comprehensive coverage of mathematical operations with proper integration into the build system and development workflow.

*Last Updated: October 22, 2025*