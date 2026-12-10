---
name: conventional-commits
description: Use whenever creating, editing, squashing, merging, or recommending git/GitHub commit messages. Enforces Conventional Commits v1.0.0 syntax such as "feat:", "fix:", optional scopes, and breaking-change markers.
metadata:
  short-description: Write git commit messages using Conventional Commits
---

# Conventional Commits

Follow Conventional Commits v1.0.0 for every git/GitHub commit message.

## Format

```text
<type>[optional scope][optional !]: <description>

[optional body]

[optional footer(s)]
```

## Required rules

- Prefix every commit with a noun type and `: `.
- Use `feat` for new user-visible features.
- Use `fix` for bug fixes.
- Use `!` before `:` or a `BREAKING CHANGE:` footer for breaking API/behavior changes.
- Put the short description immediately after `: `.
- Separate body and footer sections with a blank line.
- Use git-trailer-style footers; keep `BREAKING CHANGE` uppercase.

## Recommended types

- `feat`: new feature
- `fix`: bug fix
- `docs`: documentation only
- `style`: formatting only, no behavior change
- `refactor`: code change that is neither a feature nor a fix
- `perf`: performance improvement
- `test`: tests only
- `build`: build system or dependency changes
- `ci`: CI configuration changes
- `chore`: maintenance that does not fit another type

## Examples

```text
feat(auth): add passkey login
fix: prevent duplicate webhook delivery
docs: update API setup guide
refactor(api)!: remove legacy pagination fields
```

```text
feat: allow config inheritance

BREAKING CHANGE: config files now resolve `extends` before local overrides
```

## Commit workflow

- Inspect the staged diff before choosing the type.
- Prefer one logical change per commit; split mixed feature/fix/docs changes when practical.
- If multiple types apply and changes are separable, make multiple commits.
- If project instructions specify narrower types/scopes, follow them while preserving Conventional Commits syntax.
