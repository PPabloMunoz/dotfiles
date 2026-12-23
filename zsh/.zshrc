# My ZSH configuration (interactive only — PATH/Homebrew live in .zprofile)
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"

export CARAPACE_BRIDGES='zsh'
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export EDITOR="nvim"
export VISUAL="nvim"
export ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=8'
export ZSH_AUTOSUGGEST_STRATEGY=(history)

# ====== History ======
HISTFILE=$HOME/.zsh_history
HISTSIZE=10000
SAVEHIST=10000

setopt SHARE_HISTORY          # Share history between sessions
setopt APPEND_HISTORY         # Append to history file
setopt INC_APPEND_HISTORY     # Write to history file immediately
setopt HIST_IGNORE_ALL_DUPS   # Don't store duplicates
setopt HIST_REDUCE_BLANKS     # Remove unnecessary blanks
setopt HIST_IGNORE_SPACE      # Don't record commands starting with a space
setopt autocd extendedglob nomatch menucomplete interactive_comments
unsetopt correct_all BEEP
autoload -Uz colors && colors
bindkey -e

# ====== Functions ======
# Eval $2 only if command $1 exists. Pass $2 single-quoted so it is
# NOT expanded at the call site before the check (e.g. 'eval "$(fnm env)"').
eval_if_exists() {
  (( $+commands[$1] )) && eval "$2"
}

# ====== Completions ======
autoload -Uz compinit
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
zstyle ':completion:*:git:*' group-order 'main commands' 'alias commands' 'external commands'

_comp_options+=(globdots)
compinit -C

# ====== Tool init ======
eval_if_exists fnm 'eval "$(fnm env --use-on-cd)"'
eval_if_exists fzf 'eval "$(fzf --zsh)"'
eval_if_exists carapace 'source <(carapace _carapace)'
eval_if_exists starship 'eval "$(starship init zsh)"'

# ====== Plugins (Homebrew-managed, see Brewfile) ======
# Guarded: shell still works before `brew bundle` has been run.
# zsh-syntax-highlighting must be sourced last.
[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ] \
  && source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
export ZSH_HIGHLIGHT_HIGHLIGHTERS_DIR="${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-syntax-highlighting/highlighters"
[ -f "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] \
  && source "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# ====== Aliases ======
# Navigation & LS
alias ls="eza -s type"
alias ll="eza --color=always --icons --no-time --git --long"
alias la="eza --color=always --icons --no-time --git --long --all"

# Tools
alias cat="bat --paging=never --wrap=never --style=plain"
alias lg="lazygit -ucd ~/.config/lazygit/"
alias oc="opencode"
alias j="just"

# ZSH
alias zsh:reload="source $HOME/.zshrc"
alias zsh:edit="nvim $HOME/.zshrc"

# Tmux
alias t="tmux"
alias ta="t a"
alias tls="t ls"

# Machine-local additions (Bun, pnpm, Kiri, …) — not tracked in dotfiles
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# Added by Kiri: its docker and kiri commands (kiri setup --uninstall removes this)
case ":$PATH:" in *":$HOME/.kiri/bin:"*) ;; *) export PATH="$PATH:$HOME/.kiri/bin" ;; esac
