#!/usr/bin/env bash
# Set up (or re-sync) this Mac from ~/.dotfiles. Safe to run again any time.
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"
step() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }

# --- Xcode command line tools (git, compilers) --------------------------------
if ! xcode-select -p >/dev/null 2>&1; then
  step "Installing Xcode command line tools (finish the dialog, then re-run this script)"
  xcode-select --install
  exit 0
fi

# --- Homebrew -----------------------------------------------------------------
if [ ! -x /opt/homebrew/bin/brew ]; then
  step "Installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

# ~/.gitconfig rewrites https://github.com to SSH, which fails before the SSH key
# is on the machine. Homebrew strips GIT_CONFIG_GLOBAL from git's environment, so
# move the file aside while brew runs. The trap puts it back even if a step fails.
restore_gitconfig() { [ -L ~/.gitconfig.install-off ] && mv ~/.gitconfig.install-off ~/.gitconfig; return 0; }
trap restore_gitconfig EXIT
[ -L ~/.gitconfig ] && mv ~/.gitconfig ~/.gitconfig.install-off

step "Installing Brewfile packages (sign in to the App Store first for the mas apps)"
brew update
brew tap hashicorp/tap
brew trust --formula hashicorp/tap/terraform 2>/dev/null || true
brew bundle --file="$DOTFILES/Brewfile"

restore_gitconfig

# --- Link configs with GNU Stow -----------------------------------------------
# home/ mirrors $HOME. These dirs are created first so Stow links the files
# inside them instead of the whole directory (apps keep their state there).
step "Linking configs into \$HOME"
mkdir -p ~/.config ~/.config/git ~/.config/zed ~/.claude "$HOME/Library/Application Support/Beyond Compare 5"
mkdir -p -m 700 ~/.ssh ~/.ssh/controlmasters   # ssh ControlPath needs this

# Move real files/dirs that would block a link out of the way (once).
# fish, nvim, rex and mise are linked as whole directories.
cd "$DOTFILES/home"
find . -mindepth 1 \
  \( -path ./.config/fish -o -path ./.config/nvim -o -path ./.config/rex -o -path ./.config/mise \) -prune -print \
  -o \( -type f -o -type l \) -print |
while read -r rel; do
  target="$HOME/${rel#./}"
  # Skip anything already served from the repo, e.g. via a linked parent directory
  [ "$(realpath "$target" 2>/dev/null)" = "$DOTFILES/home/${rel#./}" ] && continue
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    echo "  backing up $target -> $target.pre-dotfiles"
    mv "$target" "$target.pre-dotfiles"
  fi
done
cd "$DOTFILES"
stow --dir="$DOTFILES" --target="$HOME" --restow home
# A running Rex server read its config before init.lua was linked; make it re-read.
command -v rex >/dev/null 2>&1 && rex config reload --autostart=false >/dev/null 2>&1 || true

# --- App settings stored in macOS preferences ----------------------------------
step "Applying Rex settings (restart Rex to see them)"
"$DOTFILES/bin/rex-settings" apply

# --- Language runtimes via mise (~/.config/mise/config.toml) -------------------
step "Installing runtimes with mise"
mise install --yes
# Let macOS tools (/usr/libexec/java_home, Android Studio, Xcode builds) find mise's JDK
JDK_LINK=/Library/Java/JavaVirtualMachines/mise-java.jdk
JDK_SRC="$(mise where java)/Contents"
if [ "$(readlink "$JDK_LINK/Contents" 2>/dev/null)" != "$JDK_SRC" ]; then
  sudo mkdir -p "$JDK_LINK"
  sudo ln -sfn "$JDK_SRC" "$JDK_LINK/Contents"
fi

# --- Rust ---------------------------------------------------------------------
if ! command -v rustup >/dev/null 2>&1 && [ ! -x "$HOME/.cargo/bin/rustup" ]; then
  step "Installing Rust (rustup)"
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path
fi
"$HOME/.cargo/bin/rustup" default stable >/dev/null

# --- Claude Code MCP servers (user scope, stored in ~/.claude.json) ------------
if command -v claude >/dev/null 2>&1 && ! claude mcp get grafana >/dev/null 2>&1; then
  step "Registering Grafana Cloud MCP server with Claude Code (sign in on first use)"
  claude mcp add --scope user --transport http grafana https://mcp.grafana.com/mcp/mittatb.grafana.net
fi

# --- fish as login shell ------------------------------------------------------
FISH="$(brew --prefix)/bin/fish"
if ! grep -qx "$FISH" /etc/shells; then
  step "Adding fish to /etc/shells"
  echo "$FISH" | sudo tee -a /etc/shells >/dev/null
fi
if [ "$(dscl . -read ~ UserShell | awk '{print $2}')" != "$FISH" ]; then
  step "Making fish your login shell"
  chsh -s "$FISH"
fi

step "Done. Open a new terminal."
