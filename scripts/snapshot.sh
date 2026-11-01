#!/usr/bin/env bash
# Copy one stack from /opt/stacks into the repo, scrub secrets, and commit it.
# Usage: scripts/snapshot.sh <stack-folder> "<commit message>"
set -euo pipefail

STACKS="${STACKS:-/opt/stacks}"
REPO="${REPO:-$HOME/homelab}"

stack="${1:?Usage: snapshot.sh <stack-folder> \"<commit message>\"}"
msg="${2:?Give a commit message}"
src="$STACKS/$stack"
dest="$REPO/stacks/$stack"

[ -d "$src" ] || { echo "No such stack folder: $src"; exit 1; }

# 1. Stop before copying anything if a compose file has a real secret typed into it
q="[\"']"
pat="(password|passwd|secret|token|api_?key)[A-Za-z0-9_]*${q}?[:=] *${q}?[^\$\"' ]"
found=0
for f in docker-compose.yml docker-compose.yaml compose.yml compose.yaml; do
  [ -f "$src/$f" ] || continue
  found=1
  hits=$(grep -n -i -E "$pat" "$src/$f" | grep -v -i '_FILE' || true)
  if [ -n "$hits" ]; then
    echo "Stopping. $f seems to have real secrets in it:"
    echo "$hits"
    echo "Move them into .env and use \${VARIABLE} in the compose file, then run this again."
    exit 1
  fi
done
[ "$found" = 1 ] || { echo "No compose file at the top of $src. Look with: ls $src"; exit 1; }

# 2. Copy the compose files
mkdir -p "$dest"
for f in docker-compose.yml docker-compose.yaml compose.yml compose.yaml; do
  [ -f "$src/$f" ] && cp "$src/$f" "$dest/$f"
done

# 3. Turn .env into .env.example with every value blanked
if [ -f "$src/.env" ]; then
  sed -E 's/^([A-Za-z_][A-Za-z0-9_]*)=.*/\1=/' "$src/.env" > "$dest/.env.example"
fi

# 4. Swap the tailnet name and Tailscale IPs for placeholders
for f in "$dest"/*.yml "$dest"/*.yaml "$dest"/.env.example; do
  [ -f "$f" ] || continue
  sed -i -E \
    -e 's/\.[a-z0-9-]+\.ts\.net/.<your-tailnet>.ts.net/g' \
    -e 's/\b100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]+\.[0-9]+\b/100.x.x.x/g' \
    "$f"
done

# 5. Commit just this stack
cd "$REPO"
git add "stacks/$stack"
if git diff --cached --quiet; then
  echo "Nothing new in $stack, so no commit was made."
  exit 0
fi
git commit -q -m "$msg"
echo "Committed:"
git log --oneline -1
