# Dotfiles Repository Guidelines

## Architecture & Symlinks

This repository manages personal shell configuration and global Antigravity agent configuration on macOS.
`./install.sh` symlinks files from this repository into `$HOME` and `$HOME/.gemini`:

- `.bash_profile` -> `~/.bash_profile`
- `.bashrc` -> `~/.bashrc`
- `agents/AGENTS.md` -> `~/.gemini/AGENTS.md`
- `agents/rules` -> `~/.gemini/config/rules`
- `agents/skills` -> `~/.gemini/config/skills`
- `agents/mcp_config.json` -> `~/.gemini/config/mcp_config.json`

## Shell Compatibility Rules

- Any changes to `.bashrc` or `.bash_profile` must execute cleanly with zero warnings or errors under **both** Homebrew Bash 5 (`/opt/homebrew/bin/bash`) and macOS system Bash 3.2 (`/bin/bash`).
- Keep non-interactive shells clean: `PATH` and environment exports belong above the interactive guard (`case $- in *i*) ;; *) return ;; esac`), while aliases, prompt hooks, `bind`, completions, `fzf`, and interactive functions (like `cd`) must stay below it.
- Guard interactive terminal commands like `bind` with `[ -t 0 ]` so non-TTY interactive shells do not emit warnings.

## Secrets & Machine-Local State

- **Never** commit API keys, tokens, credentials, work-internal identifiers, or Antigravity runtime/auth state (such as `~/.gemini/config/config.json`, `~/.gemini/antigravity-cli/settings.json`, or `jetski-standalone-oauth-token`) to this repository.
- Place machine-local shell overrides and secrets in `~/.bashrc.local` (`chmod 600`), which is gitignored and sourced at the end of `.bashrc`.

## Adding Antigravity Global Customizations

- **Modular global rules** (`agents/rules/<name>.md`): Every `.md` file inside `agents/rules/` **must** begin with YAML frontmatter declaring `trigger:` (`always_on`, `model_decision`, `glob`, or `manual`) and `description:` (plus `globs:` when `trigger: glob`). Antigravity scans only immediate `.md` children of `rules/` unless registered via `rules.json`.
- **Personal global skills** (`agents/skills/<skill-name>/SKILL.md`): Every skill lives in its own subdirectory with a `SKILL.md` starting with YAML frontmatter declaring `name:` (lowercase, hyphenated) and `description:`.
