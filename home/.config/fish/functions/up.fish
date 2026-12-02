function up --description "Update everything (topgrade), then report Brewfile drift"
    topgrade $argv
    or return
    echo
    echo "Installed but not in ~/.dotfiles/Brewfile (add them, or 'brew bundle cleanup --force' to remove):"
    brew bundle cleanup --file=~/.dotfiles/Brewfile 2>/dev/null | grep -vE '^(Would|Run )' ; or echo "  nothing, all in sync"
end
