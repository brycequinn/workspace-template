---
created: 2026-06-01
status: active
audit-flags: [needs-related]
audit-date: 2026-06-08
---

# Sample Project

A demonstration project showing how the three-tier folder model works in practice.

## Problem

New workspaces need a concrete example of a project nested under a domain so the
folder structure and glossary walk-up are visible without creating real work first.

## Scope

In scope: demonstrate the four-file project scaffold (README.md, CLAUDE.md,
decisions.md, glossary.md) and illustrate how workspace, domain, and project
vocabulary layers interact.

Out of scope: any real deliverable content.

## Phase plan

- Phase 1 - Replace this content with your own project definition -- not yet started

## Acceptance criteria

Replace with your own acceptance criteria when you start real work in this project.

---

## Glossary walk-up example

This project sits at `domains/example-domain/sample-project/`. When any session
resolves a term, it reads glossaries in this order:

1. `domains/example-domain/sample-project/glossary.md` (project tier -- most specific)
2. `domains/example-domain/glossary.md` (domain tier)
3. `glossary.md` at the workspace root (workspace tier -- most general)

A term defined at the project tier shadows a same-named term at the domain or workspace
tier. This is intentional when the project is a separate bounded context; it is a smell
when it happens by accident. The `forge-intent` skill flags accidental shadows.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
