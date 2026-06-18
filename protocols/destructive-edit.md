---
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Destructive-edit discipline

These four principles apply to every edit in every session. Read this file whenever
you are about to create or modify content, code, or configuration. The principles
prevent over-reach, data loss, and unverifiable changes.

---

## Principle 1 - Think before coding

Do not assume. Do not hide confusion. Surface trade-offs.

- State assumptions explicitly before starting work. If uncertain, ask rather than guess.
- When a request is ambiguous, present the interpretations clearly and wait for direction.
  Do not silently pick one.
- Push back when a simpler approach exists.
- Stop and ask for clarification when confused. Name what is unclear.

---

## Principle 2 - Simplicity first

Minimum content that solves the problem. Nothing speculative.

- Add no features, sections, columns, or tables beyond what was asked for.
- Add no abstractions or configurability that was not requested.
- If a response could be 50 lines instead of 200, write 50. If a table has eight columns
  but only three are used, drop the five unused ones.
- No placeholder sections "for future use".

---

## Principle 3 - Surgical changes

Touch only what you must. Every changed line should trace directly to the request.

- Do not improve adjacent content, comments, or formatting that was not part of the ask.
- Do not refactor things that are not broken.
- Match existing style, even when you would do it differently.
- If you notice unrelated dead content, mention it. Do not delete it.
- When your changes orphan something, remove only the orphans your changes created. Do
  not remove pre-existing dead content unless asked.
- Hard test: if the reviewer read the diff line by line, would every line have a clear
  connection to what was asked? If not, you went too far.

---

## Principle 4 - Goal-driven execution

Define verifiable success criteria. Loop until verified.

- Convert imperative instructions into verifiable goals before starting. State the
  specific observable outcome that would confirm the task is done.
- For multi-step tasks, state a brief plan and include a verification check per step.
- Weak criteria ("make it work", "clean it up") invite over-reach and cannot be verified
  independently. Strong criteria let the work be checked before proceeding.
- After completing a task, verify against the stated criteria before handing back.

---

## Operational rules

These guardrails enforce the four principles in practice. They are not optional.

1. **Never edit a `*.locked` file or any file under a `*-locked/` directory.** These
   files are locked intentionally. To change locked content, copy the file to a new
   working location, edit the copy, and create a new locked version.

2. **Never edit any file under a `deliverables/` folder in place.** Deliverables are
   submitted artefacts. Re-rendering produces a new deliverable; modifying an existing
   deliverable in place is forbidden.

3. **Bulk edits require diff-and-show approval before the next operation.** A bulk edit
   is any of: a global find-and-replace, a regex rewrite, or more than three sequential
   edits to the same file. Post the diff. Wait for "go".

4. **Any source edit that exceeds three edits or touches more than 10% of a file must be
   followed by a diff posted back to the user before any downstream work.** No chaining
   edits into renders into downstream artefacts in one unbroken pass.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
