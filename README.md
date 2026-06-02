# Life OS Architecture — Sample Artifact

> A generic, reusable template showing the 4-layer Life OS pattern.
> Replace the example content with your own projects, areas, and monitoring.

## Quick Start

```bash
# 1. Copy this structure to your Google Drive (or equivalent)
cp -r life-os-architecture-sample ~/GoogleDrive/

# 2. Customize AGENTS.md files for your actual folders
# 3. Set up the monitoring cron jobs (see scripts/)
# 4. Run a daily pulse to verify it works
bash .monitor/scripts/daily-pulse.sh
```

## Structure

```
.
├── projects/          # Active, time-bound deliverables
│   ├── project-alpha/
│   │   └── AGENTS.md
│   └── project-beta/
│       └── AGENTS.md
├── areas/             # Ongoing life domains
│   ├── health/
│   │   └── AGENTS.md
│   └── finance/
│       └── AGENTS.md
├── resources/         # Reference material (no AGENTS.md needed)
│   ├── templates/
│   └── references/
├── archive/           # Inactive folders go here
├── _wiki/             # Cross-reference knowledge graph
│   ├── entities/
│   ├── concepts/
│   ├── SCHEMA.md
│   └── index.md
└── .monitor/          # Health checks and automation
    ├── scripts/
    │   ├── daily-pulse.sh
    │   ├── weekly-review.sh
    │   └── monthly-audit.sh
    └── health/
        ├── daily/
        ├── weekly/
        └── monthly/
```

## The 4 Layers

| Layer | What | Purpose |
|-------|------|---------|
| 0 | `AGENTS.md` | One markdown file per folder — tells any AI agent what this folder is |
| 1 | PARA folders | File-system organization that's human-friendly and agent-parseable |
| 2 | `_wiki/` | Cross-reference engine — `[[wikilinks]]` connect related concepts |
| 3 | `.monitor/` | Bash cron scripts — health checks with zero LLM tokens |

## The Core Pattern

**AGENTS.md** is the smallest possible agent interface:

```markdown
# AGENTS.md — Project Alpha

**Type:** Project | **Status:** Active
**Last reviewed:** 2026-06-01

**What this is:** One sentence describing this folder.

**Key files:**
  - `notes.md` — Working notes
  - `todo.md` — Task list

**Relationships:**
  - [[some-wiki-page]]
```

Every project and area folder gets one. Resources and archive get container-level AGENTS.md (listing their subfolders), but individual resource and archive folders don't need per-folder manifests.

## License

MIT — use it, fork it, adapt it. Share what you build.
