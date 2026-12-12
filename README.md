# dotfiles

Personal macOS shell configuration and global Antigravity agent customizations.

## Managed Symlinks

| Repo Path | Target Path | Purpose |
| --- | --- | --- |
| `.bash_profile` | `~/.bash_profile` | Login shell entrypoint (sources `~/.bashrc`) |
| `.bashrc` | `~/.bashrc` | PATH, environment, prompt, completions, fzf, lazy conda, aliases |
| `agents/AGENTS.md` | `~/.gemini/AGENTS.md` | Global `always_on` agent rules |
| `agents/rules/` | `~/.gemini/config/rules` | Modular global rules (with YAML frontmatter) |
| `agents/skills/` | `~/.gemini/config/skills` | Personal reusable agent skills |
| `agents/mcp_config.json` | `~/.gemini/config/mcp_config.json` | Global MCP server configuration |

## Setup

1. Install recommended Homebrew packages:
   ```bash
   brew install bash bash-completion@2 fzf
   ```
2. Run the idempotent installer (backs up existing files to `~/.dotfiles_backup/`):
   ```bash
   ./install.sh
   ```
3. Switch your macOS default login shell to Homebrew Bash 5:
   ```bash
   echo /opt/homebrew/bin/bash | sudo tee -a /etc/shells
   chsh -s /opt/homebrew/bin/bash
   ```

## Machine-Local Overrides & Secrets

Place API keys, tokens, and host-specific configuration in `~/.bashrc.local` (`chmod 600`). It is gitignored and sourced automatically at the end of `~/.bashrc`.

## Antigravity Agent Customizations

- **Modular Rules (`agents/rules/*.md`)**: Each `.md` file must include YAML frontmatter with `trigger` (`always_on`, `model_decision`, `glob`, or `manual`) and `description`.
- **Personal Skills (`agents/skills/<name>/SKILL.md`)**: Each skill directory must contain a `SKILL.md` with YAML frontmatter (`name` and `description`).
