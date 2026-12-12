# Clean, fast, classic Zsh configuration (Tokyo Night palette)

# --- PATH & Environment ---
typeset -U path
path=("$HOME/.local/bin" $path)
export EDITOR="nano"
export PAGER="less"

# --- History ---
HISTFILE="${ZDOTDIR:-$HOME}/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt SHARE_HISTORY
setopt APPEND_HISTORY

# --- Shell Behavior ---
setopt AUTO_CD
setopt INTERACTIVE_COMMENTS
setopt PROMPT_SUBST

# --- Fast Completion (rebuilds dump once every 24h) ---
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi
zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# --- Keybindings (Emacs mode + prefix history search) ---
bindkey -e
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A'   up-line-or-beginning-search
bindkey '^[[B'   down-line-or-beginning-search
bindkey '^[[H'   beginning-of-line
bindkey '^[[F'   end-of-line
bindkey '^[[3~'  delete-char
bindkey '^[[1;5C' forward-word
bindkey '^[[1;5D' backward-word

# --- Classic Git-Aware Prompt (native vcs_info, zero lag) ---
autoload -Uz vcs_info
precmd() { vcs_info }
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:git:*' check-for-changes true
zstyle ':vcs_info:git:*' unstagedstr '*'
zstyle ':vcs_info:git:*' stagedstr '+'
zstyle ':vcs_info:git:*' formats ' %F{#bb9af7}(%b%u%c)%f'
zstyle ':vcs_info:git:*' actionformats ' %F{#bb9af7}(%b|%a%u%c)%f'

if [[ "$TERM" == "linux" ]]; then
  PROMPT='%F{blue}%n%f@%F{cyan}%m%f %F{green}%~%f${vcs_info_msg_0_} %(?.%F{blue}.%F{red})>%f '
else
  PROMPT='%F{#7aa2f7}%n%f%F{#565f89}@%f%F{#7dcfff}%m%f %F{#9ece6a}%~%f${vcs_info_msg_0_} %(?.%F{#7aa2f7}.%F{#f7768e})❯%f '
fi

# --- Colors & Aliases ---
alias ls='ls --color=auto'
alias ll='ls -lah --color=auto'
alias la='ls -A --color=auto'
alias grep='grep --color=auto'
alias ip='ip -c'
alias ..='cd ..'
alias ...='cd ../..'

# Man pages colors
man() {
    LESS_TERMCAP_mb=$'\e[1;34m'   \
    LESS_TERMCAP_md=$'\e[1;32m'   \
    LESS_TERMCAP_so=$'\e[1;33m'   \
    LESS_TERMCAP_us=$'\e[1;4;31m' \
    LESS_TERMCAP_me=$'\e[0m'      \
    LESS_TERMCAP_se=$'\e[0m'      \
    LESS_TERMCAP_ue=$'\e[0m'      \
    command man "$@"
}

# --- Optional Lightweight Plugins (auto-enabled if installed via pacman) ---
if [[ -r /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
fi
if [[ -r /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]]; then
  source /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
fi

# --- Rice Helpers ---
alias ff='fastfetch'
alias wall='~/.local/bin/wallpaper'
alias mons='~/.local/bin/hypr-monitors'
alias wifi='~/.local/bin/wifi-menu'
alias bat='~/.local/bin/battery-mode'
alias ytm='~/.local/bin/youtube-music'
alias eq='~/.local/bin/audio-eq'
alias settings='~/.local/bin/settings'

# Yazi wrapper that changes directory on exit
yy() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# --- Modern CLI Tools (auto-enabled if installed) ---
if [[ "$TERM" != "linux" ]] && command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons=auto --group-directories-first'
    alias ll='eza -lh --icons=auto --git --group-directories-first'
    alias la='eza -lah --icons=auto --git --group-directories-first'
    alias lt='eza --tree --level=2 --icons=auto --group-directories-first'
fi

if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never'
    export MANPAGER="sh -c 'col -bx | bat -l man -p'"
    export MANROFFOPT="-c"
fi

if command -v fzf >/dev/null 2>&1; then
    export FZF_DEFAULT_OPTS="--color=bg+:#283457,bg:#1a1b26,spinner:#bb9af7,hl:#7dcfff,fg:#c0caf5,header:#7aa2f7,info:#e0af68,pointer:#bb9af7,marker:#9ece6a,fg+:#c0caf5,prompt:#7aa2f7,hl+:#7dcfff,border:#7aa2f7 --border=rounded --height=45% --layout=reverse"
    source <(fzf --zsh) 2>/dev/null || true
fi

if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh)"
fi
