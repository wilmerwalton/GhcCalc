# GhcCalc Multi-Language Testing Framework 🧪

This document describes the comprehensive testing infrastructure for GhcCalc, covering multiple programming languages and testing methodologies.

## 🌟 Testing Overview

GhcCalc uses a multi-layered testing approach to ensure quality across all components:

- **🏗️ Haskell Testing**: HSpec for behavior-driven development, QuickCheck for property-based testing
- **📜 JavaScript/TypeScript Testing**: Vitest for unit tests, Jest for integration tests
- **🐍 Python Testing**: pytest for comprehensive testing with fixtures and parametrization
- **🖥️ GUI Testing**: Playwright for cross-browser end-to-end testing
- **🔄 Continuous Testing**: Watch mode and CI/CD integration

## 🚀 Quick Start

### Prerequisites

1. **Install Node.js dependencies:**
```bash
npm install
```

2. **Install Python dependencies:**
```bash
pip install -r requirements.txt
```

3. **Install Haskell dependencies:**
```bash
cabal update && cabal build --only-dependencies
```

4. **Install Playwright browsers:**
```bash
npx playwright install
```

### Running Tests

**Run all tests:**
```bash
ninja all-tests
```

**Run specific language tests:**
```bash
ninja haskell-tests     # Haskell (HSpec + QuickCheck)
ninja javascript-tests  # JavaScript/TypeScript (Vitest + Jest)
ninja python-tests      # Python (pytest)
ninja gui-tests         # GUI (Playwright)
```

**Continuous testing:**
```bash
ninja watch-tests       # Watch mode for all languages
```

## 🏗️ Haskell Testing

### Framework: HSpec + QuickCheck + Tasty

**Location:** `tests/haskell/`

**Configuration:** `ghc-calc.cabal` test suites

**Features:**
- Behavior-driven development with HSpec
- Property-based testing with QuickCheck
- Documentation testing with DocTest
- Coverage reporting

**Example test:**
```haskell
spec :: Spec
spec = describe "GhcCalc.Core.Expression" $ do
  it "evaluates addition correctly" $
    evaluateExpression (BinaryOp Add (Number 2.0) (Number 3.0)) []
      `shouldBe` Right (Number 5.0)
  
  it "addition is commutative" $ property $ \a b ->
    let expr1 = BinaryOp Add (Number a) (Number b)
        expr2 = BinaryOp Add (Number b) (Number a)
    in evaluateExpression expr1 [] == evaluateExpression expr2 []
```

**Running:**
```bash
ninja haskell-tests
# or
cabal test --enable-coverage
```

## 📜 JavaScript/TypeScript Testing

### Framework: Vitest + Jest

**Location:** `tests/javascript/`

**Configuration:** 
- `vitest.config.ts` - Unit tests
- `jest.config.ts` - Integration tests

**Features:**
- Fast unit testing with Vitest
- Integration testing with Jest
- TypeScript support
- Coverage reporting
- Custom matchers for mathematical operations

**Example test:**
```typescript
import { describe, it, expect } from 'vitest'
import { ExpressionParser } from '../src/expression-parser'

describe('ExpressionParser', () => {
  it('should evaluate simple arithmetic', () => {
    const expr = ExpressionParser.parse('2 + 3')
    const result = ExpressionParser.evaluate(expr)
    expect(result).toHaveCalculationResult(5)
  })
})
```

**Running:**
```bash
ninja javascript-tests
# or
npm test
```

## 🐍 Python Testing

### Framework: pytest

**Location:** `tests/python/`

**Configuration:** `pyproject.toml`

**Features:**
- Comprehensive test discovery
- Fixtures and parametrized tests
- Coverage reporting with HTML output
- Property-based testing with Hypothesis
- Integration with SymPy for mathematical validation

**Example test:**
```python
import pytest
from src.python.expression_parser import ExpressionParser

class TestExpressionParser:
    def test_basic_arithmetic(self):
        result = ExpressionParser.evaluate_string("2 + 3")
        assert result == 5.0
    
    @pytest.mark.parametrize("a,b", [(1, 2), (5, 3), (-2, 4)])
    def test_addition_commutativity(self, a: float, b: float):
        result1 = ExpressionParser.evaluate_string(f"{a} + {b}")
        result2 = ExpressionParser.evaluate_string(f"{b} + {a}")
        assert abs(result1 - result2) < 1e-10
```

**Running:**
```bash
ninja python-tests
# or
python -m pytest tests/python/ --cov=src --cov-report=html
```

## 🖥️ GUI Testing

### Framework: Playwright

**Location:** `tests/gui/`

**Configuration:** `playwright.config.ts`

**Features:**
- Cross-browser testing (Chrome, Firefox, Safari)
- Mobile and tablet viewport testing
- Visual regression testing
- Accessibility testing
- Performance monitoring

**Example test:**
```typescript
import { test, expect } from '@playwright/test'

test('calculator performs basic arithmetic', async ({ page }) => {
  await page.goto('/')
  
  await page.click('[data-testid="key-2"]')
  await page.click('[data-testid="key-+"]')
  await page.click('[data-testid="key-3"]')
  await page.click('[data-testid="key-="]')
  
  const display = page.locator('[data-testid="calculator-display"]')
  await expect(display).toContainText('5')
})
```

**Running:**
```bash
ninja gui-tests
# or
npx playwright test
```

## 🔄 Continuous Testing

### Watch Mode

**JavaScript/TypeScript:**
```bash
npm run test:watch
# or
ninja watch-tests
```

**Python:**
```bash
pytest-watch tests/python/
```

**Haskell:**
```bash
# Use ghcid for continuous compilation
ghcid --command="cabal repl" --test="main"
```

## 📊 Coverage Reports

### Haskell Coverage
- Generated automatically with `cabal test --enable-coverage`
- HTML reports in `dist-newstyle/build/.../hpc/`

### JavaScript/TypeScript Coverage
- Vitest: `coverage/` directory with HTML reports
- Jest: `coverage/integration/` directory

### Python Coverage
- HTML reports in `coverage/python/`
- Terminal summary with `--cov-report=term-missing`

### Combined Coverage
```bash
# Generate all coverage reports
ninja all-tests
```

## 🧪 Test Categories

### Unit Tests
- **Purpose**: Test individual functions and components
- **Location**: `tests/*/unit/`
- **Fast execution**: < 1 second per test

### Integration Tests  
- **Purpose**: Test component interactions
- **Location**: `tests/*/integration/`
- **Medium execution**: 1-10 seconds per test

### Property-Based Tests
- **Purpose**: Verify mathematical properties and edge cases
- **Frameworks**: QuickCheck (Haskell), Hypothesis (Python)
- **Automatic**: Generate thousands of test cases

### GUI Tests
- **Purpose**: End-to-end user interface testing
- **Location**: `tests/gui/`
- **Slow execution**: 10+ seconds per test

### Performance Tests
- **Purpose**: Verify calculation speed and memory usage
- **Markers**: `@pytest.mark.slow` (Python), `slow` (others)

## 🚀 CI/CD Integration

### GitHub Actions Example
```yaml
name: Multi-Language Testing
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
      - uses: actions/setup-python@v4
      - uses: actions/setup-haskell@v4
      
      - name: Install dependencies
        run: |
          npm install
          pip install -r requirements.txt
          cabal update && cabal build --only-dependencies
          npx playwright install
      
      - name: Run all tests
        run: ninja all-tests
      
      - name: Upload coverage
        uses: codecov/codecov-action@v3
```

## 🔧 Configuration Files

### Package Management
- `package.json` - Node.js dependencies and scripts
- `requirements.txt` - Python dependencies
- `ghc-calc.cabal` - Haskell dependencies and test suites

### Test Configuration
- `vitest.config.ts` - Vitest unit test configuration
- `jest.config.ts` - Jest integration test configuration
- `playwright.config.ts` - Playwright GUI test configuration
- `pyproject.toml` - pytest configuration

### Build System
- `build.ninja` - Ninja build system with test orchestration
- `tsconfig.json` - TypeScript compiler configuration

## 🎯 Best Practices

### 1. Test Naming
- **Descriptive**: `test_addition_is_commutative`
- **Behavior-focused**: `should_evaluate_complex_expressions`
- **Domain-specific**: `calculator_handles_division_by_zero`

### 2. Test Organization
- Group related tests in classes/describe blocks
- Use setup/teardown for common test data
- Separate unit, integration, and e2e tests

### 3. Mathematical Testing
- Use appropriate precision for floating-point comparisons
- Test edge cases (zero, infinity, NaN)
- Verify mathematical properties (commutativity, associativity)

### 4. Property-Based Testing
- Generate comprehensive test cases automatically
- Focus on invariants and mathematical properties
- Shrink failing cases to minimal examples

### 5. GUI Testing
- Use data-testid attributes for reliable selectors
- Test keyboard navigation and accessibility
- Include visual regression testing

## 🐛 Debugging Tests

### Haskell
```bash
cabal test --test-show-details=always
ghci tests/haskell/TestSuite.hs
```

### JavaScript/TypeScript
```bash
npm run test:debug
# or use VS Code debugger
```

### Python
```bash
pytest --pdb tests/python/
python -m pdb -m pytest tests/python/
```

### GUI Tests
```bash
npx playwright test --debug
npx playwright test --headed
```

## 📈 Performance Monitoring

### Test Execution Times
```bash
# Python: Show slowest tests
pytest --durations=10 tests/python/

# JavaScript: Coverage and timing
npm run test -- --reporter=verbose

# Haskell: Profiling
cabal test --enable-profiling
```

### Memory Usage
```bash
# Python memory profiling
mprof run python -m pytest tests/python/
mprof plot

# Monitor during GUI tests
npx playwright test --trace=on
```

## 🛠️ Troubleshooting

### Common Issues

**1. Haskell Build Failures**
```bash
cabal clean
cabal update
cabal build --only-dependencies
```

**2. Node Module Conflicts**
```bash
rm -rf node_modules package-lock.json
npm install
```

**3. Python Environment Issues**
```bash
python -m venv venv
source venv/bin/activate  # or venv\Scripts\activate on Windows
pip install -r requirements.txt
```

**4. Playwright Browser Issues**
```bash
npx playwright install --with-deps
```

### Test Debugging Tips

1. **Run single test**: Focus on failing test in isolation
2. **Use verbose output**: Enable detailed test reporting
3. **Check dependencies**: Ensure all required packages installed
4. **Verify environment**: Check language versions match requirements
5. **Clean build**: Remove build artifacts and rebuild

---

**Happy Testing!** 🧪✨

For more information, see individual test suite documentation in their respective directories.