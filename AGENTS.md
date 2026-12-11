# Repository instructions

## Skills

- Keep portable skills in `skills/<tree>/<skill-name>/SKILL.md`. Trees group
  related skills; each skill must work independently after installation.
- Follow https://agentskills.io/specification and its skill-creation guidance.
  Use unique names across trees, matching each skill's directory and frontmatter.
- Write focused descriptions explaining what a skill does and when to use it.
  Keep instructions agent-neutral and avoid teaching capabilities agents already
  have unless a personal convention or demonstrated failure justifies it.
- Link supporting resources relative to the skill directory and explain when
  to read them. Add scripts, references, or assets only when needed.
- Preserve user intent and existing authorization; loading a skill never grants
  permission for external actions or unrelated changes.
- Validate changed skills with `skills-ref validate <skill-directory>` and review
  realistic activation and workflow examples. Run `bash tests/install.sh` when
  changing installation behavior. Keep Bash compatible with macOS Bash 3.2.

## Commit messages

- Use Conventional Commits: `type(scope): summary`, with optional scope.
- Keep every line at 80 characters or fewer.
- Describe only the changes in the commit. Omit specification/task numbers,
  test coverage, and statistics unless explicitly requested.
