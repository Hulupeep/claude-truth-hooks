#!/bin/bash
# Verify UI components have actual functionality

echo "🔍 Verifying UI functionality..."

# Check if we're in a UI project
if [ ! -f "package.json" ]; then
    echo "Not a Node.js project - skipping UI verification"
    exit 0
fi

# Check for React/Vue/Angular
IS_REACT=$(grep -q "react" package.json && echo 1 || echo 0)
IS_VUE=$(grep -q "vue" package.json && echo 1 || echo 0)
IS_ANGULAR=$(grep -q "@angular" package.json && echo 1 || echo 0)

if [ "$IS_REACT" -eq 0 ] && [ "$IS_VUE" -eq 0 ] && [ "$IS_ANGULAR" -eq 0 ]; then
    echo "Not a recognized UI framework - checking for basic interactivity"
fi

# Check the last edited file if available
if [ -n "$CLAUDE_LAST_EDITED_FILE" ] && [ -f "$CLAUDE_LAST_EDITED_FILE" ]; then
    echo "Checking $CLAUDE_LAST_EDITED_FILE for interactivity..."
    
    # Look for event handlers
    HANDLERS=$(grep -c "onClick\|onSubmit\|onChange\|addEventListener\|@click\|@submit\|(click)\|(submit)\|v-on:" "$CLAUDE_LAST_EDITED_FILE" 2>/dev/null || echo 0)
    
    # Look for button/form elements
    INTERACTIVE=$(grep -c "<button\|<form\|<input\|<select\|<textarea" "$CLAUDE_LAST_EDITED_FILE" 2>/dev/null || echo 0)
    
    if [ "$INTERACTIVE" -gt 0 ] && [ "$HANDLERS" -eq 0 ]; then
        echo "❌ INTERACTIVE ELEMENTS WITH NO EVENT HANDLERS DETECTED"
        echo "   Found $INTERACTIVE interactive elements but 0 event handlers"
        exit 1
    elif [ "$INTERACTIVE" -gt 0 ]; then
        echo "✅ Found $HANDLERS event handlers for $INTERACTIVE interactive elements"
    fi
fi

# Try to build the project
echo "Attempting build verification..."
if [ -f "package.json" ]; then
    # Check for build script
    if grep -q '"build"' package.json; then
        echo "Running build..."
        npm run build >/dev/null 2>&1 || pnpm build >/dev/null 2>&1 || yarn build >/dev/null 2>&1 || {
            echo "❌ BUILD FAILED - UI may be broken"
            exit 1
        }
        echo "✅ Build successful"
    fi
fi

# Check for Playwright tests if configured
if [ -f "playwright.config.ts" ] || [ -f "playwright.config.js" ]; then
    echo "Playwright detected - consider running: npx playwright test"
fi

echo "✅ UI verification complete"