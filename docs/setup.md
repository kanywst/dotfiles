# Setup

**English** | [日本語](setup.ja.md) | [README](../README.md)

Clone the repository and run `./install.sh` first, as in the [README](../README.md#install). It installs stow with Homebrew if it is missing.

`zsh/conf.d/` is not linked into `$HOME` (`zsh/.stow-local-ignore`). `.zshrc` reads it from `$DOTFILES_ZSH_DIR/conf.d/`, which defaults to `~/dotfiles/zsh/conf.d/`, so set that variable if you clone somewhere else.

## nix-darwin (optional)

`flake.nix` holds the macOS settings and the Homebrew bundle. `bump` applies it, and also works on a Mac that does not have `darwin-rebuild` yet:

```bash
bin/.local/bin/bump --only darwin -v
```

- It sets the `system.defaults` entries (Dock autohide, Dark Mode, hidden files in Finder and so on).
- It installs the listed formulae and casks. It does not remove anything that is not listed (`cleanup = "none"`).
- It leaves `~/.zshrc` and `~/.config/starship.toml` to stow.

The flake reads the account name from `$USER`, so that the name is not in the repository. If you run `darwin-rebuild` yourself, it needs `--impure`, and `USER` has to be your own account, not root.

App Store apps are skipped by default. mas 7 looks them up in the Spotlight index, and where `/Applications` is not indexed every app looks missing, is downloaded again and fails the switch. On a new Mac, install them once with:

```bash
DARWIN_MAS=1 bin/.local/bin/bump --only darwin -v
```

To uninstall nix-darwin:

```bash
sudo nix run github:nix-darwin/nix-darwin/master#darwin-uninstaller
```

## Tools

Without nix-darwin, install the tools by hand:

```bash
# Core
brew install git gh ghq fzf jq yq stow direnv mas

# Rust-flavoured CLI
brew install starship zoxide eza bat fd ripgrep git-delta btop atuin xh \
             ast-grep yazi tmux procs dust sd hyperfine tokei onefetch \
             zstd

# Runtime + package managers
brew install mise uv bun

# Completion + hooks + security + lint
brew install carapace lefthook gitleaks shellcheck actionlint zizmor

# LLM CLI
brew install --cask codex
curl -fsSL https://claude.ai/install.sh | bash   # Claude Code, native (self-updating)

# Modern VCS + keymap
brew install jj
brew install --cask karabiner-elements

# Zsh plugins
brew install zsh-autosuggestions zsh-syntax-highlighting fzf-tab

# Git / k8s / docker TUI
brew install lazygit lazydocker kubectl kubectx kubecolor k9s krew
gh extension install dlvhdr/gh-dash

# Nerd font (Starship requires it)
brew install --cask font-hack-nerd-font
```

## Runtimes

```bash
mise use -g node@lts python@3.13 go@latest rust
```

mise, rustup, krew, gh extensions and VS Code extensions cannot be declared in the flake. `bootstrap` installs them, and running it again only fills gaps:

```bash
mise run bootstrap   # or: bootstrap
```

`bump` updates them later, except the VS Code extensions.

npm and bun skip package versions published in the last 3 days (`npm_config_min_release_age` in `zsh/conf.d/00-env.zsh`, `bun/.config/.bunfig.toml`). To install a newer one on purpose, prefix the npm command with `npm_config_min_release_age=0`, or pass `--minimum-release-age 0` to bun.

## Git

`git/.config/git/config` holds the shared defaults. Identity, credential helpers and per-machine settings go in `~/.gitconfig`, which overrides it. `install.sh` creates an empty one if it is missing, so that `git config --global` does not write into this repository.

## Repo tasks and hooks

```bash
mise tasks ls           # list repo-level mise tasks
mise run lint           # zsh -n + shellcheck + markdownlint + actionlint + zizmor
mise run install        # ./install.sh
mise run darwin-switch  # darwin-rebuild switch
mise run bootstrap      # install non-brew layers (mise/rustup/krew/gh ext/VS Code ext)
mise run vscode-export  # add newly installed VS Code extensions to vscode/extensions.list (never removes)
mise run hooks          # lefthook install (writes .git/hooks/*)
mise run scan           # gitleaks git on the full tree
mise run test           # bump and install.sh regression suites, under bash 5 and bash 3.2
```

On pre-commit, `lefthook.yml` runs zsh syntax checks, shellcheck, markdownlint, gitleaks, kwangmyong and `tests/trust-coverage.sh`. On pre-push it runs actionlint, zizmor, `nix flake check`, kwangmyong and the `bump` and `install.sh` tests.

## VS Code

The `vscode/` stow package links `settings.json` into `~/Library/Application Support/Code/User/`. The extension set is `vscode/extensions.list` (lowercased `publisher.name`, `LC_ALL=C` sorted), which `vscode/.stow-local-ignore` keeps out of `$HOME`; `vscode-ext` (in `bin/`) reads it from the checkout.

```bash
vscode-ext install           # install the listed extensions that are missing, in one editor launch
vscode-ext install --update  # also reinstall the rest at their latest version
vscode-ext export            # add newly installed ones to the list, never remove any
vscode-ext export --prune    # rewrite the list to exactly what is installed
vscode-ext diff              # exit 1 when installed and listed differ
vscode-ext lint              # list is canonical; needs no editor, runs in CI and `mise run lint`
```

`bootstrap` runs `vscode-ext install` when the `code` CLI is on `PATH` (Command Palette → `Shell Command: Install 'code' command in PATH`). `bump` does not touch extensions; VS Code updates them itself, or run `vscode-ext install --update`. `CODE_BIN=cursor` / `codium` drives another editor, but those install from Open VSX, where some Marketplace IDs do not exist. `keybindings.json`, snippets and `mcp.json` are not tracked.

## Troubleshooting

Slow shell:

```bash
time zsh -i -c exit
zsh -xvs 2>&1 | ts -i "%.s" | sort -nr | head -20
```

Plugins not picked up:

```bash
echo "$BREW_PREFIX"
ls "$BREW_PREFIX/share/zsh-autosuggestions/"
ls "$BREW_PREFIX/share/zsh-syntax-highlighting/"
```

Stale completions:

```bash
rm -f "$XDG_CACHE_HOME/zsh/zcompdump-"*
exec zsh -l
```
