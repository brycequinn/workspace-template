---
created: 2026-06-01
audit-flags: [needs-related]
audit-date: 2026-06-08
---

# Example Domain

This folder is a domain: a grouping of related projects under a shared area of work.
A domain might represent a product area, a life area, a team, or any other neutral
grouping that makes sense for your workspace.

## What lives here

Each sub-folder directly under a domain folder is a project. Every project is scaffolded
with four files (README.md, CLAUDE.md, decisions.md, glossary.md) by the `new-project`
skill.

```
domains/
  example-domain/
    glossary.md          <- domain-tier vocabulary (this domain)
    README.md            <- this file
    sample-project/      <- a project inside this domain
      README.md
      CLAUDE.md
      decisions.md
      glossary.md
```

## The tier model

Terms defined in `glossary.md` at this level apply to every project nested under this
domain. Project glossaries can add or refine terms; the walk-up resolution order is:

1. Project glossary (`domains/example-domain/<project>/glossary.md`)
2. Domain glossary (`domains/example-domain/glossary.md`) -- this file's peer
3. Workspace glossary (`glossary.md` at the workspace root)

Lower tiers shadow higher tiers when terms share a canonical name.

## Creating a new project here

Run the `new-project` skill and specify `example-domain` as the domain when prompted.
The skill will scaffold the four project files and update the workspace memory index.

Replace this domain with your own domain name (rename the folder and update the glossary
frontmatter) when you deploy the template.

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
