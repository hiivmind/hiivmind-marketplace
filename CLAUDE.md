# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

This is a **meta-marketplace** that aggregates all hiivmind documentation corpus plugins via git submodules. It provides a unified installation point for 13 corpus plugins spanning data engineering, developer tools, and domain-specific documentation.

## Architecture

```
hiivmind-marketplace/
├── .claude-plugin/
│   ├── plugin.json         # Plugin metadata
│   └── marketplace.json    # Lists all 13 plugins with relative paths
├── hiivmind-corpus-data/           # Submodule (container): polars, ibis, narwhals, substrait
├── hiivmind-corpus-claude/         # Submodule (container): claude-agent-sdk
├── hiivmind-corpus-github/         # Submodule (container): github-docs
├── hiivmind-corpus-airtable/       # Submodule (standalone)
├── hiivmind-corpus-atproto/        # Submodule (standalone)
├── hiivmind-corpus-better-auth/    # Submodule (standalone)
├── hiivmind-corpus-clickhouse/     # Submodule (standalone)
├── hiivmind-corpus-expo/           # Submodule (standalone)
├── hiivmind-corpus-flyio/          # Submodule (standalone)
└── hiivmind-corpus-sonatype/       # Submodule (standalone)
```

**Container vs Standalone**: Container submodules (data, claude, github) host multiple plugins internally. Standalone submodules are single corpus plugins.

## Common Commands

### Submodule Operations

```bash
# Initialize all submodules after clone
git submodule update --init --recursive

# Update all submodules to latest from upstream
git submodule update --remote --merge

# Check submodule status
git submodule status
```

### After Updating Submodules

```bash
# Commit updated submodule references
git add .
git commit -m "Update submodules to latest"
git push
```

## Key Files

| File | Purpose |
|------|---------|
| `.claude-plugin/marketplace.json` | Plugin registry - maps plugin names to submodule paths |
| `.gitmodules` | Submodule URL definitions |

## Adding a New Corpus Plugin

1. Add as submodule:
   ```bash
   git submodule add https://github.com/hiivmind/hiivmind-corpus-<name>
   ```

2. Update `.claude-plugin/marketplace.json` with new plugin entry

3. Update `README.md` plugin count and listing

## Marketplace Limitation

The `marketplace.json` format only supports **relative paths within the repository**. This is why submodules are used - they appear as local directories after checkout, allowing the marketplace to reference them with `./submodule-name` paths.
