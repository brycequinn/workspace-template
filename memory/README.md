# Memory folder

This folder holds fact files for the workspace auto-memory system. Each file is a plain
markdown document capturing durable information about the workspace owner, their projects,
and their working context.

---

## How the auto-memory system works

1. The workspace kernel (`CLAUDE.md`) points at `MEMORY.md` as the index.
2. `MEMORY.md` holds one-line pointers to each fact file in this folder.
3. At session start, the kernel is loaded. Memory files are loaded on demand, not upfront.
4. When a session reveals new information, the relevant memory file is updated before
   the session closes.

---

## Frontmatter convention

Every fact file in this folder should carry YAML frontmatter with at least these fields:

```yaml
---
name: <human-readable name for this file>
description: <one sentence: what does this file hold?>
metadata:
  type: <profile | status | knowledge | preference | crm | other>
last_updated: YYYY-MM-DD
---
```

The `type` field tells the kernel what kind of fact this file holds, which guides
load decisions.

---

## Adding a new memory file

1. Create the file in this folder (`memory/<slug>.md`).
2. Add the frontmatter convention above.
3. Add a one-line pointer to `MEMORY.md` at the workspace root.
4. The file is now discoverable by the auto-memory system.
