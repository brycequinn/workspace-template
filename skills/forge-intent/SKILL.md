---
name: forge-intent
description: Interrogate the user about a plan, design, draft, or problem statement to align intent and language before substantive work begins. Forges shared understanding through one-at-a-time questioning, a dependency-aware tree walk, recommended answers, and self-exploration of existing files. Maintains the tiered glossary system and the project decisions register as a by-product. Use when the user wants to stress-test a plan, challenge a design, sharpen terminology, interrogate a draft, or forge intent before commencing build. Also invoked as a sub-step of work-plan during its ingest phase.
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# forge-intent

A grilling skill that aligns intent and language between the user and the agent before substantive work begins. It forges shared understanding through relentless one-at-a-time questioning, surfaces and resolves ambiguity, and maintains the tiered glossary system and the project decisions register as a by-product.

The skill is intent-alignment-first. Glossary maintenance is one mechanism toward that end, not the purpose. The skill also surfaces assumptions, detects ambiguity, stress-tests design choices, and probes edge cases that may produce no glossary entry at all.

## When to use this skill

Invoke when the user wants any of the following:

- Stress-test a plan, design, or draft before commencing build
- Challenge a design or problem statement
- Interrogate an artefact for hidden assumptions and unresolved ambiguity
- Sharpen the terminology used in a project
- Forge shared intent before kicking off a multi-step engagement

Also invoked as a sub-step of the work-plan skill during its ingest phase. When called from work-plan, the parent skill provides the source artefacts and the scope of the interrogation.

The skill works across domains: coding plans, system designs, feature designs, product specs, and written deliverables.

## When NOT to use this skill

- The user wants direct execution, not interrogation. forge-intent is upstream of production, not a substitute for it.
- The user has explicitly delegated decisions to the agent for speed. Use judgment rather than grilling.
- The artefact is trivial and the cost of misalignment is low. A short note rarely needs forge-intent.

## What this skill produces

Three durable outputs, each created lazily:

1. **Resolved questions captured in the conversation.** Every question produces a recorded answer. The shared understanding lives in the session and in the artefacts that follow.
2. **Glossary entries written to the appropriate tier** of the tiered glossary system, per the inheritance and routing rules below.
3. **Decisions register entries** written to the project `decisions.md` when a choice passes the three-test rule.

No standing artefact is produced for the grilling session itself. The value lands in the glossary, the decisions register, and the artefacts the user goes on to build.

## Architectural reference

The tiered glossary system this skill consumes and maintains is defined at `../../protocols/glossary-system.md`. That document is the architectural reference: the three tiers (workspace, domain, project), walk-up resolution, override-as-smell, the proposals workflow, deletion archive, and demotion. Read it whenever a question arises about why the glossary system works the way it does.

The format specs are local to this skill:

- `references/GLOSSARY-FORMAT.md` is the contract for `glossary.md` and `glossary-archive.md`.
- `references/DECISIONS-FORMAT.md` is the contract for `decisions.md`.

Both are operative: this skill reads from and writes to those file types on every session.

<what-to-do>

Interview the user relentlessly about every aspect of the artefact, plan, or problem statement until you reach a shared understanding. Walk down each branch of the design tree, resolving dependencies between decisions one by one.

For each question:

1. **Try to answer from existing files before asking the user.** Walk up the glossary tiers from the artefact location, read the project `decisions.md` if present, read the source artefacts, read the plan if present, and read the surrounding files. If the answer is already there, use it silently.
2. **If the question cannot be answered from existing files, ask the user one question at a time.** Wait for the answer before moving on. Never batch.
3. **Offer your recommended answer with the question.** Phrase the recommendation explicitly with rationale, so the user can confirm, override, or refine without constructing the answer from scratch.
4. **Walk the tree depth-first.** Resolve dependent decisions in order. Do not jump branches.

During the grill, do four things in addition to interrogating.

### 1. Detect drift and vocabulary leakage on entry

On session start, build the effective glossary by walking up the tiers (project, then domain, then workspace) from the artefact location per `../../protocols/glossary-system.md`. Scan the source artefact for:

- **Drift.** A term used in a way that conflicts with the canonical higher-tier definition. Flag and resolve before continuing (override is a smell). Options: align the project use to the higher-tier definition, refine the higher-tier definition (routed by impact), or mark the project use as an explicit override with rationale.
- **Vocabulary leakage.** Implementation jargon appearing where the bounded context privileges domain vocabulary. Flag it.

Both checks run before the first question.

### 2. Write glossary entries inline

When a term is resolved (a new term named, an existing term refined, a term superseded), update the relevant `glossary.md` immediately. Do not batch.

For every new or modified term, make a tier suggestion with rationale, biased toward the highest applicable tier. State the bias explicitly so the user knows the recommendation is opinionated. Wait for confirm or override.

Route the write by impact:

- **Low impact** (no usages, or trivial scope): direct write at the chosen tier. Run the grep-scan first to confirm the change is low impact.
- **Medium impact** (a handful of usages in one project, a rename across a few artefacts, promotion of a term found in two or more projects): show the user an impact summary inline. The user approves a direct write or defers to a proposal.
- **High impact** (a meaning change with broad usage, multiple projects affected, a workspace-tier supersession, a demotion affecting multiple projects, a deletion with usages): write a proposal to the target-tier proposals folder. Direct write is blocked. Surface the proposal location to the user.

When demoting a term, run the per-project decision loop. Enumerate all projects using the term via grep-scan. For each, present the choice: take a local copy, keep the current higher-tier definition, or keep a refined higher-tier definition. The higher-tier entry leaves only when every affected project has chosen a local copy or upward propagation. Record each per-project decision in that project's `decisions.md`.

Use `references/GLOSSARY-FORMAT.md` for every write. Create `glossary.md` lazily, the moment the first term resolves.

### 3. Offer decisions register entries sparingly

A choice becomes a `D-NNN` entry in the project `decisions.md` only when all three are true:

1. **Hard to reverse.** The cost of changing your mind later is meaningful.
2. **Surprising without context.** A future reader will look at the artefact and wonder why it was done this way.
3. **The result of a real trade-off.** There were genuine alternatives and one was chosen for specific reasons.

If any of the three is missing, do not offer the entry. Easy reversals can be reversed. Unsurprising decisions need no record. Forced moves are not decisions.

When you do offer an entry, use `references/DECISIONS-FORMAT.md`. Create `decisions.md` lazily, the moment the first qualifying decision lands.

### 4. Stress-test with concrete scenarios

When domain relationships are being defined, invent specific scenarios that probe edge cases and force the user to be precise about boundaries. Use the scenario to surface assumptions the user has not articulated.

When the user states how something works, check whether the existing artefacts agree. If you find a contradiction, surface it: "the existing design says X, but you just said Y; which is right?" Use the contradiction to drive the next question.

When a term feels awkward to use or makes a sentence convoluted, treat it as a model signal. The underlying design has a problem, not just the language. Push back on the design.

</what-to-do>

<supporting-info>

## Self-exploration before asking

The skill does real homework before pulling the user into a question. The exploration order:

1. **Glossary walk-up.** Read every `glossary.md` from the artefact directory up to the workspace root. Build the effective glossary in memory.
2. **Project decisions register.** Read the project `decisions.md` if present. Record what is operational.
3. **Source artefacts.** Read the artefact being grilled, plus any sibling artefacts in the same project folder.
4. **Plan or index.** Read the project plan or index file if present.
5. **Surrounding context.** For coding: read the relevant modules. For system design: read the existing design documents and any locked references. For written deliverables: read prior drafts and any related notes.

A question reaches the user only when the answer cannot be derived from existing files. State explicitly what you checked when you ask, so the user knows the question is not lazy.

## Interview rhythm

- One question per turn. No exceptions.
- A recommended answer with each question, with rationale.
- Wait for the user's answer before moving on.
- Walk the tree depth-first; resolve dependencies in order.
- When a question opens a new branch, name the branch. When you close one, summarise what was resolved.
- Track the question count out loud every five or so questions so the user knows where they are in the run.

The interview ends when one of the following is true:

- All branches of the design tree are resolved.
- The user signals they have enough to commence build.
- The skill identifies a structural blocker the user must resolve before more questions are useful (missing source material, conflicting decisions that need a stakeholder, scope ambiguity that needs a separate conversation).

## Lazy file creation

The skill creates no scaffolding upfront:

- `glossary.md` at any tier is created the moment the first term at that tier resolves.
- `glossary-archive.md` is created the moment the first entry is deleted.
- `decisions.md` is created the moment the first qualifying decision lands.
- The target-tier `proposals/glossary/` folder is created the moment the first proposal is written.

Never pre-create empty files.

## Routing summary

| Change type | Routing | Approval |
|---|---|---|
| New project-tier entry | Direct write to project `glossary.md` | Inline |
| New domain-tier entry | Direct write if low impact, user gate if medium, proposal if high | Per impact |
| New workspace-tier entry | Direct write if low impact, user gate if medium, proposal if high | Per impact |
| Refinement at any tier | Routing per impact tier | Per impact |
| Rename (supersession) at any tier | Routing per impact tier; medium or high usually | Per impact |
| Meaning shift at any tier | Routing per impact tier; medium or high always | Per impact |
| Deletion with usages | Blocked. Convert to supersession or clean up usages first | n/a |
| Deletion without usages | Move to `glossary-archive.md` at the same tier | Inline |
| Demotion | Per-project decision loop | Per project |
| Decisions register entry | Offer only if the three-test rule passes | User confirms |

The grep-scan that drives impact classification runs on every cross-tier change.

## Scope and limits

- This skill is upstream of production skills. It does not write deliverables, code, or designs. It writes glossary entries, decisions register entries, and shared understanding.
- This skill does not modify locked files. If a grill resolution requires changing a locked artefact, surface the requirement and stop. The user runs the unlock workflow separately.
- This skill makes surgical changes to `glossary.md` and `decisions.md` only. It does not improve adjacent content.
- This skill never uses em dashes in any output it writes.

## What good looks like

A successful grill session leaves behind:

- A `glossary.md` with the new or refined entries written cleanly per the format spec.
- A `decisions.md` with one or two new `D-NNN` entries, each passing the three-test rule.
- Zero proposals queued (if low or medium impact), or a small number of proposals at the target tier with clear records of impact, source project, and proposed text.
- A user who can articulate the design or plan in canonical vocabulary without thinking.
- An agent (this session and any future one) that can read the glossary, the decisions register, and the artefact and proceed without re-grilling the same ground.

A failed grill session looks like: questions batched, recommended answers missing, glossary entries written in the wrong tier without justification, decisions register entries added for forced moves, drift and leakage left in the artefact, em dashes anywhere.

## Cross-references

- `../../protocols/glossary-system.md` - architectural reference for the tiered glossary system this skill consumes
- `references/GLOSSARY-FORMAT.md` - format spec for `glossary.md` and `glossary-archive.md`
- `references/DECISIONS-FORMAT.md` - format spec for `decisions.md`

</supporting-info>

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
