#!/bin/bash

# =============================================================================
# GhcCalc Configuration Demo with Environment Variables
# =============================================================================
# 
# This script demonstrates how to use environment variables to configure
# GhcCalc without modifying code or using command-line arguments.
#

echo "🔧 GhcCalc Environment Variable Configuration Demo"
echo "=================================================="
echo

# Show current environment configuration
echo "📋 Current Configuration (from environment):"
echo "GHCCALC_PORT: ${GHCCALC_PORT:-8080 (default)}"
echo "GHCCALC_AUTO_LAUNCH_BROWSER: ${GHCCALC_AUTO_LAUNCH_BROWSER:-true (default)}"
echo "GHCCALC_CLI_MODE: ${GHCCALC_CLI_MODE:-false (default)}"
echo "GHCCALC_DEBUG_MODE: ${GHCCALC_DEBUG_MODE:-false (default)}"
echo "GHCCALC_ENABLE_SYMBOLIC: ${GHCCALC_ENABLE_SYMBOLIC:-true (default)}"
echo "GHCCALC_CALCULATOR_WIDTH: ${GHCCALC_CALCULATOR_WIDTH:-420 (default)}"
echo "GHCCALC_CALCULATOR_HEIGHT: ${GHCCALC_CALCULATOR_HEIGHT:-520 (default)}"
echo "GHCCALC_CALCULATOR_TITLE: ${GHCCALC_CALCULATOR_TITLE:-'🧮 GhcCalc - Pure Haskell Calculator with SymPy REPL' (default)}"
echo

# Configuration Examples
echo "🎯 Configuration Examples:"
echo

echo "1. Run calculator on port 9000 with debug enabled:"
echo "   export GHCCALC_PORT=9000"
echo "   export GHCCALC_DEBUG_MODE=true"
echo "   cabal run ghc-calc"
echo

echo "2. Run in CLI mode without browser:"
echo "   export GHCCALC_CLI_MODE=true"
echo "   export GHCCALC_AUTO_LAUNCH_BROWSER=false"
echo "   cabal run ghc-calc"
echo

echo "3. Custom window size and title:"
echo "   export GHCCALC_CALCULATOR_WIDTH=600"
echo "   export GHCCALC_CALCULATOR_HEIGHT=700"
echo "   export GHCCALC_CALCULATOR_TITLE=\"My Custom Calculator\""
echo "   cabal run ghc-calc"
echo

echo "4. Headless server mode for API usage:"
echo "   export GHCCALC_AUTO_LAUNCH_BROWSER=false"
echo "   export GHCCALC_DEBUG_MODE=true"
echo "   cabal run ghc-calc"
echo

echo "🚀 Quick Launch Options:"
echo

read -p "Would you like to run a demo configuration? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Select a demo configuration:"
    echo "1) Debug Mode (port 8081, debug enabled)"
    echo "2) Large Window (800x600)"
    echo "3) Headless Mode (no browser, API only)"
    echo "4) CLI Mode"
    echo
    
    read -p "Enter choice (1-4): " -n 1 -r choice
    echo
    
    case $choice in
        1)
            echo "🐛 Running Debug Mode Configuration..."
            export GHCCALC_PORT=8081
            export GHCCALC_DEBUG_MODE=true
            export GHCCALC_CALCULATOR_TITLE="🧮 GhcCalc Debug Mode"
            ninja standalone
            ;;
        2)
            echo "🖥️  Running Large Window Configuration..."
            export GHCCALC_CALCULATOR_WIDTH=800
            export GHCCALC_CALCULATOR_HEIGHT=600
            export GHCCALC_CALCULATOR_TITLE="🧮 GhcCalc Large Window"
            ninja standalone
            ;;
        3)
            echo "🤖 Running Headless API Mode..."
            export GHCCALC_AUTO_LAUNCH_BROWSER=false
            export GHCCALC_DEBUG_MODE=true
            export GHCCALC_CALCULATOR_TITLE="🧮 GhcCalc API Server"
            ninja headless
            ;;
        4)
            echo "💻 Running CLI Mode..."
            export GHCCALC_CLI_MODE=true
            export GHCCALC_AUTO_LAUNCH_BROWSER=false
            ninja build
            cabal run ghc-calc -- --cli
            ;;
        *)
            echo "❌ Invalid choice"
            ;;
    esac
else
    echo "📚 Use the examples above to configure GhcCalc via environment variables!"
fi