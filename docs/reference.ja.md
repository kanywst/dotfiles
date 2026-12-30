# リファレンス

[English](reference.md) | **日本語** | [README](../README.ja.md)

## ツール

| レイヤ | ツール | 置き換え対象 |
| --- | --- | --- |
| Shell | zsh | - |
| Terminal | ghostty | iTerm2 / Alacritty / wezterm |
| Prompt | starship | oh-my-zsh テーマ |
| Completion | carapace + fzf-tab | ツール別の補完スクリプト |
| History | atuin (daemon) | 素の `history` + Ctrl-R |
| Listing | eza | ls |
| Pager-cat | bat | cat |
| Find | fd | find |
| Grep | ripgrep | grep |
| Sed | sd | sed (安全な書き換え用) |
| Process | procs | ps |
| Disk usage | dust | du |
| Diff | delta | git の diff |
| Top | btop | top / htop |
| Bench | hyperfine | `time` ループ |
| Code stats | tokei | cloc |
| Repo info | onefetch | 手動の `git log` 集計 |
| HTTP | xh | curl / httpie |
| Cd | zoxide | cd + autojump |
| Fuzzy | fzf + fzf-tab | 手動補完 |
| Files TUI | yazi | ranger |
| Multiplex | herdr + tmux | zellij |
| Runtime | mise | nvm / pyenv / nodebrew |
| Per-dir env | direnv | 手書きの `.env` source |
| Python pkgs | uv | pip / poetry / virtualenv |
| JS runtime | bun | node + npm + tsx |
| Tasks | mise tasks | Makefile / justfile |
| Hooks | lefthook | husky / pre-commit (Python) |
| Secrets scan | gitleaks | 手動の `grep -i secret` |
| LLM CLI | claude-code / codex | API への単発 `curl` |
| VCS | jj (Jujutsu) + git | git 単独 |
| Keymap | Karabiner-Elements | macOS システム設定 |
| App Store | mas | 手動の GUI インストール |
| Updater | `bump` (bin/) | 場当たり的な `brew upgrade` / `nix flake update` |
| System | nix-darwin | 手動の `defaults write` |
| User env | home-manager (input 結線済み) | stow のみ |
| Linker | GNU stow | 手書きの `ln -s` スクリプト |

## ナビゲーション

| Cmd | 動作 |
| --- | --- |
| `cd foo` | zoxide の frecency ジャンプ |
| `..` / `...` / `....` | `cd ../..` など |
| `mkcd dir` | `mkdir -p && cd` |
| `Alt-C` | fzf ディレクトリ選択 |
| `Ctrl-T` | fzf ファイル選択 (挿入) |

## リスト & 表示

| Cmd | 動作 |
| --- | --- |
| `ls` / `ll` / `la` / `lt` / `ltt` | eza のバリエーション |
| `cat` | bat |
| `top` | btop |
| `ps` | procs |
| `du` | dust |
| `diff` | delta |
| `tree` | eza --tree |

## Git

| Cmd | 動作 |
| --- | --- |
| `gs` / `gst` | status (短縮 / 詳細) |
| `ga` / `gap` | add / patch-add |
| `gc` / `gcm` / `gcs` | commit / -m / -s |
| `gca` / `gcan` | amend / amend --no-edit |
| `gd` / `gdc` | diff / diff --cached |
| `gdt` | structural diff (difftastic) |
| `gl` / `gla` / `glo` | log グラフ / + all / 直近20件 |
| `gco` / `gcb` | checkout / -b |
| `gsw` / `gswc` | switch / switch -c |
| `gb` / `gbd` | branch / branch -d |
| `gp` / `gpf` | push / push --force-with-lease |
| `gpl` / `gfa` | pull --rebase / fetch --all --prune |
| `gss` / `gsp` | stash / stash pop |
| `gwl` / `gwa` / `gwr` | worktree list / add / remove |
| `gcv` / `gcam` | commit -v / commit -a -m |
| `gcf` / `gri` / `grc` / `gra` | commit --fixup / rebase -i / --continue / --abort |
| `lg` | lazygit |

## Jujutsu (jj), git 互換

| Cmd | 動作 |
| --- | --- |
| `jjs` / `jjl` / `jjll` | status / log / log no-pager |
| `jjn` / `jje` / `jjd` | new / edit / diff |
| `jjp` / `jjf` | git push / git fetch --all-remotes |
| `jjsq` / `jjab` | squash / abandon |

既存の git repo 内で jj を初期化 (colocated):

```bash
cd <repo> && jj git init --colocate
```

## Git + fzf

| Cmd | 動作 |
| --- | --- |
| `gcof` | fzf でブランチ checkout (log プレビュー) |
| `gwt` | fzf で worktree ジャンプ |
| `repo` / `g` | ghq + fzf で repo ジャンプ |

## GitHub CLI

| Cmd | 動作 |
| --- | --- |
| `ghco` | fzf で PR checkout |
| `ghpr` | `gh pr create --web` |
| `ghprl` / `ghprv` | PR 一覧 / web で表示 |
| `ghd` | `gh dash` |

## Docker

| Cmd | 動作 |
| --- | --- |
| `d` | docker |
| `dc` / `dcu` / `dcd` | compose / up -d / down |
| `dcl` / `dcb` / `dcr` | logs -f / build / restart |
| `dps` / `dpsa` / `dimg` | 整形 ps / ps -a / images |
| `dprune` | system prune -af --volumes |
| `ld` | lazydocker |

## Kubernetes

| Cmd | 動作 |
| --- | --- |
| `k` | kubecolor (色付き kubectl) |
| `ktx` / `kns` / `kkn` | kubectx / kubens / namespace 設定 |
| `kgp` / `kgpa` | get pods / -A |
| `kgs` / `kgd` / `kgi` / `kgn` / `kga` | get svc / deploy / ing / nodes / all |
| `kge` | 時刻順の events |
| `kdp` / `kds` / `kdd` | describe pod / svc / deploy |
| `kl` / `klf` / `klp` | logs / -f / --previous |
| `kex` / `kpf` | exec -it / port-forward |
| `kaf` / `kdf` | apply -f / delete -f |
| `kw` | watch pods |
| `k9` | k9s TUI |
| `kex-fzf` / `klog-fzf` | fzf で pod 選択 → exec / logs |

## ランタイム / パッケージマネージャ

| Cmd | 動作 |
| --- | --- |
| `m` / `mr` / `mt` / `mu` / `ml` | mise / run / tasks ls / use / ls |
| `uvr` / `uva` / `uvs` / `uvi` / `uvp` | uv run / add / sync / init / pip |
| `br` / `bi` / `ba` / `bre` / `bd` / `bt` | bun run / install / add / remove / dev / test |

## フック + ベンチ

| Cmd | 動作 |
| --- | --- |
| `lh` | lefthook |
| `glk` | gitleaks git (redacted) |
| `hf` | hyperfine ベンチ |
| `onef` | onefetch の repo サマリ |
| `ast` | atuin stats |

## 関数

| Cmd | 動作 |
| --- | --- |
| `mkcd <dir>` | mkdir + cd |
| `groot` | git の toplevel へジャンプ |
| `extract <file>` | アーカイブ展開を自動判別 (tar/zip/zst/7z/…) |
| `port <num>` | そのポートを listen しているプロセス |
| `killport <num>` | その listener を kill |
| `gi <stack>` | gitignore.io フェッチャ |
| `fkill` | fzf でプロセス kill |
| `avg [path]` | Antigravity で開く |

## システム

| Cmd | 動作 |
| --- | --- |
| `ports` | listen 中のポート |
| `myip` / `localip` | グローバル / en0 IP |
| `path` | `$PATH` を1行ずつ |
| `pbjson` | クリップボードの JSON を整形 |
| `flushdns` | macOS の DNS キャッシュフラッシュ |
| `showfiles` / `hidefiles` | Finder の隠しファイル表示トグル |
| `reload` / `sz` / `ez` | シェル再読込 / source / zshrc 編集 |

## キーバインド

| Key | 動作 |
| --- | --- |
| `Ctrl-R` | Atuin の全文履歴 |
| `Ctrl-T` | fzf でファイル挿入 |
| `Alt-C` | fzf で cd |
| `Ctrl-/` | fzf プレビュー切替 |
| `↑` / `↓` | prefix 検索の履歴 |
| `Ctrl-←` / `Ctrl-→` | 単語ジャンプ |
| `Ctrl-X Ctrl-E` | 現在のコマンドラインを `$EDITOR` で編集 |
| `Caps Lock` (タップ) | Escape (Karabiner) |
| `Caps Lock` (長押し) | Hyper Key (cmd+ctrl+opt+shift) |
| `Hyper + h/j/k/l` | 矢印キー |
