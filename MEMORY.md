---
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Memory Index

Auto-memory index for this workspace. Each line is a one-line pointer to a fact file
in `memory/`. The kernel reads this file to discover what memory is available; each
fact file is loaded on demand, not at startup.

Updated automatically at session end when new information is captured.

---

<!-- One line per memory file, format: `memory/<filename>.md` - one-line description -->
<!-- Example: `memory/profile.md` - identity, role, and working preferences -->

memory/profile.md - identity, role, and working preferences
memory/status-board.md - live project status and open commitments

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
