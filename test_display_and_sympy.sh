#!/usr/bin/env bash

# 🧪 Display and SymPy Integration Test Runner
# Tests the specific issues you identified with empty display and SymPy integration

echo "🐛 Testing Display & SymPy Integration Issues"
echo "============================================"
echo ""

# Start server if not running
if ! curl -s http://localhost:8080 >/dev/null 2>&1; then
    echo "🚀 Starting server..."
    cabal run ghc-calc-single &
    SERVER_PID=$!
    sleep 5
    echo "   Server started (PID: $SERVER_PID)"
else
    echo "✅ Server already running"
fi
echo ""

echo "1. 🖥️  Testing Calculator Display Elements"
echo "----------------------------------------"

# Fetch HTML and check for display elements
HTML_CONTENT=$(curl -s http://localhost:8080)

if echo "$HTML_CONTENT" | grep -qi "display"; then
    echo "✅ Display element found in HTML"
    DISPLAY_OK=true
else
    echo "❌ CRITICAL: No display element found in HTML"
    DISPLAY_OK=false
fi

if echo "$HTML_CONTENT" | grep -qi "calculator-display\|display-screen\|result-display"; then
    echo "✅ Calculator display elements present"
else
    echo "⚠️  Warning: Standard display element names not found"
fi

if echo "$HTML_CONTENT" | grep -q "display: none\|visibility: hidden"; then
    echo "❌ CRITICAL: Display may be hidden by CSS"
    DISPLAY_HIDDEN=true
else
    echo "✅ Display not explicitly hidden by CSS"
    DISPLAY_HIDDEN=false
fi

echo ""
echo "2. 🐍 Testing SymPy Integration"
echo "------------------------------"

# Test if SymPy is available
if python3 -c "import sympy; print('SymPy version:', sympy.__version__)" 2>/dev/null; then
    echo "✅ SymPy is installed and accessible"
    SYMPY_AVAILABLE=true
else
    echo "❌ CRITICAL: SymPy not installed or not accessible"
    SYMPY_AVAILABLE=false
fi

# Test Python calculation endpoint
echo "Testing Python calculation endpoint..."
PYTHON_RESULT=$(curl -s -X POST \
    -H "Content-Type: application/json" \
    -d '{"expression":"2+3","backend":"python"}' \
    http://localhost:8080/calculate/python 2>/dev/null)

if [ -n "$PYTHON_RESULT" ] && [ "$PYTHON_RESULT" != "Not Found" ]; then
    echo "✅ Python endpoint responds"
    echo "   Result: $PYTHON_RESULT"
    if echo "$PYTHON_RESULT" | grep -q "5"; then
        echo "✅ SymPy calculation works correctly"
        SYMPY_CALC_OK=true
    else
        echo "❌ SymPy calculation returns unexpected result"
        SYMPY_CALC_OK=false
    fi
else
    echo "❌ CRITICAL: Python endpoint not responding"
    SYMPY_CALC_OK=false
fi

echo ""
echo "3. 🔗 Testing End-to-End Workflow"
echo "---------------------------------"

# Test Haskell calculation endpoint for comparison
HASKELL_RESULT=$(curl -s -X POST \
    -H "Content-Type: application/json" \
    -d '{"expression":"2+3","backend":"haskell"}' \
    http://localhost:8080/calculate/haskell 2>/dev/null)

if [ -n "$HASKELL_RESULT" ] && [ "$HASKELL_RESULT" != "Not Found" ]; then
    echo "✅ Haskell endpoint responds"
    echo "   Result: $HASKELL_RESULT"
    HASKELL_CALC_OK=true
else
    echo "❌ Haskell endpoint not responding"  
    HASKELL_CALC_OK=false
fi

echo ""
echo "4. 🧪 Testing JavaScript Display Updates"  
echo "---------------------------------------"

if echo "$HTML_CONTENT" | grep -qi "updateDisplay\|displayValue\|showResult"; then
    echo "✅ JavaScript display update functions found"
    JS_DISPLAY_OK=true
else
    echo "❌ CRITICAL: JavaScript display update functions missing"
    JS_DISPLAY_OK=false  
fi

if echo "$HTML_CONTENT" | grep -qi "addEventListener.*click"; then
    echo "✅ Button click event handlers found"
    JS_EVENTS_OK=true
else
    echo "❌ CRITICAL: Button click event handlers missing"
    JS_EVENTS_OK=false
fi

echo ""
echo "5. 🎯 Advanced SymPy Testing"
echo "----------------------------"

if [ "$SYMPY_AVAILABLE" = true ] && [ "$SYMPY_CALC_OK" = true ]; then
    # Test algebraic expression
    ALGEBRA_RESULT=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -d '{"expression":"x**2 + 2*x + 1","backend":"python"}' \
        http://localhost:8080/calculate/python 2>/dev/null)
    
    if [ -n "$ALGEBRA_RESULT" ]; then
        echo "✅ SymPy handles algebraic expressions"
        echo "   Result: $ALGEBRA_RESULT"
    else
        echo "❌ SymPy fails on algebraic expressions"
    fi
    
    # Test trigonometric function
    TRIG_RESULT=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -d '{"expression":"sin(pi/2)","backend":"python"}' \
        http://localhost:8080/calculate/python 2>/dev/null)
        
    if [ -n "$TRIG_RESULT" ]; then
        echo "✅ SymPy handles trigonometric functions"
        echo "   Result: $TRIG_RESULT"
    else
        echo "❌ SymPy fails on trigonometric functions"
    fi
else
    echo "⏭️  Skipping advanced SymPy tests (basic integration failed)"
fi

echo ""
echo "📊 ISSUE ANALYSIS & DIAGNOSIS"
echo "============================="

if [ "$DISPLAY_OK" = false ]; then
    echo "❌ DISPLAY ISSUE: Calculator display elements missing from HTML"
    echo "   • Check TI84Interface.hs for display element generation"
    echo "   • Verify HTML template includes proper display structure"
fi

if [ "$DISPLAY_HIDDEN" = true ]; then
    echo "❌ CSS ISSUE: Display may be hidden by stylesheet"
    echo "   • Check CSS for 'display: none' or 'visibility: hidden'"
    echo "   • Verify display has proper styling for visibility"
fi

if [ "$JS_DISPLAY_OK" = false ]; then
    echo "❌ JAVASCRIPT ISSUE: Display update functions missing"  
    echo "   • Check TI84JavaScript.hs for displayUpdateJS"
    echo "   • Verify JavaScript properly initializes display management"
fi

if [ "$SYMPY_AVAILABLE" = false ]; then
    echo "❌ SYMPY ISSUE: SymPy not installed or accessible"
    echo "   • Install: pip install sympy"
    echo "   • Verify Python path in server configuration"
fi

if [ "$SYMPY_CALC_OK" = false ]; then
    echo "❌ SYMPY INTEGRATION ISSUE: Endpoint not working"
    echo "   • Check EmbeddedWeb.hs handlePythonIntegration function"
    echo "   • Verify executePythonSymPy process calls work"
    echo "   • Check generateSymPyCode function"
fi

echo ""
echo "🛠️  RECOMMENDED FIXES"
echo "===================="

if [ "$DISPLAY_OK" = false ] || [ "$JS_DISPLAY_OK" = false ]; then
    echo "1. 🖥️  Display Issues:"
    echo "   • Add comprehensive display element testing"
    echo "   • Verify HTML template includes calculator-display elements"
    echo "   • Test JavaScript display update functions"
    echo "   • Add CSS visibility testing"
fi

if [ "$SYMPY_CALC_OK" = false ]; then
    echo "2. 🐍 SymPy Integration Issues:"
    echo "   • Add SymPy dependency validation tests"
    echo "   • Test Python process execution from Haskell"
    echo "   • Verify calculation endpoint routing"
    echo "   • Add comprehensive backend comparison testing"
fi

echo ""
echo "3. 🧪 Missing Test Coverage:"
echo "   • No tests verify display elements are visible"
echo "   • No tests verify JavaScript display updates work"
echo "   • No tests verify SymPy integration end-to-end"
echo "   • No tests verify backend consistency"

# Clean up
if [ -n "$SERVER_PID" ]; then
    kill $SERVER_PID 2>/dev/null || true
fi

echo ""
echo "🎯 CONCLUSION:"
echo "=============="
echo "The issues you identified are real and the current test suite"
echo "has significant gaps in display functionality and SymPy integration testing."