---
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Self-update

After any task that reveals new durable information, update the relevant memory files
before closing the session. Do not wait to be asked. Apply silently.

---

## Primary update targets

| What changed | File to update |
|---|---|
| Project state, next action, blockers, due dates, or risks | `memory/status-board.md` |
| New or resolved commitment to or from another person | `memory/status-board.md` (Commitments section) |
| Work deferred, paused, or cancelled | `memory/status-board.md` and `TASKS.md` |
| New task or action item | `TASKS.md` |
| Identity, role, or working-style information | `memory/profile.md` |
| Design decision meeting the three-test rule | The project's `decisions.md` register |
| New project started | `memory/status-board.md` (new project block) |
| New term established or superseded | The relevant `glossary.md` at project, domain, or workspace tier |

---

## Hard rule for status-board.md

`memory/status-board.md` must be updated any time the session reveals:
- The state of any active project (even a passing comment such as "that's blocked",
  "that's done", or "pushing that to next week").
- A commitment made to or from another person.
- A deadline change, a risk materialising, or a blocker resolving.

This file is the live source of truth for all project and commitment state. If it is
not updated in the session where the information surfaces, it will be stale in the
next session.

---

## Hard rule for decisions.md

Any session in any project must capture design decisions to the project's `decisions.md`
register the moment they are made. Write the entry before continuing the response or
moving to other work. Do not defer to session end.

A decision triggers capture when all three tests are true:

- **Hard to reverse.** The cost of changing your mind later is meaningful.
- **Surprising without context.** A future reader would wonder "why was it done this way?"
- **The result of a real trade-off.** There were genuine alternatives and one was picked
  for specific reasons.

Write each entry in D-NNN format:

```
## D-NNN - Title

**Decision.** One sentence stating what was decided.

**Why.** Rationale, alternatives considered, and the specific reasons they were
rejected.

**How to apply.** Concrete guidance for anyone implementing or reviewing this decision
later.
```

This rule exists because context compaction and session boundaries lose decisions that
are not written down the moment they are made. The register is the only thing that
survives across sessions.

---

## Auto-memory system

`MEMORY.md` at the workspace root is the auto-memory index. Each line in `MEMORY.md`
names one file in `memory/` and states what it contains. When you create a new memory
file, add a line to `MEMORY.md`. When you delete one, remove the corresponding line.
Keep `MEMORY.md` current so the full memory store is discoverable in one read.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
