---
created: 2026-06-01
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Getting Started

This is the Agentic Workspace Starter: a self-contained folder structure for working
with an AI assistant (Claude or similar) across many projects, over time, without losing
context or vocabulary.

---

## Step 1 - Deploy

Copy the contents of this folder to any new location on your machine. Nothing inside
requires a specific path; the workspace is fully self-contained and path-independent.

```
cp -r template/ ~/my-workspace
```

Open the new folder as your working directory in your AI assistant's context.

---

## Step 2 - Set up your identity

Open `CLAUDE.md` (the kernel) and fill in the Identity block at the top. Replace the
placeholder lines with your own name, role, current focus, and contact. This is the
only place you need to describe who you are; everything else is loaded on demand.

---

## How the kernel and lazy protocols work

`CLAUDE.md` is the kernel: a small file loaded at the start of every session. It holds:

- Your identity snapshot
- The tier and folder model (one table)
- The skills index (name, trigger, path)
- The memory index (which fact files exist)
- The always-apply hard rules as a compressed checklist

Every protocol (git discipline, writing style, folder hygiene, self-update, and so on)
lives in its own file under `protocols/`. The kernel lists them but does not inline them.
They are loaded on demand when you start a task that needs them.

This keeps startup context small. Your AI assistant loads the kernel, knows where
everything is, and fetches only what the current task requires.

---

## The tier and folder model

The workspace uses three tiers. Every term and project resolution follows these tiers.

| Tier | Folder | Purpose |
|---|---|---|
| Workspace | root | Applies everywhere. Global skills, protocols, memory. |
| Domain | `domains/<domain>/` | A grouping of related projects (a product area, a life area). |
| Project | `domains/<domain>/<project>/` | A specific body of work. Always nested under a domain. |

Each tier holds its own `glossary.md`. When resolving a term, the system reads from the
project tier up to the workspace tier. Lower tiers shadow higher tiers when a term
appears at more than one level.

### The example domain

`domains/example-domain/` is a starter domain shipped with the template. It contains one
sample project (`sample-project/`) that shows the four-file project scaffold in place.
Delete or rename this domain when you start real work.

---

## Starting a project with new-project

The `new-project` skill scaffolds a consistent four-file project under a domain.

1. Tell your AI assistant: "start a new project" (or "scaffold a project", or "create a
   project for X").
2. The skill will ask for: the project name (as a lowercase-hyphenated slug), which
   domain to put it under, and a one-sentence purpose.
3. It confirms the plan and waits for your go-ahead.
4. It creates the four files and updates the workspace memory index.

The four files every top-level project gets:

| File | Purpose |
|---|---|
| `README.md` | Project definition, scope, phase plan, acceptance criteria |
| `CLAUDE.md` | Claude context: what to load and in what order |
| `decisions.md` | Locked design decisions (hard to reverse, surprising without context) |
| `glossary.md` | Project-scoped vocabulary (shadows domain and workspace tiers) |

Sub-projects get three files (no `glossary.md`); they inherit the parent project's
glossary via walk-up.

---

## Running a plan with work-plan

The `work-plan` skill turns a complex multi-phase task into a runnable plan of atomic
chunks, then orchestrates execution by handing each chunk to a subagent.

1. Tell your AI assistant: "plan the work for X" (or "break this into chunks", "plan
   execution", "set this up as a multi-session run").
2. The skill runs a grilling phase (via `forge-intent`) to sharpen intent and vocabulary.
3. It generates a chunk graph and presents it for your approval. One gate only.
4. After approval, it runs the chunks autonomously. Each chunk writes a completion
   handback; the parent processes it and fires the next chunk.

The `handoff` skill is invoked by every chunk to write its handback. You do not invoke
it directly; `work-plan` manages it.

---

## Memory

`MEMORY.md` at the root is the auto-memory index. It lists one line per fact file in
`memory/`. The AI assistant reads this index to discover what memory is available, then
loads individual files on demand.

Update `memory/profile.md` with your identity and working preferences. Use
`memory/status-board.md` to track live project status and open commitments. The
`self-update` protocol (`protocols/self-update.md`) explains when and how to update
these files.

---

## Notes and research

`notes/research/` is the durable output home for the `research` skill. Every research
output lands here, making findings reusable across projects. See `notes/README.md` for
the naming convention.

---

## Key files at a glance

```
<workspace-root>/
  CLAUDE.md              <- kernel: load this every session
  MEMORY.md              <- auto-memory index
  TASKS.md               <- short-horizon task list
  glossary.md            <- workspace-tier vocabulary
  memory/
    profile.md           <- your identity and working preferences
    status-board.md      <- live project status
  skills/
    forge-intent/        <- intent grilling and glossary management
    handoff/             <- chunk completion handbacks
    new-project/         <- project scaffolding
    work-plan/           <- multi-phase task planning and execution
    research/            <- grounded findings and research reports
    tech-doc-writing/    <- technical documents and reports
    diagram-writing/     <- Mermaid diagrams
  protocols/
    autonomous-execution.md
    destructive-edit.md
    folder-hygiene.md
    git-discipline.md
    glossary-system.md
    self-update.md
    writing-style.md
  domains/
    example-domain/      <- starter domain (rename or delete)
      glossary.md
      sample-project/    <- starter project (rename or delete)
  notes/
    research/            <- durable research outputs
```

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
