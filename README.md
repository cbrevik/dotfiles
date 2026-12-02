# dotfiles

macOS setup: Homebrew for packages and apps, mise for language runtimes, GNU Stow for configs.

```
Brewfile                 every CLI tool and app (brew, cask, mas)
install.sh               set up or re-sync a Mac (safe to re-run)
bin/grafana-mcp          read-only Grafana MCP server for Claude Code (token from Keychain)
home/                    mirrors $HOME, linked with `stow home`
  .config/fish           shell (linked as a whole directory)
  .config/nvim           LazyVim (whole directory)
  .config/rex            Rex terminal (whole directory)
  .config/mise           runtime versions (whole directory)
  .config/zed            settings.json only
  .config/git/ignore     global gitignore
  .config/topgrade.toml  what `up` updates
  .claude/               Claude Code settings, CLAUDE.md, statusline
  .ssh/config            ssh config only, never keys
  .gitconfig .zprofile .zshenv
```

## Everyday

| Command | What it does |
|---|---|
| `up` | Update everything (topgrade): brew + apps, mise, rustup, App Store, Claude Code, gcloud, krew, Office... then lists anything installed that isn't in the Brewfile. Fish reminds you if it's been more than a week. |
| `brew install x` | Then add it to `Brewfile`, or `up` will list it as drift. |
| `mise use -g node@24` | Change a global runtime version (writes `home/.config/mise/config.toml`). Projects use their own `.nvmrc` / `.node-version` / `.ruby-version` / `mise.toml`. |
| `uv run` / `uvx` | Python. uv fetches Python itself when needed. |
| `stow -d ~/.dotfiles -t ~ --restow home` | Re-link after adding a file under `home/`. |

To track a new config file, move it into the same path under `home/` and re-run stow.

## Moving to a new Mac

### On the old Mac, before you switch

1. `up`, then commit and push this repo.
2. Copy these secrets to the new Mac by hand (AirDrop, or a Bitwarden secure note). **Never commit them.**
   - `~/.ssh/id_ed25519` and `id_ed25519.pub`
   - `~/.gnupg/` (GPG signing key). Or export it: `gpg --export-secret-keys --armor 9ED88DB75E250456 > key.asc`
   - `~/.kube/config`
   - `~/.npmrc`, `~/.netrc` (registry and API tokens)
   - `~/.gradle/gradle.properties` (signing and registry credentials)
   - `~/.docker/config.json` (or just `docker login` again)
   - The git-crypt key(s) you use to unlock repos
   - Optional: the mkcert CA (`~/Library/Application Support/mkcert`), so existing local certs stay trusted. Otherwise run `mkcert -install` again.
3. Check that nothing important lives only on this Mac: `~/Dev` repos with unpushed branches or stashes.

### On the new Mac

1. Sign in to iCloud **and the App Store** (the `mas` apps in the Brewfile need it).
2. Install the Xcode command line tools and clone this repo:
   ```sh
   xcode-select --install
   git clone https://github.com/cbrevik/dotfiles.git ~/.dotfiles   # HTTPS: no SSH key yet
   ```
3. Run `~/.dotfiles/install.sh`. It installs Homebrew, the Brewfile, links configs, installs runtimes with mise, Rust, and makes fish your shell. If it stops halfway, fix the problem and run it again.
4. Put the secrets from the old Mac in place, then fix permissions:
   ```sh
   chmod 700 ~/.ssh ~/.gnupg && chmod 600 ~/.ssh/id_ed25519
   ```
   Then switch the repo remote to SSH: `git -C ~/.dotfiles remote set-url origin git@github.com:cbrevik/dotfiles.git`
5. Install by hand:
   - **Rex** (no Homebrew cask)
   - **Xcode**: `xcodes install --latest` (or the version your React Native projects need)
   - Android SDK / NDK: open Android Studio once and let it install them
6. Sign in again: `gh auth login`, `az login`, `gcloud auth login`, Slack, Teams/Outlook, Bitwarden (turn on its Safari extension), Tailscale, Raycast (import settings from the old Mac).
7. Grafana for Claude Code: create a token for a **Viewer** service account in mittatb.grafana.net (Administration → Service accounts), then store it in the Keychain: `security add-generic-password -U -s grafana-mcp -a mittatb -w` (it prompts for the token). `install.sh` already registered the MCP server; check with `claude mcp get grafana`.
8. Reinstall agent skills (they aren't in this repo): `npx skills add mattpocock/skills` plus `find-skills`. `~/.agents/.skill-lock.json` on the old Mac lists the sources. The Rex skill comes with Rex.
9. Run `up` once. Open a new terminal and check: `node -v`, `java -version`, `git commit` (GPG signing), `ssh -T git@github.com`.
