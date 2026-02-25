#!/bin/bash
# layered-memory setup script
# Initializes the memory file structure for OpenClaw agents

set -e

OPENCLAW_DIR="${OPENCLAW_DIR:-$HOME/openclaw}"
MEMORY_DIR="$OPENCLAW_DIR/memory"
SKILL_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "🧠 layered-memory setup"
echo "========================"
echo "Target directory: $OPENCLAW_DIR"
echo ""

# Create directory structure
mkdir -p "$MEMORY_DIR/lessons"
mkdir -p "$MEMORY_DIR/archive"
mkdir -p "$MEMORY_DIR/tasks"

echo "✅ Created directory structure"

# Copy MEMORY.md template (only if not exists)
if [ ! -f "$OPENCLAW_DIR/MEMORY.md" ]; then
  cp "$SKILL_DIR/templates/MEMORY.md" "$OPENCLAW_DIR/MEMORY.md"
  echo "✅ Created MEMORY.md from template"
else
  echo "⏭️  MEMORY.md already exists — skipped"
fi

# Create today's daily log (if not exists)
TODAY=$(date +%Y-%m-%d)
DAILY_LOG="$MEMORY_DIR/$TODAY.md"
if [ ! -f "$DAILY_LOG" ]; then
  sed "s/{{DATE}}/$TODAY/g" "$SKILL_DIR/templates/daily.md" > "$DAILY_LOG"
  echo "✅ Created today's daily log: memory/$TODAY.md"
else
  echo "⏭️  Today's log already exists — skipped"
fi

# Create current-task.md placeholder (if not exists)
if [ ! -f "$OPENCLAW_DIR/current-task.md" ]; then
  cp "$SKILL_DIR/templates/task.md" "$OPENCLAW_DIR/current-task.md"
  echo "✅ Created current-task.md template"
else
  echo "⏭️  current-task.md already exists — skipped"
fi

echo ""
echo "🎉 Setup complete!"
echo ""
echo "Next steps:"
echo "  1. Edit $OPENCLAW_DIR/MEMORY.md — add your agent's core facts & preferences"
echo "  2. Add SKILL.md to your OpenClaw skills directory or reference it in your agent config"
echo "  3. Start a session — the agent will now use layered memory automatically"
echo ""
echo "Directory structure created:"
echo "  $OPENCLAW_DIR/"
echo "  ├── MEMORY.md              ← always in context"
echo "  ├── current-task.md        ← task re-entrancy"
echo "  └── memory/"
echo "      ├── $TODAY.md   ← today's log"
echo "      ├── lessons/           ← categorized learnings"
echo "      ├── tasks/             ← task files"
echo "      └── archive/           ← retired entries"
