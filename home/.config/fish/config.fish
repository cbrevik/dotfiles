abbr k 'kubectl'
abbr ga 'git add'
abbr gs 'git status'
abbr gb 'git branch'
abbr gcom 'git commit'
abbr gd 'git difftool --no-prompt'
abbr gdd 'git difftool --dir-diff'
abbr gco 'git checkout'
abbr gpr 'git pull --rebase'
abbr gpo 'git pull origin'
abbr gppo 'git push origin'
abbr gr 'git rebase'
abbr yad 'rm -rf node_modules && yarn'
abbr gf 'git fixup'
abbr gfix 'git add -A && git fixup'
abbr kga 'kubectl get all'
abbr kcg 'kubectl config get-contexts'
abbr p 'pnpm'
abbr --add --set-cursor pkill "lsof -ti tcp:% | xargs kill -9"

# react native
abbr podi 'cd ios; bundle exec pod install; cd ..'

# mise: node, java, ruby, go... (versions in ~/.config/mise/config.toml)
mise activate fish | source

# z jump command init
zoxide init fish | source

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init2.fish 2>/dev/null || :

fish_add_path --append $HOME/.krew/bin

