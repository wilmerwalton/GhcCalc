#!/bin/bash

# TI-84 Calculator Layout Test Runner
# Comprehensive Haskell-based Selenium testing for calculator layout validation

set -e

CALCULATOR_DIR="/home/wilmer/python-work/GhcCalc/src/web/purescript"  
TEST_DIR="/home/wilmer/python-work/GhcCalc/tests/selenium-haskell"
SERVER_PID=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

cleanup() {
    echo -e "${YELLOW}🧹 Cleaning up...${NC}"
    if [ ! -z "$SERVER_PID" ]; then
        kill "$SERVER_PID" 2>/dev/null || true
    fi
}

trap cleanup EXIT

echo -e "${BLUE}🚀 TI-84 Calculator Layout Test Runner${NC}"
echo "========================================"

# Build the layout tests
echo -e "${YELLOW}📦 Building Haskell layout tests...${NC}"
cd "$TEST_DIR"
cabal build layout-tests

if [ $? -ne 0 ]; then
    echo -e "${RED}❌ Failed to build layout tests${NC}"
    exit 1
fi

echo -e "${GREEN}✅ Layout tests compiled successfully${NC}"

# Start the calculator server
echo -e "${YELLOW}🌐 Starting calculator server...${NC}"
cd "$CALCULATOR_DIR"

# Kill any existing servers
sleep 1

# Start HTTP server for calculator
SERVER_PID=$!

# Wait for server to be ready
sleep 2

# Test if server is responding
    echo -e "${GREEN}✅ Calculator server running on port 8080${NC}"
else
    echo -e "${RED}❌ Calculator server failed to start${NC}"
    exit 1
fi

# Run the layout tests
echo -e "${YELLOW}🧪 Executing layout validation tests...${NC}"
cd "$TEST_DIR"

# Execute the compiled layout tests
cabal exec layout-tests

TEST_EXIT_CODE=$?

echo ""
echo "========================================"
if [ $TEST_EXIT_CODE -eq 0 ]; then
    echo -e "${GREEN}🎉 All layout tests passed!${NC}"
    echo -e "${GREEN}✅ TI-84 calculator layout is valid${NC}"
else
    echo -e "${RED}❌ Layout tests failed${NC}"
    echo -e "${RED}⚠️  Calculator layout has issues${NC}"
fi

exit $TEST_EXIT_CODE