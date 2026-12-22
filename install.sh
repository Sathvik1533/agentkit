#!/usr/bin/env bash
# agentkit install.sh
# Bootstraps any project repo with agentkit standards.
# Run once at the root of a new project:
#   curl -sSL https://raw.githubusercontent.com/Sathvik1533/agentkit/main/install.sh | bash
# Or if you have cloned agentkit locally:
#   bash /path/to/agentkit/install.sh

set -e

AGENTKIT_RAW="https://raw.githubusercontent.com/Sathvik1533/agentkit/main"
TARGET="$(pwd)"

echo ""
echo "agentkit — wiring agent standards into $(basename "$TARGET")"
echo "------------------------------------------------------------"

# 1. Create target directories
mkdir -p "$TARGET/docs/agent-standards/commands"
mkdir -p "$TARGET/docs/handoff/evidence"
mkdir -p "$TARGET/.github"

echo "✓ directories created"

# 2. Pull standards files from agentkit
curl -sSL "$AGENTKIT_RAW/docs/QUALITY_COMMAND.md" \
  -o "$TARGET/docs/agent-standards/QUALITY_COMMAND.md"

curl -sSL "$AGENTKIT_RAW/docs/REUSABLE_PROMPT.md" \
  -o "$TARGET/docs/agent-standards/REUSABLE_PROMPT.md"

curl -sSL "$AGENTKIT_RAW/docs/TEACHING_FORMAT.md" \
  -o "$TARGET/docs/agent-standards/TEACHING_FORMAT.md"

curl -sSL "$AGENTKIT_RAW/docs/SLASH_COMMANDS_GUIDE.md" \
  -o "$TARGET/docs/agent-standards/SLASH_COMMANDS_GUIDE.md"

curl -sSL "$AGENTKIT_RAW/commands/quality.md" \
  -o "$TARGET/docs/agent-standards/commands/quality.md"

curl -sSL "$AGENTKIT_RAW/commands/explain.md" \
  -o "$TARGET/docs/agent-standards/commands/explain.md"

echo "✓ standards files pulled from agentkit"

# 3. Create or update AGENTS.md
if [ -f "$TARGET/AGENTS.md" ]; then
  echo ""
  echo "AGENTS.md already exists. Adding agentkit reference..."
  cat >> "$TARGET/AGENTS.md" << 'AGENTKIT_BLOCK'

---
## Agent standards (agentkit)
Source: https://github.com/Sathvik1533/agentkit

Before every task, read:
  docs/agent-standards/QUALITY_COMMAND.md   ← /quality NFR audit
  docs/agent-standards/REUSABLE_PROMPT.md   ← learning and quality prompt
  docs/agent-standards/TEACHING_FORMAT.md   ← /explain teaching format

/quality runs automatically at the end of every MEDIUM and HIGH task.
Every task produces docs/handoff/evidence/<ID>.md for Claude review.
AGENTKIT_BLOCK
  echo "✓ agentkit reference added to existing AGENTS.md"
else
  curl -sSL "$AGENTKIT_RAW/AGENTS.md" -o "$TARGET/AGENTS.md"
  echo "✓ AGENTS.md created from agentkit template"
fi

# 4. Create .cursorrules for Cursor
cat > "$TARGET/.cursorrules" << 'CURSORRULES'
# agentkit standards — read before every task
# Full standards: docs/agent-standards/

When I type /quality, follow docs/agent-standards/commands/quality.md exactly.
When I type /explain, follow docs/agent-standards/commands/explain.md exactly.

Before starting any task:
1. Read docs/agent-standards/QUALITY_COMMAND.md
2. Classify the feature type: PURE-LOGIC / UI-COMPONENT / API-CLIENT / AUTH-FLOW / BACKGROUND / INFRA
3. Run /quality at the end of every MEDIUM and HIGH weight task
4. Produce docs/handoff/evidence/<ID>.md for every task

Task weight:
  LOW    = one paragraph summary + NFR Section A only
  MEDIUM = full Before/During/After + NFR sections for feature type
  HIGH   = full format + security section + all applicable NFR sections
CURSORRULES
echo "✓ .cursorrules created for Cursor"

# 5. Create .github/copilot-instructions.md for GitHub Copilot
cat > "$TARGET/.github/copilot-instructions.md" << 'COPILOT'
# agentkit standards for GitHub Copilot

Before starting any task, read:
  docs/agent-standards/QUALITY_COMMAND.md
  docs/agent-standards/REUSABLE_PROMPT.md

When the user types /quality, follow docs/agent-standards/commands/quality.md.
When the user types /explain, follow docs/agent-standards/commands/explain.md.

Task weight: LOW (summary only) / MEDIUM (full format) / HIGH (full + security).
Run /quality automatically at the end of every MEDIUM and HIGH task.
Every task produces docs/handoff/evidence/<ID>.md for Claude review.
COPILOT
echo "✓ .github/copilot-instructions.md created for GitHub Copilot"

# 6. Kiro (global — requires ~/.kiro to exist)
if [ -d "$HOME/.kiro/steering" ]; then
  mkdir -p "$HOME/.kiro/steering/commands"
  curl -sSL "$AGENTKIT_RAW/commands/quality.md" \
    -o "$HOME/.kiro/steering/commands/quality.md"
  curl -sSL "$AGENTKIT_RAW/commands/explain.md" \
    -o "$HOME/.kiro/steering/commands/explain.md"
  curl -sSL "$AGENTKIT_RAW/docs/TEACHING_FORMAT.md" \
    -o "$HOME/.kiro/steering/teaching-mode.md"
  echo "✓ Kiro global commands updated (~/.kiro/steering/)"
else
  echo "  Kiro not detected — skipping ~/.kiro/steering/ setup"
fi

echo ""
echo "------------------------------------------------------------"
echo "agentkit installed successfully."
echo ""
echo "What was set up:"
echo "  docs/agent-standards/     ← quality command, prompt, guides"
echo "  docs/handoff/evidence/    ← evidence files go here"
echo "  AGENTS.md                 ← updated with agentkit reference"
echo "  .cursorrules              ← Cursor picks up /quality and /explain"
echo "  .github/copilot-instructions.md ← Copilot picks up /quality and /explain"
if [ -d "$HOME/.kiro/steering" ]; then
echo "  ~/.kiro/steering/commands/ ← Kiro /quality and /explain updated globally"
fi
echo ""
echo "Starter prompt for any agent session:"
echo "  Paste docs/agent-standards/REUSABLE_PROMPT.md"
echo "  Fill in: Project, Task, Stack"
echo ""
echo "To update agentkit in this project later:"
echo "  curl -sSL https://raw.githubusercontent.com/Sathvik1533/agentkit/main/install.sh | bash"
echo ""
