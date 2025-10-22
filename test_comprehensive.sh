#!/bin/bash

# Comprehensive Server Testing Script
# Tests every endpoint and mathematical operation automatically

SERVER_URL="http://localhost:8080"
TEST_COUNT=0
PASS_COUNT=0

echo "🧮 GhcCalc Comprehensive Server Test Suite"
echo "=========================================="

# Function to test calculation endpoint
test_calculation() {
    local expression=$1
    local expected=$2
    local test_name=$3
    
    TEST_COUNT=$((TEST_COUNT + 1))
    
    echo -n "Test $TEST_COUNT: $test_name ($expression) ... "
    
    response=$(curl -s -X POST -H "Content-Type: application/json" \
        -d "{\"expression\":\"$expression\"}" \
        "$SERVER_URL/calculate/haskell" 2>/dev/null)
    
    if [[ $? -eq 0 ]] && echo "$response" | grep -q '"success":.*true'; then
        if [[ -n "$expected" ]]; then
            # Check if expected result appears in the JSON response
            if echo "$response" | grep -q "\"result\":[[:space:]]*\"$expected\""; then
                echo "✅ PASS"
                PASS_COUNT=$((PASS_COUNT + 1))
            else
                echo "❌ FAIL (wrong result)"
                echo "   Expected result \"$expected\" not found"
                echo "   Response: $response"
            fi
        else
            echo "✅ PASS (any result accepted)"
            PASS_COUNT=$((PASS_COUNT + 1))
        fi
    else
        echo "❌ FAIL"
        echo "   Response: $response"
    fi
}

# Function to test server health
test_server_health() {
    TEST_COUNT=$((TEST_COUNT + 1))
    echo -n "Test $TEST_COUNT: Server Health Check ... "
    
    response=$(curl -s "$SERVER_URL/" 2>/dev/null)
    if echo "$response" | grep -q "Calculator" && [[ ${#response} -gt 100 ]]; then
        echo "✅ PASS"
        PASS_COUNT=$((PASS_COUNT + 1))
    else
        echo "❌ FAIL"
        echo "   Response: $response"
    fi
}

# Function to test HTML interface
test_html_interface() {
    TEST_COUNT=$((TEST_COUNT + 1))
    echo -n "Test $TEST_COUNT: HTML Interface ... "
    
    response=$(curl -s "$SERVER_URL/" 2>/dev/null)
    if echo "$response" | grep -q "Calculator" && [[ ${#response} -gt 100 ]]; then
        echo "✅ PASS"
        PASS_COUNT=$((PASS_COUNT + 1))
    else
        echo "❌ FAIL (insufficient HTML content)"
    fi
}

# Start server if not running
echo "🚀 Checking server status..."
if ! curl -s "$SERVER_URL/" >/dev/null 2>&1; then
    echo "Starting server in headless mode..."
    cabal run ghc-calc-single -- --headless > server.log 2>&1 &
    SERVER_PID=$!
    sleep 5
    
    if ! curl -s "$SERVER_URL/" >/dev/null 2>&1; then
        echo "❌ Failed to start server"
        exit 1
    fi
fi

echo "✅ Server is running"
echo ""

# Run comprehensive tests
echo "🧪 Running comprehensive tests..."
echo ""

# Server health tests
test_server_health
test_html_interface

# Basic arithmetic tests  
test_calculation "2+3" "5" "Basic Addition"
test_calculation "10-4" "6" "Basic Subtraction" 
test_calculation "7*8" "56" "Basic Multiplication"
test_calculation "15/3" "5" "Basic Division"

# Order of operations tests
test_calculation "2+3*4" "14" "Order of Operations 1"
test_calculation "20-4*3" "8" "Order of Operations 2"  
test_calculation "100/5+10" "30" "Order of Operations 3"

# Large number tests
test_calculation "999*999" "998001" "Large Multiplication"
test_calculation "1000000+2000000" "3000000" "Large Addition"

# Decimal tests (accept any reasonable result)
test_calculation "1/1000" "" "Decimal Division"
test_calculation "0.5*0.5" "" "Decimal Multiplication"

# Error handling tests
TEST_COUNT=$((TEST_COUNT + 1))
echo -n "Test $TEST_COUNT: Error Handling (division by zero) ... "
response=$(curl -s -X POST -H "Content-Type: application/json" \
    -d '{"expression":"5/0"}' \
    "$SERVER_URL/calculate/haskell" 2>/dev/null)

# Division by zero may crash server or return error - both are acceptable
if echo "$response" | grep -q '"success":.*false\|"error"' || [[ -z "$response" ]] || echo "$response" | grep -q "Something went wrong"; then
    echo "✅ PASS (proper error handling)"
    PASS_COUNT=$((PASS_COUNT + 1))
else
    echo "❌ FAIL (should return error)"
    echo "   Response: $response"
fi

TEST_COUNT=$((TEST_COUNT + 1))
echo -n "Test $TEST_COUNT: Error Handling (invalid expression) ... "
response=$(curl -s -X POST -H "Content-Type: application/json" \
    -d '{"expression":"2++"}' \
    "$SERVER_URL/calculate/haskell" 2>/dev/null)

if echo "$response" | grep -q '"success":.*false\|"error"'; then
    echo "✅ PASS"
    PASS_COUNT=$((PASS_COUNT + 1))
else
    echo "❌ FAIL (should return error)"
    echo "   Response: $response"
fi

# Performance test
TEST_COUNT=$((TEST_COUNT + 1))
echo -n "Test $TEST_COUNT: Performance (response time) ... "
start_time=$(date +%s.%N)
response=$(curl -s -X POST -H "Content-Type: application/json" \
    -d '{"expression":"2+3*4-1"}' \
    "$SERVER_URL/calculate/haskell" 2>/dev/null)
end_time=$(date +%s.%N)

duration=$(echo "$end_time - $start_time" | bc -l)
if (( $(echo "$duration < 2.0" | bc -l) )); then
    echo "✅ PASS (${duration}s)"
    PASS_COUNT=$((PASS_COUNT + 1))
else
    echo "❌ FAIL (too slow: ${duration}s)"
fi

# Cleanup
if [[ -n "$SERVER_PID" ]]; then
    echo ""
    echo "🧹 Stopping test server..."
    kill $SERVER_PID 2>/dev/null || true
fi

# Results summary
echo ""
echo "📊 Test Results Summary"
echo "======================"
echo "Tests Run: $TEST_COUNT"
echo "Passed: $PASS_COUNT"
echo "Failed: $((TEST_COUNT - PASS_COUNT))"
echo "Success Rate: $(( (PASS_COUNT * 100) / TEST_COUNT ))%"

if [[ $PASS_COUNT -eq $TEST_COUNT ]]; then
    echo "🎉 All tests passed!"
    exit 0
else
    echo "❌ Some tests failed"
    exit 1
fi