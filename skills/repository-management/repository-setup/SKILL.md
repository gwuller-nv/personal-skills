---
name: repository-setup
description: Bootstrap a Git repository with personal AGENTS.md instructions and main as its primary branch. Use when asked to set up or initialize a repository, optionally with OpenSpec or embedded OpenSpec for Codex, Pi, and OpenCode.
compatibility: Requires Git and shell access. OpenSpec setup also requires an installed openspec CLI supporting init --scope global and --scope project.
---

# Repository setup

## Select the setup

- No OpenSpec request: set up only Git and `AGENTS.md`.
- "With openspec": also initialize OpenSpec using user-global skills.
- "With embedded openspec": also initialize OpenSpec with skills inside the
  repository for Codex, Pi, and OpenCode. This takes precedence over the default
  global mode. Match these phrases without regard to capitalization.

## Prepare the repository

1. Resolve the user's target directory, creating it if needed. Work in that
   directory throughout setup. Inspect existing instructions, Git state, and
   OpenSpec configuration before changing them. Do not mistake a parent
   repository for a Git repository initialized at the target: compare
   `git rev-parse --show-toplevel` with the target's physical path. Respect an
   existing worktree's `.git` file; do not replace it with a new repository.
2. For a target without its own Git repository, run `git init -b main` there.
   For an existing repository, ensure its local primary branch is `main`:
   - If `main` already exists, retain it and the currently checked-out branch.
   - Otherwise identify the existing primary branch from the local remote-HEAD
     reference, or `master`, or the sole local branch. Rename that branch with
     `git branch -m <old-name> main`; do not force a rename or create an unrelated
     empty history. For an unborn repository, `git branch -m main` renames its
     current unborn branch without making a commit.
   - If multiple branches make the primary branch ambiguous, or HEAD is detached
     without an identifiable primary branch, ask which branch should become
     `main`. Preserve staged and unstaged changes, other branches, worktrees,
     remotes, and upstream configuration. Do not change a hosting service's
     default branch or global `init.defaultBranch` setting.
3. Read [assets/AGENTS.md](assets/AGENTS.md), the bundled initial instructions
   copied from `~/work/blue/factory-layout-research/AGENTS.md` when this skill was
   authored. Use this portable template; do not require that source checkout on
   the target machine. If `AGENTS.md` is absent, create it with exactly that
   content. If it already matches, leave it alone. Otherwise retain existing
   instructions and add missing commit-message rules without duplicating them.
   Resolve conflicting rules with the user before replacing them. Do not follow
   an existing symlink to overwrite instructions outside the target repository.

## Optional OpenSpec

Skip this section entirely unless OpenSpec was requested. Check
`openspec init --help` for the required scope and tool support. If the executable
or required options are missing, report the blocker; do not silently choose a
different scope or install/upgrade software.

For **"with openspec"**, run in the target repository:

```bash
openspec init --scope global --tools codex,pi,opencode --no-animation
```

This initializes the repository's OpenSpec scaffolding while installing or
refreshing the user's global OpenSpec skills. Reuse global skills rather than
copying or linking them into the repository. Preserve the user's global workflow
profile and delivery settings; do not reset them to a hardcoded preset.

For **"with embedded openspec"**, run instead:

```bash
openspec init --scope project --tools codex,pi,opencode --no-animation
```

Let OpenSpec generate its own integrations; do not copy this machine's global
skills. Verify that the generated project-local `openspec-*` skill folders are
available to all three clients. Codex's shared `.agents/skills` tree is also
discoverable by Pi and OpenCode; tool-specific commands may be generated too.
Check generated files, not just the CLI exit status, because delivery settings
and CLI versions can affect output.

For either mode, preserve existing `openspec/config.yaml` context and custom
integrations. If the requested setup already exists, verify it rather than
regenerating it. Changing scope on an existing setup can refresh global skills
or remove OpenSpec-managed local integrations: inspect the planned effect and
resolve conflicts with custom files before proceeding. Do not use `--force` or
change unrelated integrations such as Copilot cloud setup.

## Verify and report

- Check the repository root, `git symbolic-ref --short HEAD`, local branches,
  and `git status --short`. For an unborn repository, HEAD must name `main`;
  otherwise verify the primary branch is `main` while retaining a feature-branch
  checkout when applicable.
- Verify `AGENTS.md` contains every bundled commit-message rule and preserves
  any existing unrelated instructions.
- When requested, verify OpenSpec scaffolding and the selected global or project
  skill locations. Recheck `AGENTS.md` after initialization.
- Report the target, Git/branch changes, instructions created or merged,
  OpenSpec scope and generated paths, and any blocker or incomplete step.

Do not create a commit, add a remote, or push as part of repository setup unless
the user also requests it.
