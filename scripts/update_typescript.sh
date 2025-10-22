#!/bin/bash
# Script to update Haskell server with compiled TypeScript

echo "🔄 Updating Haskell server with compiled TypeScript..."

# Compile TypeScript first
echo "📦 Compiling TypeScript..."
cd /home/wilmer/python-work/GhcCalc
npx tsc

if [ $? -ne 0 ]; then
    echo "❌ TypeScript compilation failed!"
    exit 1
fi

echo "✅ TypeScript compiled successfully!"

# Read the compiled JavaScript
JS_CONTENT=$(cat dist/web/calculator.js)

# Escape special characters for Haskell string
JS_ESCAPED=$(echo "$JS_CONTENT" | sed 's/\\/\\\\/g' | sed 's/"/\\"/g' | sed 's/$/",/' | sed 's/^/    "/')

# Create temporary file with new JavaScript
cat > /tmp/new_ti84_js.hs << EOF
ti84AuthenticJS :: Text
ti84AuthenticJS = T.pack \$ unlines [
$JS_ESCAPED
    ""
    ]
EOF

echo "📝 Generated new Haskell JavaScript embedding"
echo "🔧 Manual update required: Replace ti84AuthenticJS in src/GhcCalc/Server/TI84AuthenticLayout.hs"
echo "📄 New content available in /tmp/new_ti84_js.hs"

# Show a preview
echo ""
echo "📊 Statistics:"
echo "   - Original calculator.js: $(wc -l src/web/calculator.js | cut -d' ' -f1) lines"
echo "   - Compiled TypeScript: $(wc -l dist/web/calculator.js | cut -d' ' -f1) lines"
echo "   - TypeScript features: Types, interfaces, comprehensive logging, testing integration"

echo ""
echo "✨ TypeScript conversion complete!"