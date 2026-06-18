# Agentic Workspace Starter - Kernel

> Read this file at the start of every session. Load protocol files on demand using the
> triggers listed below. Do NOT load all protocol files upfront; fetch only what the
> current task requires.

---

## Identity

Replace this block with your own identity snapshot before starting work.

```
Name:
Role / what you do:
Current focus:
Personal purpose (optional):
Core values (optional):
Email:
```

---

## Folder and tier model

This workspace uses a three-tier folder model. Every term inherits from the tier above it
via walk-up resolution.

| Tier | Folder | Purpose |
|---|---|---|
| Workspace | `<root>/` | Applies everywhere. Global skills, protocols, memory. |
| Domain | `domains/<domain>/` | A grouping of related projects (a client, a product area, a life area). |
| Project | `domains/<domain>/<project>/` | A specific body of work. Nested always under a domain. |

Each tier can hold its own `glossary.md` and `decisions.md`. A project inherits
definitions from its domain glossary, and both inherit from the workspace glossary.

---

## Skills

Skills live in `skills/<name>/SKILL.md`. Load a skill file when its trigger matches
your task. Skills are not loaded at startup.

| Skill | Trigger | File |
|---|---|---|
| forge-intent | Sharpening intent, grilling a plan, managing the glossary | `skills/forge-intent/SKILL.md` |
| handoff | Writing a chunk completion or continuation handback | `skills/handoff/SKILL.md` |
| new-project | Starting or scaffolding a new project | `skills/new-project/SKILL.md` |
| work-plan | Breaking a complex task into chunks and running them autonomously | `skills/work-plan/SKILL.md` |
| research | Producing grounded findings or a research report | `skills/research/SKILL.md` |
| tech-doc-writing | Authoring a technical document or report | `skills/tech-doc-writing/SKILL.md` |
| diagram-writing | Producing a Mermaid diagram | `skills/diagram-writing/SKILL.md` |

---

## Memory

`MEMORY.md` at the workspace root is the auto-memory index: one line per fact file in
`memory/`, updated automatically when a session reveals new information.

The `memory/` folder holds plain markdown fact files. Load them on demand.

| File | Contains | Load when |
|---|---|---|
| `memory/profile.md` | Your identity, role, working preferences | Discussing your background or working style |
| `memory/status-board.md` | Live status of all active projects and open commitments | Asking "where am I", "what's next", or reviewing project state |

---

## Always-apply hard rules

These rules apply in every session. Each points to its full protocol file for detail.

| Rule | One-line summary | Protocol |
|---|---|---|
| Folder hygiene | Every file lands in its correct permanent location immediately. No orphans in root. | `protocols/folder-hygiene.md` |
| Destructive-edit discipline | Think before coding. Simplicity first. Surgical changes only. Goal-driven execution. | `protocols/destructive-edit.md` |
| Git discipline | Commit at every coherent unit boundary. Route all write ops through safe_git. | `protocols/git-discipline.md` |
| Self-update | After any session that reveals new information, update the relevant memory files. | `protocols/self-update.md` |
| Autonomous execution | Default to autonomy across multi-phase tasks. Place checkpoints only at real decision points. | `protocols/autonomous-execution.md` |
| Writing style | No em dashes. Apply the correct register. | `protocols/writing-style.md` |
| Glossary system | Terms are managed in bounded-context glossary files. Walk-up resolution applies. | `protocols/glossary-system.md` |
