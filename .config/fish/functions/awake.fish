function awake --description "Keep Mac awake across lid close (wraps pmset disablesleep). Usage: awake [DURATION|off|status]"
    set -g AWAKE_LOW_PCT 15
    switch (count $argv)
        case 0
            _awake_on ""
        case 1
            switch $argv[1]
                case off stop
                    _awake_off
                case status
                    _awake_status
                case -h --help help
                    _awake_help
                case '*'
                    _awake_on $argv[1]
            end
        case '*'
            _awake_help
            return 2
    end
end

function _awake_help
    echo "awake                 keep awake indefinitely (survives closed lid, until 'awake off')"
    echo "awake 2h | 30m | 45s  keep awake for that long, then allow sleep again"
    echo "awake off             allow sleep again now"
    echo "awake status          show SleepDisabled, pending reset, battery, thermal"
    echo ""
    echo "Battery safety net: whichever form you use, awake also allows sleep early"
    echo "if the battery drops below $AWAKE_LOW_PCT% while discharging."
end

function _awake_parse_duration
    set -l s $argv[1]
    switch $s
        case '*h'
            math (string replace h '' $s)' * 3600'
        case '*m'
            math (string replace m '' $s)' * 60'
        case '*s'
            string replace s '' $s
        case '*'
            echo $s
    end
end

function _awake_cancel_timer
    set -l pidfile /tmp/awake.$USER.pid
    if test -e $pidfile
        set -l pid (cat $pidfile)
        if kill -0 $pid 2>/dev/null
            kill $pid 2>/dev/null
        end
        rm -f $pidfile
    end
    rm -f /tmp/awake.$USER.until
end

function _awake_on
    set -l dur $argv[1]
    _awake_cancel_timer

    if not sudo -n pmset -a disablesleep 1 2>/dev/null
        echo "awake: can't enable passwordless sleep toggle." >&2
        echo "       Install the sudoers rule first (one time):" >&2
        echo "         sudo install -m 440 -o root -g wheel /tmp/awake.sudoers /etc/sudoers.d/awake" >&2
        return 1
    end

    set -l deadline 0
    if test -n "$dur"
        set -l secs (_awake_parse_duration $dur)
        if not string match -qr '^\d+$' -- $secs
            echo "awake: invalid duration '$dur' (use 2h / 30m / 45s)" >&2
            sudo -n pmset -a disablesleep 0 >/dev/null
            return 2
        end
        set deadline (math (date +%s)' + '$secs)
        echo $deadline >/tmp/awake.$USER.until
    end

    # Background watcher: ends on deadline OR battery below threshold while discharging.
    # Survives the shell exiting via nohup + disown.
    set -l low $AWAKE_LOW_PCT
    nohup fish -c "
        while true
            set -l now (date +%s)
            if test $deadline -gt 0; and test \$now -ge $deadline
                set reason timer
                break
            end
            set -l ps (pmset -g ps)
            if string match -q '*discharging*' \$ps
                set -l pct (string match -r '([0-9]+)%' -- \$ps)[2]
                if test -n \"\$pct\"; and test \$pct -le $low
                    set reason low_battery
                    break
                end
            end
            sleep 60
        end
        sudo -n pmset -a disablesleep 0
        if test \"\$reason\" = low_battery
            osascript -e 'display notification \"Battery below $low% — sleep re-enabled.\" with title \"awake\"' 2>/dev/null
        end
        rm -f /tmp/awake.$USER.pid /tmp/awake.$USER.until
    " </dev/null >/dev/null 2>&1 &
    disown
    echo $last_pid >/tmp/awake.$USER.pid

    if test $deadline -gt 0
        echo "awake: sleep disabled until "(date -r $deadline '+%H:%M')" (or sooner if battery drops below $low%). 'awake off' to end early."
    else
        echo "awake: sleep disabled indefinitely (or until battery drops below $low%). 'awake off' to stop."
    end
end

function _awake_off
    _awake_cancel_timer
    if sudo -n pmset -a disablesleep 0 2>/dev/null
        echo "awake: sleep allowed again."
    else
        echo "awake: couldn't toggle (sudoers rule missing?)." >&2
        return 1
    end
end

function _awake_status
    set -l disabled (pmset -g | awk '$1=="SleepDisabled"{print $2}')
    if test "$disabled" = "1"
        echo "awake:   ON (SleepDisabled=1, lid close will NOT sleep the Mac)"
    else
        echo "awake:   off (SleepDisabled=0, normal sleep behavior)"
    end
    if test -e /tmp/awake.$USER.until
        set -l until_epoch (cat /tmp/awake.$USER.until)
        set -l now (date +%s)
        if test $until_epoch -gt $now
            echo "timer:   scheduled reset at "(date -r $until_epoch '+%H:%M')" ("(math $until_epoch - $now)"s left)"
        end
    end
    echo "battery: "(pmset -g ps | tail -n +2 | string trim)
    echo "thermal: "(pmset -g therm | string collect)
end
