# Plan: hiivmind Marketplace Web Portal

## Overview

Build a web-based discovery portal for hiivmind plugins using:
- **Expo (React Native Web)** - Frontend framework
- **Airtable** - Headless CMS for plugin catalog
- **Fly.io** - Hosting platform

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Data Flow                                 │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  marketplace.json ──sync──▶ Airtable ──API──▶ Expo Web App     │
│  (source of truth)         (CMS + enrichment)   (Fly.io)        │
│                                                                  │
│  Manual enrichment in Airtable:                                 │
│  - Screenshots, icons                                           │
│  - Rich descriptions                                            │
│  - Categories, featured flags                                   │
│  - Usage stats (manual or webhook-fed)                          │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Components

### 1. Airtable Base Structure

**Table: plugins**
| Field | Type | Source |
|-------|------|--------|
| name | Text | marketplace.json |
| source_path | Text | marketplace.json |
| description | Long text | marketplace.json (editable) |
| version | Text | marketplace.json |
| keywords | Multiple select | marketplace.json |
| category | Single select | Manual (Data, Claude, GitHub, Domain) |
| marketplace_source | Text | Auto (hiivmind-corpus-data, etc.) |
| install_command | Formula | Auto-generated |
| icon | Attachment | Manual |
| screenshots | Attachment | Manual |
| featured | Checkbox | Manual |
| status | Single select | Manual (Active, Beta, Deprecated) |
| last_synced | Date | Auto |

**Table: categories**
| Field | Type |
|-------|------|
| name | Text |
| description | Long text |
| icon | Text (emoji) |
| sort_order | Number |

### 2. Sync Script (marketplace.json → Airtable)

Location: `hiivmind-marketplace/scripts/sync-to-airtable.ts`

```
- Read marketplace.json
- For each plugin:
  - Check if exists in Airtable (by name)
  - Create or update record
  - Preserve manual fields (icon, screenshots, featured, category)
- Mark stale records (in Airtable but not in marketplace.json)
```

### 3. Expo Web App Structure

```
hiivmind-marketplace-web/
├── app/                          # Expo Router pages
│   ├── _layout.tsx              # Root layout
│   ├── index.tsx                # Home / plugin grid
│   ├── plugins/
│   │   └── [slug].tsx           # Plugin detail page
│   └── categories/
│       └── [category].tsx       # Category filter page
├── components/
│   ├── PluginCard.tsx           # Grid card component
│   ├── PluginDetail.tsx         # Full plugin view
│   ├── CategoryFilter.tsx       # Category navigation
│   ├── SearchBar.tsx            # Keyword search
│   └── InstallCommand.tsx       # Copy-to-clipboard install
├── lib/
│   ├── airtable.ts              # Airtable API client
│   └── types.ts                 # TypeScript types
├── app.json                     # Expo config
├── fly.toml                     # Fly.io deployment config
└── package.json
```

### 4. Key Features

**Home Page (index.tsx)**
- Grid of plugin cards
- Category filter tabs
- Search by name/keywords
- Featured plugins section

**Plugin Detail ([slug].tsx)**
- Full description
- Screenshots gallery
- Install command with copy button
- Keywords/tags
- Link to GitHub repo
- Related plugins

**SEO**
- Expo Router Head component for meta tags
- Dynamic OG images per plugin
- Sitemap generation

### 5. Fly.io Deployment

**fly.toml**
```toml
app = "hiivmind-marketplace"
primary_region = "syd"  # Sydney, Australia

[build]
  dockerfile = "Dockerfile"

[http_service]
  internal_port = 3000
  force_https = true

[env]
  NODE_ENV = "production"
```

**Dockerfile**
```dockerfile
FROM node:20-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npx expo export -p web

FROM nginx:alpine
COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80
```

## Implementation Steps

### Phase 1: Airtable Setup
1. Create Airtable base "hiivmind-marketplace"
2. Create plugins table with schema above
3. Create categories table
4. Generate Personal Access Token with data:read scope
5. Manually populate initial categories

### Phase 2: Sync Script
1. Create `scripts/sync-to-airtable.ts`
2. Parse marketplace.json
3. Upsert records to Airtable
4. Test sync with current 13 plugins
5. Add to npm scripts

### Phase 3: Expo Web App
1. Initialize Expo project with router template
2. Configure for web platform
3. Set up Airtable client (environment variables)
4. Build plugin grid (home page)
5. Build plugin detail page
6. Add search and category filtering
7. Add SEO/meta tags

### Phase 4: Fly.io Deployment
1. Create Fly.io app
2. Configure fly.toml
3. Add Dockerfile for static export
4. Set secrets (AIRTABLE_API_KEY, AIRTABLE_BASE_ID)
5. Deploy and test
6. Configure custom domain (optional)

### Phase 5: Polish
1. Add screenshots to Airtable for each plugin
2. Assign categories
3. Mark featured plugins
4. Write richer descriptions

## Technology Choices

| Choice | Rationale |
|--------|-----------|
| Expo Router | File-based routing, SEO support, React Native Web |
| Airtable | Visual CMS, easy manual editing, REST API |
| Fly.io | Edge deployment, simple CLI, good for static sites |
| Static export | No server runtime needed, fast CDN delivery |

## Files to Create

1. `hiivmind-marketplace/scripts/sync-to-airtable.ts` - Airtable sync script
2. `hiivmind-marketplace/scripts/package.json` - Script dependencies
3. `hiivmind-marketplace/.github/workflows/sync-and-deploy.yml` - CI/CD
4. `hiivmind-marketplace-web/` (new Expo project in same repo or separate)
5. `hiivmind-marketplace-web/fly.toml` - Fly.io config
6. `hiivmind-marketplace-web/Dockerfile` - Static build container

## Environment Variables

```
AIRTABLE_API_KEY=pat_xxx
AIRTABLE_BASE_ID=appXxx
```

## Decisions

- **Build type**: Static export (simpler, CDN-friendly)
- **Auto-sync**: GitHub Action triggered on marketplace.json changes

## GitHub Action: Sync & Deploy

`.github/workflows/sync-and-deploy.yml`
```yaml
name: Sync and Deploy Marketplace

on:
  push:
    branches: [main]
    paths:
      - '.claude-plugin/marketplace.json'
      - 'hiivmind-marketplace-web/**'

jobs:
  sync:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
      - run: npm ci
        working-directory: scripts
      - run: npx ts-node sync-to-airtable.ts
        working-directory: scripts
        env:
          AIRTABLE_API_KEY: ${{ secrets.AIRTABLE_API_KEY }}
          AIRTABLE_BASE_ID: ${{ secrets.AIRTABLE_BASE_ID }}

  deploy:
    needs: sync
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: superfly/flyctl-actions/setup-flyctl@master
      - run: flyctl deploy --remote-only
        working-directory: hiivmind-marketplace-web
        env:
          FLY_API_TOKEN: ${{ secrets.FLY_API_TOKEN }}
```

## Corpus References

- **Expo**: hiivmind-corpus-expo (855+ docs, covers web deployment, router, SEO)
- **Airtable**: hiivmind-corpus-airtable (288+ endpoints, REST API, webhooks)
- **Fly.io**: hiivmind-corpus-flyio (747 docs, deployment, Node.js, static sites)
