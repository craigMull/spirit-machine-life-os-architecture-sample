#!/bin/bash
# daily-pulse.sh — Check what changed in the last 24h
# Part of the Life OS monitoring system
# Usage: bash .monitor/scripts/daily-pulse.sh

BASE_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
HEALTH_DIR="$BASE_DIR/.monitor/health/daily"
TODAY=$(date +%Y-%m-%d)

mkdir -p "$HEALTH_DIR"

# Scan for changes in the last 24h
CHANGED=0
CHANGED_NAMES=""

for dir in "$BASE_DIR"/projects/*/ "$BASE_DIR"/areas/*/; do
  [ -d "$dir" ] || continue
  modified=$(stat -c %Y "$dir" 2>/dev/null || stat -f %m "$dir" 2>/dev/null)
  now=$(date +%s)
  age=$(( (now - modified) / 86400 ))
  if [ "$age" -le 1 ]; then
    CHANGED=$((CHANGED + 1))
    name=$(basename "$dir")
    CHANGED_NAMES="$CHANGED_NAMES • $name"
  fi
done

# Count folders with AGENTS.md
TOTAL=0
WITH_AGENTS=0
for dir in "$BASE_DIR"/projects/*/ "$BASE_DIR"/areas/*/; do
  [ -d "$dir" ] || continue
  TOTAL=$((TOTAL + 1))
  [ -f "$dir/AGENTS.md" ] && WITH_AGENTS=$((WITH_AGENTS + 1))
done

# Write report
cat > "$HEALTH_DIR/$TODAY.md" <<EOF
---
type: daily
date: $TODAY
changed_folders: $CHANGED
total_folders: $TOTAL
agents_coverage: $WITH_AGENTS
---
# Daily Pulse — $TODAY

## Changes
Changed folders: $CHANGED
$CHANGED_NAMES

## Coverage
Folders with AGENTS.md: $WITH_AGENTS / $TOTAL
EOF

# Output warm summary for notification
if [ "$CHANGED" -gt 0 ]; then
  echo "☀️ Daily Pulse — $TODAY"
  echo "Changed: $CHANGED folder(s)"
  echo "$CHANGED_NAMES"
  echo "✅ AGENTS.md: $WITH_AGENTS/$TOTAL"
  echo "📁 Report: .monitor/health/daily/$TODAY.md"
fi
