#!/bin/bash
# GhcCalc Clean Script
# Removes build files and cache directories

echo "🧹 Cleaning GhcCalc build files..."

# Remove build directory
echo "🗑️  Removing build directory..."
rm -rf build/

# Remove any cache directories in source
echo "🗑️  Removing cache directories..."
find src/ -name "__pycache__" -type d -exec rm -rf {} + 2>/dev/null || true
find src/ -name "__coconut_cache__" -type d -exec rm -rf {} + 2>/dev/null || true

# Remove any compiled Python files that might be in source
echo "🗑️  Removing any Python files in source..."
find src/ -name "*.py" -not -path "*/numerical_stubs/*" -not -path "*/pade/*" -delete 2>/dev/null || true

echo "✅ Clean complete! Source directory now only contains .coco files."