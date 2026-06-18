---
name: research
description: Conduct structured research that produces grounded, reusable findings. The foundation skill for any task that needs evidence: recommendations, technical reports, strategy work, market scans, vendor evaluations, person or organisation briefs, comparisons. Use whenever a task requires researching a topic, gathering evidence, evaluating or comparing options, scanning a landscape, or producing a fact-grounded recommendation, even when the user does not say "research". Three modes (Quick, Standard, Deep) sized to the question. Every project produces a cited research report and a durable note under notes/research/. Pairs with tech-doc-writing (writes the report) and diagram-writing (produces visuals).
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Research Skill

Structured research that turns a question into grounded, cited findings and a durable note future work can reuse. This is the foundation under any task that must be true rather than plausible: recommendations, technical reports, vendor evaluations, market scans, strategy input, person and organisation briefs.

## Why this skill exists

Research done ad hoc is consumed once and lost. The findings get pasted into a document, the document is shared, and the underlying sources vanish. The next similar question starts from zero, and nobody can check whether a claim was ever true. This skill makes research:

- Grounded. Every claim traces to an original external source.
- Reusable. Every project leaves a durable note under `notes/research/` so later work can find and re-cite the finding.
- Auditable. Confidence levels and counterargument passes are recorded, not implied.
- Resumable. A status log lets a fresh session pick up exactly where a dead one stopped.

## Output home

Research outputs live under a workspace-local research folder:

```
notes/research/<topic-slug>/
  _project/          working area: brief, status log, decision log, findings
  <note-name>.md     the durable, reusable research note
  report.md          the human-readable cited report (written by tech-doc-writing)
```

The `_project/` subfolder is scratch and process. The note and report alongside it are the artefacts that outlive the project. When the research belongs to a specific project, you may also write the report into that project's own folder; the durable note still lands under `notes/research/` so it is findable from anywhere.

Paths in this skill are relative to the workspace root. Sibling skills referenced below are `skills/tech-doc-writing/` and `skills/diagram-writing/`.

## The three modes

Pick the smallest mode that answers the question. Recommend a mode after intake; let the user confirm or override. Full rules in `references/modes.md`.

| Mode | Shape | Use for |
|---|---|---|
| Quick | One or two searches, a direct answer with citations, minutes | Factual lookups, quick context, "is there a thing for X" |
| Standard | Several sources, structured findings, one synthesis and one counterargument pass | Vendor comparisons, decision support with clear options, market context |
| Deep | Multi-phase, reassessment between phases, multiple synthesis and validation passes | High-stakes decisions, strategy, novel domains, or a question that is unclear at the start |

## Core workflow

The skill runs in this order regardless of mode. Deeper modes expand the middle steps; they never skip them.

1. Intake. Lock scope, audience, output, and mode.
2. Discovery. Search existing notes before commissioning new work.
3. Plan. Deep mode only: a phase plan with gates.
4. Execute. The self-explore-then-search loop, with adversarial verification.
5. Output. The cited report plus the durable note.
6. Close. Verify on disk that every promised file exists.

Read the matching reference before doing a step. Do not load all references upfront.

### Step 1 - Intake

Define the question before researching it. Capture, briefly:

1. Objective. What question is this answering?
2. Decision. What choice will the answer inform? This right-sizes the work.
3. Audience. Who reads the output?
4. Output type. Internal note, report, recommendation backing, deck input, other.
5. Out of scope. What the research deliberately will not cover.
6. Success criteria. How you will know it is done.
7. Deadline and urgency.

Write a short brief to `notes/research/<topic-slug>/_project/brief.md`, then recommend a mode and confirm it with the user.

### Step 2 - Discovery

Before any new search, look at what already exists. Search `notes/research/` for prior findings on this topic and adjacent ones, and read any matches.

- If prior research substantially answers the question, surface that before doing more. The right outcome may be a refresh, not a new project.
- If it partially covers the question, note the gaps in the brief and scope the new work to fill only those.
- If it exists but is stale, treat it as a refresh candidate and re-validate before reusing.

### Step 3 - Plan (deep mode only)

For deep mode, write a phase plan to the `_project/` folder before executing. Quick and Standard run linearly and need no plan. A default phase structure, adapted to the question:

1. Scope confirmation. Restate the brief, surface ambiguity, confirm.
2. Landscape scan. Broad survey, identify the key sub-questions and likely sources.
3. Focused investigation. One sub-phase per high-value sub-question.
4. Synthesis. Pull findings into answers to the objective.
5. Validation. Counterargument pass, confidence check, conflict and gap check.
6. Output. Produce the report, the note, and any project-defined deliverables.

Each phase ends at a gate: did this phase achieve its purpose, what changed, do we proceed, revise, or stop. The plan is living; update it after each phase from what the findings reveal.

### Step 4 - Execute (the self-explore-then-search loop)

The execution engine is a loop, not a single pass. For each open question:

1. Self-explore first. Before searching the web, state what you already believe and why, and name the specific gap a source must fill. This keeps searches targeted and stops you re-confirming what you already know.
2. Search to fill the named gap. Run focused searches, fetch the most credible candidates, and read them. Capture each claim with its source as you go into a findings file in `_project/`.
3. Verify adversarially. For every non-trivial finding, run a counterargument pass: what evidence would flip this, who disagrees and why, is the disagreement credible, what is the strongest opposing case. Search specifically for disconfirming sources, not just confirming ones. Detail in `references/citations-and-sources.md`.
4. Tag confidence. Each finding gets High, Medium, or Low with a one-line reason. Confidence is about the strength of the evidence, not the importance of the finding.
5. Resolve or surface conflicts. When sources disagree on a material point, never silently pick a side. Look for a third source; if it stays unresolved, record it as an open question.
6. Update the status log continuously. Write to `_project/status-log.md` as you work, not at the end. If the session dies, the next one reads this file and resumes. It is the resumability mechanism, so it must be current.

Loop until the question is answered to the brief's success criteria or until a real gap remains that no available source closes (which becomes an open question).

### Step 5 - Output

Every project produces two things, plus whatever the brief defined.

1. The cited report. A human-readable document presenting the findings, written by calling the tech-doc-writing skill at `skills/tech-doc-writing/` with the findings, audience, and required format as input. Research supplies the substance; tech-doc-writing supplies the form. If a visual would clarify a finding (architecture, flow, comparison, decision tree, timeline), call the diagram-writing skill at `skills/diagram-writing/`.
2. The durable note. A reusable note at `notes/research/<topic-slug>/<note-name>.md` capturing the themes, findings, confidence levels, open questions, and the original sources behind each claim. This is what later work finds and re-cites. Write it in plain language so it makes sense out of its original context.

Project-defined outputs (a recommendation memo, a comparison matrix, a scorecard, a sizing model) are produced by calling the relevant producer skill with the findings as input.

The hard citation rule applies to all outputs: every claim traces to its original external source. Never cite the durable note itself as the source of a claim; the note preserves the original citations so any future use can trace through to them. Full guidance in `references/citations-and-sources.md`.

### Step 6 - Close (verify on disk)

Before declaring a project complete, confirm on disk, not from the status log, that:

1. The brief, status log, and findings exist under `notes/research/<topic-slug>/_project/`.
2. The durable note at `notes/research/<topic-slug>/<note-name>.md` exists, is non-empty, and meets the citation rule.
3. The report exists wherever the brief said it should.
4. Every project-defined output from the brief has been produced.

The status log is for resumability. The disk is the record of completion. If a check fails, fix it before reporting done. If a check cannot be satisfied, say so explicitly rather than silently marking complete.

## Composition with other skills

This skill is the foundation for grounded work. The relationships are one-directional:

- Project plans call this skill first, then call a producer skill (such as tech-doc-writing) with the research output.
- This skill calls tech-doc-writing to write the report, and diagram-writing for visuals.
- tech-doc-writing never calls this skill back. If a document in progress needs more grounding, it flags "more research needed" and stops; the user re-engages this skill explicitly.
- This skill never calls itself recursively. A new research question discovered mid-project is logged as future work, not spawned as a nested project.

## Key rules (always apply)

1. Every claim traces to its original external source. Never cite a research note as the source of a claim.
2. Every non-trivial finding gets at least one explicit counterargument pass and a confidence level.
3. No non-trivial claim rests on a single source. Material claims need two independent sources, contested ones more.
4. Every finding has a source, a confidence level, and a date.
5. When sources conflict on a material point, surface it; never silently choose a side.
6. The status log is updated continuously, for resumability.
7. Completion is verified on disk, not asserted from the status log.

## Writing rules

Apply the workspace writing-style protocol at `protocols/writing-style.md` to every output: briefs, findings, notes, and reports. In particular, never use em dashes, and use the register that fits the audience. When the report is written, the tech-doc-writing skill handles form and audience fit; pass it the findings, the audience, and the required format.

## Reference files

Read these as the workflow needs them, not all upfront.

- `references/citations-and-sources.md` - source quality, citation format, counterargument discipline, confidence levels, conflict handling.
- `references/modes.md` - Quick, Standard, and Deep definitions and the rules for recommending one.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
