---
name: git-commit
description: Prepare and create focused Git commits from local changes using repository conventions or Conventional Commits. Use when asked to commit changes, split changes into commits, or draft a commit message.
compatibility: Requires Git and shell access to the target repository.
---

# Git commit

1. Read the target repository's applicable instructions and commit conventions.
   Inspect `git status --short`, `git diff`, and `git diff --cached` before
   selecting changes. Check recent commit subjects when conventions are unclear.
2. Identify the changes the user intends to commit. Preserve unrelated staged,
   unstaged, and untracked work. If existing staged changes mix intended and
   unrelated work, resolve the intended scope with the user before changing the
   index or committing. Do not discard changes, reset the index, or stash work
   just to simplify the commit.
3. Review the intended diff for accidental secrets, generated output, and unrelated
   edits. Stage only the intended paths or hunks; avoid blanket staging. Review
   `git diff --cached` again and run the repository's relevant required checks.
   If a required check fails, address failures in scope or report the blocker
   before committing; do not bypass hooks or required checks.
4. Follow the target repository's message rules. Otherwise use
   `type(scope): summary`, with optional scope and every line at most 80 characters.
   Describe only the changes in the commit. Omit specification/task numbers,
   test coverage, and statistics unless requested. Add a body only when it helps
   explain the change or rationale.
5. Create a commit only when the user requested it; a request for a message or
   review alone does not authorize committing. If there are no intended changes,
   report that instead of creating an empty commit. Use the repository's existing
   identity and signing settings.
6. After committing, inspect `git show --stat --oneline HEAD` and
   `git status --short`. Report the commit ID, concise summary, checks performed, and any
   remaining work. Leave unrelated changes intact.

Do not infer permission to push, amend, rebase, or otherwise rewrite history from
a request to create a commit.
