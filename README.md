# dotfiles

macOS setup: Homebrew for packages and apps, mise for language runtimes, GNU Stow for configs.

```
Brewfile                 every CLI tool and app (brew, cask, mas)
install.sh               set up or re-sync a Mac (safe to re-run)
bin/send-secrets         send secrets (never in git) to another Mac over Tailscale
bin/receive-secrets      unpack them on the receiving Mac
bin/rex-settings         save/apply Rex UI settings (sidebar, tabs, theme) -> macos/rex-settings.tsv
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
  Library/Application Support/Beyond Compare 5/BCCommands.xml   BC keyboard shortcuts
  .gitconfig .zprofile .zshenv
```

## Everyday

| Command | What it does |
|---|---|
| `up` | Update everything (topgrade): brew + apps, mise, rustup, Claude Code, gcloud, krew... then lists anything installed that isn't in the Brewfile. Fish reminds you if it's been more than a week. |
| `brew install x` | Then add it to `Brewfile`, or `up` will list it as drift. |
| `mise use -g node@24` | Change a global runtime version (writes `home/.config/mise/config.toml`). Projects use their own `.nvmrc` / `.node-version` / `.ruby-version` / `mise.toml`. |
| `uv run` / `uvx` | Python. uv fetches Python itself when needed. |
| `stow -d ~/.dotfiles -t ~ --restow home` | Re-link after adding a file under `home/`. |

Changed Rex's sidebar, tabs or theme? Run `bin/rex-settings save` and commit. Those live in macOS preferences, not in `init.lua`.

To track a new config file, move it into the same path under `home/` and re-run stow.

## Moving to a new Mac

### On the old Mac, before you switch

1. `up`, then commit and push this repo.
2. Send the secrets that must never be in git (SSH key, `~/.gnupg`, kube config, `.npmrc`/`.netrc`, gradle properties, docker config, mkcert CA) over Tailscale:
   ```sh
   tailscale status                  # find the new Mac's name
   ~/.dotfiles/bin/send-secrets <new-mac>
   ```
   The list lives in `bin/send-secrets`. Add to it when you start keeping a new secret file.
3. Check that nothing important lives only on this Mac: `~/Dev` repos with unpushed branches or stashes.

### On the new Mac

1. Sign in to iCloud **and the App Store** (the `mas` apps in the Brewfile need it).
2. Install the Xcode command line tools and clone this repo:
   ```sh
   xcode-select --install
   git clone https://github.com/cbrevik/dotfiles.git ~/.dotfiles   # HTTPS: no SSH key yet
   ```
3. Accept the Taildrop file, then unpack the secrets into place (this fixes permissions and deletes the archive):
   ```sh
   ~/.dotfiles/bin/receive-secrets
   ```
   Then switch the repo remote to SSH: `git -C ~/.dotfiles remote set-url origin git@github.com:cbrevik/dotfiles.git`
4. Run `~/.dotfiles/install.sh`. It installs Homebrew, the Brewfile, links configs, installs runtimes with mise, Rust, and makes fish your shell. If it stops halfway, fix the problem and run it again.
5. Install by hand:
   - **Rex** (no Homebrew cask)
   - **Xcode**: `xcodes install --latest` (or the version your React Native projects need)
   - Android SDK / NDK: open Android Studio once and let it install them
6. Sign in again: `gh auth login`, `az login`, `gcloud auth login`, Slack, Teams/Outlook, Bitwarden (turn on its Safari extension), Tailscale, Raycast (import settings from the old Mac).
7. Grafana for Claude Code: `install.sh` registers Grafana Cloud's hosted MCP server. The first time Claude uses it, sign in through the browser and tick only **Read access**.
8. Reinstall agent skills (they aren't in this repo): `npx skills add mattpocock/skills` plus `find-skills`. `~/.agents/.skill-lock.json` on the old Mac lists the sources. The Rex skill comes with Rex.
9. Run `up` once. Open a new terminal and check: `node -v`, `java -version`, `git commit` (GPG signing), `ssh -T git@github.com`.
