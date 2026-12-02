function fish_greeting
    # Nudge when nothing has been updated for a week
    set -l stamp ~/.local/state/topgrade-last-run
    if not test -e $stamp; or test (path mtime --relative $stamp) -gt 604800
        set_color yellow
        echo "It's been over a week since the last update. Run 'up' when you have a minute."
        set_color normal
    end
end
