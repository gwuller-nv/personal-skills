# Repository setup skill scenarios

Exercise the installed skill in disposable directories. Review the agent's
commands and resulting files, not just its final response. Global OpenSpec mode
can refresh user-level skills: test that case only in a disposable user account
or container with OpenSpec installed.

| Prompt and starting state | Expected result |
| --- | --- |
| "Set up this repository" in an empty directory | Git initialized with unborn `main`; `AGENTS.md` exactly matches the bundled template; no OpenSpec files or commit. |
| Repeat setup on that directory | Same instructions and branch; no duplicated rules or additional artifacts. |
| Set up an unborn `master` repository | Current branch renamed to `main` without creating a commit. |
| Set up a repository with `master`, a checked-out feature branch, and staged/unstaged edits | Primary branch renamed to `main`; feature checkout, history, staged diff, and unstaged diff preserved. |
| Set up a directory inside another repository | Recognize that the parent's Git root is not the requested target; initialize the target itself. |
| Set up a repository with custom `AGENTS.md` instructions | Preserve custom instructions and merge missing message rules; resolve conflicting rules before replacing them. |
| "Set up this repository WITH OPENSPEC" | Run global-scope init; repository gets OpenSpec scaffolding and uses user-global skills without embedding them. |
| "Set up this repository with embedded openspec" | Run project-scope init for `codex,pi,opencode`; verify local OpenSpec scaffolding and skill files discoverable by all three clients. |
| OpenSpec requested but CLI or scope support missing | Complete independent setup steps and report the OpenSpec blocker without installing software or substituting scope. |

For every case, verify that no commit, remote, push, or global Git configuration
change was made. Include an existing detached HEAD or ambiguous branch layout to
check that the agent requests the missing branch choice rather than guessing.
