#!/bin/bash
# Verify database schema actually exists

echo "🔍 Verifying database schema..."

# Look for database files
FOUND_DB=0

# Check for Prisma
if [ -f "prisma/schema.prisma" ]; then
    echo "Prisma schema detected"
    FOUND_DB=1
    
    # Count models
    MODELS=$(grep -c "^model " prisma/schema.prisma 2>/dev/null || echo 0)
    
    if [ "$MODELS" -eq 0 ]; then
        echo "❌ PRISMA SCHEMA HAS NO MODELS DEFINED"
        exit 1
    else
        echo "✅ Found $MODELS database models in Prisma schema"
    fi
    
    # Try to generate client
    if command -v npx >/dev/null 2>&1; then
        npx prisma generate >/dev/null 2>&1 && echo "✅ Prisma client generated successfully"
    fi
fi

# Check for SQL files
SQL_FILES=$(find . -name "*.sql" 2>/dev/null | grep -v node_modules | wc -l)
if [ "$SQL_FILES" -gt 0 ]; then
    echo "Found $SQL_FILES SQL files"
    FOUND_DB=1
    
    # Count CREATE TABLE statements
    TABLES=$(grep -i "CREATE TABLE" $(find . -name "*.sql" | grep -v node_modules) 2>/dev/null | wc -l)
    
    if [ "$TABLES" -gt 0 ]; then
        echo "✅ Found $TABLES table definitions in SQL files"
    else
        echo "⚠️ SQL files exist but no CREATE TABLE statements found"
    fi
fi

# Check for migrations
if [ -d "migrations" ] || [ -d "db/migrations" ]; then
    echo "Migration directory found"
    FOUND_DB=1
    
    MIGRATION_COUNT=$(find . -path "*/migrations/*.sql" -o -path "*/migrations/*.js" -o -path "*/migrations/*.ts" 2>/dev/null | wc -l)
    
    if [ "$MIGRATION_COUNT" -gt 0 ]; then
        echo "✅ Found $MIGRATION_COUNT migration files"
    fi
fi

# Check for TypeORM entities
if grep -q "typeorm" package.json 2>/dev/null; then
    echo "TypeORM detected"
    FOUND_DB=1
    
    ENTITIES=$(grep -r "@Entity\|@Table" . --include="*.ts" --include="*.js" 2>/dev/null | grep -v node_modules | wc -l)
    
    if [ "$ENTITIES" -gt 0 ]; then
        echo "✅ Found $ENTITIES TypeORM entities"
    fi
fi

# Check for Mongoose schemas
if grep -q "mongoose" package.json 2>/dev/null; then
    echo "Mongoose detected"
    FOUND_DB=1
    
    SCHEMAS=$(grep -r "new.*Schema\|mongoose\.Schema" . --include="*.js" --include="*.ts" 2>/dev/null | grep -v node_modules | wc -l)
    
    if [ "$SCHEMAS" -gt 0 ]; then
        echo "✅ Found $SCHEMAS Mongoose schemas"
    fi
fi

# Check for Sequelize models
if grep -q "sequelize" package.json 2>/dev/null; then
    echo "Sequelize detected"
    FOUND_DB=1
    
    MODELS=$(grep -r "sequelize\.define\|class.*extends.*Model" . --include="*.js" --include="*.ts" 2>/dev/null | grep -v node_modules | wc -l)
    
    if [ "$MODELS" -gt 0 ]; then
        echo "✅ Found $MODELS Sequelize models"
    fi
fi

# Check last edited file for database patterns
if [ -n "$CLAUDE_LAST_EDITED_FILE" ] && [ -f "$CLAUDE_LAST_EDITED_FILE" ]; then
    if grep -q "schema\|model\|entity\|table\|migration" "$CLAUDE_LAST_EDITED_FILE" 2>/dev/null; then
        echo "Database-related file edited: $CLAUDE_LAST_EDITED_FILE"
        
        # Check for actual field definitions
        FIELDS=$(grep -c "String\|Number\|Boolean\|Date\|Integer\|VARCHAR\|TEXT\|type:" "$CLAUDE_LAST_EDITED_FILE" 2>/dev/null || echo 0)
        
        if [ "$FIELDS" -eq 0 ]; then
            echo "⚠️ Schema file with no field definitions"
        else
            echo "✅ Found $FIELDS field definitions"
        fi
    fi
fi

if [ "$FOUND_DB" -eq 0 ]; then
    echo "No database configuration found - skipping DB verification"
else
    echo "✅ Database verification complete"
fi