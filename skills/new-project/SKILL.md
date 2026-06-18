---
name: new-project
description: Scaffold a new project or sub-project at the correct path under a domain, with the right file set and minimal memory updates.
triggers:
  - "start a new project"
  - "create a project for"
  - "scaffold a project"
  - "set up a project folder"
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# new-project

Scaffold a new project or sub-project with a consistent file set. Every project nests
under a domain at `domains/<domain>/<project>/`. The skill confirms or creates the domain
folder before writing any project files.

---

## When to use

Invoke when the user wants to start a new top-level project or a sub-project inside an
existing project.

Do not use when:

- The project folder already exists. The skill does not overwrite or migrate existing
  projects.
- The user wants a single file inside an existing project, not a full scaffold.

---

## What this skill produces

### Top-level project (four files)

```
domains/<domain>/<project>/README.md
domains/<domain>/<project>/CLAUDE.md
domains/<domain>/<project>/decisions.md
domains/<domain>/<project>/glossary.md
```

Plus domain setup if the domain is new (one-time, before any project in that domain):

```
domains/<domain>/glossary.md
```

Memory updates (minimal, per D-007):

- `memory/status-board.md` - new project block added
- `MEMORY.md` - one-line pointer appended

### Sub-project (three files)

```
domains/<domain>/<project>/<sub-project>/README.md
domains/<domain>/<project>/<sub-project>/CLAUDE.md
domains/<domain>/<project>/<sub-project>/decisions.md
```

No glossary for sub-projects. No memory updates for sub-projects.

---

## How to run

### Step 1 - Gather inputs

Collect the following before creating anything. If any are missing from the user's message,
ask for them one at a time:

1. **Project name.** The folder slug: lowercase, hyphenated (for example `market-scan` or
   `data-pipeline`). Derive it from a natural-language name and confirm.
2. **Domain.** Which domain folder this project sits under. List existing domains if any.
   If the domain does not exist, confirm the user wants to create it.
3. **Top-level or sub-project.** If sub-project, collect the parent project name and
   confirm the parent folder exists.
4. **One-sentence purpose.** What this project is for. Used to populate the README and
   memory entries.

Ask only for what is genuinely missing. Do not ask for all four at once if some are clear.

### Step 2 - Confirm before creating

Present the plan before writing any files:

- Full path of the project (and domain, if new)
- File list that will be created
- Memory updates that will happen (or "none" for sub-projects)

Wait for confirmation. One gate only.

### Step 3 - Set up the domain (if new)

If the domain does not already have a `domains/<domain>/glossary.md`, create it now
before creating any project files. Use the domain glossary template from the templates
section below.

### Step 4 - Create project files

Create all files in a single pass using the templates in the `Templates` section.
Substitute all placeholders with the actual values.

Rules:

- No content beyond the template is added speculatively.
- Never overwrite an existing file. If a collision is found, list all colliding files,
  stop, and ask how to proceed.
- Create parent directories as needed.
- Use plain relative paths in all files. Do not use wiki links.

### Step 5 - Update memory (top-level projects only)

For top-level projects only, make two memory updates after the files are created.

**memory/status-board.md**

Add a new project block. Follow the existing entry format in the file. Minimum fields:

```
### <Project Display Name>
- Last touched: <YYYY-MM-DD> (Project scaffolded.)
- State: Scaffolded. Work not yet started.
- Next action: Define scope and phase plan in README.
- Waiting on: Nothing.
```

**MEMORY.md**

Append one line to the auto-memory index:

```
- [<Project display name>](<relative-path-to-fact-file>) -- <one-line hook>
```

If the workspace uses a dedicated memory fact file per project, create it under `memory/`
using the naming convention established in that workspace before appending the pointer.

### Step 6 - Report

After all files and memory updates are written, confirm:

- Every file created with its path
- Memory files updated (or "none" for sub-projects)
- Suggested next action

Keep the report concise.

---

## Templates

Use these templates verbatim, substituting the placeholders shown. Do not add sections or
content beyond what is shown.

Placeholders:

| Placeholder | Value |
|---|---|
| `PROJECT_DISPLAY` | Title-case display name (for example `Market Scan`) |
| `PROJECT_SLUG` | Lowercase, hyphenated folder name (for example `market-scan`) |
| `DOMAIN_SLUG` | Domain folder name (for example `product`, `personal`, `acme-corp`) |
| `PURPOSE` | One sentence stating what this project is for |
| `DATE` | YYYY-MM-DD (today's date) |
| `PARENT_SLUG` | Parent project slug (sub-project only) |

---

### Domain glossary (create only when the domain is new)

File: `domains/DOMAIN_SLUG/glossary.md`

```markdown
---
tier: domain
domain: DOMAIN_SLUG
last_updated: DATE
---

# Glossary - DOMAIN_SLUG

Domain-tier vocabulary for the DOMAIN_SLUG domain. Format per
`skills/forge-intent/references/GLOSSARY-FORMAT.md`.

Walk-up resolution: terms here shadow the workspace glossary. Project glossaries within
this domain shadow this file.

---

## Active

<no entries yet>

## Superseded

None yet.
```

---

### README.md

File: `domains/DOMAIN_SLUG/PROJECT_SLUG/README.md`

```markdown
---
created: DATE
status: active
---

# PROJECT_DISPLAY

PURPOSE

## Problem

<what problem this project solves, or what it builds>

## Scope

<what is in scope; what is explicitly out of scope>

## Phase plan

- Phase 1 - <first phase name> -- not yet started

## Acceptance criteria

<leave as a prompt if not yet defined>
```

---

### CLAUDE.md

File: `domains/DOMAIN_SLUG/PROJECT_SLUG/CLAUDE.md`

```markdown
---
created: DATE
status: active
---

# PROJECT_DISPLAY - Claude Context

> Load the workspace root CLAUDE.md first. Then load this file when working inside
> domains/DOMAIN_SLUG/PROJECT_SLUG/.

## What this project is

PURPOSE See README.md for full scope and phase plan.

## Key files

| File | Role |
|---|---|
| README.md | Project definition, scope, phase plan, acceptance criteria |
| decisions.md | Locked design decisions |
| glossary.md | Project-scoped vocabulary |

## Design constraints

<none locked yet - populate as decisions are made>

## Current phase

Not yet started.
```

For a sub-project, remove the `glossary.md` row from the Key files table.

---

### decisions.md

File: `domains/DOMAIN_SLUG/PROJECT_SLUG/decisions.md`

```markdown
---
created: DATE
status: draft
---

# Operational decisions - PROJECT_DISPLAY

Design decisions for PROJECT_DISPLAY. Capture entries here when a decision passes the
three-test rule (hard to reverse, surprising without context, result of a real trade-off).
Format per `skills/forge-intent/references/DECISIONS-FORMAT.md`.

---

## Superseded

None yet.
```

This template is identical for top-level projects and sub-projects.

---

### glossary.md (top-level projects only)

File: `domains/DOMAIN_SLUG/PROJECT_SLUG/glossary.md`

```markdown
---
tier: project
domain: DOMAIN_SLUG
project: PROJECT_SLUG
last_updated: DATE
---

# Glossary - PROJECT_DISPLAY

Project-scoped vocabulary for PROJECT_DISPLAY. Walk-up resolution applies: the domain
glossary at `../glossary.md` and the workspace glossary at the root are higher tiers.
Format per `skills/forge-intent/references/GLOSSARY-FORMAT.md`.

---

## Active

<no entries yet>

## Superseded

None yet.
```

Never create this file for a sub-project. Sub-projects inherit the parent project's
glossary via walk-up resolution.

---

## Sub-project notes

For a sub-project at `domains/<domain>/<project>/<sub-project>/`:

- Create README.md, CLAUDE.md, and decisions.md only (no glossary).
- In the CLAUDE.md, the loading instruction points to the workspace root and names the
  parent project CLAUDE.md as the next file to load.
- No memory updates. Sub-project state is tracked under the parent project's status-board
  entry.

---

## Scaffold rules quick reference

| File | Top-level project | Sub-project |
|---|---|---|
| README.md | Yes | Yes |
| CLAUDE.md | Yes | Yes |
| decisions.md | Yes | Yes |
| glossary.md | Yes | No |
| Domain glossary (if new domain) | Yes | Yes (domain must exist) |
| memory/status-board.md update | Yes | No |
| MEMORY.md update | Yes | No |

---

## Naming conventions

| Element | Convention | Example |
|---|---|---|
| Project folder | lowercase, hyphenated | `market-scan` |
| Domain folder | lowercase, hyphenated | `product`, `personal` |
| Display name | Title Case | `Market Scan` |
| decisions.md status on creation | `draft` | |
| glossary.md tier on creation | `project` | |

---

## Collision handling

If any file in the proposed scaffold already exists:

1. List the colliding files.
2. Stop. Do not create any files, not even the non-colliding ones.
3. Ask how to proceed: abort, choose a different project name, or confirm which files to
   skip.

Never silently overwrite an existing file.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
