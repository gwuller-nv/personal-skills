# Personal skills

Portable personal skills for Codex, Pi, and OpenCode, organized into independent
trees using the [Agent Skills format](https://agentskills.io/specification).

## Fetch and install

Requires Git, Bash 3.2 or later, and standard filesystem tools on Linux, macOS,
or WSL. No package manager or network connection is needed after cloning.

Once this repository has a remote, substitute its URL below:

```bash
git clone <repository-url> ~/work/personal-skills
cd ~/work/personal-skills
./scripts/install.sh repository-management
```

The installer links individual skills into `~/.agents/skills`, a shared discovery
location supported by [Codex](https://learn.chatgpt.com/docs/build-skills),
[Pi](https://github.com/badlogic/pi-mono/blob/main/packages/coding-agent/docs/skills.md),
and [OpenCode](https://opencode.ai/docs/skills/). Use current versions of these
clients. Restart the client if new skills do not appear; Pi also supports `/reload`.
Do not install a second copy of the same skill through an agent-specific path.

Pass multiple tree names to install multiple trees. To choose another destination,
including a project's `.agents/skills` directory:

```bash
./scripts/install.sh --target /path/to/project/.agents/skills repository-management
```

All tree selections and destination collisions are checked before links are
created. Reinstalling the same links is safe. Existing files, directories, and
unrelated or broken symlinks are never replaced. A filesystem error during link
creation can leave some skills installed; fix the error and rerun the command.

Review unfamiliar skills before installing them: their instructions can ask an
agent to run commands or modify files.

## Available trees

| Tree | Skill | Purpose |
| --- | --- | --- |
| `repository-management` | `git-commit` | Focused Git commits with personal message conventions |
| `repository-management` | `repository-setup` | Initialize Git on `main`, add personal `AGENTS.md` rules, and optionally set up OpenSpec |

The commit skill defaults to Conventional Commits and an 80-character line limit;
the target repository's instructions take precedence. It supports drafting
messages without committing and does not authorize pushing or rewriting history.

Ask `repository-setup` to set up a repository, optionally **with openspec** for
user-global OpenSpec skills, or **with embedded openspec** for project-local
Codex, Pi, and OpenCode skills. It bundles the initial `AGENTS.md` template, so
the source repository is not needed on another machine. OpenSpec is optional;
when requested, its installed CLI must support `init --scope global|project`.
Global setup can install or refresh user-level skills. Existing instructions
and unrelated repository work are preserved; setup does not make a commit.

## Update and remove

```bash
cd ~/work/personal-skills
git pull --ff-only
./scripts/install.sh repository-management
```

Existing symlinks see edits immediately; rerunning installs newly added skills.
Inspect updates before using them. Removed or renamed skills leave old symlinks;
remove those explicitly. Keep the checkout at its installed path: moving or
deleting it breaks the links. To remove the initial skill, inspect its target
first, then remove just the symlink (no trailing slash):

```bash
ls -l ~/.agents/skills/git-commit
test -L ~/.agents/skills/git-commit && rm ~/.agents/skills/git-commit
```

Use your custom target instead if one was supplied during installation.

## Develop a tree

```text
skills/
└── repository-management/
    ├── git-commit/
    │   └── SKILL.md
    └── repository-setup/
        ├── SKILL.md
        └── assets/
            └── AGENTS.md
```

Add another tree directory for a new domain, or another skill directory for a
coherent workflow within a tree. The installer discovers immediate skill
directories; no registry or generated manifest needs updating. Skill names must
be unique across selected trees and match their directory names. Each `SKILL.md`
needs YAML frontmatter with `name` and a clear `description`, followed by focused
instructions. Resources must live inside the skill directory and use relative
links so each skill remains independently portable.

Follow the [authoring best practices](https://agentskills.io/skill-creation/best-practices):
ground instructions in actual workflows and preferences, keep entrypoints short,
and load supporting references only when needed. See [AGENTS.md](AGENTS.md) for
contributor conventions.

Run the isolated installer tests:

```bash
bash tests/install.sh
```

For format validation, install the upstream reference validator in a disposable
environment with [uv](https://docs.astral.sh/uv/):

```bash
uvx --from 'git+https://github.com/agentskills/agentskills.git#subdirectory=skills-ref' \
  skills-ref validate skills/repository-management/git-commit
```

Repeat validation for each added or changed skill. The validator is development
tooling, not an installation dependency. Format validation does not verify agent
behavior: review realistic prompts covering staged and unstaged changes, unrelated
work, and conflicting repository message conventions before changing the commit
workflow. Review the [repository setup scenarios](tests/repository-setup.md) when
changing that skill. Native Windows and live cross-client discovery have not
been tested.
