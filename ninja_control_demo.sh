#!/bin/bash

# =============================================================================
# GhcCalc Central Control Panel - Ninja Configuration Demo
# =============================================================================
# 
# This script demonstrates the centralized configuration system using Ninja
# as the control panel with environment variable override capabilities.

echo "🎯 GhcCalc Central Control Panel"
echo "================================="
echo
echo "This system uses a 3-tier configuration hierarchy:"
echo "1. 📋 Ninja defaults (in build.ninja)"  
echo "2. 🌍 Environment variables (override defaults)"
echo "3. 🚀 Build targets (may override environment)"
echo

# Show current Ninja configuration defaults
echo "📋 Current Ninja Configuration Defaults:"
echo "----------------------------------------"
echo "GHCCALC_PORT = 8080"
echo "GHCCALC_AUTO_LAUNCH_BROWSER = true"
echo "GHCCALC_CLI_MODE = false"  
echo "GHCCALC_DEBUG_MODE = false"
echo "GHCCALC_ENABLE_SYMBOLIC = true"
echo "GHCCALC_CALCULATOR_WIDTH = 420"
echo "GHCCALC_CALCULATOR_HEIGHT = 520"
echo

echo "🌍 Current Environment Overrides:"
echo "---------------------------------"
echo "GHCCALC_PORT: ${GHCCALC_PORT:-'(using default: 8080)'}"
echo "GHCCALC_AUTO_LAUNCH_BROWSER: ${GHCCALC_AUTO_LAUNCH_BROWSER:-'(using default: true)'}"
echo "GHCCALC_CLI_MODE: ${GHCCALC_CLI_MODE:-'(using default: false)'}"
echo "GHCCALC_DEBUG_MODE: ${GHCCALC_DEBUG_MODE:-'(using default: false)'}"
echo "GHCCALC_ENABLE_SYMBOLIC: ${GHCCALC_ENABLE_SYMBOLIC:-'(using default: true)'}"
echo "GHCCALC_CALCULATOR_WIDTH: ${GHCCALC_CALCULATOR_WIDTH:-'(using default: 420)'}"
echo "GHCCALC_CALCULATOR_HEIGHT: ${GHCCALC_CALCULATOR_HEIGHT:-'(using default: 520)'}"
echo

echo "🚀 Available Ninja Targets (with mode overrides):"
echo "------------------------------------------------"
echo "Primary Modes:"
echo "  ninja calculator    # Default configuration"  
echo "  ninja standalone    # Forces browser=true"
echo "  ninja headless      # Forces browser=false, debug=true"
echo "  ninja debug         # Forces debug=true"
echo "  ninja cli           # Forces CLI mode"
echo
echo "Port Modes:"
echo "  ninja port8080      # Default port"
echo "  ninja port8081      # Alternative port"
echo
echo "Server Control:"
echo "  ninja server        # Respects environment"
echo "  ninja server_debug  # Forces debug mode"
echo "  ninja server_headless # Headless server"
echo

echo "💡 Example Usage Scenarios:"
echo "---------------------------"
echo
echo "1. 🐛 Debug on alternative port:"
echo "   export GHCCALC_PORT=9000"
echo "   export GHCCALC_DEBUG_MODE=true" 
echo "   ninja calculator"
echo
echo "2. 🖥️  Headless API server:"
echo "   ninja headless"
echo "   # This forces: browser=false, debug=true"
echo
echo "3. 🌐 Custom window size with browser:"
echo "   export GHCCALC_CALCULATOR_WIDTH=800"
echo "   export GHCCALC_CALCULATOR_HEIGHT=600"
echo "   ninja standalone"
echo
echo "4. 💻 CLI development mode:"
echo "   ninja cli"
echo "   # This forces: CLI=true, browser=false"
echo
echo "5. 🔄 Override environment with target:"
echo "   export GHCCALC_AUTO_LAUNCH_BROWSER=false"
echo "   ninja standalone  # Still launches browser (target override)"
echo

read -p "Would you like to launch a demo? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "Select a demonstration:"
    echo "1) Default Calculator (respects current environment)"
    echo "2) Debug Mode (forces debug=true)"
    echo "3) Headless API Server (forces browser=false, debug=true)"
    echo "4) Custom Port Demo (port 8081)"
    echo "5) CLI Mode (forces CLI=true)"
    echo
    
    read -p "Enter choice (1-5): " -n 1 -r choice
    echo
    
    case $choice in
        1)
            echo "🚀 Launching Default Calculator..."
            echo "Using: ninja calculator"
            ninja calculator
            ;;
        2)
            echo "🐛 Launching Debug Mode..."
            echo "Using: ninja debug" 
            ninja debug
            ;;
        3)
            echo "🖥️  Launching Headless API Server..."
            echo "Using: ninja headless"
            ninja headless
            ;;
        4)
            echo "🌐 Launching on Port 8081..."
            echo "Using: ninja port8081"
            ninja port8081
            ;;
        5)
            echo "💻 Launching CLI Mode..."
            echo "Using: ninja cli"
            ninja cli
            ;;
        *)
            echo "❌ Invalid choice"
            ;;
    esac
else
    echo "📚 Use the examples above to configure GhcCalc via the central control panel!"
fi