---
title: Decisions Register Format Specification
status: locked
---

# Decisions Register Format Specification

This is the operative format spec for every `decisions.md` file in the workspace. The forge-intent skill reads and writes these files; this spec is the contract.

The decisions register is a single file per project. ADR-style identifiers (`D-001`, `D-002`, and so on) replace the multi-file one-decision-per-file pattern. One file, sequential entries, in-file supersession.

---

## File location

Every project has at most one `decisions.md`. A register may also exist at the domain or workspace tier for cross-cutting decisions.

| Tier | Location |
|---|---|
| Project | `domains/<domain>/<project>/decisions.md` |
| Domain | `domains/<domain>/decisions.md` (rare; reserve for cross-project decisions within a domain) |
| Workspace | `decisions.md` at the workspace root (rare; reserve for operating-system level decisions) |

The skill creates `decisions.md` lazily, the moment the first qualifying entry lands. Never pre-create an empty file.

---

## File structure

Every `decisions.md` follows this structure:

```markdown
---
created: YYYY-MM-DD
status: <draft | operational | partial>
---

# Operational decisions - <project-name>

<one or two lines of intro stating the scope and the binding nature of operational entries>

## D-001 - <Short title of the decision>

**Decision.** <one or two sentences stating what was decided>

**Why.** <the reasoning: the trade-off considered, the alternatives rejected, the constraints that made this the chosen path>

**How to apply.** <how this decision should shape future work in the project>

## D-002 - <Next decision title>

...

---

## Superseded

## D-NNN - <Old decision title> (superseded)

**Decision.** <historical decision text>

**Why.** <historical reasoning>

**Superseded by.** D-MMM - <New decision title>

**Superseded date.** YYYY-MM-DD

**Reason for supersession.** <brief reason>

---

## Related

<plain relative paths to related files: glossary, project index, source artefacts>
```

---

## Identifier convention

- Identifiers are `D-NNN` with three-digit zero-padding.
- The sequence is per-register, starting at `D-001`.
- Identifiers are immutable. A superseded decision keeps its original `D-NNN` and moves to the Superseded section with the supersession marking.
- Identifiers are never reused. Once `D-007` is allocated, even if superseded or removed, the next new entry takes `D-008`.

## Active and Superseded sectioning

- The body of the file holds Active entries as `## D-NNN - <title>` headings, in sequential order.
- A `## Superseded` divider sits below the active entries, with superseded headings moved underneath and updated with the supersession fields.
- The Superseded section can be empty or absent until the first supersession lands.

## In-file supersession marking

When a decision is superseded:

1. The entry moves from the Active section to the Superseded section.
2. The heading gains a ` (superseded)` suffix: `## D-NNN - <title> (superseded)`.
3. Three fields are appended: `**Superseded by.**`, `**Superseded date.**`, `**Reason for supersession.**`.
4. The new decision is added as a new `D-NNN` entry in the Active section, taking the next sequential identifier.
5. The new entry's `**Why.**` line references the entry it supersedes when useful.

Supersession is in-file. There is no separate archive for decisions, unlike the glossary.

---

## The three-test rule

A choice becomes a `D-NNN` entry only when all three are true:

1. **Hard to reverse.** The cost of changing your mind later is meaningful.
2. **Surprising without context.** A future reader will look at the artefact and wonder why it was done this way.
3. **The result of a real trade-off.** There were genuine alternatives and one was chosen for specific reasons.

If any of the three is missing, do not write the entry. Easy reversals can be reversed. Unsurprising decisions need no record. Forced moves are not decisions.

The forge-intent skill applies this test before offering any new entry. If the user wants to record a choice that fails the test, the skill suggests capturing it elsewhere (a glossary entry, a project note, a status comment).

### What qualifies

The three-test rule applies across all domains. Examples by domain:

- **System-design choices.** The architectural shape (for example, an event-sourced write model with a projected read model). Integration patterns between contexts (for example, two contexts communicating via events rather than synchronous calls). Boundary and ownership decisions (for example, one context owns an entity and others reference it by identifier only).
- **Feature-design choices.** Which input drives a piece of behaviour when several could. A scope boundary between a shared component and per-feature components. A resolution mechanism chosen for a stated reason over a tempting default.
- **Product-spec choices.** A scope decision that closes off a tempting adjacency. A success-metric decision where several plausible metrics existed. A staging-versus-launch decision with a defensible reason.
- **Engagement choices.** Stakeholder ownership of a sign-off. Scope-fencing that keeps one contested item out of an assessment so a recommendation can be reached on its merits. Phase gating that blocks downstream work until an upstream artefact is locked.
- **Engineering choices.** Technology choices that carry lock-in (a datastore, a message bus, an auth provider, a deployment target, but not every library). Deliberate deviations from the obvious path. Constraints not visible in the code (for example, a latency budget driven by an external contract).

### What does not qualify

- **Easy reversals.** A name for a private function. A formatting preference. A folder layout that can be changed in minutes.
- **The obvious move.** If nobody would seriously suggest the alternative, there is no decision.
- **In-progress choices.** Something still being actively decided belongs in conversation, status notes, or a working draft. The register holds operational decisions.
- **Glossary entries.** Agreeing what a term means is a glossary entry, not a decision. Vocabulary belongs in `glossary.md`.
- **Routine policy.** Policy that lives elsewhere does not need a decision entry. Reference it, do not duplicate it.

---

## Status frontmatter

The `status` field captures the lifecycle of the register as a whole:

- `draft` - some entries are still being negotiated; the register is open to change without supersession.
- `operational` - all entries are binding; changes require explicit supersession.
- `partial` - mixed; specific entries may carry an inline `status: draft` line if the register is mostly operational but a few items remain open.

The default after the first round of grilling is `operational`. Use `draft` only when you genuinely expect to refactor entries without going through supersession.

---

## Example entries

### System-design example

```markdown
## D-003 - Read model projected into a separate store

**Decision.** The write model is event-sourced. The read model is projected from the event stream into a separate relational store that serves all queries. No query reads the event stream directly.

**Why.** Serving queries from the event stream forced expensive replays on every read. Projecting into a query-optimised store decouples read performance from write history. Trade-off: eventual consistency on the read side and a projection to maintain, against fast, simple queries. The read-performance win is binding for the product's latency target.

**How to apply.** New query features read from the projection, never from the event stream. Schema changes to the projection are rebuild-and-replay operations, planned as such.
```

### Feature-design example

```markdown
## D-007 - Regional variants resolved as explicit lines, not runtime lookup

**Decision.** Each low-count regional variant is modelled as an explicit configured line rather than resolved by a runtime lookup against a classification table.

**Why.** An earlier design resolved every variant at runtime by default. On review, the low-count cases (a handful of variants each) did not justify the runtime machinery. Trade-off: more explicit lines to maintain against simpler, more predictable resolution. The runtime simplicity does not earn its keep at low variant counts.

**How to apply.** Designers assess variant count for each slot and use explicit lines below the agreed threshold. Document the count and the choice in the design rationale.
```

### Engagement example

```markdown
## D-002 - One contested item excluded from the assessment scope

**Decision.** The platform assessment scopes the core layers under review. One contested item is deliberately excluded from the assessment and handled in a separate workstream.

**Why.** Including the contested item would put it on trial and politicise the architectural recommendation. Fencing the scope lets the recommendation be reached on its merits. Trade-off: a less complete picture in the assessment artefact against a cleaner, less contested recommendation.

**How to apply.** Assessment deliverables do not name the excluded item as a candidate. Stakeholders asking about it are routed to the separate workstream owner.
```

### Engineering example

```markdown
## D-005 - Optimistic concurrency for direct writes to shared files

**Decision.** Direct writes to higher-tier shared files use optimistic concurrency. The tool computes a file hash on read, recomputes it just before writing, and aborts the direct write if the file changed since the session started. On abort, the change is converted to a proposal.

**Why.** Multiple sessions, and eventually multiple people, edit shared files. Lock files are awkward in a file-based vault. Optimistic concurrency with a graceful fallback to the proposals workflow is the simplest correct mechanism. Alternatives rejected: pessimistic locking (awkward in a file-based vault), append-only journal (defers the merge problem), no concurrency control (silently loses writes).

**How to apply.** All cross-tier writes implement the hash-check pattern. The message on abort tells the user the file changed and the change is being submitted as a proposal.
```

---

## Anti-patterns the skill should detect

### Anti-pattern: decision without a real trade-off

A decision recording a choice where no genuine alternative was considered. Skip the entry.

### Anti-pattern: decision that is too easy to reverse

A choice that can be changed at any time with little cost belongs in a preference file or a status comment, not an operational decision.

### Anti-pattern: decision restating an obvious move

Policy that lives elsewhere. Reference it, do not duplicate it.

### Anti-pattern: vague Why

`**Why.** It seemed like the right choice.` - the Why is the reason the entry exists. Name the alternatives considered, the trade-off, and the constraint that mattered.

### Anti-pattern: missing How-to-apply

The How-to-apply line lets future readers act on the decision without re-deriving the reasoning. Every entry needs it.

### Anti-pattern: silent supersession

Editing an Active entry in place without moving it to Superseded. The audit trail is the point of the register. Always supersede explicitly.

### Anti-pattern: identifier reuse

Allocating a new entry the identifier of a superseded or removed one. Identifiers are immutable. Take the next free identifier.

---

## Validation rules the skill should apply

On every write:

1. Frontmatter present with `created` and `status` fields.
2. Every Active entry has `Decision`, `Why`, and `How to apply`.
3. Every Superseded entry has `Decision`, `Why`, `Superseded by`, `Superseded date`, and `Reason for supersession`.
4. Identifiers are sequential and unique within the file.
5. No em dashes anywhere in the file.
6. Cross-references use plain relative paths, not wiki links.
7. The three-test rule passes for every Active entry. If a draft fails, surface it to the user and offer to capture it elsewhere.

On every read (when used as input to a grill session):

1. Operational entries are binding. Do not relitigate without explicit supersession.
2. Draft entries can be revisited.
3. The Active list is the canonical state. The Superseded list is audit history only.

---

## Related

- `GLOSSARY-FORMAT.md` (companion format spec for `glossary.md`)
- `../../../protocols/glossary-system.md` (architectural reference; the decisions register mirrors the lazy-file rule)
