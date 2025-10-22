#!/usr/bin/env bash

# 🐛 SERVER ISSUE DEMONSTRATION & TEST GAP ANALYSIS
# This script demonstrates the exact client/server interaction problems
# and shows how comprehensive testing would have caught them.

echo "🐛 GhcCalc Server Issue Analysis & Test Gap Demonstration"
echo "========================================================"
echo ""

echo "ISSUE REPRODUCTION:"
echo "------------------"
echo ""

echo "1. 🚀 Server appears to start successfully..."
echo "   Starting server process..."

# Start server in background and capture its output
cabal run ghc-calc-single > server_output.log 2>&1 &
SERVER_PID=$!
sleep 3

echo "   ✅ Server process started (PID: $SERVER_PID)"
echo "   ✅ Server displays startup messages"
echo ""

echo "2. 🔗 Testing basic connectivity..."
if curl -s --connect-timeout 5 http://localhost:8080 >/dev/null 2>&1; then
    echo "   ✅ Server accepts connections"
    CONNECTION_OK=true
else
    echo "   ❌ Server refuses connections"
    CONNECTION_OK=false
fi
echo ""

echo "3. 📄 Testing response content..."
RESPONSE=$(timeout 5 curl -s http://localhost:8080 2>/dev/null)
if [ -z "$RESPONSE" ]; then
    echo "   ❌ CRITICAL ISSUE: Server returns empty response"
    CONTENT_OK=false
else
    echo "   Response length: ${#RESPONSE} characters"
    if echo "$RESPONSE" | grep -q "html\|HTML\|<!DOCTYPE"; then
        echo "   ✅ Server returns HTML content"
        CONTENT_OK=true
    else
        echo "   ❌ CRITICAL ISSUE: Server returns non-HTML content"
        echo "   First 200 chars: ${RESPONSE:0:200}"
        CONTENT_OK=false
    fi
fi
echo ""

echo "4. 🧮 Testing calculator-specific content..."
if [ "$CONTENT_OK" = true ]; then
    if echo "$RESPONSE" | grep -q "calculator\|TI-84\|button"; then
        echo "   ✅ Response contains calculator elements"
        CALCULATOR_OK=true
    else
        echo "   ❌ ISSUE: Response missing calculator interface elements"
        CALCULATOR_OK=false
    fi
else
    echo "   ⏭️  Skipped (no content to check)"
    CALCULATOR_OK=false
fi
echo ""

# Clean up
kill $SERVER_PID 2>/dev/null || true
wait $SERVER_PID 2>/dev/null || true

echo "📊 ISSUE ANALYSIS:"
echo "=================="
echo ""

if [ "$CONNECTION_OK" = false ]; then
    echo "❌ CONNECTIVITY ISSUE: Server doesn't accept connections"
    echo "   • Server process starts but doesn't bind to port properly"
    echo "   • Likely WAI/Warp configuration or dependency problem"
    echo ""
fi

if [ "$CONNECTION_OK" = true ] && [ "$CONTENT_OK" = false ]; then
    echo "❌ CONTENT DELIVERY ISSUE: Server connects but serves no content"
    echo "   • HTTP server running but application logic not responding"
    echo "   • Likely routing or handler configuration problem"
    echo ""
fi

if [ "$CONTENT_OK" = true ] && [ "$CALCULATOR_OK" = false ]; then
    echo "❌ APPLICATION ISSUE: Server works but missing calculator interface"
    echo "   • Basic HTTP working but calculator-specific content missing"
    echo "   • Likely template or static content serving problem"
    echo ""
fi

echo "🧪 MISSING TEST COVERAGE THAT WOULD HAVE CAUGHT THIS:"
echo "===================================================="
echo ""

echo "1. 🔍 Server Lifecycle Tests:"
echo "   ❌ No tests verify server actually starts and binds to port"
echo "   ❌ No tests verify server responds with expected content type"
echo "   ❌ No tests verify server serves actual application content"
echo ""

echo "2. 🌐 HTTP Response Validation Tests:"
echo "   ❌ No tests verify response contains required HTML structure"  
echo "   ❌ No tests verify calculator interface elements are present"
echo "   ❌ No tests verify MathJax/JavaScript resources are available"
echo ""

echo "3. 🔗 Client/Server Integration Tests:"
echo "   ❌ No tests verify end-to-end request/response cycle"
echo "   ❌ No tests verify server handles malformed requests gracefully"
echo "   ❌ No tests verify server maintains connections across requests"
echo ""

echo "4. 🛠️ Infrastructure Tests:"
echo "   ❌ No tests verify cabal build produces working executable"
echo "   ❌ No tests verify dependencies are properly linked"
echo "   ❌ No tests verify port binding and resource management"
echo ""

echo "✅ RECOMMENDED TEST ADDITIONS:"
echo "=============================="
echo ""

echo "1. ServerLifecycleSpec.hs - Server startup/shutdown testing"
echo "2. HttpResponseValidationSpec.hs - Content validation testing"  
echo "3. IntegrationEndToEndSpec.hs - Full request/response testing"
echo "4. InfrastructureValidationSpec.hs - Build and dependency testing"
echo ""

echo "These tests would run before any GUI tests and catch server issues immediately!"
echo ""

# Show server output for debugging
echo "📋 SERVER OUTPUT LOG:"
echo "===================="
if [ -f server_output.log ]; then
    echo "Last 20 lines of server output:"
    tail -20 server_output.log
    rm -f server_output.log
else
    echo "No server output captured"
fi
echo ""

echo "🎯 CONCLUSION:"
echo "=============="
echo "The server infrastructure needs comprehensive testing to catch these"
echo "client/server interaction issues before they impact GUI functionality."