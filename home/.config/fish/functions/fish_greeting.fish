function fish_greeting
    # Nudge when nothing has been updated for a week
    set -l stamp ~/.local/state/topgrade-last-run
    if not test -e $stamp; or test (path mtime --relative $stamp) -gt 604800
        set_color yellow
        echo "It's been over a week since the last update. Run 'up' when you have a minute."
        set_color normal
    end

    # Nudge when ~/.dotfiles has changes not on GitHub yet (e.g. config Claude edited)
    set -l repo ~/.dotfiles
    set -l changed (git -C $repo status --porcelain 2>/dev/null | count)
    set -l unpushed (git -C $repo rev-list --count '@{u}..HEAD' 2>/dev/null; or echo 0)
    if test $changed -gt 0 -o $unpushed -gt 0
        set_color yellow
        echo "~/.dotfiles: $changed changed file(s), $unpushed unpushed commit(s). Commit and push to sync your other Macs."
        set_color normal
    end
end
