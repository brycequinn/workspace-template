---
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Citations, Sources, Confidence, and Conflicts

The integrity of a research output depends on how its sources are handled. This is the standard. It applies across all three modes.

## The hard rule on citations

Every claim traces to its original external source. Never cite a research note as the source of a claim.

A research note under `notes/research/` is an index of what has already been found. It preserves the citations from the original research. When later work reuses a finding from a note, it cites through to the original source, not to the note. The note's own "Sources" section holds external links to the original material; any internal cross-references it carries are navigation aids, not citations.

In practice: a statement like "Vendor X holds roughly 23% market share" must cite the report or primary source the figure came from, not the note that recorded it.

## Source quality

Tag every source when you capture it. Default credibility is a starting point, not a verdict.

| Type | Examples | Default credibility |
|---|---|---|
| Peer-reviewed academic | Journal articles, conference papers | High |
| Primary documents | Filings, government data, official standards | High |
| Industry analyst | Established research and advisory firms | Medium-High |
| Trade press | Reputable publications with editorial standards | Medium |
| Vendor primary | Whitepapers, datasheets, product docs | Medium for facts about their own product, Low for comparative or market claims |
| Vendor marketing | Marketing collateral, sponsored content | Low |
| Community | Forums, Q&A sites | Low, but useful for surfacing real experience and sentiment |
| Personal blog | Individual blog or newsletter | Variable, depends on the author |
| Encyclopaedia | General reference articles | Starting point only; cite the underlying sources it cites |
| News media | News reporting | Variable, weight by the outlet's reputation and the topic |

Adjust credibility up or down based on:

- Date. Newer is usually better for fast-moving topics; older may be better for foundational concepts.
- Author credentials and track record.
- Methodology disclosure. Good sources show their work.
- Conflict of interest. A vendor describing its own market sits lower.
- Corroboration. Does an independent source agree?

## Diversity rule

No non-trivial claim rests on a single source. A non-trivial claim is one where being wrong would change the conclusion. The minimum for such a claim is two independent sources. Contested data, interpretation, or future projection wants three or more.

An easily verified, uncontested fact can rest on one authoritative source.

## Citation format

Every claim in findings, reports, and notes carries a citation.

Inline in prose, with a numbered reference list at the end:

> Vendor X holds roughly 23% of the segment [1].

```
[1] Author or publisher, "Title", published YYYY-MM-DD, accessed YYYY-MM-DD. URL: https://...
```

In a findings file, more structured:

```
- Finding: Vendor X holds ~23% of the segment.
- Confidence: Medium
- Sources:
  - Publisher, "Title", 2024-03-15 (analyst report, High credibility): https://...
  - Vendor X annual report, 2024-02 (primary doc, High for self-reported, not for independent market share): https://...
- Date captured: YYYY-MM-DD
- Notes: Two sources agree within +/-2%.
```

Every citation includes title, type, publication date, access date, and URL or location.

## Counterargument discipline

For every finding above the trivial level, run an explicit counterargument pass:

1. What would change this finding? Name the evidence that, if it existed, would flip the conclusion.
2. Who disagrees, and why? Search specifically for sources that contradict it.
3. Is the counterargument credible? Apply the same source-quality standards to opposing views.
4. What is the strongest version of the opposite position? Steel-man it before dismissing it.

Record the pass in the findings file. If a credible counterargument weakens the finding, lower its confidence. If it flips the finding, change the finding and note the journey.

- Deep mode: mandatory at the validation phase for the overall conclusion, and at each investigation sub-phase for that sub-question's answer.
- Standard mode: mandatory once, on the synthesis.
- Quick mode: encouraged, not required; the question is usually too narrow to matter.

## Confidence levels

Every finding gets a level:

- High. Multiple high-credibility sources agree, no credible counterargument. Solid ground.
- Medium. Sources agree but the evidence is thinner, or one credible source disagrees, or the topic has known data gaps. Quote with appropriate hedging.
- Low. Limited sources, contested topic, or significant counterarguments. Useful as input, not as a conclusion on its own.

Confidence is about the strength of the evidence, not the importance of the finding. A High-confidence finding can be banal; a Low-confidence one can be critical. When findings combine into a conclusion, the conclusion's confidence is at most the lowest of any finding it depends on. Do not stack Low-confidence findings into a High-confidence conclusion.

## Conflict handling

When sources disagree on a material point:

1. Surface the conflict. Do not silently pick a side.
2. Examine the sources. Is one more credible, more recent, more independent?
3. Look for a third source that resolves it.
4. If reconcilable, record which source was right and why.
5. If not, record it as an open question:

```
- Open question: Sources disagree on X. Source A says Y; Source B says Z. No third source resolves it. Treating as open.
```

Open questions appear in both the durable note (so future work knows it is unresolved) and the report (so the audience knows the finding carries uncertainty).

## Date discipline

Every finding has a date. Two matter:

- Source date. When the source was published.
- Capture date. When you read it and recorded it.

For fast-moving topics, also set a review-by date so a future reader knows when to re-validate. Rough defaults: vendor capabilities, prices, and market sizes at three to six months; industry structure and organisational facts at twelve months; concepts and frameworks need no review-by.

## Reuse rule

Structure findings so future work can reuse them as a source:

- Cite original sources, not just your interpretation.
- Preserve enough context (date, method, scope) for a future reader to judge whether the finding still applies.
- Record the confidence level so later use can compound or discount it.
- Write in plain language, not project-specific jargon, so the finding makes sense out of context.

When future work reuses a finding from a note, it cites the original external source from the note, re-validates if the finding is past its review-by date, and notes the reasoning chain if the original confidence flows into a new finding.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
