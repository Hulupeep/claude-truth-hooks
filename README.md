# Claude Truth Enforcement Hooks 🚨

**Stop LLMs from lying about code functionality with automated verification hooks**

## The Problem

LLMs confidently make false claims:
- "Tests are passing!" → Empty test files
- "API works!" → Returns 404  
- "Button clicks properly!" → No event handlers
- "Database schema created!" → Empty tables

## The Solution

Force **executable proof** for every claim through hooks that automatically verify Claude's work.

## Quick Install

```bash
# Clone the repository
git clone https://github.com/Hulupeep/claude-truth-hooks.git
cd claude-truth-hooks

# Run installer
./install.sh
```

## Manual Setup

### 1. Choose Scope

**Global** (all projects):
```bash
mkdir -p ~/.claude/scripts
cp scripts/* ~/.claude/scripts/
cp configs/global-settings.json ~/.claude/settings.json
chmod +x ~/.claude/scripts/*
```

**Local** (single project):
```bash
mkdir -p .claude/scripts
cp scripts/* .claude/scripts/
cp configs/local-settings.json .claude/settings.json
chmod +x .claude/scripts/*
```

### 2. Test Installation

```bash
# Verify hooks are active
echo "Testing hook installation..."
jq . .claude/settings.json || jq . ~/.claude/settings.json
```

## What Gets Installed

### Core Verification Scripts

- **count-tests.sh** - Detects fake test files with no assertions
- **verify-ui.sh** - Ensures buttons have event handlers
- **verify-api.sh** - Tests API endpoints actually respond
- **verify-db.sh** - Validates database schemas exist
- **detect-project.sh** - Auto-detects project type and runs appropriate checks

### Hook Configurations

- **Test Validation** - Runs after test file edits
- **UI Verification** - Runs after component edits
- **API Testing** - Runs after API/route edits
- **TypeScript Checking** - Runs after TS/TSX edits
- **Build Verification** - Ensures code actually compiles

## How It Works

1. Claude edits a file
2. Hook matches the file pattern
3. Verification script runs automatically
4. If verification fails, Claude is notified
5. Claude must fix the issue before continuing

## Examples

### Test File Hook
When Claude writes a test:
```javascript
// empty.test.js
describe('User Auth', () => {
  it('should work', () => {
    // TODO
  })
})
```

Hook catches it:
```
❌ 1 TEST FILE BUT ZERO ASSERTIONS - FAKE TESTS
```

### UI Component Hook
When Claude creates a button without handlers:
```jsx
<button>Click me</button>
```

Hook catches it:
```
❌ INTERACTIVE COMPONENT WITH NO EVENT HANDLERS
```

## Configuration

Edit `.claude/settings.json` or `~/.claude/settings.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Write:*.test.*|Edit:*.test.*",
        "hooks": [
          {
            "type": "command",
            "command": "./scripts/count-tests.sh"
          }
        ]
      }
    ]
  }
}
```

## Supported Project Types

- Next.js / React / Vue
- Node.js / Express APIs
- TypeScript projects
- Python projects
- Rust / Go projects
- Generic web projects

## Troubleshooting

### Hooks not running?
```bash
# Check config
ls -la ~/.claude/settings.json
jq . ~/.claude/settings.json

# Test script manually
~/.claude/scripts/count-tests.sh
```

### Too strict?
Edit scripts to adjust thresholds or add exceptions.

### Performance issues?
Add timeouts to long-running checks:
```json
{"type": "command", "command": "timeout 30s ./scripts/verify-ui.sh"}
```

## Why This Matters

- **Saves hours** of debugging "working" code
- **Catches lies** immediately, not after deployment
- **Forces quality** through automated verification
- **Builds trust** in AI-generated code

## Contributing

PRs welcome! Add new verification scripts or improve existing ones.

## License

MIT - Use freely to keep your AI honest.