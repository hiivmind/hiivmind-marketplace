# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Purpose

This is a **meta-marketplace** that aggregates all hiivmind documentation corpus plugins via git submodules. It provides a unified installation point for 14 corpus plugins spanning data engineering, developer tools, and domain-specific documentation.

## Architecture

```
hiivmind-marketplace/
├── .claude-plugin/
│   ├── plugin.json         # Plugin metadata
│   └── marketplace.json    # Lists all plugins with relative paths
├── scripts/
│   └── sync-from-local.sh  # Automated sync with local corpus repos
├── hiivmind-corpus-data/           # Submodule (container): polars, ibis, narwhals, substrait
├── hiivmind-corpus-claude/         # Submodule (container): claude-agent-sdk
├── hiivmind-corpus-github/         # Submodule (container): github-docs
├── hiivmind-corpus-airtable/       # Submodule (standalone)
├── hiivmind-corpus-atproto/        # Submodule (standalone)
├── hiivmind-corpus-better-auth/    # Submodule (standalone)
├── hiivmind-corpus-clickhouse/     # Submodule (standalone)
├── hiivmind-corpus-expo/           # Submodule (standalone)
├── hiivmind-corpus-fastmail/       # Submodule (standalone)
├── hiivmind-corpus-flyio/          # Submodule (standalone)
├── hiivmind-corpus-frictionless/   # Submodule (standalone)
├── hiivmind-corpus-python-packaging/ # Submodule (standalone)
├── hiivmind-corpus-sonatype/       # Submodule (standalone)
└── hiivmind-corpus-stakpak/        # Submodule (standalone)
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
| `.gitmodules` | Submodule URL and branch definitions |
| `scripts/sync-from-local.sh` | Automated sync with local corpus repos |

## Sync Script

The `scripts/sync-from-local.sh` script automates marketplace synchronization with local corpus repositories.

### Usage

```bash
# Sync from default location (/home/nathanielramm/git/hiivmind)
./scripts/sync-from-local.sh

# Sync from custom location
./scripts/sync-from-local.sh /path/to/hiivmind
```

### What It Does

1. Scans local `hiivmind-corpus-*` directories
2. Adds new repos as submodules (skips unpublished repos without remotes)
3. Sets `branch = main` for new submodules
4. Updates all submodules to latest commits
5. Regenerates `marketplace.json` from submodule plugin.json files
6. Updates README.md plugin count

### Requirements for Discovery

A corpus repo is added to the marketplace if it has:
- A git remote (published to GitHub)
- A `.claude-plugin/plugin.json` file

## Marketplace Limitation

The `marketplace.json` format only supports **relative paths within the repository**. This is why submodules are used - they appear as local directories after checkout, allowing the marketplace to reference them with `./submodule-name` paths.
