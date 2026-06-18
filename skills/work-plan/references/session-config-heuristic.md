---
title: Session-config heuristic - per-chunk model, effort, mode
created: <YYYY-MM-DD>
audit-flags: [orphan]
audit-date: 2026-06-08
---

# Session-config heuristic

This file is work-plan's heuristic for picking a model tier, thinking effort, and mode per chunk at Phase 3 plan generation time.

The heuristic feeds two outputs:

- The `recommended_config` line in each chunk's frontmatter, used by the parent agent when it spawns the subagent and by the user at manual launch.
- The "next session" config block emitted at end-of-run, so the user has a consistent recommendation interface across the system.

Model names change between providers and releases. To keep the template provider-neutral, this heuristic uses three generic capability tiers. Map them to whatever models your environment offers.

---

## The model tiers

| Tier | What it is | Map to |
|---|---|---|
| High-capability | The strongest reasoning model available. Highest cost. | Your top-tier reasoning model. |
| Mid-tier | The default workhorse: strong, fast, and economical for firm-spec execution. | Your standard general-purpose model. |
| Fast-tier | The cheapest, fastest model. For mechanical and lookup work with no judgment. | Your lightweight model. |

---

## The three axes

Every config recommendation is a tuple of three independent picks.

### Axis 1: Model tier

| Pick | When |
|---|---|
| High-capability | Architecture and hard design calls, multi-source synthesis, binding decisions, anything where the cost of a wrong call is high. |
| Mid-tier | Most execution work where the spec is firm. The default for the bulk of build chunks. |
| Fast-tier | Lookups, formatting, mechanical transforms, batch operations with no judgment required. |

### Axis 2: Thinking effort

| Pick | When |
|---|---|
| High | Novel problems, design choices, anything where the model should reason at length before acting. |
| Medium | Standard execution with some judgment calls. |
| Low | Well-specified mechanical work. |
| Off | Trivial or batch operations. |

### Axis 3: Mode

| Pick | When |
|---|---|
| Plan-first | The chunk crosses several files or decisions; a wrong opening move is costly; surface the plan before any write. |
| Autonomous | The spec is firm; run end-to-end and surface results at the end. |
| Interactive | Judgment calls expected mid-flight; keep the user in the loop. |

A note on the mode column for work-plan chunks specifically: chunks spawned as subagents by the parent run autonomously by default. The mode recommendation in the frontmatter is primarily for the manual-launch escape hatch and for end-of-run recommendations.

---

## Preset patterns

Common combinations that fit cleanly. Pick from these when the chunk shape matches; pick a custom combination when it does not.

| Pattern | When to use |
|---|---|
| High-capability + high + plan-first | Architecture chunks, hard design calls, multi-source synthesis, binding decisions. Verification chunks for high-stakes plans. |
| Mid-tier + medium + autonomous | The default. Most execution chunks where the spec is firm and the deliverable shape is known. |
| Mid-tier + high + autonomous | Substantive build chunks that need reasoning depth but have firm specs. Common for skill-build chunks. |
| Mid-tier + high + interactive | Tricky refactor or content edits where mid-flight judgment calls are likely and the user can be in the loop (manual-launch case). |
| Fast-tier + low + autonomous | Lookups, formatting, mechanical transforms, link audits, file moves, pre-render greps. |
| Fast-tier + off + autonomous | Batch operations with no judgment required (rename N files, regenerate N derivatives from a template). |

The presets are not exhaustive. A chunk that needs high-capability + medium + autonomous (high-stakes synthesis with a firm spec) is a fine custom combination. Use judgment.

---

## Chunk-shape signals

Phase 3 has four signals from the chunk specification to feed the heuristic.

### Signal 1: Primary skill

The chunk's single primary skill is the strongest signal.

| Primary skill | Default pattern |
|---|---|
| `research` (light) | Mid-tier + medium + autonomous |
| `research` (deep) | High-capability + high + plan-first |
| `tech-doc-writing` | Mid-tier + medium + autonomous (mid-tier + high for high-stakes documents) |
| `diagram-writing` | Mid-tier + medium + autonomous |
| `forge-intent` | High-capability + high + interactive (default); high-capability + high + autonomous when work-plan calls it as a sub-step |
| `handoff` | Mid-tier + medium + autonomous |
| Skill-build (building another skill) | Mid-tier + high + plan-first |
| Verification chunk | Mid-tier + medium + autonomous (default); high-capability + high + autonomous (high-stakes plan or multi-source synthesis) |

### Signal 2: Estimated context

Expressed as a fraction of the session window per `runtime-overflow-protocol.md`.

| Estimated context | Adjustment |
|---|---|
| Below ~0.4 of the window | No adjustment from the primary-skill default. Plenty of headroom. |
| ~0.4 to ~0.65 | No adjustment. The default target zone. |
| ~0.65 to ~0.85 | Consider downshifting effort one notch (high to medium) to leave more budget for output emission. Consider splitting the chunk if the downshift is not viable. |
| Above ~0.85 | Plan-time validation rejects the chunk. Split before commit. |

### Signal 3: Stakes

| Stake level | Adjustment |
|---|---|
| High (binding decision, external deliverable, locked artefact write) | Upshift model one tier for the deliverable chunk and the verification chunk. |
| Medium (project artefact, internal deliverable, draft for review) | No adjustment. The default. |
| Low (mechanical transform, lookup, batch op) | Downshift model one tier if the chunk has no judgment calls. |

Stakes are read from the project context. A chunk feeding an external or published artefact is usually high-stakes; an internal project artefact is usually medium; a sandbox or scratch chunk is low.

### Signal 4: Novelty

| Novelty | Adjustment |
|---|---|
| Novel (no comparable prior chunk in the project; no locked exemplar) | Upshift effort one notch (medium to high) and prefer plan-first mode. |
| Familiar (a prior chunk in the project produced a similar deliverable; a locked exemplar exists) | No adjustment from the primary-skill default. |
| Mechanical (the deliverable is a derivative of an existing artefact via a known transform) | Downshift effort one notch (medium to low). |

Novelty is read from the project's existing artefacts and any locked-exemplar markers (for example, `*.locked` files or a locked reference folder).

---

## Composition rule

Phase 3 starts from the primary-skill default for each chunk, then applies signals 2 to 4 as adjustments in order. The adjustments can compound but should not flip the recommendation more than one notch on any single axis. If the signals push a chunk past one notch on any axis, that is a signal to re-examine chunk sizing or scope before committing the recommendation.

Example walk-through for a chunk that builds a high-stakes external document:

| Step | Outcome |
|---|---|
| Primary skill: `tech-doc-writing` | Mid-tier + medium + autonomous (default) |
| Estimated context: ~0.55 of the window | No adjustment (in target zone) |
| Stakes: high (external deliverable) | Upshift model: high-capability + medium + autonomous |
| Novelty: novel (no comparable document in the project) | Upshift effort and prefer plan-first: high-capability + high + plan-first |
| Final | High-capability + high + plan-first |

Example walk-through for a chunk that runs a mechanical link audit on the same document:

| Step | Outcome |
|---|---|
| Primary skill: mechanical audit | Fast-tier + low + autonomous (default for mechanical work) |
| Estimated context: ~0.2 of the window | No adjustment |
| Stakes: low (mechanical audit on a draft) | No adjustment (already downshifted) |
| Novelty: mechanical (running a known checker over the artefact) | Downshift effort: fast-tier + off + autonomous |
| Final | Fast-tier + off + autonomous |

---

## Where the recommendation lands

The Phase 3 plan generator writes the recommendation in two places:

- **Chunk prompt frontmatter.** Format: `recommended_config: <tier> + <effort> + <mode>`. Used by the parent agent when it spawns the subagent and by the user at manual launch.
- **plan.md chunk listing.** Format: one line per chunk with `[NN] <slug> - <tier>/<effort>/<mode> - est ~XXk`. Used for human review at the Phase 4 approval gate.

The end-of-run summary emits a "next session" config block for any follow-up work the user might want to run, following the same shape.

---

## What the heuristic does not cover

- **Per-chunk effort tuning above the primary-skill default.** The heuristic recommends a starting point; the user can override at manual launch. Subagents spawned by the parent use the recommendation as-is.
- **Cross-chunk dependencies on config.** Each chunk's config is independent. A high-stakes chunk does not force its predecessor or successor into the same config.
- **Model availability.** The heuristic assumes all three tiers are available. If a tier is gated for the user, the recommendation still emits the optimal pick; the user picks an alternative at launch.

---

## Related

- `../SKILL.md` - Phase 3 plan generation consumes this heuristic.
- `runtime-overflow-protocol.md` - the context-window fractions the estimated-context signal references.
- `handback-contract-defaults.md` - the handback shape every chunk returns.
