#!/bin/bash
# monthly-audit.sh — Monthly full inventory
# Usage: bash .monitor/scripts/monthly-audit.sh

BASE_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
HEALTH_DIR="$BASE_DIR/.monitor/health/monthly"
MONTH=$(date +%Y-%m)
mkdir -p "$HEALTH_DIR"

TOTAL=0
WITH_AGENTS=0
ARCHIVE_CANDIDATES=0
ARCHIVE_NAMES=""

for dir in "$BASE_DIR"/projects/*/ "$BASE_DIR"/areas/*/; do
  [ -d "$dir" ] || continue
  TOTAL=$((TOTAL + 1))
  name=$(basename "$dir")
  
  [ -f "$dir/AGENTS.md" ] && WITH_AGENTS=$((WITH_AGENTS + 1))
  
  modified=$(stat -c %Y "$dir" 2>/dev/null || stat -f %m "$dir" 2>/dev/null)
  now=$(date +%s)
  age=$(( (now - modified) / 86400 ))
  if [ "$age" -gt 90 ]; then
    ARCHIVE_CANDIDATES=$((ARCHIVE_CANDIDATES + 1))
    ARCHIVE_NAMES="$ARCHIVE_NAMES • $name ($age days)"
  fi
done

cat > "$HEALTH_DIR/$MONTH.md" <<EOF
---
type: monthly
month: $MONTH
total_folders: $TOTAL
agents_coverage: $WITH_AGENTS
archive_candidates: $ARCHIVE_CANDIDATES
---
# Monthly Audit — $MONTH

## Summary
Total folders: $TOTAL
AGENTS.md coverage: $WITH_AGENTS / $TOTAL

## Archive Candidates (90+ days stale)
$ARCHIVE_CANDIDATES folder(s):
$ARCHIVE_NAMES
EOF

echo "📈 Monthly Audit — $MONTH"
echo "$TOTAL total folders · $WITH_AGENTS have AGENTS.md"
echo "🗄️  $ARCHIVE_CANDIDATES folders untouched 90+ days"
echo "📁 Report: .monitor/health/monthly/$MONTH.md"
