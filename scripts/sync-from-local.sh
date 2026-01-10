#!/usr/bin/env bash
set -euo pipefail

# Configuration
LOCAL_CORPUS_DIR="${1:-/home/nathanielramm/git/hiivmind}"
MARKETPLACE_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "Syncing marketplace from: $LOCAL_CORPUS_DIR"
cd "$MARKETPLACE_DIR"

# Get current submodules
current_submodules=$(git config --file .gitmodules --get-regexp path | awk '{print $2}' || true)

# Additional non-corpus repos to track
ADDITIONAL_REPOS="hiivmind-corpus hiivmind-pulse-gh"

# Find all hiivmind repos with remotes (corpus-* pattern + additional repos)
for dir in "$LOCAL_CORPUS_DIR"/hiivmind-corpus-*/ $(for r in $ADDITIONAL_REPOS; do echo "$LOCAL_CORPUS_DIR/$r"; done); do
  [ -d "$dir" ] || continue

  name=$(basename "$dir")

  # Skip if no remote (not published)
  remote=$(git -C "$dir" remote get-url origin 2>/dev/null) || continue

  # Skip if no plugin.json (not a valid plugin)
  [ -f "$dir/.claude-plugin/plugin.json" ] || continue

  # Normalize remote to SSH format
  remote=$(echo "$remote" | sed -E 's|https://[^@]*@?github.com/|git@github.com:|' | sed 's|\.git$||').git

  # Check if already a submodule
  if echo "$current_submodules" | grep -q "^${name}$"; then
    echo "✓ $name (already present)"
  else
    echo "➕ Adding $name from $remote"
    git submodule add "$remote" "$name"
    git config -f .gitmodules submodule."$name".branch main
  fi
done

# Ensure all submodules (including newly added) are fully initialized
echo ""
echo "Initializing all submodules..."
git submodule update --init --recursive

# Update all submodules to latest from remotes
echo "Updating submodules to latest..."
git submodule update --remote --merge

# Generate marketplace.json from all submodule plugin.json files
echo ""
echo "Regenerating marketplace.json..."

# Build plugins array from all submodules
plugins_json=$(
  for subdir in hiivmind-*/; do
    [ -d "$subdir" ] || continue
    plugin_json="$subdir/.claude-plugin/plugin.json"
    [ -f "$plugin_json" ] || continue

    name=$(jq -r '.name' "$plugin_json")
    desc=$(jq -r '.description' "$plugin_json")
    version=$(jq -r '.version // "1.0.0"' "$plugin_json")
    keywords=$(jq -c '.keywords // []' "$plugin_json")

    jq -n \
      --arg name "$name" \
      --arg source "./$subdir" \
      --arg desc "$desc" \
      --arg version "$version" \
      --argjson keywords "$keywords" \
      '{name: $name, source: ($source | rtrimstr("/")), description: $desc, version: $version, keywords: $keywords}'
  done | jq -s '.'
)

# Write marketplace.json
jq -n \
  --argjson plugins "$plugins_json" \
  '{
    name: "hiivmind-marketplace",
    owner: {name: "hiivmind"},
    repository: "https://github.com/hiivmind/hiivmind-marketplace",
    metadata: {
      description: "Unified marketplace for all hiivmind documentation corpus plugins",
      version: "1.0.0"
    },
    plugins: $plugins
  }' > .claude-plugin/marketplace.json

plugin_count=$(echo "$plugins_json" | jq 'length')
echo "✓ marketplace.json updated with $plugin_count plugins"

# Update README plugin count
if [ -f README.md ]; then
  sed -i -E "s/Available Plugins \([0-9]+\)/Available Plugins ($plugin_count)/" README.md
  echo "✓ README.md count updated"
fi

echo ""
echo "Done! Review changes with: git status && git diff"
