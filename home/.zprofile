# zsh is not the interactive shell (fish is), but tools like Claude Code,
# IDEs and scripts run zsh, so give them the same PATH.
eval "$(/opt/homebrew/bin/brew shellenv)"

# OrbStack: docker/kubectl and friends
source ~/.orbstack/shell/init.zsh 2>/dev/null || :

# mise shims, so non-interactive zsh (Claude Code, IDEs, scripts) gets the same node/java/ruby/go
eval "$(mise activate zsh --shims)"
