#!/bin/bash
# Verify API endpoints actually work

echo "🔍 Verifying API endpoints..."

# Check if this is an API project
if [ ! -f "package.json" ] && [ ! -f "requirements.txt" ] && [ ! -f "go.mod" ]; then
    echo "No recognized backend project files - skipping API verification"
    exit 0
fi

# Find package manager and try to start server
if [ -f "package.json" ]; then
    echo "Node.js project detected"
    
    # Check for dev script
    if grep -q '"dev"' package.json || grep -q '"start"' package.json; then
        # Start server in background
        if [ -f "pnpm-lock.yaml" ]; then
            timeout 10s pnpm dev >/dev/null 2>&1 &
        elif [ -f "yarn.lock" ]; then
            timeout 10s yarn dev >/dev/null 2>&1 &
        else
            timeout 10s npm run dev >/dev/null 2>&1 &
        fi
        
        SERVER_PID=$!
        sleep 3
        
        # Test common ports
        PORTS=(3000 3001 4000 5000 8000 8080)
        ACTIVE_PORT=""
        
        for port in "${PORTS[@]}"; do
            if curl -s "http://localhost:$port" >/dev/null 2>&1; then
                ACTIVE_PORT=$port
                echo "✅ Server responding on port $port"
                break
            fi
        done
        
        # Kill the server
        kill $SERVER_PID 2>/dev/null
        wait $SERVER_PID 2>/dev/null
        
        if [ -z "$ACTIVE_PORT" ]; then
            echo "⚠️ Server didn't respond on common ports"
        fi
    fi
fi

# Look for route definitions in code
echo "Scanning for API route definitions..."

# Node.js/Express routes
EXPRESS_ROUTES=$(grep -r "app\.\(get\|post\|put\|delete\|patch\)\|router\.\(get\|post\|put\|delete\|patch\)" . --include="*.js" --include="*.ts" 2>/dev/null | grep -v node_modules | wc -l)

# Next.js API routes
NEXTJS_ROUTES=$(find . -path "*/api/*.js" -o -path "*/api/*.ts" 2>/dev/null | grep -v node_modules | wc -l)

# FastAPI/Flask routes (Python)
PYTHON_ROUTES=$(grep -r "@app\.\(route\|get\|post\|put\|delete\)\|@router\." . --include="*.py" 2>/dev/null | wc -l)

TOTAL_ROUTES=$((EXPRESS_ROUTES + NEXTJS_ROUTES + PYTHON_ROUTES))

if [ "$TOTAL_ROUTES" -gt 0 ]; then
    echo "✅ Found $TOTAL_ROUTES API route definitions"
else
    echo "⚠️ No API routes found in code"
fi

# Check for common API patterns in last edited file
if [ -n "$CLAUDE_LAST_EDITED_FILE" ] && [ -f "$CLAUDE_LAST_EDITED_FILE" ]; then
    echo "Checking $CLAUDE_LAST_EDITED_FILE..."
    
    # Check for proper error handling
    ERROR_HANDLING=$(grep -c "catch\|\.catch\|try\|except\|res\.status\|return.*[4-5][0-9][0-9]" "$CLAUDE_LAST_EDITED_FILE" 2>/dev/null || echo 0)
    
    # Check for actual route handlers
    ROUTE_HANDLERS=$(grep -c "req.*res\|request.*response\|ctx\|params" "$CLAUDE_LAST_EDITED_FILE" 2>/dev/null || echo 0)
    
    if [ "$ROUTE_HANDLERS" -gt 0 ] && [ "$ERROR_HANDLING" -eq 0 ]; then
        echo "⚠️ API routes without error handling detected"
    elif [ "$ROUTE_HANDLERS" -gt 0 ]; then
        echo "✅ Found $ROUTE_HANDLERS route handlers with error handling"
    fi
fi

echo "✅ API verification complete"