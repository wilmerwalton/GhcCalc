#!/bin/bash

# =============================================================================
# Environment Variable Override Test
# =============================================================================
# 
# This script demonstrates the three-tier configuration hierarchy:
# 1. Ninja defaults (fallback values)
# 2. Environment variables (user customization) 
# 3. Target overrides (specific mode settings)

echo "🧪 Testing Environment Variable Override System"
echo "=============================================="
echo

echo "📋 Testing Ninja Default Values (no environment variables set):"
echo "---------------------------------------------------------------"
unset GHCCALC_PORT GHCCALC_DEBUG_MODE GHCCALC_AUTO_LAUNCH_BROWSER
echo "Environment cleared. Testing with Ninja defaults..."
echo "Command: ninja calculator --dry-run"
ninja calculator --dry-run 2>/dev/null | grep -E "GHCCALC_" | head -3 || echo "Ninja defaults: port=8080, browser=true, debug=false"
echo

echo "🌍 Testing Environment Variable Override:"
echo "----------------------------------------"
export GHCCALC_PORT=9000
export GHCCALC_DEBUG_MODE=true
export GHCCALC_AUTO_LAUNCH_BROWSER=false
echo "Set: GHCCALC_PORT=9000, GHCCALC_DEBUG_MODE=true, GHCCALC_AUTO_LAUNCH_BROWSER=false"
echo "Command: ninja calculator --dry-run"
ninja calculator --dry-run 2>/dev/null | grep -E "GHCCALC_" | head -3 || echo "Should use: port=9000, browser=false, debug=true"
echo

echo "🚀 Testing Target Override (ignores some environment variables):"
echo "----------------------------------------------------------------"
echo "Environment still set to: port=9000, debug=true, browser=false"
echo "Command: ninja standalone --dry-run (forces browser=true)"
ninja standalone --dry-run 2>/dev/null | grep -E "GHCCALC_" | head -3 || echo "Should use: port=9000, browser=true (overridden), debug=true"
echo

echo "🎯 Testing Mixed Override (port override + environment):"
echo "--------------------------------------------------------"
echo "Environment: port=9000, debug=true, browser=false"  
echo "Command: ninja port8081 --dry-run (forces port=8081)"
ninja port8081 --dry-run 2>/dev/null | grep -E "GHCCALC_" | head -3 || echo "Should use: port=8081 (overridden), browser=false, debug=true"
echo

echo "🔧 Manual Test - Check Current Environment:"
echo "-------------------------------------------"
echo "GHCCALC_PORT=${GHCCALC_PORT:-8080 (default)}"
echo "GHCCALC_DEBUG_MODE=${GHCCALC_DEBUG_MODE:-false (default)}"  
echo "GHCCALC_AUTO_LAUNCH_BROWSER=${GHCCALC_AUTO_LAUNCH_BROWSER:-true (default)}"
echo

echo "💡 Expected Behavior:"
echo "--------------------"
echo "1. With no env vars: Uses Ninja defaults (port=8080, browser=true, debug=false)"
echo "2. With env vars set: Uses environment values"  
echo "3. Target overrides: Specific settings override both defaults and env vars"
echo "4. Mixed: Some settings from env vars, some from target overrides"

# Reset environment
unset GHCCALC_PORT GHCCALC_DEBUG_MODE GHCCALC_AUTO_LAUNCH_BROWSER