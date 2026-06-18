---
name: diagram-writing
description: Produce a Mermaid diagram to accompany a document, research report, or plan. Mermaid source only; no rendered images, no external toolchain. Call this skill when a visual would communicate a relationship, flow, structure, or sequence more clearly than prose. Used as a utility by research, tech-doc-writing, and work-plan.
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# diagram-writing

A utility skill that produces Mermaid diagram source. It is called by producer skills (research, tech-doc-writing, work-plan) whenever a visual would clarify something prose cannot.

This skill outputs Mermaid source blocks only. No SVG, no PNG, no Graphviz, no external renderer. The copy-and-run goal of this workspace requires zero toolchain dependencies beyond what a Mermaid-aware markdown renderer provides. The caller embeds the source block in their document.

---

## When to use this skill

Call this skill when:

- A relationship, hierarchy, or dependency is hard to follow as prose
- A sequence of steps benefits from a timeline or swim-lane view
- A data model or schema needs an entity-level overview
- A state machine or lifecycle needs to be traced
- A system boundary or integration point needs to be visible at a glance

Do not call this skill for:

- Simple two-item comparisons (a table is cleaner)
- Decoration (diagrams that do not carry information)
- Anything requiring pixel-level layout or a branded visual (use a design tool instead)

---

## Diagram types and when to use each

### Flowchart

Use for: processes, decision trees, algorithms, step-by-step logic, conditional branching.

```mermaid
flowchart TD
    A[Start] --> B{Decision?}
    B -- Yes --> C[Path A]
    B -- No --> D[Path B]
    C --> E[End]
    D --> E
```

Direction options: `TD` (top-down), `LR` (left-right). Use `LR` when step labels are long or when the flow is horizontal by nature.

Clarity rules:
- Every node has a label. No unlabelled boxes.
- Decision nodes use `{}` rhombus shape; label the outgoing edges (Yes/No, or the condition).
- Keep the happy path on the main vertical or horizontal axis. Exceptions branch off it.
- Cap at roughly 12 nodes before splitting into sub-diagrams.

---

### Sequence

Use for: API calls, inter-service communication, user-system interactions, protocol handshakes, temporal ordering between actors.

```mermaid
sequenceDiagram
    actor User
    participant API
    participant DB

    User->>API: POST /submit
    API->>DB: INSERT record
    DB-->>API: OK
    API-->>User: 201 Created
```

Clarity rules:
- Name participants as they appear in the system (not generic "Client/Server" unless that IS the domain language).
- Use `-->>` (dashed) for responses, `->>` (solid) for requests or triggers.
- Add `activate`/`deactivate` only when the activation lifetime genuinely matters to the reader.
- Avoid more than six participants; split into two diagrams if needed.

---

### Entity-Relationship (ER)

Use for: data models, schema overviews, domain object relationships.

```mermaid
erDiagram
    ORDER ||--o{ LINE_ITEM : contains
    LINE_ITEM }o--|| PRODUCT : references
    ORDER }o--|| CUSTOMER : "placed by"

    ORDER {
        string id PK
        date placed_at
        string status
    }
```

Clarity rules:
- Show cardinality on every relationship line using Mermaid's crow-foot notation.
- Include the key fields for each entity. Omit derived or rarely-needed fields.
- Label relationships with a verb phrase in quotes when the relationship name is not self-evident.
- Do not show every table column; ER diagrams are for orientation, not full schema documentation.

---

### Class

Use for: object-oriented designs, type hierarchies, interface contracts, module dependency graphs where types are the unit of interest.

```mermaid
classDiagram
    class Document {
        +String id
        +String title
        +render() String
    }
    class Report {
        +String[] sections
        +exportPDF() Blob
    }
    Document <|-- Report : extends
```

Clarity rules:
- Show visibility modifiers (`+` public, `-` private, `#` protected) only when they are meaningful to the reader.
- Use inheritance (`<|--`), composition (`*--`), and dependency (`..>`) precisely.
- Cap at roughly eight classes before splitting. A class diagram that needs scrolling has lost its purpose.

---

### State

Use for: lifecycle stages, status transitions, workflow states, anything with a defined set of states and labelled transitions between them.

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> InReview : submit
    InReview --> Approved : approve
    InReview --> Draft : request_changes
    Approved --> Published : publish
    Published --> [*]
```

Clarity rules:
- Label every transition with the event or action that triggers it.
- Use `[*]` for the initial and terminal pseudo-states.
- Keep the diagram to a single happy path plus the key exception paths. Full exhaustive state machines belong in a spec document, not a diagram.
- Use `stateDiagram-v2` (not `stateDiagram`) for better rendering compatibility.

---

### Architecture / block

Use for: system boundaries, component relationships, integration maps, high-level service decompositions. Mermaid does not have a dedicated architecture type; use `flowchart LR` or `graph LR` with styling to approximate a block diagram.

```mermaid
flowchart LR
    subgraph External
        UI[Browser]
        Partner[Partner API]
    end

    subgraph Core
        GW[API Gateway]
        SVC[Service Layer]
        DB[(Database)]
    end

    UI --> GW
    Partner --> GW
    GW --> SVC
    SVC --> DB
```

Clarity rules:
- Use `subgraph` to draw system boundaries or groupings. Label every subgraph.
- Use `[(name)]` for data stores, `[name]` for services and components.
- Keep the diagram to one level of abstraction. Do not mix service-level and function-level nodes in the same diagram.
- External systems sit outside any subgraph, or in an `External` subgraph.

---

## General clarity conventions

These apply to every diagram type.

**Labels must carry meaning.** A node labelled `Process` or `Step 2` tells the reader nothing. Use the actual name from the domain.

**One diagram, one question.** A diagram should answer one question clearly. If it is answering two, split it.

**Direction matches reading pattern.** Top-down for hierarchies and trees. Left-right for flows and sequences. Match the reader's natural scan.

**Consistent node shapes within a diagram.** Do not mix rectangle and rounded-rectangle for the same semantic role. Pick one shape per role and hold it.

**No orphan nodes.** Every node must connect to at least one other node. Orphans are always either mislabelled or belong in a different diagram.

**Cap complexity.** Roughly 15 nodes or fewer per diagram. When a diagram exceeds that, identify the sub-cluster with the most cohesion and extract it into a child diagram. Reference the child from the parent with a note.

**Avoid colour as the sole encoding.** If colour is used, pair it with a shape or label difference so the diagram is still readable without colour.

---

## How this skill composes

This skill is a utility. It does not call other skills. It is called by:

- **research** - when a finding is best communicated visually. The research skill passes the substance and diagram type; this skill returns the Mermaid block for embedding in the report.
- **tech-doc-writing** - when a document section would benefit from a visual. The writing skill passes the content; this skill returns the block.
- **work-plan** - when a plan chunk summary or tracker would benefit from a flow or state diagram.

The calling skill embeds the returned Mermaid block directly in the document using a fenced code block:

````
```mermaid
<diagram source here>
```
````

This skill does not manage file placement, document structure, or prose surrounding the diagram. Those are the caller's responsibility.

### What to pass when calling this skill

- **Diagram type**: one of flowchart, sequence, ER, class, state, architecture. If unsure, describe the relationship and let this skill choose.
- **Substance**: the specific entities, steps, states, or actors to show. The more concrete the better.
- **Audience**: who will read the diagram, so the level of detail can be calibrated.
- **Fit note** (optional): any constraint on node count, direction preference, or label length.

---

## Out of scope

The following are explicitly outside this skill:

- **Rendered images** (SVG, PNG, PDF). This skill produces source only. Rendering requires a Mermaid-aware environment; the skill has no dependency on one.
- **Graphviz / DOT language**. Graphviz requires a runtime binary. Not supported.
- **Animated or interactive diagrams**. Static source only.
- **Charting** (bar charts, line charts, pie charts). Mermaid supports `pie` and `xychart-beta`, but data visualisation belongs in a spreadsheet or a charting tool, not here.
- **Full schema documentation**. An ER or class diagram is an orientation aid. Exhaustive column listings or method signatures belong in a spec or data dictionary.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
