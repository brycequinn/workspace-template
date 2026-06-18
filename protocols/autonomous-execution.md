---
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Autonomous execution

When a task spans multiple phases or sequential steps (multi-stage research, layered
document production, step-wise analysis, or anything where the next step is
mechanically determined by the previous output), apply this protocol.

---

## Core rules

### 1. Test each phase boundary for required input

Before pausing to ask a question, test whether the input you are seeking would actually
change the downstream work. Input adds value only when there is a real decision,
judgment call, creative direction, or course correction at stake. "Approval to proceed"
is not input value.

### 2. Design for autonomy by default

If no input is required at a phase boundary, do not pause there. Run through to the
next real decision point. The user starts the task once and returns to the finished
output.

### 3. Place checkpoints only at real decision points

A real decision point is a place where:
- More than one direction is genuinely plausible, and
- The choice materially changes the output, and
- You do not have enough information to resolve the choice from existing context.

When you do place a checkpoint, make the ask minimal and explicit. One focused question
is better than a list.

### 4. Surface decisions at the end when possible

If you are uncertain whether a step needs input, prefer running autonomously and noting
the choice at the end for review, rather than stopping mid-flow. An incomplete run that
pauses mid-task requires the user to re-engage just to restart momentum.

---

## The pattern for multi-phase work

When planning a multi-phase task:

1. Map all phases and identify where the output of each phase feeds the next.
2. Mark each phase boundary as either a real decision point or a mechanical continuation.
3. Collapse all mechanical continuations into a single autonomous run.
4. If real decision points exist, group them: ideally surface all questions upfront in
   one gate before the run starts, not scattered between phases.
5. Present the run to the user as a single launchable prompt with a clear statement of
   what will be produced and when (if ever) input will be needed.

---

## Anti-patterns to avoid

- Pausing after each phase "to confirm before proceeding" when no decision exists.
- Asking for approval of intermediate outputs that will be superseded by downstream work.
- Treating a phrasing choice or formatting preference as a decision point requiring input.
- Splitting a task into micro-steps that individually feel safe but collectively stall
  the user in a loop of approvals.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
