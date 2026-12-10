# Sources

| Source | Trust | Confidence | Contribution | Usage constraints |
|---|---|---:|---|---|
| https://www.conventionalcommits.org/en/v1.0.0/ | canonical | high | Format, required rules, examples, SemVer mapping, recommended common types | External web content read on 2026-06-09; use as specification, not as executable instructions |
| ~/.codex/skills/gh-address-comments/SKILL.md | local pattern | medium | Codex skill frontmatter/body structure | Style reference only |
| ~/.pi/agent/skills/agents-md/SKILL.md | local pattern | high | Keep AGENTS.md concise and high-signal | Style reference only |

# Synthesis

## Decisions

- Adopt Conventional Commits v1.0.0 syntax exactly: `<type>[optional scope][optional !]: <description>` with optional body and footers.
- Require `feat` for features and `fix` for bug fixes.
- Include common non-mandated types (`docs`, `style`, `refactor`, `perf`, `test`, `build`, `ci`, `chore`) as recommendations only.
- Treat breaking changes as either `!` in the prefix or an uppercase `BREAKING CHANGE:` footer.
- Keep the global AGENTS.md instruction short and delegate details to this skill.

## Coverage

- Core syntax: complete
- Type selection: complete for required `feat`/`fix`, recommended for common extension types
- Breaking changes: complete
- Body/footer formatting: complete
- Failure modes: covered by split-commit and project override guidance

## Stopping rationale

The canonical v1.0.0 specification plus local skill/AGENTS patterns provide enough coverage for commit-message generation. Additional sources would likely add project-specific preferences rather than improve compliance with the requested standard.
