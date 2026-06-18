#!/usr/bin/env sh
# =============================================================================
# safe_git.sh - lock-aware, PAT-authenticated git wrapper template
#
# CONFIGURE BEFORE USE - fill in every placeholder marked <LIKE_THIS>:
#
#   PAT_PATH   Path (relative to repo root) to a gitignored file containing
#              your personal access token. One line, no trailing newline.
#              Example: shared/config/pat
#              Add the path to .gitignore if not already excluded.
#
#   PUSH_HOST  Hostname for the authenticated push URL.
#              Example: github.com
#
#   PUSH_ORG   The GitHub/GitLab org or username that owns the repo.
#              Example: my-org
#
#   PUSH_REPO  The repository name only, without a .git suffix. The script
#              appends .git for you, so do not include it here.
#              Example: my-workspace
#
#   DEFAULT_BRANCH  The default branch name for push operations.
#                   Example: main
#
# HOW IT WORKS
#   - Write operations (add, commit, push, fetch, pull, reset, checkout,
#     merge, rebase, stash, tag, am, cherry-pick, restore, switch, revert,
#     mv, rm, clean) run through lock detection before git is invoked.
#   - Read-only operations (status, log, diff, show, ls-remote, ls-files,
#     rev-parse, etc.) pass straight through with a diagnostic notice.
#   - Push reads the PAT from <PAT_PATH>, builds an inline authenticated URL,
#     and pushes without writing the token to .git/config.
#
# LOCK-DETECTION PATTERN
#   If stale .git/*.lock files are found:
#     1. One "LOCKS_DETECTED: <path>" line is printed to stdout per lock.
#     2. rm -f is attempted on each lock.
#     3. If any lock survives, the script exits 75 with a remediation hint.
#   The calling agent reads the LOCKS_DETECTED lines, clears each path using
#   whatever mechanism your environment provides, then re-invokes safe_git.
#
# EXIT CODES
#   0   success
#   N   git exit code (passed through)
#   64  not inside a git working tree
#   65  PAT file missing or unreadable (push only)
#   66  push/fetch/pull refused: no configured origin remote
#   75  locks still present after rm attempt; caller must clear and retry
#
# USAGE
#   bash protocols/safe_git.sh add <path>
#   bash protocols/safe_git.sh commit -m "[NN-slug] message"
#   bash protocols/safe_git.sh push origin <DEFAULT_BRANCH>
#   bash protocols/safe_git.sh status   # passes through with a notice
# =============================================================================

set -eu

# ---- CONFIGURE: fill these four values before use --------------------------
PAT_RELATIVE_PATH="<PAT_PATH>"          # e.g. shared/config/pat
PUSH_HOST="<PUSH_HOST>"                 # e.g. github.com
PUSH_ORG="<PUSH_ORG>"                   # e.g. my-org
PUSH_REPO="<PUSH_REPO>.git"             # e.g. my-workspace (script adds .git)
# ---------------------------------------------------------------------------

# ---- locate repo root ------------------------------------------------------
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    printf 'safe_git: not inside a git working tree\n' >&2
    exit 64
fi

REPO_ROOT="$(git rev-parse --show-toplevel)"
GIT_DIR="$(git rev-parse --git-dir)"
case "$GIT_DIR" in
    /*) ABS_GIT_DIR="$GIT_DIR" ;;
    *)  ABS_GIT_DIR="$REPO_ROOT/$GIT_DIR" ;;
esac
PAT_PATH="$REPO_ROOT/$PAT_RELATIVE_PATH"

# ---- subcommand detection --------------------------------------------------
SUBCMD="${1:-}"
if [ -z "$SUBCMD" ]; then
    printf 'safe_git: usage: safe_git <subcommand> [args...]\n' >&2
    exit 64
fi

is_readonly_subcmd() {
    case "$1" in
        status|log|diff|show|ls-remote|ls-files|ls-tree|rev-parse|rev-list| \
        shortlog|describe|blame|grep|reflog|whatchanged|cat-file| \
        count-objects|fsck|name-rev|verify-commit|verify-tag| \
        help|version|--version|--help)
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# ---- read-only short-circuit -----------------------------------------------
if is_readonly_subcmd "$SUBCMD"; then
    printf "safe_git: read-only op '%s', passing through; bare git would be fine\n" \
        "$SUBCMD" >&2
    exec git "$@"
fi

# ---- remote-required guard -------------------------------------------------
is_remote_required_subcmd() {
    case "$1" in
        push|fetch|pull) return 0 ;;
        *)               return 1 ;;
    esac
}

if is_remote_required_subcmd "$SUBCMD"; then
    if ! git remote get-url origin >/dev/null 2>&1; then
        printf 'safe_git: %s refused. No configured origin remote.\n' "$SUBCMD" >&2
        printf 'safe_git: This clone has no origin. Push/fetch/pull from the authoritative clone.\n' >&2
        exit 66
    fi
fi

# ---- lock detection and clearance ------------------------------------------
collect_locks() {
    find "$ABS_GIT_DIR" -maxdepth 4 -type f -name '*.lock' 2>/dev/null || true
}

LOCKS="$(collect_locks)"

if [ -n "$LOCKS" ]; then
    # Surface every lock to stdout for the calling agent.
    echo "$LOCKS" | while IFS= read -r lock; do
        [ -n "$lock" ] && printf 'LOCKS_DETECTED: %s\n' "$lock"
    done

    # Attempt removal.
    echo "$LOCKS" | while IFS= read -r lock; do
        [ -n "$lock" ] && rm -f "$lock" 2>/dev/null || true
    done

    # Recheck: if any locks remain, the agent must intervene.
    REMAINING="$(collect_locks)"
    if [ -n "$REMAINING" ]; then
        REMAINING_COUNT="$(printf '%s\n' "$REMAINING" | grep -c .)"
        printf 'safe_git: %d lock(s) still present after rm attempt.\n' \
            "$REMAINING_COUNT" >&2
        printf 'safe_git: use your environment file-delete tool for each LOCKS_DETECTED path, then re-invoke safe_git.\n' >&2
        exit 75
    fi
fi

# ---- push: inline PAT URL --------------------------------------------------
if [ "$SUBCMD" = "push" ]; then
    if [ ! -r "$PAT_PATH" ]; then
        printf 'safe_git: PAT file unreadable at %s\n' "$PAT_PATH" >&2
        exit 65
    fi
    TOKEN="$(tr -d '\r\n' < "$PAT_PATH")"
    if [ -z "$TOKEN" ]; then
        printf 'safe_git: PAT file is empty\n' >&2
        exit 65
    fi
    shift  # drop the literal "push"
    PUSH_URL="https://x-access-token:${TOKEN}@${PUSH_HOST}/${PUSH_ORG}/${PUSH_REPO}"
    unset TOKEN
    # Replace the first literal "origin" argument with the inline URL.
    # If no "origin" appears, append the URL at the end.
    NEW_ARGS=""
    URL_INSERTED=0
    for arg in "$@"; do
        if [ "$URL_INSERTED" -eq 0 ] && [ "$arg" = "origin" ]; then
            NEW_ARGS="$NEW_ARGS $PUSH_URL"
            URL_INSERTED=1
        else
            NEW_ARGS="$NEW_ARGS $arg"
        fi
    done
    if [ "$URL_INSERTED" -eq 0 ]; then
        NEW_ARGS="$NEW_ARGS $PUSH_URL"
    fi
    # shellcheck disable=SC2086
    exec git push $NEW_ARGS
fi

# ---- all other write subcommands -------------------------------------------
exec git "$@"
