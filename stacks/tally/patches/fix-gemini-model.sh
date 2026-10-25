#!/usr/bin/env bash
# Replace the retired Gemini model name in Tally's source.
# Usage: bash fix-gemini-model.sh /opt/stacks/tally
set -euo pipefail

DIR="${1:-/opt/stacks/tally}"
FILE="$DIR/src/lib/ai-providers.ts"

[ -f "$FILE" ] || { echo "Not found: $FILE"; exit 1; }

cp "$FILE" "$FILE.bak"
sed -i 's/gemini-2.5-flash/gemini-flash-latest/g' "$FILE"

echo "Now using:"
grep -n "gemini-" "$FILE"
echo "Rebuild with: cd $DIR && docker compose up -d --build"
