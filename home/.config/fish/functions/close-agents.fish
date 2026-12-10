function close-agents --description "Close the Claude job panes (labeled 'agent: ...') in this Rex session"
    set -l panes (rex block ls --json | jq -r '.blocks[] | select(.label // "" | startswith("agent:")) | "\(.block_id)\t\(.label)"')
    if test (count $panes) -eq 0
        echo "No agent panes open."
        return
    end
    for p in $panes
        echo "  "(string split -f2 \t $p)
    end
    read -l -P "Close these "(count $panes)" pane(s)? [y/N] " answer
    string match -qi y -- $answer; or return
    rex block close (string split -f1 \t $panes)
end
