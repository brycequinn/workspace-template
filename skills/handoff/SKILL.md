---
name: handoff
description: Write a self-contained bridge document across any session boundary so a fresh agent can act without backchannel context. Covers completion handbacks, continuation handoffs, re-chunk handbacks, and parent-divergence handoffs. Invoked directly by subagents at the end of a chunk and programmatically by the work-plan skill.
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# handoff

A handoff is a written bridge across a session boundary. The agent that writes it has full context; the agent that reads it has none. The skill's job is to make the bridge complete enough that the receiving agent can act without asking.

---

## When to use

Invoke this skill when any of the following is true:

- A subagent is completing a chunk and returning work to its parent (completion handback).
- A subagent is approaching its context budget and must hand work to a fresh subagent (continuation handoff).
- A subagent realises mid-flight that the chunk cannot complete even via continuation (re-chunk handback).
- A parent agent is approaching its context budget and must hand orchestration to a fresh parent (divergence handoff).
- An ad-hoc task is being paused and the next pickup may be days away.

Do not use this skill when the next step is the same session continuing without a context break; just keep working.

---

## Arguments

Three arguments:

- `focus` (required): a short description of what was completed or what the next session will focus on. Drives the output filename slug and content framing.
- `target_location` (optional): explicit destination path. When passed, skips walk-up resolution. Use when the caller already knows where the handoff must land.
- `mark_consumed` (optional, file path): puts the skill into consumption-marking mode. Updates frontmatter fields on a workspace-level handoff file to record when it was read. Does not write a new handoff.

When `focus` is absent on a standalone invocation, ask for it once before doing anything else.

---

## File naming and location

Handoffs for work-plan chunks land at:

```
<project-root>/plan/handoff/NN-<slug>-<status>.md
```

where:

- `NN` is the zero-padded chunk number matching the prompt filename.
- `slug` is derived from `focus`: lower-case, hyphens, 3-7 words, stop-words removed.
- `status` is one of: `complete`, `continuation`, `re-chunk`, `divergence`.

Examples:

```
plan/handoff/06-skill-handoff-complete.md
plan/handoff/07-skill-new-project-continuation.md
plan/handoff/08-skill-work-plan-re-chunk.md
plan/handoff/00-parent-divergence.md
```

For ad-hoc tasks with no project ancestor, fall back to the workspace `handoffs/` folder with a date prefix: `handoffs/YYYY-MM-DD-<slug>.md`. Ad-hoc workspace handoffs carry YAML frontmatter (`created`, `consumed`, `expires` all null until marked) and a "Before you start" block instructing the consuming agent to mark the file consumed.

---

## Walk-up resolution

When `target_location` is not passed, identify the dominant file-path context and walk up the directory tree. The first ancestor that contains `decisions.md`, `deliverables/`, or an existing `handoff/` folder is the project root.

- If a `plan/` subfolder exists at that root, write to `plan/handoff/`.
- Otherwise write to `handoff/` at the root.
- If no ancestor qualifies, fall back to the workspace `handoffs/` folder.

Sub-projects take precedence over their parents: the deepest qualifying ancestor wins.

Show the resolved path and confirm with the user before writing, unless `target_location` was supplied.

---

## Four handback types

### Completion handback

Status: `complete`. The chunk finished and all deliverables were produced.

Required content:

1. What was built: paths to all files created or modified, one-line description each, and the commit SHA from `safe_git`.
2. Design choices made beyond the brief.
3. Proposed decisions meeting the three-test rule (hard to reverse, surprising without context, real trade-off).
4. Proposed glossary terms created or refined.
5. Open questions the parent must resolve.
6. Token usage estimate.

The standard six-section structure is defined in `plan/handback-contract.md` (relative to the project root). Follow it exactly; do not duplicate the section headings.

### Continuation handoff

Status: `continuation`. The subagent hit its context budget with substantive work remaining.

Before writing, save a dense progress-notes file to `plan/notes/NN-<slug>-progress-<timestamp>.md`. The notes file is for the next subagent; it records what is done, what is in progress, what remains, decisions made, and where to pick up. Target 800-2000 words; polish costs context.

The continuation handoff file is for the parent agent and contains:

- Why continuation was needed (one paragraph).
- State at handover: how much is done, what remains.
- Path to the notes file.
- Path to the original chunk prompt.
- Estimated context for the continuation subagent.

Frontmatter:

```yaml
---
chunk: NN-<slug>
status: continuation
notes_file: plan/notes/NN-<slug>-progress-<timestamp>.md
context_at_handover: ~NNNk
estimated_continuation_context: ~NNNk
---
```

The parent responds by spawning a fresh subagent with the notes file as primary input. The continuation subagent writes a `complete` handback when it finishes.

### Re-chunk handback

Status: `re-chunk`. The subagent determined that the chunk cannot complete even via continuation; the plan must be re-decomposed.

Content:

- Why re-chunk (one paragraph: what made the chunk wrong-sized).
- Suggested split seams.
- Any partial artefacts built so far and their state.
- Instruction to the parent to surface the re-chunk to the user before committing the new plan slice.

Frontmatter:

```yaml
---
chunk: NN-<slug>
status: re-chunk
context_at_decision: ~NNNk
---
```

The parent pauses execution, re-plans the affected segment, and presents the new plan to the user for approval before continuing.

### Parent divergence handoff

Status: `divergence`. The parent orchestration agent is approaching its own context budget and must hand orchestration to a fresh parent.

Content covers:

- Which chunks are complete, in-progress, and queued.
- The tracker file path and current state.
- The plan file path.
- Any mid-flight decisions the new parent must know.
- Config recommendation for the next parent session.

The new parent reads this file, reads the tracker, and resumes the run from the next pending chunk.

---

## Commit before the handback

For completion and continuation handbacks (not divergence, not ad-hoc):

1. Stage all chunk outputs (not the handback file itself) via `safe_git`.
2. Commit: `safe_git commit -m "[NN-<slug>] <one-line summary>"`.
3. Capture the SHA via `git rev-parse HEAD`.
4. Name the SHA in the handback's "What was built" section.

If `safe_git` exits 75 with `LOCKS_DETECTED:` lines, follow the lock-remediation pattern in `protocols/git-discipline.md`: resolve each lock path, then re-invoke `safe_git`.

Do not push. The parent agent pushes once at the end of the full run.

---

## Composition with work-plan

work-plan generates a chunk prompt for each chunk. The chunk prompt specifies:

- The `target_location` for the handback (so the subagent skips walk-up resolution).
- The `focus` slug to use.
- Any additional sections the parent needs beyond the standard six.

The subagent invokes this skill at the end of its run to write the handback. The parent reads the handback, runs its per-chunk verification checks, updates the tracker, and fires the next chunk group.

Subagents do not push. Subagents do not spawn further subagents. The chunk graph is flat; a chunk that turns out too large returns `re-chunk` and the parent re-decomposes.

---

## What to write

Every handoff body must be self-contained: a fresh agent reading it can act without backchannel context. Use references, not duplication: when a full spec or decisions register exists, link to it by path; do not inline it.

Scan every draft for sensitive information (API keys, passwords, credentials, personally identifiable data) before writing. Redact in place as `[REDACTED: <kind>]` or refuse and ask the invoking agent to remove the secret upstream.

---

## Constraints

- No em dashes. Use hyphens, commas, or parentheses.
- Plain relative paths only. No wiki links.
- Nothing in this file or any handoff it writes may reference a path outside the template tree.
- Four destructive-edit principles apply: surgical changes, simplicity first, goal-driven, think before acting.
- Folder hygiene: handoffs land at their correct permanent path from creation.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
