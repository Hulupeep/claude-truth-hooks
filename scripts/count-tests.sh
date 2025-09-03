#!/bin/bash
# Count real test assertions, not empty test files

echo "🔍 Counting actual test assertions..."

ASSERTIONS=$(grep -r "expect\|assert\|should" . --include="*.test.*" --include="*.spec.*" 2>/dev/null | grep -v node_modules | wc -l)
TEST_FILES=$(find . -name "*.test.*" -o -name "*.spec.*" 2>/dev/null | grep -v node_modules | wc -l)

if [ "$TEST_FILES" -eq 0 ]; then
    echo "No test files found in project"
    exit 0
fi

if [ "$ASSERTIONS" -eq 0 ]; then
    echo "❌ $TEST_FILES TEST FILES BUT ZERO ASSERTIONS - FAKE TESTS"
    exit 1
fi

if [ "$TEST_FILES" -gt 0 ]; then
    RATIO=$(echo "scale=1; $ASSERTIONS / $TEST_FILES" | bc -l 2>/dev/null || echo "0")
    echo "✅ Found $ASSERTIONS assertions across $TEST_FILES files (avg: $RATIO per file)"
    
    if [ $(echo "$RATIO < 2" | bc -l 2>/dev/null || echo "0") -eq 1 ]; then
        echo "⚠️ Low assertion density - may indicate placeholder tests"
    fi
fi