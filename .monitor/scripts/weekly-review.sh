#!/bin/bash
# weekly-review.sh — Weekly staleness scan
# Usage: bash .monitor/scripts/weekly-review.sh

BASE_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
HEALTH_DIR="$BASE_DIR/.monitor/health/weekly"
WEEK=$(date +%Y-W%V)
mkdir -p "$HEALTH_DIR"

STALE_COUNT=0
MISSING_AGENTS=0
STALE_NAMES=""
MISSING_NAMES=""

for dir in "$BASE_DIR"/projects/*/ "$BASE_DIR"/areas/*/; do
  [ -d "$dir" ] || continue
  name=$(basename "$dir")
  modified=$(stat -c %Y "$dir" 2>/dev/null || stat -f %m "$dir" 2>/dev/null)
  now=$(date +%s)
  age=$(( (now - modified) / 86400 ))
  
  if [ "$age" -gt 30 ]; then
    STALE_COUNT=$((STALE_COUNT + 1))
    STALE_NAMES="$STALE_NAMES • $name ($age days)"
  fi
  
  if [ ! -f "$dir/AGENTS.md" ]; then
    MISSING_AGENTS=$((MISSING_AGENTS + 1))
    MISSING_NAMES="$MISSING_NAMES • $name"
  fi
done

cat > "$HEALTH_DIR/$WEEK.md" <<EOF
---
type: weekly
week: $WEEK
stale_folders: $STALE_COUNT
missing_agents: $MISSING_AGENTS
---
# Weekly Review — $WEEK

## Stale (30+ days untouched)
$STALE_COUNT folder(s):
$STALE_NAMES

## Missing AGENTS.md
$MISSING_AGENTS folder(s):
$MISSING_NAMES
EOF

# Silent if nothing to report
if [ "$STALE_COUNT" -gt 0 ] || [ "$MISSING_AGENTS" -gt 0 ]; then
  echo "📊 Weekly Review — $WEEK"
  [ "$STALE_COUNT" -gt 0 ] && echo "⚠️  $STALE_COUNT stale folder(s)"
  [ "$MISSING_AGENTS" -gt 0 ] && echo "⚠️  $MISSING_AGENTS missing AGENTS.md"
  echo "📁 Report: .monitor/health/weekly/$WEEK.md"
fi
