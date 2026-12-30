# セットアップ

[English](setup.md) | **日本語** | [README](../README.ja.md)

先に [README](../README.ja.md#インストール) のとおり clone して `./install.sh` を実行する。stow がなければ Homebrew で入れる。

`zsh/conf.d/` は `$HOME` に link しない (`zsh/.stow-local-ignore`)。`.zshrc` が `$DOTFILES_ZSH_DIR/conf.d/` から直接読む。既定は `~/dotfiles/zsh/conf.d/` なので、別の場所に clone したらこの変数を設定する。

## nix-darwin (任意)

macOS の設定と Homebrew の bundle は `flake.nix` に書いてある。反映は `bump` で行う。`darwin-rebuild` がまだない Mac でも動く。

```bash
bin/.local/bin/bump --only darwin -v
```

- `system.defaults` の項目 (Dock の自動隠し、Dark Mode、Finder の隠しファイル表示など) を設定する。
- 一覧にある formula と cask を入れる。一覧にないものは消さない (`cleanup = "none"`)。
- `~/.zshrc` と `~/.config/starship.toml` には触らない。stow の担当。

アカウント名をリポジトリに書かずに済むよう、flake は `$USER` を読む。`darwin-rebuild` を自分で実行するなら `--impure` を付け、`USER` は root ではなく自分のアカウントにする。

App Store アプリは既定で飛ばす。mas 7 は Spotlight インデックスを見るので、`/Applications` がインデックスされていないと全部が未インストールに見え、ダウンロードし直して switch が失敗する。新しい Mac では一度だけ次を実行して入れる。

```bash
DARWIN_MAS=1 bin/.local/bin/bump --only darwin -v
```

nix-darwin をやめるとき:

```bash
sudo nix run github:nix-darwin/nix-darwin/master#darwin-uninstaller
```

## ツール

nix-darwin を使わないなら、手で入れる。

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
curl -fsSL https://claude.ai/install.sh | bash   # Claude Code (native 版、自己更新)

# Modern VCS + keymap
brew install jj
brew install --cask karabiner-elements

# Zsh plugins
brew install zsh-autosuggestions zsh-syntax-highlighting fzf-tab

# Git / k8s / docker TUI
brew install lazygit lazydocker kubectl kubectx kubecolor k9s krew
gh extension install dlvhdr/gh-dash

# Nerd font (Starship が要求)
brew install --cask font-hack-nerd-font
```

## ランタイム

```bash
mise use -g node@lts python@3.13 go@latest rust
```

mise、rustup、krew、gh 拡張、VS Code 拡張は flake に書けない。`bootstrap` で入れる。もう一度実行しても、足りない分だけを入れる。

```bash
mise run bootstrap   # または: bootstrap
```

更新は `bump` で行う。VS Code 拡張だけは対象外。

npm と bun は、公開から 3 日以内の版を入れない (`zsh/conf.d/00-env.zsh` の `npm_config_min_release_age` と `bun/.config/.bunfig.toml`)。すぐ新しい版が要るときは、npm ならコマンドの前に `npm_config_min_release_age=0` を付け、bun なら `--minimum-release-age 0` を渡す。

## Git

共通の設定は `git/.config/git/config` に置く。identity、credential helper、マシンごとの設定は `~/.gitconfig` に書く (こちらが優先される)。`~/.gitconfig` がなければ `install.sh` が空のファイルを作る。これがないと `git config --global` がこの公開リポジトリのファイルに書き込む。

## Repo タスクとフック

```bash
mise tasks ls           # repo レベルの mise タスク一覧
mise run lint           # zsh -n + shellcheck + markdownlint + actionlint + zizmor
mise run install        # ./install.sh
mise run darwin-switch  # darwin-rebuild switch
mise run bootstrap      # brew 外の層を導入 (mise/rustup/krew/gh ext/VS Code ext)
mise run vscode-export  # 新しく入れた VS Code 拡張を vscode/extensions.list に足す (消さない)
mise run hooks          # lefthook install (.git/hooks/* を書く)
mise run scan           # ツリー全体に gitleaks git
mise run test           # bump の回帰テスト (bash 5 と bash 3.2 の両方)
```

`lefthook.yml` は pre-commit で zsh の構文チェック、shellcheck、markdownlint、gitleaks、kwangmyong、`tests/trust-coverage.sh` を、pre-push で actionlint、zizmor、`nix flake check`、kwangmyong、`bump` と `install.sh` のテストを走らせる。

## VS Code

stow パッケージ `vscode/` は `settings.json` を `~/Library/Application Support/Code/User/` に link する。拡張の一覧は `vscode/extensions.list` (小文字の `publisher.name` を `LC_ALL=C` でソート) で、`vscode/.stow-local-ignore` により `$HOME` には link されない。`bin/` の `vscode-ext` がチェックアウトから直接読む。

```bash
vscode-ext install           # 一覧のうち入っていない拡張を 1 回の起動でまとめて入れる
vscode-ext install --update  # 入っている分も最新版で入れ直す
vscode-ext export            # 新しく入れた分だけ一覧に足し、何も消さない
vscode-ext export --prune    # 一覧を入っている拡張とぴったり同じに書き直す
vscode-ext diff              # 入っている拡張と一覧がずれていれば exit 1
vscode-ext lint              # 一覧が正規形か確認。エディタ不要で、CI と `mise run lint` で走る
```

`bootstrap` は `code` CLI が `PATH` にあれば `vscode-ext install` を走らせる (コマンドパレット → `Shell Command: Install 'code' command in PATH`)。`bump` は拡張を更新しない。更新は VS Code 自身に任せるか、`vscode-ext install --update` を使う。`CODE_BIN=cursor` / `codium` で別エディタも扱えるが、そちらは Open VSX から入れるため、Marketplace にしかない ID は入らない。`keybindings.json`、snippets、`mcp.json` は管理しない。

## トラブルシューティング

シェルが遅い:

```bash
time zsh -i -c exit
zsh -xvs 2>&1 | ts -i "%.s" | sort -nr | head -20
```

プラグインが読まれない:

```bash
echo "$BREW_PREFIX"
ls "$BREW_PREFIX/share/zsh-autosuggestions/"
ls "$BREW_PREFIX/share/zsh-syntax-highlighting/"
```

補完が古い:

```bash
rm -f "$XDG_CACHE_HOME/zsh/zcompdump-"*
exec zsh -l
```
