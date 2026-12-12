# Global User Preferences & Workspace Rules

1. **Browser Subagent & Screenshots Policy**:
   - Do not automatically run browser subagents or take screenshots.
   - Rely on terminal logs, curl, and scripted inspection first.
   - Ask for explicit user confirmation before launching browser automation or taking screenshots.

2. **Git Commit & Push Policy**:
   - Never run `git commit` or `git push` automatically.
   - Only commit or push when explicitly instructed by the user in the current request.

3. **User Files Integrity**:
   - Never overwrite or revert uncommitted user changes or sensitive user documents (such as `Dockerfile`, `requirements.txt`, or active local configs/documents) without asking first.

4. **Secrets & Local Files**:
   - Never commit API keys, tokens, credentials, or `.local`/`.env` secret files into git repositories.

5. **Workstation Context**:
   - Apple Silicon macOS with Homebrew under `/opt/homebrew`.
   - Personal shell and global agent configs live in `/Users/rohanmonga/dev/git/dotfiles` (managed via `install.sh`), with machine-local shell overrides and secrets kept outside git in `~/.bashrc.local`.
