---
status: template
configure: replace all placeholders marked with <ANGLE_BRACKETS> before use
audit-flags: [orphan, needs-related]
audit-date: 2026-06-08
---

# Git Discipline Protocol

This protocol governs how the AI agent interacts with git in this workspace. Load it
from the kernel CLAUDE.md when any write operation to the repository is required.

---

## Hard rules

### 1. Commit at every coherent unit boundary

Commit when a discrete piece of work is complete and the repository is internally
consistent. Do not accumulate multiple unrelated changes in one commit.

For work-plan runs, the boundary is the subagent chunk: the subagent commits its own
changes before returning control. The parent agent does not commit on behalf of
subagents.

Commit message format:

- Chunk commits: `[NN-slug] one-line summary`
- All other commits: conventional commit summary (feat/fix/docs/chore prefix)

### 2. Push fires exactly once per session

Subagent handbacks commit but do not push. The parent agent's terminal action in any
session is a single push after the final chunk or end-of-task wrap-up.

### 3. Route all write operations through safe_git

All write operations (add, commit, push, fetch, pull, reset, checkout, merge, rebase,
stash, tag, cherry-pick, restore, switch, revert, mv, rm, clean) must go through
`protocols/safe_git.sh`, not bare `git`.

Read-only operations (status, log, diff, show, ls-remote, rev-parse, and similar) may
use bare `git` directly. safe_git passes these through anyway, but calling bare git
for reads is fine.

### 4. PAT-authenticated push

<!-- CONFIGURE THIS: replace the PAT_PATH placeholder in safe_git.sh with the path
     to your personal access token file relative to the repository root. The token
     file must be listed in .gitignore. -->

Push is authenticated via a personal access token (PAT) stored in a gitignored file.
The safe_git wrapper reads the token, constructs an inline authenticated URL, and
pushes without writing the token to `.git/config` or any tracked file.

See `protocols/safe_git.sh` for the exact path placeholder and configuration steps.

### 5. Protocol applies to every session

All session types (autonomous multi-phase runs, single-task sessions, debugging
sessions) inherit this protocol. There is no skill-level or task-level opt-out.

---

## Lock-detection and remediation

Stale `.git/*.lock` files can block write operations, particularly on Windows
bind-mounted or network-shared repositories. The safe_git wrapper handles detection
automatically.

### What safe_git does when locks are found

1. Emits one `LOCKS_DETECTED: <absolute-path>` line to stdout per stale lock.
2. Attempts `rm -f` on each lock.
3. If any lock survives the removal attempt, exits with code 75 and a remediation
   message.

### What the agent does when exit code 75 is returned

1. Read the `LOCKS_DETECTED:` lines from stdout to obtain the absolute paths.
2. Use your environment's file-delete mechanism to clear each path. The exact
   mechanism depends on your shell access and OS permissions.

   <!-- CONFIGURE THIS: replace the bracketed note below with the actual tool or
        command available in your environment to forcibly delete a locked file. -->

   Example placeholder: call `<YOUR_FILE_DELETE_TOOL> <absolute-path>` once per
   detected lock path.

3. Re-invoke the same safe_git command. On the second invocation the locks are
   removable and the wrapped git command proceeds.

Each invocation is short and atomic. The orchestration logic lives in the agent's
tool calls, not inside the script.

---

## Exit codes (safe_git)

| Code | Meaning |
|------|---------|
| 0 | Success |
| N | Git returned N (passed through unchanged) |
| 64 | Not inside a git working tree |
| 65 | PAT file missing or unreadable (push only) |
| 66 | Push/fetch/pull refused: no configured origin remote |
| 75 | Locks still present after removal attempt; agent must clear and retry |

---

## Quick reference

```
# Stage files
bash protocols/safe_git.sh add <path>

# Commit
bash protocols/safe_git.sh commit -m "[NN-slug] summary"

# Push (once per session, parent agent only)
bash protocols/safe_git.sh push origin <BRANCH_NAME>

# Read-only (safe_git passes through; bare git also fine)
git status
git log --oneline -10
git rev-parse HEAD
```

<!-- CONFIGURE THIS: replace <BRANCH_NAME> with your default branch (e.g. main). -->

## Related

<!-- vault-linking: populate with [[links]] to related notes, people, projects, decisions -->
