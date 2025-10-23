#!/bin/bash

# ============================================================================
# 🛡️ GhcCalc Liquid Haskell Verification Script
# ============================================================================
#
# This script provides convenient commands for running Liquid Haskell
# verification on GhcCalc mathematical operations while preserving
# your fast development build performance.
#
# Usage:
#   ./verify_math.sh check      - Check if Liquid Haskell is installed
#   ./verify_math.sh install    - Install Liquid Haskell via Cabal
#   ./verify_math.sh core       - Verify core mathematical operations
#   ./verify_math.sh full       - Full verification with totality checking  
#   ./verify_math.sh incremental- Incremental verification (faster)
#   ./verify_math.sh build      - Build verification library
#   ./verify_math.sh demo       - Run verification demo

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m' 
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Project configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIQUID_SOURCES="$PROJECT_ROOT/src/GhcCalc/CAS/CoreSafe.hs"
BUILD_DIR="$PROJECT_ROOT/dist-newstyle"
LIQUID_CACHE="$PROJECT_ROOT/.liquid"

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

print_header() {
    echo -e "${CYAN}============================================================================${NC}"
    echo -e "${CYAN}🛡️  GhcCalc Liquid Haskell Verification: $1${NC}" 
    echo -e "${CYAN}============================================================================${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

check_liquid_haskell() {
    if ! command -v liquid &> /dev/null; then
        return 1
    fi
    return 0
}

# ============================================================================
# VERIFICATION COMMANDS
# ============================================================================

cmd_check() {
    print_header "Checking Liquid Haskell Installation"
    
    if check_liquid_haskell; then
        LIQUID_VERSION=$(liquid --version 2>/dev/null | head -n1)
        print_success "Liquid Haskell is installed: $LIQUID_VERSION"
        
        # Check Z3 SMT solver
        if command -v z3 &> /dev/null; then
            Z3_VERSION=$(z3 --version | head -n1)
            print_success "Z3 SMT solver is available: $Z3_VERSION"
        else
            print_warning "Z3 SMT solver not found. Install with: sudo apt install z3"
        fi
        
        return 0
    else
        print_error "Liquid Haskell is not installed"
        print_info "Install with: cabal install liquidhaskell"
        return 1
    fi
}

cmd_install() {
    print_header "Installing Liquid Haskell"
    
    print_info "Installing Liquid Haskell via Cabal..."
    cabal update
    cabal install liquidhaskell
    
    print_info "Installing Z3 SMT solver..."
    if command -v apt &> /dev/null; then
        sudo apt update && sudo apt install -y z3
    elif command -v brew &> /dev/null; then
        brew install z3
    else
        print_warning "Please install Z3 manually for your system"
    fi
    
    print_success "Liquid Haskell installation completed"
}

cmd_core() {
    print_header "Verifying Core Mathematical Operations"
    
    if ! check_liquid_haskell; then
        print_error "Liquid Haskell not found. Run: $0 install"
        return 1
    fi
    
    print_info "Verifying: $LIQUID_SOURCES"
    
    # Run Liquid Haskell with safe target
    liquid --target=safe "$LIQUID_SOURCES"
    
    if [ $? -eq 0 ]; then
        print_success "Core mathematical operations verified successfully!"
        print_info "✅ Division by zero prevention verified"
        print_info "✅ Square root domain (x ≥ 0) verified"  
        print_info "✅ Logarithm domain (x > 0) verified"
        print_info "✅ Trigonometric bounds verified"
    else
        print_error "Verification failed. Check the Liquid Haskell output above."
        return 1
    fi
}

cmd_full() {
    print_header "Full Mathematical Safety Verification"
    
    if ! check_liquid_haskell; then
        print_error "Liquid Haskell not found. Run: $0 install"
        return 1
    fi
    
    print_info "Running full verification with totality checking..."
    
    # Run with maximum verification settings
    liquid --target=safe --totality --check-measure-bodies "$LIQUID_SOURCES"
    
    if [ $? -eq 0 ]; then
        print_success "Full mathematical safety verification completed!"
    else
        print_error "Full verification failed"
        return 1  
    fi
}

cmd_incremental() {
    print_header "Incremental Verification (Fast)"
    
    if ! check_liquid_haskell; then
        print_error "Liquid Haskell not found. Run: $0 install"
        return 1
    fi
    
    print_info "Running incremental verification..."
    
    # Use diff mode for faster checking of only changed proofs
    liquid --diff --target=safe "$LIQUID_SOURCES"
    
    if [ $? -eq 0 ]; then
        print_success "Incremental verification completed successfully!"
    else
        print_warning "Incremental verification found issues"
        return 1
    fi
}

cmd_build() {
    print_header "Building Verification Library with Cabal"
    
    print_info "Building lib:ghc-calc-verification with -fverification flag..."
    
    # Build the verification library using Cabal flag
    cabal build lib:ghc-calc-verification -fverification
    
    if [ $? -eq 0 ]; then
        print_success "Verification library built successfully!"
        print_info "This confirms Liquid Haskell integration with Cabal works"
    else
        print_error "Verification library build failed"
        print_warning "You may need to install Liquid Haskell: $0 install"
        return 1
    fi
}

cmd_demo() {
    print_header "Liquid Haskell Verification Demo"
    
    print_info "This demonstrates the mathematical safety guarantees..."
    echo
    
    # Show example safe operations
    cat << 'EOF'
🧮 Examples of what Liquid Haskell verifies:

✅ SAFE OPERATIONS (Verified at compile time):
   safeMathSqrt 4.0        -- ✓ Input ≥ 0, output ≥ 0  
   safeMathLog 10.0        -- ✓ Input > 0
   safeDivision 6.0 2.0    -- ✓ Divisor ≠ 0
   safeMathSin 1.57        -- ✓ Output bounded [-1,1]

❌ PREVENTED AT COMPILE TIME:
   safeMathSqrt (-4.0)     -- ✗ Negative input rejected
   safeMathLog 0.0         -- ✗ Non-positive input rejected  
   safeDivision 5.0 0.0    -- ✗ Division by zero rejected

🎯 LIQUID HASKELL REFINEMENT TYPES:
   {x:Double | x >= 0}     -- Non-negative numbers
   {x:Double | x > 0}      -- Positive numbers  
   {x:Double | x != 0}     -- Non-zero numbers
   {r:Double | -1 <= r && r <= 1}  -- Bounded outputs

EOF

    print_info "Running actual verification to demonstrate..."
    cmd_core
    
    if [ $? -eq 0 ]; then
        echo
        print_success "Demo completed! Your mathematical operations are now verifiably safe."
        print_info "Integration: Use 'ninja verify_safety' in your build workflow"
    fi
}

# ============================================================================
# MAIN COMMAND DISPATCHER  
# ============================================================================

case "${1:-help}" in
    check)
        cmd_check
        ;;
    install)  
        cmd_install
        ;;
    core)
        cmd_core
        ;;
    full)
        cmd_full
        ;;
    incremental)
        cmd_incremental
        ;;
    build)
        cmd_build
        ;; 
    demo)
        cmd_demo
        ;;
    help|*)
        echo -e "${PURPLE}🛡️  GhcCalc Liquid Haskell Verification Script${NC}"
        echo
        echo "Usage: $0 <command>"
        echo
        echo "Commands:"
        echo "  check       - Check if Liquid Haskell is installed"
        echo "  install     - Install Liquid Haskell and dependencies"
        echo "  core        - Verify core mathematical operations"  
        echo "  full        - Full verification with totality checking"
        echo "  incremental - Fast incremental verification"
        echo "  build       - Build verification library with Cabal"
        echo "  demo        - Run verification demonstration"
        echo "  help        - Show this help message"
        echo
        echo -e "${CYAN}Examples:${NC}"
        echo "  $0 demo                    # See what Liquid Haskell can do"
        echo "  $0 install                 # Set up Liquid Haskell"  
        echo "  $0 core                    # Verify your math is safe"
        echo
        echo -e "${CYAN}Integration with Ninja:${NC}"
        echo "  ninja verify_safety        # Same as '$0 core'"
        echo "  ninja verify_build         # Same as '$0 build'"
        echo "  ninja verify_full          # Same as '$0 full'"
        echo
        ;;
esac