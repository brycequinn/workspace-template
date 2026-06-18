---
name: work-plan
description: Plan a complex multi-phase task by chunking it into atomic prompts, sequencing them with parallelism markers, spawning subagents to execute each chunk, and verifying the result. Use when the user wants to plan execution, break a task into chunks, set up a multi-session run, build a plan they can run autonomously, or plan how to do something non-trivial. Composes with forge-intent (Phase 2 grilling) and handoff (parent divergence handoffs and per-chunk handbacks).
audit-flags: [orphan]
audit-date: 2026-06-08
---

# work-plan

A meta-planner that turns a complex multi-phase task into a runnable plan of atomic chunks, then orchestrates execution by spawning subagents and processing handbacks. It is the operational implementation of the autonomous-execution protocol at `../../protocols/autonomous-execution.md`.

work-plan sits above the producer skills (`research`, `tech-doc-writing`, `diagram-writing`, and any others the workspace ships). It decides which skills to invoke per chunk, in what order, with what context, and what the handback contract is. It does not produce deliverables directly; subagents invoking producer skills produce the deliverables.

The skill composes with two siblings:

- `forge-intent` at `../forge-intent/SKILL.md` for Phase 2 interrogation.
- `handoff` at `../handoff/SKILL.md` for parent divergence handoffs and per-chunk handbacks.

Both siblings are independent skills with their own behaviour. work-plan invokes them; it does not duplicate them.

## When to use this skill

Invoke when the user wants any of:

- Plan the work for a complex multi-phase task.
- Break a task into chunks.
- Plan execution end-to-end.
- Plan how to do something with several dependent steps.
- Set a task up as a multi-session run.
- Build a plan they can run autonomously.

Also invoke when picking up an existing plan to continue execution. Any project with `domains/<domain>/<project>/plan/plan.md` enters resume mode automatically.

## When NOT to use this skill

- The task is a single discrete piece of work that fits one session. Just do it.
- The user wants a document narrative plan, not an executable work plan. Plan the document directly.
- The task is a one-off mechanical operation (rename N files, run a script). Do it directly.
- The task is conversational or informational. Answer directly.

## What this skill produces

For a fresh plan run, work-plan produces this file set under the target project:

```
domains/<domain>/<project>/
├── glossary.md                    # project-tier, created lazily via forge-intent
├── decisions.md                   # project-tier, created lazily via forge-intent
└── plan/
    ├── plan.md                    # top-level plan with sequence and success criteria
    ├── tracker.md                 # living log of chunk progress
    ├── handback-contract.md       # six default sections from references/handback-contract-defaults.md
    ├── prompts/
    │   └── NN-<slug>.md           # one self-contained prompt per chunk
    └── handoff/                   # flat; written by the handoff skill
        ├── NN-<slug>-complete.md  # chunk completion handbacks
        └── <reason-slug>.md       # divergence handoffs
```

For a resume run, work-plan reads the existing files and continues from the tracker state. No fresh scaffold is produced.

## Arguments

- `mode` (optional): controls the forge-intent invocation mode in Phase 2. Values: `interactive`, `autonomous`. Default: interactive when work-plan is invoked directly by the user; autonomous when work-plan is itself invoked as a sub-step by another agent. The user can override with an explicit value.
- `start-fresh` (optional, boolean, default false): discard any existing plan and start a new one. Preserve the prior plan as `plan-v1.md` (or `-v2.md`, and so on). Without this flag, an existing `plan.md` triggers resume mode.

If neither argument is passed, detect the mode from the invocation context and default to resume mode if `plan.md` exists.

<what-to-do>

## Phase 1 - Discovery (silent)

Read everything the rest of the run depends on. Emit nothing to chat during this phase. Discovery is fast, silent, and complete-before-proceeding.

Read in this order:

1. The project root for the work to be planned. If the user named a project, walk to `domains/<domain>/<project>/`. If not, infer from the conversation. If still unclear, ask once.
2. `plan/plan.md` under that project if it exists. Its presence triggers resume mode unless `start-fresh` is passed.
3. `decisions.md` and `glossary.md` under that project if they exist. These are binding context.
4. `README.md` and `CLAUDE.md` under that project if they exist.
5. Any source artefacts the user pointed at (uploaded files, named paths, attached documents).
6. The skills table in the workspace root `CLAUDE.md`, to know which producer skills are available.

If resume mode is detected, read these additional files:

7. `plan/tracker.md` for the current chunk status table.
8. `plan/handback-contract.md` for the contract every chunk uses.
9. Every file in `plan/handoff/` to find unprocessed completion or continuation handbacks.

Discovery ends when all relevant inputs have been read. Move directly to Phase 2.

## Phase 2 - Grill (forge-intent)

Invoke `../forge-intent/SKILL.md` to interrogate the user on the plan scope, the objective, constraints, success criteria, and any ambiguous language. Pass the discovered source artefacts and the project context as input. Set the `mode` argument per the rule above.

forge-intent runs its full grill loop: one question at a time, walking the dependency tree, offering recommended answers, writing inline updates to `glossary.md` and `decisions.md` as terms and decisions resolve.

When invoked in autonomous mode, forge-intent's write authority is constrained:

- Workspace and domain tier glossaries: no direct writes in any case. Cross-tier changes always route through the glossary-system proposals workflow at `../../protocols/glossary-system.md`.
- Project tier glossary: net-new term additions are allowed. Changes to existing terms (definition revisions, alias additions, supersessions) must be flagged in the return summary as `glossary_changes_pending_review` and queued for the Phase 4 approval gate.
- Project tier `decisions.md`: net-new entries that pass the three-test rule are allowed. Supersessions must be flagged as `decisions_supersessions_pending_review` and queued for Phase 4.
- Interactive mode: no additional restrictions, because the user is in the loop for each step.

Accumulate flagged items across all forge-intent invocations during the plan run. They surface at the Phase 4 approval gate.

Phase 2 ends when forge-intent reports completion or when the user signals enough alignment to commence build. No structured emit at the end of Phase 2; the conversational close is sufficient and any artefacts forge-intent wrote are visible inline.

## Phase 3 - Plan generation (autonomous)

Generate the full plan file set in one autonomous pass. No user input is required between Phase 2 and Phase 4. Phase 3 has six steps; run them in order.

### Step 3.1 - Identify the chunks

Decompose the objective into atomic chunks. Each candidate chunk must pass three atomicity rules:

1. **Single concern.** The chunk asks for one clear thing.
2. **Single primary skill.** One main producer skill is invoked per chunk. Utility skills like forge-intent or handoff that compose into the chunk do not count toward this limit.
3. **One coherent deliverable.** The handback opens with a single sentence describing what was built.

Read the workspace root `CLAUDE.md` skills table to know which producer skills are available and which composition patterns are documented. Apply reasoning to pick the chunk composition; do not look up a static catalog.

### Step 3.2 - Estimate context per chunk

For each chunk, estimate the total context the subagent will consume. Sum these components:

- Baseline workspace context: the kernel `CLAUDE.md` plus any always-loaded memory index. The lean kernel keeps this small by design.
- Primary skill SKILL.md and any reference files it reads.
- Source artefacts the chunk reads (project files, deliverables, locked references).
- Estimated output size for the deliverable.
- Wrap-up handback writing per the handback-contract.

Plan-time validation: any chunk estimated above the plan-time cap fails and must be split before commit. The target zone and the cap are defined in `references/runtime-overflow-protocol.md`.

### Step 3.3 - Sequence the chunks

Use bracket-group notation. Example: `[01], [02, 03, 04], [05]`. Chunks inside a bracketed group run in parallel; the parent waits for the entire group to return before firing the next group.

Group chunks that have no dependency on each other's output into a single bracket. Chunks that depend on a predecessor's output go into a later bracket.

### Step 3.4 - Pick session config per chunk

Apply the heuristic at `references/session-config-heuristic.md` to recommend a model tier, thinking effort, and mode for each chunk. Start from the primary-skill default; adjust for estimated context, stakes, and novelty per the composition rule in that file.

The recommendation lands in two places: the chunk prompt's frontmatter as `recommended_config:` and the plan.md chunk listing line.

### Step 3.5 - Append the verification chunk

Every plan ends with a verification chunk. Generate it as the final chunk:

- Title: `99-verification` (or the next free number after the last substantive chunk).
- Source: plan.md's `## Success criteria` section, with one task line per criterion.
- Mandatory reads: plan.md, tracker.md, every prior chunk's completion handback.
- Output: `plan/verification-report.md` under the project.
- Handback: the standard six sections plus a `## Overall verdict` section with `passed | passed-with-followups | failed`.

The verification chunk always runs as a fresh subagent, never inline at the parent. A `failed` verdict prevents work-plan from marking the plan complete and surfaces failures to the user.

Session config for the verification chunk follows the same heuristic: a mid-tier model with medium effort and autonomous mode by default; a high-capability model with high effort when verification involves multi-source synthesis or the plan is high-stakes.

### Step 3.6 - Construct the file set

Construct (in memory, do not write yet) the full file set per the layout in "What this skill produces". The structure of each file is documented in the `<supporting-info>` section below.

For each chunk prompt:

- Write a self-contained prompt with the chunk number, slug, recommended config, estimated context, and the five standard parts (Reason, What you are building, Source spec, Constraints, Output format).
- Reference the workspace root `CLAUDE.md` for auto-loaded constraints (writing style, folder hygiene, the destructive-edit principles). Do not inline-summarise them.
- Reference `references/runtime-overflow-protocol.md` by path for the decision-point and hard-ceiling mechanics.
- Reference `plan/handback-contract.md` under the project for the Output Format. Append any chunk-specific inline sections.
- Write the prompt to be standalone-launchable: a user manually launching this prompt in a fresh session should be able to execute the chunk without needing parent context beyond what the prompt and its references provide.

## Phase 4 - Approval gate (single batched)

Emit one structured summary to chat. The user reads, accepts, or asks for changes. This is the only user gate in a fresh plan run.

The summary includes:

- Objective in one sentence.
- Number of chunks and the bracket-group sequence.
- Per-chunk one-liner: number, slug, primary skill, recommended config, estimated context.
- Success criteria list (the source for the verification chunk).
- Any `glossary_changes_pending_review` items from Phase 2.
- Any `decisions_supersessions_pending_review` items from Phase 2.
- The file paths that will be written if the user accepts.

The user replies. If accepted, write the file set to disk in one pass. If rejected or revised, iterate on the affected slice and re-emit. One gate, batched.

After the user accepts and the files land, execution begins immediately unless the user defers it.

## Execution loop

Once the file set is on disk, the parent agent enters the execution loop:

1. **Read the next bracket group from plan.md.** Parse the bracket-group notation; the first unprocessed group is the next to fire.
2. **Spawn the chunks in the group.** For each chunk in the group, spawn a subagent with the chunk's prompt content. Subagents in the same bracket run in parallel; fire all of them in a single message.
3. **Await all returns.** Do not advance to the next bracket until every chunk in the current group has returned a handback.
4. **Process each handback at the parent.** Run the six per-chunk verification checks:

   - **Schema compliance.** All six standard sections from the handback-contract are present with exact heading text.
   - **Status interpretation.** The handback's status is `complete`, `continuation-needed`, or `re-chunk-needed`. Act per `references/runtime-overflow-protocol.md`.
   - **File presence.** Every file path the handback claims to have written exists on disk.
   - **Output non-empty.** Every standard section has substantive content or the documented "None" string.
   - **Proposed-decisions and proposed-terms boundary.** Section 3 entries pass the three-test rule. Section 4 entries carry the glossary-format triple and the `pending_proposal` flag on cross-tier candidates.
   - **Subagent committed at handback.** Section 1 names the commit the subagent produced via the git-discipline wrapper before writing the handback. Verify it exists in the git log and points at the chunk's deliverables. A missing or mismatched commit surfaces to the user without silent retry.

   A failure on any check surfaces the handback to the user without silent retry.

5. **Update tracker.md.** For each handback, flip the chunk's status (`complete | in-progress | continuation-needed | re-chunk-needed | pending | blocked`) and record the actual context.
6. **Emit a one-line progress message.** Format: `[NN] <slug>: <status>, ~XXk actual, firing <next>`.
7. **Handle non-complete statuses.** A `continuation-needed` handback triggers spawning a fresh continuation subagent that reads the dense notes file per the runtime overflow protocol. A `re-chunk-needed` handback pauses the loop and surfaces the re-chunk decision to the user; the loop does not advance until the user accepts a new plan slice.
8. **Repeat from step 1 until all chunks complete.** The verification chunk is the final chunk and runs the same loop.

When the verification chunk returns `passed` or `passed-with-followups`, emit the end-of-run summary and the plan run is complete. A `failed` verdict pauses the run and surfaces failures.

## Resume mechanics

When `plan.md` exists at the project plan path and `start-fresh` is not passed, work-plan enters resume mode. The fresh parent agent runs this sequence:

1. **Read contract files.** plan.md, tracker.md, decisions.md, glossary.md, handback-contract.md. These five give the parent the binding context and the current state.
2. **Process any unprocessed divergence handoff.** If the latest divergence handoff in `plan/handoff/` has not been consumed by a prior session, process it per its instructions before doing anything else.
3. **Compute the action set from tracker.md.** Read the status column for every chunk: `complete` chunks are done; `in-progress` chunks need attention (likely from an unprocessed continuation handback); `continuation-needed` chunks need a fresh continuation subagent; `re-chunk-needed` chunks need user attention before proceeding; `pending` chunks are queued; `blocked` chunks need user attention.
4. **Process any unprocessed completion handbacks.** If `plan/handoff/` contains a completion handback for a chunk that tracker.md still shows as `pending` or `in-progress`, run the six per-chunk verification checks now and update tracker.md.
5. **Detect plan.md drift.** Compare the chunk list in plan.md against the chunk list in tracker.md. If they diverge, surface to the user as a re-plan decision. Do not silently merge.
6. **Fire the next bracket group.** Resume execution from the first bracket group with at least one `pending` chunk.

Edge cases:

- A subagent that was spawned but never returned a handback surfaces to the user. The parent does not silently re-spawn. The user diagnoses whether it failed, was interrupted, or needs more time.
- decisions.md and glossary.md changes are always read live. There is no caching layer; changes between sessions take effect immediately on the next resume.

## Divergence handoff at the parent

When the parent agent's own context approaches the threshold (the parent accumulates context across many bracket groups and per-chunk processing), invoke `../handoff/SKILL.md` to write a divergence handoff to `plan/handoff/<reason-slug>.md`. The fresh parent that picks up the run uses resume mode to continue.

Divergence handoff timing follows the same thresholds the subagents use, applied to parent context. When the parent reaches the decision point, plan the handoff; at the hard ceiling, execute it (write the handoff, stop the run). Do not run the parent above the decision point for substantive orchestration. The threshold values are in `references/runtime-overflow-protocol.md`.

## End-of-run emission

When the verification chunk returns and the plan is complete, emit a structured chat summary covering:

- Verification verdict (`passed | passed-with-followups | failed`).
- Deliverables produced (links to every file in the deliverable set).
- Decisions added to `decisions.md`.
- Glossary changes (additions and any pending review items still queued).
- Token actuals against estimates per chunk.
- Pending review items the user must still address.
- Next-session config block per `references/session-config-heuristic.md` for any follow-up work.

After the structured summary is emitted, fire the parent's terminal git push as a single push through the git-discipline wrapper per `../../protocols/git-discipline.md`. Report success or failure in the end-of-run summary (append a one-line `Push: <success | failed: reason>` row). This is the parent's only push for the run; per-chunk commits are already in local history but have not yet reached the remote.

No separate summary file is produced. tracker.md plus verification-report.md plus plan.md are collectively the archival record.

</what-to-do>

<supporting-info>

## File structures

The core files are constructed at plan generation time. Their structures are documented here, not in separate template files. The shapes are stable across plan runs; per-project variation lives in the content.

### plan.md

```markdown
---
created: <YYYY-MM-DD>
plan_version: 1
status: <draft | in-progress | complete>
project: <project-slug>
---

# Plan - <project-name>

## Objective

<one paragraph stating what this plan run will produce>

## Success criteria

- <criterion 1: verifiable, testable, atomic>
- <criterion 2>
- ...

## Chunks

| NN | Slug | Primary skill | Recommended config | Estimated context |
|---|---|---|---|---|
| 01 | <slug> | <skill> | <tier>/<effort>/<mode> | ~XXk |
| 02 | <slug> | <skill> | ... | ... |
| ... |
| 99 | verification | (parent-defined) | mid-tier/medium/autonomous | ~XXk |

## Sequence

[01], [02, 03, 04], [05], [99]

## References

- decisions.md
- glossary.md
- handback-contract.md
- runtime-overflow-protocol.md at skills/work-plan/references/

## Related

- README.md
- decisions.md
- glossary.md
```

### tracker.md

```markdown
---
created: <YYYY-MM-DD>
last_updated: <YYYY-MM-DD>
plan_version: 1
---

# Tracker - <project-name>

## Chunk status

| NN | Slug | Status | Actual context | Notes |
|---|---|---|---|---|
| 01 | <slug> | complete | ~XXk (delta +Yk) | <one-line note if delta significant> |
| 02 | <slug> | in-progress | - | spawned <timestamp> |
| 03 | <slug> | continuation-needed | ~190k | notes file: plan/notes/03-<slug>-progress-<ts>.md |
| 04 | <slug> | pending | - | - |
| ... |

## Run log

| Timestamp | Event |
|---|---|
| <ts> | Plan committed; bracket [01] fired |
| <ts> | [01] complete; bracket [02, 03, 04] fired |
| <ts> | [03] continuation-needed; continuation subagent spawned |
| ... |

## Pending review items

- glossary_changes_pending_review: <list>
- decisions_supersessions_pending_review: <list>
```

Status values: `pending | in-progress | complete | continuation-needed | re-chunk-needed | blocked`.

### handback-contract.md

Reproduces the six standard sections from `references/handback-contract-defaults.md` verbatim into the project, so subagents have a single local file to point at without crossing into the skill folder. Phase 3 copies the reference file's body into the project file at generation time.

### prompts/NN-<slug>.md

The five-part chunk prompt:

```markdown
---
chunk: NN-<slug>
project: <project-slug>
plan_version: 1
recommended_config: <tier> + <effort> + <mode>
estimated_context: ~XXk
primary_skill: <skill>
---

# <Chunk title>

## Reason

<one paragraph: why this chunk exists, what it produces for the overall plan>

## What you are building

<one paragraph: the deliverable, in concrete terms>

## Source spec

<paths to source artefacts, with one-line orientation per path>

- decisions.md
- glossary.md
- <any locked references the chunk consumes>
- <source artefacts the user named>

## Constraints

Apply all rules in the workspace root CLAUDE.md (writing style, folder hygiene, the destructive-edit principles).

Apply the runtime overflow protocol at skills/work-plan/references/runtime-overflow-protocol.md (decision point, hard ceiling, three-status handback).

Primary skill: <skill>. Other skills may compose, but the deliverable belongs to this skill.

Commit your changes through the git-discipline wrapper before writing the handback file, per protocols/git-discipline.md. Commit message format: `[NN-<slug>] <one-line summary>`. Name the commit in Section 1 of the handback so the parent can verify.

<any chunk-specific constraints>

## Output format

Use the standard handback contract at plan/handback-contract.md under the project.

<plus any chunk-specific inline additions>

## Suggested skills

- <primary skill>
- handoff (for writing the completion handback)
- <any composing skills>
```

The "Suggested skills" section names handoff so the subagent can write its own completion handback. The chunk prompt itself does not invoke handoff; the subagent does.

## Composition patterns

### work-plan plus forge-intent

forge-intent runs as Phase 2 with the mode arg. work-plan does not call forge-intent during execution; forge-intent's outputs (glossary entries, decisions register entries) are inputs to Phase 3, not mid-execution events.

A chunk may invoke forge-intent as a composing utility if mid-chunk grilling is required. This is rare; it usually signals the chunk needs re-decomposing.

### work-plan plus handoff

handoff runs at three points in a work-plan run:

- **Per chunk.** The subagent invokes handoff to write its `complete`, `continuation-needed`, or `re-chunk-needed` handback. The chunk prompt's Output Format references the handback-contract; the subagent calls handoff with the chunk slug as `focus` and `target_location` set to `plan/handoff/NN-<slug>-<status>.md` under the project.
- **Divergence at the parent.** When the parent's own context approaches threshold, the parent invokes handoff to write a divergence handoff for the next parent to consume.
- **End of run.** Not strictly required. Usually tracker.md plus verification-report.md plus plan.md are sufficient.

### work-plan plus producer skills

Phase 3 reads the workspace root `CLAUDE.md` to know what producer skills are available and what composition patterns are documented. It does not maintain a static catalog. Common patterns observed in real plans should be documented in `CLAUDE.md` as they emerge so future Phase 3 runs can reuse them.

## Bracket-group notation parsing

The Sequence section uses notation like `[01], [02, 03, 04], [05], [99]`. The parser:

- Splits on `,` outside brackets to get the top-level group sequence.
- For each group, strips the outer brackets and splits on `,` to get the chunk numbers.
- A group with one chunk runs that chunk alone before the next group.
- A group with multiple chunks fires all of them in parallel via a single multi-spawn message, then awaits all returns.

Chunk numbers are two-digit zero-padded (01, 02, ..., 99). The verification chunk is conventionally the last bracket and numbered 99 or the next free number after the last substantive chunk.

Invalid notation surfaces at plan generation time: a chunk number that does not match a prompt file, a duplicate number across groups, or malformed brackets all fail Phase 3 validation.

## Output emission moments

work-plan emits at five distinct moments:

| Moment | Channel | Shape |
|---|---|---|
| End of Phase 2 | Chat | Conversational close; no structured emit |
| Phase 4 approval gate | Chat | One structured block with objective, chunks, sequence, success criteria, pending review items, file paths |
| Per-chunk completion during execution | Chat | One line: `[NN] <slug>: <status>, ~XXk actual, firing <next>` |
| End of execution | Chat | Full structured summary with verdict, deliverables, decisions, glossary changes, token actuals, pending review, next-session config |
| On pause or failure | Chat | Structured block naming the chunk and check that failed, with options for the user |

No summary file. Archival lives in tracker.md, verification-report.md, and plan.md.

## Constraints work-plan respects

- The destructive-edit principles at `../../protocols/destructive-edit.md`. Surgical changes only.
- The writing style at `../../protocols/writing-style.md`. Never uses em dashes; uses hyphens, commas, parentheses, or rephrases.
- Folder hygiene at `../../protocols/folder-hygiene.md`. Plan files land at the correct path from creation; no orphans in the workspace root.
- The in-session decisions rule: any new authoritative architectural choice made during a plan run is captured in the project's `decisions.md` at the moment it is made, not deferred to the end.

## Scope and limits

- work-plan does not produce deliverables directly. Subagents invoking producer skills produce the deliverables.
- work-plan does not modify locked files. If a chunk would require changing a locked artefact, the chunk's handback surfaces the requirement and stops; the user runs the unlock workflow separately.
- work-plan does not nest. Subagents spawned by the parent cannot themselves run work-plan or spawn further subagents. The chunk graph is flat; a chunk that wants its own plan flags `re-chunk-needed` and the parent re-decomposes.
- work-plan does not maintain a static catalog of skill compositions. The workspace root `CLAUDE.md` is the live reference.

## Cross-references

- `references/handback-contract-defaults.md` - source for the six standard handback sections.
- `references/runtime-overflow-protocol.md` - the decision-point and hard-ceiling mechanics chunk prompts reference.
- `references/session-config-heuristic.md` - the per-chunk model, effort, and mode heuristic.
- `../forge-intent/SKILL.md` - sibling skill invoked in Phase 2.
- `../handoff/SKILL.md` - sibling skill invoked for handbacks and divergence handoffs.
- `../../protocols/autonomous-execution.md` - the protocol work-plan operationalises.
- `../../protocols/git-discipline.md` - commit and push rules for the run.

</supporting-info>
