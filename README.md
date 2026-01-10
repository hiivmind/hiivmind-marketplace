# hiivmind-marketplace

Unified marketplace for all hiivmind documentation corpus plugins.

## Available Plugins (16)

### Data Engineering
- **hiivmind-corpus-polars** - Polars dataframe library
- **hiivmind-corpus-ibis** - Portable dataframe expressions across 20+ backends
- **hiivmind-corpus-narwhals** - Dataframe-agnostic code for pandas, Polars, PyArrow
- **hiivmind-corpus-substrait** - Cross-language query plans

### Developer Tools
- **hiivmind-corpus-claude-agent-sdk** - Claude Agent SDK documentation
- **hiivmind-corpus-github-docs** - GitHub Actions, Copilot, REST API, GraphQL

### Domain-Specific
- **hiivmind-corpus-airtable** - Airtable API and platform
- **hiivmind-corpus-atproto** - AT Protocol (Bluesky) documentation
- **hiivmind-corpus-better-auth** - Better Auth authentication library
- **hiivmind-corpus-clickhouse** - ClickHouse OLAP database
- **hiivmind-corpus-expo** - Expo / React Native development
- **hiivmind-corpus-flyio** - Fly.io edge deployment platform
- **hiivmind-corpus-sonatype** - Sonatype Nexus repository manager

## Installation

### Clone with submodules

```bash
git clone --recursive https://github.com/hiivmind/hiivmind-marketplace
```

### Or init submodules after clone

```bash
git clone https://github.com/hiivmind/hiivmind-marketplace
cd hiivmind-marketplace
git submodule update --init --recursive
```

### Add to Claude Code

```
/plugin marketplace add hiivmind/hiivmind-marketplace
```

> **Known Issue:** Claude Code's marketplace installation doesn't clone git submodules, leaving plugin directories empty. See [issue #17293](https://github.com/anthropics/claude-code/issues/17293) for tracking.
>
> **Workaround:** After adding the marketplace, manually initialize the submodules:
> ```bash
> cd ~/.claude/plugins/marketplaces/hiivmind-marketplace
> git submodule update --init --recursive
> ```

### Install individual plugins

```
/plugin install hiivmind-corpus-polars@hiivmind-marketplace
/plugin install hiivmind-corpus-clickhouse@hiivmind-marketplace
```

## Updating

To update all submodules to latest:

```bash
git submodule update --remote --merge
git add .
git commit -m "Update submodules to latest"
git push
```

## Structure

This marketplace uses git submodules to aggregate plugins from separate repositories, maintaining their independence while providing a unified installation point.

```
hiivmind-marketplace/
├── .claude-plugin/
│   ├── plugin.json
│   └── marketplace.json
├── hiivmind-corpus-data/           # Container: polars, ibis, narwhals, substrait
├── hiivmind-corpus-claude/         # Container: claude-agent-sdk
├── hiivmind-corpus-github/         # Container: github-docs
├── hiivmind-corpus-airtable/       # Standalone
├── hiivmind-corpus-atproto/        # Standalone
├── hiivmind-corpus-better-auth/    # Standalone
├── hiivmind-corpus-clickhouse/     # Standalone
├── hiivmind-corpus-expo/           # Standalone
├── hiivmind-corpus-flyio/          # Standalone
└── hiivmind-corpus-sonatype/       # Standalone
```
