# Login shell setup (macOS): Homebrew + PATH.
# Loaded by login shells (Terminal/Ghostty) before .zshrc.
# Keep non-interactive PATH/interface setup here, interactive
# config (prompt, plugins, aliases) in .zshrc.

export XDG_CONFIG_HOME="$HOME/.config"

# Homebrew (Apple Silicon or Intel)
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv zsh)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv zsh)"
fi

# Java 25 (brew openjdk@25) — derive from HOMEBREW_PREFIX (set by shellenv
# above) instead of forking /usr/libexec/java_home on every login
export JAVA_HOME="${HOMEBREW_PREFIX:-/opt/homebrew}/opt/openjdk@25/libexec/openjdk.jdk/Contents/Home"
export CPPFLAGS="-I${HOMEBREW_PREFIX:-/opt/homebrew}/opt/openjdk@25/include"

typeset -U path
path=(
  $JAVA_HOME/bin
  $HOME/.cargo/bin
  $HOME/go/bin
  /usr/local/go/bin
  $HOME/.local/bin
  /opt/homebrew/opt/libpq/bin
  /opt/homebrew/opt/rustup/bin
  $path
)
export PATH

# Machine-local additions (OrbStack, …) — not tracked in dotfiles
[ -f "$HOME/.zprofile.local" ] && source "$HOME/.zprofile.local"

# Added by Kiri: its docker and kiri commands (kiri setup --uninstall removes this)
case ":$PATH:" in *":$HOME/.kiri/bin:"*) ;; *) export PATH="$PATH:$HOME/.kiri/bin" ;; esac
