# Install:            brew bundle
# What's missing:     brew bundle check --verbose
# Installed, not here: brew bundle cleanup        (add --force to uninstall)

tap 'hashicorp/tap'   # terraform (core formula is frozen at the last MPL version)
tap 'nikolaia/tap'    # heylisten

# --- Shell & everyday CLI -----------------------------------------------------
brew 'fish'
brew 'fzf'
brew 'jq'
brew 'yq'
brew 'neovim'
brew 'tree-sitter-cli' # Neovim/LazyVim builds treesitter parsers with it
brew 'ripgrep'
brew 'zoxide'
brew 'stow'            # symlinks this repo into $HOME
brew 'mise'            # runtime versions: node, java, ruby, go, maven
brew 'uv'              # Python: uv run, uvx, uv python install
brew 'topgrade'        # 'up' updates everything
brew 'qrtool'
brew 'imagemagick'
brew 'hunk'            # diff viewer for reviewing Claude's changes (skill: hunk-review)
brew 'mas'             # Mac App Store CLI (for the mas lines below)

# --- Git & signing ------------------------------------------------------------
brew 'git'
brew 'git-crypt'
brew 'git-lfs'
brew 'gh'
brew 'gnupg'
brew 'pinentry-mac'    # saves the GPG passphrase in the keychain

# --- JS tooling (Node itself comes from mise) ---------------------------------
brew 'bun'
brew 'pnpm'

# --- Mobile / React Native ----------------------------------------------------
brew 'watchman'        # Metro file watching
brew 'ios-deploy'
brew 'mint'            # Swift CLI tool runner
brew 'xcodes'          # install/switch Xcode versions

# --- Protobuf / gRPC ----------------------------------------------------------
brew 'buf'
brew 'protobuf'
brew 'grpcurl'

# --- Cloud, Kubernetes & secrets ----------------------------------------------
cask 'azure-cli'
brew 'kubelogin'
brew 'helm'            # kustomize --enable-helm needs it to render gcp-infra's helmCharts
brew 'kubectx'
brew 'sops'
brew 'hashicorp/tap/terraform'
brew 'jwt-cli'
brew 'mkcert'          # locally trusted HTTPS certs for local dev
cask 'gcloud-cli'
cask 'orbstack'        # docker + kubectl + k8s

# --- Apps ---------------------------------------------------------------------
cask 'android-studio'
cask 'anki'
cask 'beyond-compare'
cask 'bruno'
cask 'caffeine'
cask 'claude'
cask 'claude-code@latest'
cask 'discord'
cask 'figma'
cask 'nikolaia/tap/heylisten'
cask 'jetbrains-toolbox'
cask 'miro'
cask 'qobuz'
cask 'raycast'
cask 'slack'
cask 'tailscale-app'
cask 'vlc'
cask 'zed'
cask 'zen'

# --- Microsoft 365 (updates via Microsoft AutoUpdate; sign in once) ---
cask 'microsoft-outlook'
cask 'microsoft-teams'
cask 'microsoft-word'
cask 'microsoft-excel'
cask 'microsoft-powerpoint'

# --- Mac App Store (sign in to the App Store first) ---------------------------
mas 'Bitwarden', id: 1352778147   # App Store build is the one with the Safari extension
mas 'reMarkable', id: 1276493162
mas 'Xcode', id: 497799835        # App Store build; listed so 'brew bundle cleanup' never removes it

# Installed by hand: Rex (no Homebrew cask; the `rex` formula is an unrelated tool).
