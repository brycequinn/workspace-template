---
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Folder hygiene

Every file created during a session must land in its correct permanent location
immediately. Do not create files in the wrong place with the intention of moving them
later.

---

## Correct permanent locations

| File type | Location |
|---|---|
| Skills | `skills/<skill-name>/` |
| Domain working files | `domains/<domain>/` |
| Project artefacts | `domains/<domain>/<project>/` |
| Memory files | `memory/` |
| Protocol files | `protocols/` |

---

## Rules

1. **No orphans in root.** The workspace root is for top-level structural files only
   (the kernel `CLAUDE.md`, `MEMORY.md`, `TASKS.md`, and the `skills/`, `memory/`,
   `protocols/`, `domains/` directories). Working files, scripts, and outputs do not
   belong at root.

2. **One-off scripts are temporary.** Any diagnostic or setup script generated to solve
   a problem during a session must be deleted once the problem is resolved. If the
   solution is worth keeping, encode it in a skill or document it in the relevant project
   folder, not as a loose script.

3. **Place correctly on creation.** Do not place a file at a convenient temporary path
   and plan to move it later. Determine the correct permanent location and place it there
   from the start.

4. **Session-end check.** Before closing any session, confirm no orphaned files remain
   at the workspace root or in a folder where they do not belong.

---

## What belongs where

When in doubt about where a file belongs, resolve it by asking:

- Is it reusable across domains and projects? It belongs in `skills/` or `protocols/`.
- Is it specific to a domain but applies to multiple projects? It belongs in
  `domains/<domain>/`.
- Is it specific to one project? It belongs in `domains/<domain>/<project>/`.
- Is it a fact about you or your current state that should survive sessions? It belongs
  in `memory/`.
- Is it a temporary working file that exists only to help with the current task? Delete
  it when the task is done.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
