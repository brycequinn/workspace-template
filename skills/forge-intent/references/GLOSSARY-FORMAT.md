---
title: Glossary Format Specification
status: locked
---

# Glossary Format Specification

This is the operative format spec for every `glossary.md` and `glossary-archive.md` file in the workspace. The forge-intent skill reads and writes these files; this spec is the contract.

Architectural and philosophical grounding lives in `../../../protocols/glossary-system.md`. This file is mechanics only.

---

## File location and inheritance

The workspace nests three tiers. A glossary file at each tier is the bounded context for that tier.

| File | Location | Holds |
|---|---|---|
| Workspace glossary | `glossary.md` (workspace root) | Workspace-tier vocabulary |
| Workspace archive | `glossary-archive.md` (workspace root) | Workspace-tier deleted entries |
| Domain glossary | `domains/<domain>/glossary.md` | Domain-tier vocabulary |
| Domain archive | `domains/<domain>/glossary-archive.md` | Domain-tier deleted entries |
| Project glossary | `domains/<domain>/<project>/glossary.md` | Project-tier vocabulary |
| Project archive | `domains/<domain>/<project>/glossary-archive.md` | Project-tier deleted entries |

Walk-up resolution reads only `glossary.md` files, always across exactly three levels: project, then domain, then workspace. Archives are read on explicit demand only.

---

## File structure

Every `glossary.md` follows this structure:

```markdown
---
tier: <workspace | domain | project>
<domain: <domain-slug>>           # required if tier=domain or tier=project
<project: <project-slug>>         # required if tier=project
last_updated: YYYY-MM-DD
---

# Glossary - <scope-name>

<one or two lines of intro stating the scope and pointing to this format spec>

---

## Active

### <Term canonical form>

**Definition.** <agreed meaning in one or more sentences>

[optional fields, see below]

**Provenance.** Created by <project>, YYYY-MM-DD.

### <Next term>
...

---

## Superseded

### <Old term canonical form>

**Definition.** <historical agreed meaning>

**Superseded by.** <New term canonical form>

**Superseded date.** YYYY-MM-DD

**Reason.** <brief reason for the rename or refinement>

**Provenance.** Created by <project>, YYYY-MM-DD. Superseded by <project>, YYYY-MM-DD.

---

## Related

<plain relative paths to related files>
```

`glossary-archive.md` follows the same structure with one section, `## Deleted`, and the same per-entry fields plus `**Deleted date.**` and `**Reason.**`.

---

## Entry fields

### Required fields

Every Active or Superseded entry has at minimum:

- **Definition.** One or more sentences agreeing the canonical meaning of the term. Plain prose, not bullets.
- **Provenance.** A single line capturing `Created by <project>, <date>`. For superseded entries, append `Superseded by <project>, <date>`.

### Optional fields

Use only when they add value. Do not pad entries with empty optional fields.

- **Aliases.** Other forms the term may appear in. Mark which form is canonical if not obvious. Useful for terms with multiple natural forms.
- **Source.** Where the term originates if from an external discipline (a methodology, a vendor product, a standard, a research note). Use plain relative paths for internal sources.
- **Usage.** Notes on when to use this term versus alternatives. Useful when distinguishing near-synonyms.
- **Examples.** Concrete examples drawn from artefacts in the bounded context. Important for terms that name patterns or processes.
- **Relationship.** A pointer to a related term in the same glossary or a higher tier. Use plain prose or a relative path.
- **Counterpart.** A pointer to a paired or opposite concept (for example, promotion and demotion).
- **Anti-pattern.** A common usage of the term that should be avoided. Useful for terms prone to vocabulary leakage.

### Provenance fields in detail

The Provenance line is the audit trail. Always present, always last in the entry.

- `Created by <project>, <date>` - mandatory
- `Last refined by <project>, <date>` - added when a non-trivial refinement is applied to an existing entry
- `Superseded by <project>, <date>` - added when the entry moves to the Superseded section

---

## Example entries

### Coding domain example

```markdown
### Idempotency key

**Definition.** A caller-supplied identifier on a write request that the server uses to deduplicate retries. The server records the key with the response, and any later request carrying the same key returns the recorded response rather than re-executing the operation.

**Source.** Common HTTP API convention for safe retries.

**Usage.** Required on requests that mutate billing state. Optional but recommended on other state-mutating requests. Never used on read-only requests.

**Examples.** Two create-payment requests carrying the same key produce one payment.

**Anti-pattern.** Reusing one identifier across two semantically different operations. The key must be operation-specific.

**Provenance.** Created by payments-service, 2026-03-12.
```

### Product domain example

```markdown
### Activation

**Definition.** The first session in which a new account completes the core action the product exists to enable. Activation is a behavioural event, not an account-creation event.

**Aliases.** First value moment (acceptable in discussion; "activation" is canonical in specs).

**Usage.** Reserve for the defined core action. Sign-up and email confirmation are not activation.

**Counterpart.** Churn (the account stops performing the core action).

**Provenance.** Created by onboarding-redesign, 2026-04-15.
```

### Engagement domain example

```markdown
### Stage gate

**Definition.** A formal review point at which a defined set of deliverables must be approved by a named sponsor before downstream work proceeds. Stage gates structure the timeline; they are not progress milestones.

**Aliases.** Gate (informal short form acceptable in discussion; "stage gate" canonical in deliverables).

**Usage.** Reserve for points where work cannot proceed without approval. Routine review meetings are not stage gates.

**Counterpart.** Progress milestone (a tracked date, no gating).

**Provenance.** Created by platform-review, 2026-02-20.
```

---

## How entries are written and modified

### Creating a new term (Active section)

1. The skill detects an unresolved term during the grill.
2. The skill consults the effective glossary; if the term is already defined at any tier, that definition is used silently.
3. If new, the skill makes a tier suggestion with rationale, biased up.
4. The user confirms the tier or overrides.
5. The skill drafts the entry with a Definition and any applicable optional fields.
6. The skill runs the impact scan (always, even for new terms, to verify the term is genuinely new at this scope).
7. The skill writes to the target file per the impact routing.

### Refining an existing term

1. The skill identifies the change type: clarification, rename, or meaning shift.
2. The skill runs the impact scan.
3. The skill classifies the impact tier.
4. The skill routes per impact:
   - Low impact: direct write, append `Last refined by` to Provenance.
   - Medium impact: user gate with an impact summary; the user approves a direct write or defers.
   - High impact: write a proposal to the target-tier `proposals/glossary/`.

### Superseding a term (rename)

1. The old form moves from Active to Superseded. The `**Superseded by.**`, `**Superseded date.**`, and `**Reason.**` fields are added.
2. The new form is created in Active as a fresh entry.
3. The Provenance line on both entries is updated.

### Deleting a term

1. The skill scans for usages in the bounded context.
2. If usages exist, deletion is paused; the user must clean up usages or convert to supersession first.
3. If no usages, the entry moves to `glossary-archive.md` under `## Deleted`.
4. A decisions entry is recorded in the originating project's `decisions.md`.

### Demoting a term

1. The skill enumerates all projects using the term (impact scan).
2. For each affected project, the user picks: take a local copy, keep the current higher-tier definition, or keep a refined higher-tier definition.
3. Outcomes are applied per project; per-project decisions are logged in each project's `decisions.md`.
4. If all projects accept local copies (or upward propagation), the higher-tier entry moves to that tier's archive with the reason `demoted to project tier`.
5. Otherwise, the higher-tier entry stays (optionally refined), and only the projects that chose to differ get local overrides.

---

## Anti-patterns the skill should detect

### Anti-pattern: empty optional fields

Do not write `**Aliases.** None.` when there are no aliases. Omit the field entirely.

Exception: `**Aliases.** None.` is acceptable when explicitly stating that no alternate form is permitted, useful for terms prone to drift.

### Anti-pattern: definition by example only

`**Definition.** See examples below.` is not a definition. Examples illustrate; definitions agree the meaning. Every entry needs an explicit Definition.

### Anti-pattern: hidden tier in the definition

`**Definition.** A workspace-level term that means...` - the tier is set by file location, not by entry text. Do not restate the tier inside the definition.

### Anti-pattern: vague provenance

`**Provenance.** Created during last quarter's work.` - not specific enough. Always name the project and date.

### Anti-pattern: vocabulary leakage in the definition

A glossary entry that defines a domain term using implementation jargon. Defining a business concept purely in terms of a database table or a framework idiom is exactly what the discipline aims to prevent.

---

## Validation rules the skill should apply

On every write:

1. Frontmatter present with the required fields (tier; domain and project as required by tier).
2. Every Active entry has a Definition and a Provenance line.
3. Every Superseded entry has Definition, Superseded by, Superseded date, Reason, and Provenance.
4. No em dashes anywhere in the file.
5. No empty optional fields.
6. Provenance lines name a real project.
7. Cross-references use plain relative paths, not wiki links.

On every read (when used as input to a grill session):

1. Build the effective glossary by walk-up across the three tiers.
2. Flag any drift between a project-tier override and the higher-tier definition.
3. Flag any vocabulary leakage in the source artefact being grilled.
4. Flag any artefact usage of a Superseded term that has not been renamed.

---

## Related

- `DECISIONS-FORMAT.md` (companion format spec for `decisions.md`)
- `../../../protocols/glossary-system.md` (architectural and philosophical reference)
