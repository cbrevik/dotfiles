# zsh is not the interactive shell (fish is), but tools like Claude Code,
# IDEs and scripts run zsh, so give them the same PATH.
eval "$(/opt/homebrew/bin/brew shellenv)"

# OrbStack: docker/kubectl and friends
source ~/.orbstack/shell/init.zsh 2>/dev/null || :
