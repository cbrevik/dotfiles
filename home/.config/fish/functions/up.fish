function up --description "Update everything (topgrade), then report Brewfile drift"
    # Tell Rex what's happening (spinner, lock or check mark on the tab); other terminals ignore it
    function __up_status --argument-names state msg kind
        set -l extra
        test -n "$kind"; and set extra ":kind=$kind"
        printf '\e]7501;state=%s%s:app=up:msg=%s\e\\' $state "$extra" (printf '%s' $msg | base64)
    end

    # Ask for the password up front, shown in Rex as waiting on you
    __up_status blocked "Password needed to start updating" auth
    sudo -v

    __up_status working "Updating everything"
    HOMEBREW_NO_ASK=1 topgrade $argv   # no "proceed?" question mid-run; manual brew commands still ask
    or begin
        __up_status error "Update failed, see the output"
        return 1
    end
    echo
    echo "Installed but not in ~/.dotfiles/Brewfile (add what you want to keep; 'brew bundle cleanup --force' uninstalls EVERYTHING listed, App Store apps too):"
    brew bundle cleanup --file=~/.dotfiles/Brewfile 2>/dev/null | grep -vE '^(Would|Run )' ; or echo "  nothing, all in sync"
    __up_status done "Everything updated"
end
