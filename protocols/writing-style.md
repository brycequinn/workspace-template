---
status: template
configure: replace all placeholder sections marked with CONFIGURE comments before use
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Writing Style Protocol

Load this file before writing any content on the user's behalf: emails, documents,
plans, messages, or any other text that represents the user's voice.

---

## Purpose

This protocol enforces two things:

1. The agent loads explicit style guidance before writing, rather than guessing.
2. A short, maintained anti-pattern list ensures known style failures are caught
   before content leaves the workspace.

---

## Step 1 - Load before writing

Before writing any content on behalf of the workspace owner:

1. Read `memory/profile.md` for identity and context.
2. Read this file (already done if you are here).
3. Apply the register rules below.
4. Check the output against the anti-pattern list before finalising.

There is no exception for short pieces. A two-line reply written in the wrong
register or with a known anti-pattern still ships incorrectly.

---

## Step 2 - Register switching

Different contexts call for different registers. Use the correct one every time.

### Registers

<!-- CONFIGURE THIS: edit the register names and descriptions to match the actual
     voice registers used in this workspace. The three-register model below is a
     starting point; add, remove, or rename registers to fit. -->

| Register | When to use | Hallmarks |
|----------|-------------|-----------|
| Casual | Close colleagues, internal team, informal updates | Conversational tone, short sentences, first-name sign-off |
| Professional | External stakeholders, clients, formal correspondence | Precise language, structured paragraphs, full-name sign-off |
| Analytical | Technical documents, strategy documents, structured reports | Third-person where appropriate, numbered sections, evidence cited |

### Sign-off defaults

<!-- CONFIGURE THIS: replace the placeholder sign-offs with the workspace owner's
     preferred closings for each register. -->

| Register | Default sign-off |
|----------|-----------------|
| Casual | `<CASUAL_SIGNOFF>` (e.g. "Thanks," or "Cheers,") followed by first name |
| Professional | `<PROFESSIONAL_SIGNOFF>` (e.g. "Regards," or "Kind regards,") followed by full name |
| Analytical | No personal sign-off; end with a section summary or next-steps list |

---

## Step 3 - Anti-pattern list

The items below are writing patterns that are banned, discouraged, or require
special handling in this workspace. Check every piece of content against this list
before finalising.

<!-- CONFIGURE THIS: this list is a neutral template. Replace the placeholder items
     with the actual anti-patterns relevant to your voice and domain. The format for
     each entry is: pattern name, description of why it is banned, and a correction
     or avoidance rule. Add or remove items freely. -->

### Banned patterns (never use)

| Pattern | Why banned | Correction |
|---------|-----------|------------|
| `<BANNED_PATTERN_1>` | `<REASON>` | `<CORRECTION>` |
| `<BANNED_PATTERN_2>` | `<REASON>` | `<CORRECTION>` |

Example entries to replace:

- **Passive-voice openers** on action items: obscures ownership. Use active voice
  with a named subject.
- **Hedging stacks** ("it may perhaps be possible to potentially consider"):
  weakens the message. State the recommendation directly.
- **Filler transitions** ("In conclusion", "Moving forward", "It goes without saying"):
  remove and rewrite the sentence without them.

### Punctuation rules

<!-- CONFIGURE THIS: list any punctuation conventions specific to this workspace.
     The em-dash rule below is included as a required default for this template;
     it must remain in place. Add further rules beneath it. -->

| Rule | Description |
|------|-------------|
| No em dashes | Never use the em dash character (--) as punctuation. Use a comma, a semicolon, a colon, or restructure the sentence. This rule applies to all output from this workspace. |
| `<PUNCTUATION_RULE_2>` | `<DESCRIPTION>` |

### Structural patterns to avoid

<!-- CONFIGURE THIS: list structural habits that produce weak documents in this
     workspace. Replace the placeholder items with real ones. -->

- `<STRUCTURAL_ANTI_PATTERN_1>`: description and correction.
- `<STRUCTURAL_ANTI_PATTERN_2>`: description and correction.

Example entries to replace:

- **Bullet-list overuse**: every section becomes a list, losing narrative flow.
  Use prose for explanations; reserve lists for genuinely enumerable items.
- **Over-qualification**: adding caveats to every claim. State the position; add
  one caveat where genuinely needed.

---

## Step 4 - Verification before finalising

After drafting, run through this checklist:

- [ ] Correct register applied for the audience and context.
- [ ] Sign-off matches the register.
- [ ] All banned patterns checked and cleared.
- [ ] No em dashes anywhere in the output.
- [ ] Content is the correct length (no padding, no unexplained truncation).
- [ ] For formal documents: structure matches the document type (headers, numbered
      sections, or prose as appropriate).

If any item fails, revise before delivering the content.

---

## Maintenance

When a new style failure is identified (by the user correcting the agent, or by a
review), add it to the anti-pattern list immediately. Do not wait until the end of
the session.

<!-- CONFIGURE THIS: note any workspace-specific update process here, e.g. who
     reviews style changes, whether there is a review gate before adding to the list.
     If there is no special process, delete this comment block. -->

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
