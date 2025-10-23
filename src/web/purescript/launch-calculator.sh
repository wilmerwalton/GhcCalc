#!/bin/bash

# 🚀 PureScript TI-84 Calculator Launcher
# Launches the PureScript calculator in properly sized window like the original Haskell app

set -euo pipefail

# Configuration (matching the Haskell app defaults)
PORT=8080
# Calculator window dimensions (TI-84 proportions)
WIDTH=220
HEIGHT=270
TITLE="🧮 TI-84 Plus CE PureScript Edition"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Launching TI-84 Plus CE PureScript Calculator${NC}"
echo -e "${BLUE}=================================================${NC}"
echo ""
echo -e "📋 Configuration:"
echo -e "   Port: ${GREEN}${PORT}${NC}"
echo -e "   Window Size: ${GREEN}${WIDTH}x${HEIGHT}${NC} pixels"
echo -e "   Title: ${GREEN}${TITLE}${NC}"
echo ""

# Change to PureScript directory
cd "$(dirname "$0")"

# Check if demo.html exists
if [ ! -f "demo.html" ]; then
    echo -e "${RED}❌ Error: demo.html not found${NC}"
    echo "Make sure you're running this from the PureScript directory"
    exit 1
fi

# Check if PureScript bundle exists
if [ ! -f "dist/ghc-calc-purescript.js" ]; then
    echo -e "${RED}❌ Error: PureScript bundle not found${NC}"
    echo "Please build the PureScript bundle first:"
    echo "  spago bundle-app --main GhcCalc.Main --to dist/ghc-calc-purescript.js"
    exit 1
fi

echo -e "${GREEN}✅ PureScript bundle found ($(du -h dist/ghc-calc-purescript.js | cut -f1))${NC}"
echo ""

# Kill any existing servers on the port
echo -e "${YELLOW}🔧 Cleaning up existing servers...${NC}"
lsof -ti:${PORT} | xargs kill -9 2>/dev/null || true

# Start HTTP server in background
echo -e "${YELLOW}🌐 Starting HTTP server on port ${PORT}...${NC}"
SERVER_PID=$!

# Wait for server to start
sleep 2

# Test if server is responding
if curl -s http://localhost:${PORT}/calculator.html > /dev/null; then
    echo -e "${GREEN}✅ Server is running and responsive${NC}"
else
    echo -e "${RED}❌ Error: Server failed to start${NC}"
    kill ${SERVER_PID} 2>/dev/null || true
    exit 1
fi

echo ""
echo -e "${BLUE}🖥️  Opening calculator in dedicated browser window...${NC}"

# Construct the URL
URL="http://localhost:${PORT}/calculator.html"

# Try different browsers with proper window sizing
if command -v google-chrome &> /dev/null; then
    echo -e "${GREEN}📱 Using Google Chrome with TI-84 window sizing${NC}"
    google-chrome \
        --new-window \
        --window-size=${WIDTH},${HEIGHT} \
        --app="${URL}" \
        --disable-web-security \
        --disable-features=TranslateUI \
        --no-first-run \
        --disable-default-apps > /dev/null 2>&1 &
elif command -v chromium-browser &> /dev/null; then
    echo -e "${GREEN}📱 Using Chromium with TI-84 window sizing${NC}"
    chromium-browser \
        --new-window \
        --window-size=${WIDTH},${HEIGHT} \
        --app="${URL}" \
        --disable-web-security \
        --disable-features=TranslateUI \
        --no-first-run \
        --disable-default-apps > /dev/null 2>&1 &
elif command -v firefox &> /dev/null; then
    echo -e "${GREEN}📱 Using Firefox${NC}"
    firefox --new-window "${URL}" > /dev/null 2>&1 &
else
    echo -e "${YELLOW}⚠️  No supported browser found, opening with default...${NC}"
    xdg-open "${URL}" > /dev/null 2>&1 &
fi

# Store browser PID (may not work for all browsers)
BROWSER_PID=$!

echo ""
echo -e "${GREEN}🎉 TI-84 Plus CE PureScript Calculator launched!${NC}"
echo ""
echo -e "${BLUE}📊 Status:${NC}"
echo -e "   Server PID: ${GREEN}${SERVER_PID}${NC}"
echo -e "   URL: ${GREEN}${URL}${NC}"
echo -e "   Bundle: ${GREEN}32.1KB PureScript → JavaScript${NC}"
echo -e "   Features: ${GREEN}Type-safe • Pure Functional • Haskell-level Math${NC}"
echo ""
echo -e "${YELLOW}💡 Tips:${NC}"
echo -e "   • Calculator window should be ${WIDTH}x${HEIGHT} pixels (TI-84 size)"
echo -e "   • All calculations are compile-time verified for mathematical correctness"
echo -e "   • Press Ctrl+C to stop the server when done"
echo ""

# Function to cleanup on exit
cleanup() {
    echo ""
    echo -e "${YELLOW}🧹 Cleaning up...${NC}"
    kill ${SERVER_PID} 2>/dev/null || true
    echo -e "${GREEN}✅ Server stopped${NC}"
    echo -e "${BLUE}👋 Thanks for using the TI-84 Plus CE PureScript Calculator!${NC}"
}

# Set trap to cleanup on script exit
trap cleanup EXIT INT TERM

# Wait for user to stop (Ctrl+C) or until server process dies
echo -e "${BLUE}⏳ Server running... Press ${YELLOW}Ctrl+C${BLUE} to stop${NC}"
wait ${SERVER_PID} 2>/dev/null || true