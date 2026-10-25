#!/usr/bin/env bash
# Enable Gemini Google Search and tell the prompt to prefer official sites.
# Usage: bash enable-search-grounding.sh /opt/stacks/tally
set -euo pipefail

DIR="${1:-/opt/stacks/tally}"
PROVIDERS="$DIR/src/lib/ai-providers.ts"
ROUTE="$DIR/src/app/api/ai/parse-food/route.ts"

[ -f "$PROVIDERS" ] || { echo "Not found: $PROVIDERS"; exit 1; }
[ -f "$ROUTE" ] || { echo "Not found: $ROUTE"; exit 1; }

# Anchor checks: stop if the code does not look the way we expect.
cfg=$(grep -c "generationConfig: { temperature: 0.1, maxOutputTokens: 1024 }," "$PROVIDERS" || true)
rule=$(grep -c "^- If a value cannot be determined, use null$" "$ROUTE" || true)
[ "$cfg" = "2" ] || { echo "Expected 2 generationConfig lines, found $cfg"; exit 1; }
[ "$rule" = "1" ] || { echo "Expected 1 prompt anchor line, found $rule"; exit 1; }

cp "$PROVIDERS" "$PROVIDERS.bak"
cp "$ROUTE" "$ROUTE.bak"

# 1. Add the search tool after each generationConfig line.
sed -i '/generationConfig: { temperature: 0.1, maxOutputTokens: 1024 },/a\            tools: [{ google_search: {} }],' "$PROVIDERS"

# 2. Add three prompt rules after the anchor line (no apostrophes, to keep quoting simple).
sed -i '/^- If a value cannot be determined, use null$/a\
- Use Google Search to find the official website of the brand or restaurant (for example its nutrition page) and use the published nutrition facts from there\
- Only estimate when no official source can be found\
- Even when you search, return ONLY the JSON object' "$ROUTE"

echo "Search tool lines:"
grep -n "google_search" "$PROVIDERS"
echo "Rebuild with: cd $DIR && docker compose up -d --build"
