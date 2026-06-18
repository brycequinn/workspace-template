---
title: Handback contract - default sections
created: <YYYY-MM-DD>
audit-flags: [orphan]
audit-date: 2026-06-08
---

# Handback contract - default sections

This file documents the six sections every completion handback must include. Phase 3 plan generation uses this list as the source for the per-project `handback-contract.md` file. Every chunk prompt's Output Format block references the per-project file by path so subagents return a consistent shape.

The contract is a floor, not a ceiling. Chunks that need additional sections append them inline in their own prompt. This file enumerates only the standard set.

For the format spec a section-3 decision entry follows, see `../../forge-intent/references/DECISIONS-FORMAT.md`. For the format spec a section-4 term entry follows, see `../../forge-intent/references/GLOSSARY-FORMAT.md`.

---

## Section 1 - What was built

A one-paragraph opener naming the deliverables, followed by a list of every file created or modified with absolute paths. One line per file, with a one-sentence description of what it contains.

The opener answers the question "what does the parent agent now have that it did not have before". The list is the proof. Paths must be absolute and copy-pasteable.

Per the git-discipline protocol, this section also names the commit the subagent produced through the git-discipline wrapper before writing the handback, so the parent can verify it in the git log.

Example shape:

```markdown
## What was built

The configuration module is implemented and tested. Two files added, one modified.

- `<absolute-path>/config/loader.py` - the loader with environment-variable overrides.
- `<absolute-path>/config/test_loader.py` - unit tests covering the override cases.
- `<absolute-path>/README.md` - configuration section added.

Commit: <short hash> [01-config-module].
```

## Section 2 - Design choices made

Lists every call the subagent made that the chunk prompt did not pre-specify. Each entry is one paragraph: the choice, the alternatives considered, the reason for picking this one. Order by impact: highest-impact choices first.

The parent agent uses this to spot drift from the original plan and to feed any locked design choices into `decisions.md` if they pass the three-test rule.

Choices the chunk prompt did pre-specify do not appear here. Restating the brief is noise; the parent already knows what it asked for.

If the chunk required no design judgment (for example, a pure mechanical transform), write "No design choices beyond the brief."

## Section 3 - Proposed decisions

Lists every choice from section 2 that meets the three-test rule:

1. Hard to reverse.
2. Surprising without context.
3. The result of a real trade-off.

Each candidate is written in the `D-NNN` format (Decision, Why, How to apply) per `../../forge-intent/references/DECISIONS-FORMAT.md`, so the parent can paste it directly into `decisions.md` after review. Do not invent an identifier number; the parent allocates it.

If no choice qualifies, write "None for this chunk."

This section is the bridge between mid-chunk judgment and the project's locked architectural record. The chunk does not write to `decisions.md` directly; the parent does, after verification or end-of-run review.

## Section 4 - Proposed terms

Lists every term the chunk created, refined, or superseded that should land in the project glossary (or a higher tier). Each entry uses the format from `../../forge-intent/references/GLOSSARY-FORMAT.md`: definition, source (which decision or artefact created it), aliases, counterpart, provenance.

Recommend the tier with rationale, biased toward the highest applicable tier. Flag any term that should land at the domain or workspace tier as `pending_proposal` so the parent routes it through the proposals workflow.

Any change to an existing project-tier term (definition revision, alias addition, supersession) must also surface here under a `Pending review` heading; the parent queues these for the Phase 4 single approval gate. Net-new additions can be applied directly.

If no term qualifies, write "None for this chunk."

## Section 5 - Open questions for the parent agent

Lists every question the chunk surfaced that it could not resolve from the brief or from existing project files. Each question is one paragraph: the question, what was checked, why the answer matters for downstream chunks or for the verification chunk.

These are the questions the parent agent must resolve before the plan can close. They feed the Phase 4 approval gate batch and the end-of-run summary.

A chunk that surfaces no open questions is the common case. Write "None." rather than padding the section.

## Section 6 - Token usage estimate

One paragraph reporting the approximate context budget the chunk consumed. Format:

```
Actual context: ~NNk of <window>. Estimate from frontmatter was ~MMk. Delta: +/-Xk (Y%).
```

The parent reads the estimate from the chunk prompt's frontmatter, compares it to this actual, and logs the actual (with a delta callout if significant) to `tracker.md`. After the first few plans, the running delta history feeds re-tuning of the target and cap in `runtime-overflow-protocol.md`.

A subagent that hit the runtime overflow protocol (continuation handback case) reports the actual at the point of handover, plus an estimate of how much the continuation will consume.

---

## Per-chunk inline additions

Chunks needing additional sections append them inline in their own prompt file under an "Output Format" block. Convention:

```markdown
## Output Format

Use the standard handback contract at plan/handback-contract.md under the project. Plus:

- A `## Verification queries run` section listing the checks performed, with pass/fail per query.
- A `## Findings` section grouping the discovered issues by severity.
```

The standard six are never duplicated inline. The inline list is additive only.

---

## Sectioning rules the parent applies on handback receipt

The per-chunk verification check at the parent applies six mechanical tests on every handback. Three of those tests touch this contract directly:

- Schema compliance: all six standard sections present, with the section heading text matching exactly.
- Output non-empty: every section has either substantive content or the documented "None" string. A blank section fails the check.
- Proposed-decisions and proposed-terms boundary: section 3 entries pass the three-test rule (the parent checks for the Decision / Why / How to apply triple); section 4 entries carry the glossary-format triple (definition, source, provenance) and the `pending_proposal` flag on cross-tier candidates.

A failure on any of these surfaces the handback to the user without silent retry. The chunk does not re-spawn; the user decides whether to re-prompt the subagent or accept the partial result.

---

## Related

- `../SKILL.md` - the skill consuming this contract.
- `runtime-overflow-protocol.md` - the three-status handback mechanics for continuation cases.
- `../../forge-intent/references/DECISIONS-FORMAT.md` - format spec for proposed decisions.
- `../../forge-intent/references/GLOSSARY-FORMAT.md` - format spec for proposed terms.
- `../../handoff/SKILL.md` - sibling skill that writes the handback file itself.
