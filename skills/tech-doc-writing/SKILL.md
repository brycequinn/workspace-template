---
name: tech-doc-writing
description: Author, edit, or review long-form technical documents: assessment reports, technical reports, detailed designs, recommendation documents, technical proposals, and best-practices or principle documents. Use when you need to draft, redline, or restructure a structured multi-section technical deliverable.
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# tech-doc-writing

A producer skill that authors long-form technical documents. It covers six deliverable types, each with its own voice and structure. Documents produced through this skill are self-reviewed before they are returned.

This skill does not call `research`. If a document in progress needs grounding it does not yet have, the skill flags the gap and stops. Re-engage `research` explicitly, then return here with findings in hand.

## When to use this skill

- Drafting a new technical document from a brief or research findings
- Redlining, restructuring, or reviewing an existing document
- Producing a structured review report for a document someone else authored

## When NOT to use this skill

- You need facts, figures, or evidence first: run `research`, then come back.
- The deliverable is a diagram: use `diagram-writing`.
- The output is a short note, a decision entry, or a glossary entry: those do not need a skill.

## Six deliverable types

| Type | Primary question | Voice | Typical length |
|---|---|---|---|
| Assessment report | What is the current state and what does it mean? | Observational and analytical | 15-40 pages |
| Technical report | What did we find and what do we conclude? | Investigative | 10-30 pages |
| Detailed design | How will this system or solution be built? | Declarative and prescriptive | 20-60 pages |
| Recommendation document | What should we do and why this option? | Option-comparative, decision-shaped | 8-20 pages |
| Technical proposal | What are we proposing, how, and why us? | Empathetic, credible, outcome-led | 15-40 pages |
| Best-practices / principle document | What discipline should we adopt and how? | Principle-driven, imperative, timeless | 8-25 pages |

## Three governing rules

1. **Cognitive load is the budget.** Every formatting and word choice spends or saves the reader's working memory. Treat it as finite.
2. **Answer first, support after.** The recommendation, finding, design statement, or principle appears in the first 200 words and at the top of every section.
3. **Voice is constant; register flexes by type.** The voice (analytical, direct, intellectually honest) is constant. The specific register (declarative vs. option-comparative vs. investigative) is determined by the deliverable type.

## Voice per deliverable type

### Detailed design: declarative and prescriptive

A detailed design tells the reader how the thing is or will be built. The reader is being briefed to build, configure, or operate the system.

| Sound like | Do not sound like |
|---|---|
| "The data model holds X." | "We recommend the data model hold X." |
| "Configuration values load at startup." | "It would be advisable to load configuration at startup." |
| "On failure, the service retries three times with exponential backoff." | "Failure handling could be implemented in several ways." |

Decisions appear in a decisions log with one or two sentences per entry. Options analysis is not the spine. Open decisions are marked `[FLAG: <decision>]` and listed in an appendix.

### Assessment report: observational and analytical

An assessment shows what the current state actually is. The reader is being shown reality plus analysis.

Findings follow this pattern:

> **Finding N: Title**
>
> *Observation*: What was seen.
>
> *Evidence*: Data, measurement, or source.
>
> *Implication*: What this means for the reader.

Recommendations appear in their own chapter, after findings.

### Recommendation document: option-comparative and decision-shaped

A recommendation document asks the reader to make a decision. It leads with the answer, presents options honestly, and defends the choice. Hedging is specific and tied to evidence.

### Technical proposal: empathetic, credible, outcome-led

A proposal opens with the reader's problem in their own language. The middle defines the engagement. The close establishes credibility. Mirror the reader's vocabulary throughout.

### Technical report: investigative

A technical report records an investigation. Method is explicit. Limitations are explicit. Conclusion follows the data.

### Best-practices / principle document: principle-driven and imperative

The canonical pattern for every entry is:

> **Principle: Short declarative statement.**
>
> *Why it matters.* One or two sentences on the cost of ignoring this.
>
> *Application.* Concrete description of how to apply it.

The body is the principles. Project status and delivery context do not belong here.

## Document anatomy

### Common spine

Every long-form deliverable shares this skeleton:

1. Front matter: title, metadata, table of contents.
2. Executive summary: standalone; leads with the answer for the type.
3. Context and approach: what was asked, what was done, scope, method, assumptions. Brief.
4. Body, organised by Pyramid Principle, voiced for the type.
5. Recommendation or conclusion: explicit, decision-shaped, prioritised.
6. Risks, dependencies, and next steps.
7. Appendices: detailed evidence, methodology, open design questions, flagged items.

### Per-type structures

**Assessment report**: Executive summary - Approach and method - Current state by domain - Findings (observation/evidence/implication) - Implications - Recommendations - Risks and dependencies - Appendices.

**Technical report**: Executive summary - Question or problem - Method - Results - Analysis - Conclusions and recommendations - Limitations - Appendices.

**Detailed design**: Executive summary - Context and goals - Constraints and non-functional requirements - Architecture overview - Component design - Data design - Integration design - Security, observability, and operations - Deployment - Decisions log - Open design questions - Appendices.

**Recommendation document**: Recommendation (lead paragraph) - Context and decision sought - Options considered (table) - Recommended option and rationale - Rejected options and rationale - Implementation outline - Risks and mitigations - Appendices.

**Technical proposal**: Executive summary - Understanding of the problem - Proposed approach - Scope and deliverables - Method, team, and timeline - Investment - Why us - Risks, dependencies, assumptions - Appendices.

**Best-practices / principle document**: Executive summary - How to use this document (one paragraph) - Principles (Principle/Why/Application) - Patterns (if applicable) - Anti-patterns - Application checklist - Appendices.

### Headings and navigation

- Headings are scanning hooks: informative, not generic.
- Action titles for major sections in recommendation and assessment documents.
- Section openers state the local governing thought in the type's voice.
- Numbered hierarchy, three levels maximum.

## Audience tiering

A single deliverable serves multiple readers. Layer the document so each is served.

| Layer | Function | Where it lives |
|---|---|---|
| L1 Executive | The answer, headline numbers. Standalone. | Executive summary, section openers, callout boxes |
| L2 Decision | Findings, options, trade-offs, risks. | Body, key tables and diagrams |
| L3 Implementation | Detailed evidence, methodology, configurations. | Appendices, design sections |

Tiering applies recursively: each chapter opens with a one-paragraph L1 summary, body in L2, L3 detail in chapter appendices.

Tests:

- L1 alone: can a reader who reads only the executive summary make the decision?
- L2 alone: can the body alone reach the same recommendation or design?
- L3 alone: can a technical reviewer audit from appendices and references?

## Research boundary

This skill does not call `research` and does not look up facts, market data, or technical evidence on its own. When a document needs grounding that is not already in the provided materials, the skill writes a `[FLAG: more research needed - <what is needed>]` marker at the relevant point and stops. The user re-engages `research`, then returns here with findings.

Reason: drafting over unverified claims produces confident-sounding errors. The flag-and-stop pattern keeps the boundary clean and explicit.

## Composition with diagram-writing

When a document needs a diagram, invoke `diagram-writing` to produce the Mermaid source. The diagram-writing skill handles notation selection, layout, and caption discipline. Embed the produced Mermaid block in the document source. Do not attempt to produce diagrams directly inside this skill.

Typical triggers for diagram-writing:

- Architecture diagrams (C4 context, container, or component level)
- Sequence diagrams for integration or workflow descriptions
- ER diagrams for data models
- Process flow diagrams

## Drafting process

1. Identify the deliverable type from the six types above. Load the matching voice rules.
2. Name the audience tiers. Who is the executive, the decision-maker, the implementer?
3. Outline before drafting. Write the recommendation, design statement, principle, or main finding first. Build the supporting argument backwards.
4. Apply the common spine and the type-specific structure.
5. Apply voice rules at every section opener and every paragraph. Re-read each chapter and ask: does this read as a [type] document?
6. Insert visuals only where they reduce cognitive load. Default to a table or a sentence first. Invoke diagram-writing for any structural diagram needed.
7. Run the self-review before returning any substantive draft.

## Self-review before returning

Before returning any substantive draft, run the pre-delivery checklist at `checklists/pre-delivery.md`. Silently fix common failures:

- Action-title violations where the type calls for action titles.
- Em dashes anywhere in the output. Run a search; the count must be zero.
- Three or more comma-strung items in one sentence: convert to a bulleted list.
- Missing answer-first opener at the document level and at each section.
- Missing table of contents for any document over 8 pages.
- Broken sentences, fragments, or duplicated paragraphs from drafting.

Return the polished result. Do not narrate the self-review unless explicitly asked.

## Anti-patterns

**Structural**: buried recommendation; non-self-sufficient executive summary; hierarchy deeper than three levels; generic label-style headings; missing options analysis in recommendation documents; missing risks/dependencies/assumptions section.

**Voice drift**:
- Detailed design that uses "we recommend" framing: rewrite as declarative statements.
- Best-practices document that opens with project status: rewrite as Principle/Why/Application.
- Assessment that pre-empts recommendations in findings: move recommendations to their own chapter.
- Proposal that opens with the consultant's approach instead of the reader's problem: rewrite the opening.

**Writing**: passive voice without an actor; wall of text without visual anchors; hedge-everything register; vague quantification; acronym fog; synonym variation; empty modifiers; missing methodology or limitations.

**Visual**: chartjunk; pie charts with more than five slices; 3D effects; dual y-axes; truncated axes; diagrams without captions; colour as the sole carrier of meaning.

**Consulting**: recommendation deferred to conclusion; discovery-as-narrative; failure to engage rejected options; tone mismatch with audience seniority; nice-to-know padding.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
