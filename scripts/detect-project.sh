#!/bin/bash
# Auto-detect project type and run appropriate verification

echo "🔍 Detecting project type..."

PROJECT_TYPES=()

# Next.js
if [ -f "next.config.js" ] || [ -f "next.config.ts" ]; then
    echo "📦 Next.js project detected"
    PROJECT_TYPES+=("nextjs")
    
    # Try build
    if npm run build >/dev/null 2>&1 || pnpm build >/dev/null 2>&1; then
        echo "✅ Next.js build successful"
    else
        echo "⚠️ Next.js build failed"
    fi
fi

# React (Vite)
if [ -f "vite.config.ts" ] || [ -f "vite.config.js" ]; then
    echo "📦 Vite project detected"
    PROJECT_TYPES+=("vite")
    
    if npm run build >/dev/null 2>&1 || pnpm build >/dev/null 2>&1; then
        echo "✅ Vite build successful"
    else
        echo "⚠️ Vite build failed"
    fi
fi

# Create React App
if [ -f "public/manifest.json" ] && grep -q "react-scripts" package.json 2>/dev/null; then
    echo "📦 Create React App detected"
    PROJECT_TYPES+=("cra")
fi

# Angular
if [ -f "angular.json" ]; then
    echo "📦 Angular project detected"
    PROJECT_TYPES+=("angular")
    
    if command -v ng >/dev/null 2>&1; then
        if ng build --dry-run >/dev/null 2>&1; then
            echo "✅ Angular build check passed"
        else
            echo "⚠️ Angular build check failed"
        fi
    fi
fi

# Vue
if grep -q '"vue"' package.json 2>/dev/null; then
    echo "📦 Vue project detected"
    PROJECT_TYPES+=("vue")
fi

# Express/Node.js API
if grep -q "express" package.json 2>/dev/null; then
    echo "🔌 Express API detected"
    PROJECT_TYPES+=("express")
fi

# FastAPI
if [ -f "requirements.txt" ] && grep -q "fastapi" requirements.txt 2>/dev/null; then
    echo "🔌 FastAPI project detected"
    PROJECT_TYPES+=("fastapi")
fi

# Flask
if [ -f "requirements.txt" ] && grep -q "flask" requirements.txt 2>/dev/null; then
    echo "🔌 Flask project detected"
    PROJECT_TYPES+=("flask")
fi

# Django
if [ -f "manage.py" ]; then
    echo "🔌 Django project detected"
    PROJECT_TYPES+=("django")
fi

# Rust
if [ -f "Cargo.toml" ]; then
    echo "⚙️ Rust project detected"
    PROJECT_TYPES+=("rust")
    
    if cargo check >/dev/null 2>&1; then
        echo "✅ Rust check passed"
    else
        echo "⚠️ Rust check failed"
    fi
fi

# Go
if [ -f "go.mod" ]; then
    echo "⚙️ Go project detected"
    PROJECT_TYPES+=("go")
    
    if go build ./... >/dev/null 2>&1; then
        echo "✅ Go build successful"
    else
        echo "⚠️ Go build failed"
    fi
fi

# Python
if [ -f "requirements.txt" ] || [ -f "pyproject.toml" ] || [ -f "setup.py" ]; then
    echo "🐍 Python project detected"
    PROJECT_TYPES+=("python")
    
    # Basic syntax check on Python files
    PYTHON_FILES=$(find . -name "*.py" -not -path "./venv/*" -not -path "./.venv/*" | head -5)
    if [ -n "$PYTHON_FILES" ]; then
        for file in $PYTHON_FILES; do
            if ! python -m py_compile "$file" 2>/dev/null; then
                echo "⚠️ Python syntax error in $file"
                break
            fi
        done
    fi
fi

# Generic Node.js
if [ -f "package.json" ] && [ ${#PROJECT_TYPES[@]} -eq 0 ]; then
    echo "📦 Generic Node.js project detected"
    PROJECT_TYPES+=("nodejs")
    
    # TypeScript check
    if [ -f "tsconfig.json" ]; then
        echo "🔷 TypeScript configuration found"
        if command -v npx >/dev/null 2>&1; then
            if npx tsc --noEmit >/dev/null 2>&1; then
                echo "✅ TypeScript check passed"
            else
                echo "⚠️ TypeScript errors found"
            fi
        fi
    fi
fi

# Summary
if [ ${#PROJECT_TYPES[@]} -eq 0 ]; then
    echo "❓ Unknown project type - running generic checks"
else
    echo "✅ Detected: ${PROJECT_TYPES[*]}"
fi

# Run tests if available
if [ -f "package.json" ] && grep -q '"test"' package.json; then
    echo "🧪 Test script detected"
    if timeout 30s npm test >/dev/null 2>&1; then
        echo "✅ Tests passed"
    else
        echo "⚠️ Tests failed or timed out"
    fi
fi

echo "✅ Project detection complete"