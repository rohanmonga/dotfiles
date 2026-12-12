# ~/.bashrc: executed by bash for interactive and sourced login shells.
# Managed via /Users/rohanmonga/dev/git/dotfiles

# ==============================================================================
# 1. Environment & PATH (runs for both login and non-login shells; idempotent)
# ==============================================================================

export BASH_SILENCE_DEPRECATION_WARNING=1
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export EDITOR="emacs -nw"
export VISUAL="$EDITOR"
export LESS="-FRX"

path_prepend() {
    local dir="$1"
    [ -d "$dir" ] || return 0
    case ":$PATH:" in
        *":$dir:"*) ;;
        *) PATH="$dir${PATH:+:$PATH}" ;;
    esac
}

# Homebrew environment (guarded to avoid duplicate PATH/INFOPATH on re-source)
if [ -z "${HOMEBREW_PREFIX:-}" ] && [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Prepend in reverse priority order:
# ~/.local/bin > ~/.antigravity-ide > ~/.antigravity > /opt/homebrew/bin > /opt/homebrew/sbin > system
path_prepend "/opt/homebrew/sbin"
path_prepend "/opt/homebrew/bin"
path_prepend "$HOME/.antigravity/antigravity/bin"
path_prepend "$HOME/.antigravity-ide/antigravity-ide/bin"
path_prepend "$HOME/.local/bin"
export PATH

# If not running interactively, stop here so scripts/tools stay clean
case $- in
    *i*) ;;
    *) return ;;
esac

# ==============================================================================
# 2. Interactive Shell Configuration
# ==============================================================================

# Colors
export CLICOLOR=1
export LSCOLORS=GxFxCxDxBxegedabagaced

# Shell options
shopt -s histappend checkwinsize cdspell cmdhist
if [ "${BASH_VERSINFO[0]}" -ge 4 ]; then
    shopt -s globstar dirspell 2>/dev/null || true
fi

# History
export HISTSIZE=50000
export HISTFILESIZE=100000
export HISTCONTROL=ignoreboth:erasedups
export HISTTIMEFORMAT="%F %T "
export HISTIGNORE="ls:ll:la:cd:pwd:exit:clear:history"

# Capture exit status before history sync and avoid duplicating PROMPT_COMMAND
_LAST_EXIT=0
_prompt_hook() {
    _LAST_EXIT=$?
    history -a
}
case ";${PROMPT_COMMAND:-};" in
    *";_prompt_hook;"*) ;;
    *) PROMPT_COMMAND="_prompt_hook${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
esac

# Git prompt
for _git_prompt_candidate in \
    "${HOMEBREW_PREFIX:-/opt/homebrew}/etc/bash_completion.d/git-prompt.sh" \
    "${HOMEBREW_PREFIX:-/opt/homebrew}/opt/git/etc/bash_completion.d/git-prompt.sh" \
    "/Library/Developer/CommandLineTools/usr/share/git-core/git-prompt.sh" \
    "$HOME/dev/git/dotfiles/git-prompt.sh"
do
    if [ -r "$_git_prompt_candidate" ]; then
        . "$_git_prompt_candidate"
        break
    fi
done
unset _git_prompt_candidate

export GIT_PS1_SHOWDIRTYSTATE=1
export GIT_PS1_SHOWSTASHSTATE=1
export GIT_PS1_SHOWUNTRACKEDFILES=1
export GIT_PS1_SHOWUPSTREAM="auto"

PS1='[\[\033[0;95m\]\u\[\033[0m\]@\[\033[0;93m\]\h\[\033[0m\]:\[\033[0;96m\]\w\[\033[0m\]]\[\033[0;92m\]$(type -t __git_ps1 >/dev/null && __git_ps1 " (%s)")\[\033[0m\]\[\033[0;91m\]$([ "${_LAST_EXIT:-0}" -ne 0 ] && printf " [%d]" "$_LAST_EXIT")\[\033[0m\]\$ '

# Tab completions (bash-completion@2 for Bash >= 4, direct fallback for Bash 3.2)
_hb_prefix="${HOMEBREW_PREFIX:-/opt/homebrew}"
if [ "${BASH_VERSINFO[0]}" -ge 4 ]; then
    export BASH_COMPLETION_COMPAT_DIR="$_hb_prefix/etc/bash_completion.d"
    if [ -r "$_hb_prefix/etc/profile.d/bash_completion.sh" ]; then
        . "$_hb_prefix/etc/profile.d/bash_completion.sh"
    fi
elif [ -d "$_hb_prefix/etc/bash_completion.d" ]; then
    for _comp_file in "$_hb_prefix/etc/bash_completion.d/"*; do
        [ -r "$_comp_file" ] && . "$_comp_file"
    done
    unset _comp_file
fi

if ! complete -p git >/dev/null 2>&1; then
    for _git_comp_candidate in \
        "$_hb_prefix/etc/bash_completion.d/git-completion.bash" \
        "$_hb_prefix/opt/git/etc/bash_completion.d/git-completion.bash" \
        "/Library/Developer/CommandLineTools/usr/share/git-core/git-completion.bash"
    do
        if [ -r "$_git_comp_candidate" ]; then
            . "$_git_comp_candidate"
            break
        fi
    done
    unset _git_comp_candidate
fi
unset _hb_prefix

# Readline ergonomics (only when stdin is a TTY)
if [ -t 0 ]; then
    bind 'set completion-ignore-case on'
    bind 'set show-all-if-ambiguous on'
    bind 'set mark-symlinked-directories on'
    if [ "${BASH_VERSINFO[0]}" -ge 4 ]; then
        bind 'set colored-stats on'
    fi
    bind '"\e[A": history-search-backward'
    bind '"\e[B": history-search-forward'

    # fzf integration (Ctrl-R history, Ctrl-T files, Alt-C dirs)
    if command -v fzf >/dev/null 2>&1; then
        eval "$(fzf --bash)"
    fi
fi

# Lazy-load conda to keep shell startup fast (~650ms saved)
if [ -x "/opt/homebrew/Caskroom/miniconda/base/bin/conda" ]; then
    conda() {
        unset -f conda
        local __conda_setup
        __conda_setup="$('/opt/homebrew/Caskroom/miniconda/base/bin/conda' 'shell.bash' 'hook' 2> /dev/null)"
        if [ $? -eq 0 ]; then
            eval "$__conda_setup"
        elif [ -f "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh" ]; then
            . "/opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh"
        else
            path_prepend "/opt/homebrew/Caskroom/miniconda/base/bin"
        fi
        conda "$@"
    }
fi

# Aliases
alias ls='ls -G'
alias ll='ls -alFh'
alias la='ls -A'
alias lt='ls -alFhtr'
alias grep='grep --color=auto'
alias emacs='emacs -nw'
alias reload='source "$HOME/.bash_profile"'
alias hpull='history -n'

alias gs='git status -sb'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -n 20'
alias gb='git branch -vv'

# Helper functions
cd() {
    builtin cd "$@" && ls -F
}

mkcd() {
    mkdir -p "$1" && builtin cd "$1"
}

up() {
    local count="${1:-1}"
    local d="" i
    for ((i = 0; i < count; i++)); do
        d="../$d"
    done
    builtin cd "${d:-..}"
}

extract() {
    if [ "$#" -ne 1 ] || [ ! -f "$1" ]; then
        printf 'Usage: extract <archive-file>\n' >&2
        return 1
    fi
    case "$1" in
        *.tar.bz2|*.tbz2) tar xjf "$1" ;;
        *.tar.gz|*.tgz)   tar xzf "$1" ;;
        *.tar.xz)         tar xJf "$1" ;;
        *.bz2)            bunzip2 "$1" ;;
        *.gz)             gunzip "$1" ;;
        *.xz)             unxz "$1" ;;
        *.tar)            tar xf "$1" ;;
        *.zip)            unzip "$1" ;;
        *)
            printf "extract: '%s' cannot be extracted via extract()\n" "$1" >&2
            return 1
            ;;
    esac
}

# Machine-local overrides and secrets (untracked)
[ -r "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"
