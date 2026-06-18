---
title: Glossary system
status: protocol
audience: anyone working in this workspace, including subagents
---

# Glossary system

This workspace agrees vocabulary through a tiered glossary system grounded in
**ubiquitous language** (Eric Evans, *Domain-Driven Design*, 2003). The system lands
shared terms between you and any AI working alongside you, and between people as the
workspace grows.

This file is the architectural reference. The operative format and the workflow that
maintains these files live in `skills/forge-intent/SKILL.md`.

---

## Why this exists

Work in this workspace spans many areas, each with its own vocabulary, and many terms
recur across projects. Without a shared register, two failures emerge:

1. **Translation tax.** The same vocabulary is re-derived in every project, wasting
   effort and producing slightly different definitions each time.
2. **Semantic drift.** A term comes to mean subtly different things in different
   projects. Artefacts and conversations drift apart even when they share a word.

A single rigorous shared vocabulary, used everywhere (in conversation, in documents, and
in the artefacts themselves), is the response to both.

---

## The three-tier model

The workspace nests three bounded contexts. Each tier holds the vocabulary specific to
its scope:

| Tier | File | Scope |
|---|---|---|
| Workspace | `glossary.md` | Vocabulary true across the whole workspace: operating-system terms, document pipeline names, common deliverable types, the always-apply protocol language. |
| Domain | `domains/<domain>/glossary.md` | Vocabulary true across one domain. A domain is any neutral grouping of projects: a product area, a life area, an engagement. |
| Project | `domains/<domain>/<project>/glossary.md` | Vocabulary local to one project. Concepts introduced or refined in that project only. |

A glossary file at a given tier is the **bounded context** for that tier in the DDD
sense. Within a bounded context a term has one precise meaning. Across boundaries the
same word can legitimately mean different things.

Every project nests under a domain, so the structure is always
`domains/<domain>/<project>/`. There is no project at the workspace root.

---

## Walk-up resolution

To build the **effective glossary** at any point, walk up from the query location to the
workspace root and read every `glossary.md` encountered. The walk is always exactly three
levels: project, then domain, then workspace. Lower-tier entries shadow higher-tier
entries when they share a canonical term.

For a project at `domains/<domain>/<project>/`:

1. Read `domains/<domain>/<project>/glossary.md` (project tier)
2. Read `domains/<domain>/glossary.md` (domain tier)
3. Read `glossary.md` (workspace tier)
4. The effective glossary is the union, with lower tiers winning on collisions.

Deleted entries move to a sibling `glossary-archive.md` at the same tier. Archives are
loaded only on explicit demand, never by default.

---

## Override is a smell

A project-tier entry that shadows a higher-tier entry with a different definition is a
smell. Most projects inherit their domain's bounded context wholesale. Real overrides
happen, but they should be intentional and explicitly justified.

When a real override is needed, the project entry carries its rationale: this project is a
separate bounded context for this term because of a stated reason. The decision is logged
in the project's `decisions.md`.

The `forge-intent` skill flags shadows automatically and prompts for resolution: align the
project to the higher tier, refine the higher-tier definition, or mark the override
explicitly.

---

## Cross-tier changes are routed by impact

Changing a workspace or domain term affects everything that uses it. The system controls
this without making every change heavy:

| Impact | Definition | Workflow |
|---|---|---|
| Low | No existing usages, or trivial scope (rename of a term used 0-2 times in one project, refinement that does not change meaning). | Direct write at the chosen tier. No proposal. |
| Medium | Refinement with a handful of usages in one project, rename across a few artefacts, promotion of a term found in 2 or more projects. | User gate with an impact summary. Approve a direct write or defer to a proposal. |
| High | Meaning change with broad usage, multiple projects affected, workspace-tier supersession, demotion affecting multiple projects, deletion with any usages. | Proposals workflow mandatory. Direct write is blocked. |

Impact is determined by a `grep` scan across the bounded context. Cheap, mechanical, and
good enough.

---

## The proposals workflow

When a change must go through proposals, the `forge-intent` skill writes a proposal file
to the target tier's proposals folder:

| Tier | Proposals location |
|---|---|
| Domain | `domains/<domain>/proposals/glossary/` |
| Workspace | `proposals/glossary/` |

Each proposal records the source project, date, target entry, proposed text, change type,
rationale, and impact-scan results. After review, applied proposals move to a sibling
`applied/` folder so history is preserved.

**Reconciliation** is the manual step: review pending proposals and decide apply, reject,
or edit. It is a documented workflow, not an automated one.

---

## Deletion

Deleted entries do not stay in `glossary.md`. They move to `glossary-archive.md` at the
same tier with a deletion date and reason. The reason is context pollution: a deleted
entry sitting in the same file as active entries risks bleeding back into outputs.
Separating the files removes the risk.

Deletion is paused while the term still has artefact usages in the bounded context. Either
clean up the usages first, or convert the change to supersession, which keeps the entry
visible in the Superseded section of the main file.

---

## Tier suggestion biases up

When a new term is added, `forge-intent` recommends a tier. The recommendation is
opinionated and biased toward the highest applicable tier, because the natural drift is
downward: everyone defaults to project level out of inertia. The bias is named so the
recommendation is understood to have a deliberate slant. The user can always override.

---

## Demotion is a per-project decision

When a higher-tier term turns out to be project-specific, the system runs a per-project
decision loop:

1. Enumerate every project using the term.
2. For each, choose: take a local copy of the new definition, keep the current
   higher-tier definition, or keep a refined higher-tier definition.
3. The term leaves the higher tier entirely only when every affected project has accepted
   either a local copy or upward propagation.
4. Otherwise the higher-tier entry stays, optionally refined, and only the projects that
   chose to differ get local overrides.

Each affected project logs its choice in its own `decisions.md`.

---

## Provenance is recorded on every entry

Every entry carries provenance: the project that created it and the creation date. Refined
and superseded entries also carry who refined or superseded them. Provenance enables
demotion routing (knowing where a term came from so it can return there), drift forensics
(which project introduced or refined a definition), and accountability as teams grow.

---

## How to use this in practice

1. **Starting a new project.** No glossary action is needed. Walk-up resolution finds the
   inherited vocabulary. New terms are added at the right tier as they arise.
2. **Drafting a deliverable.** Run `forge-intent` to stress-test vocabulary. It reads the
   effective glossary and the draft, flags drift, leakage, and renames, and prompts
   through resolutions.
3. **Introducing a new term.** Take the tier suggestion, confirm or override. The skill
   writes inline at low impact, gates at medium, and queues a proposal at high.
4. **Reviewing pending proposals.** Periodically open the proposals folders, review
   changes, apply or reject, archive.
5. **Adding a term you know is domain-wide or workspace-wide.** Write directly to that
   tier's `glossary.md`. The next `forge-intent` pass detects and validates it.

---

## Related

- `skills/forge-intent/SKILL.md` (operative format spec and the skill that maintains these files)
