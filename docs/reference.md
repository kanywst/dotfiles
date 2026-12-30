# Reference

**English** | [日本語](reference.ja.md) | [README](../README.md)

## Tools

| Layer | Tool | Replaces |
| --- | --- | --- |
| Shell | zsh | - |
| Terminal | ghostty | iTerm2 / Alacritty / wezterm |
| Prompt | starship | oh-my-zsh themes |
| Completion | carapace + fzf-tab | per-tool completion scripts |
| History | atuin (daemon) | bare `history` + Ctrl-R |
| Listing | eza | ls |
| Pager-cat | bat | cat |
| Find | fd | find |
| Grep | ripgrep | grep |
| Sed | sd | sed (for safe rewrites) |
| Process | procs | ps |
| Disk usage | dust | du |
| Diff | delta | git's diff |
| Top | btop | top / htop |
| Bench | hyperfine | `time` loops |
| Code stats | tokei | cloc |
| Repo info | onefetch | manual `git log` summaries |
| HTTP | xh | curl / httpie |
| Cd | zoxide | cd + autojump |
| Fuzzy | fzf + fzf-tab | manual completion |
| Files TUI | yazi | ranger |
| Multiplex | herdr + tmux | zellij |
| Runtime | mise | nvm / pyenv / nodebrew |
| Per-dir env | direnv | hand-rolled `.env` sourcing |
| Python pkgs | uv | pip / poetry / virtualenv |
| JS runtime | bun | node + npm + tsx |
| Tasks | mise tasks | Makefile / justfile |
| Hooks | lefthook | husky / pre-commit (Python) |
| Secrets scan | gitleaks | manual `grep -i secret` |
| LLM CLI | claude-code / codex | one-off `curl` to API |
| VCS | jj (Jujutsu) + git | git alone |
| Keymap | Karabiner-Elements | macOS System Settings |
| App Store | mas | manual GUI installs |
| Updater | `bump` (bin/) | ad-hoc `brew upgrade` / `nix flake update` runs |
| System | nix-darwin | manual `defaults write` |
| User env | home-manager (input wired) | stow only |
| Linker | GNU stow | hand-rolled `ln -s` scripts |

## Navigation

| Cmd | Action |
| --- | --- |
| `cd foo` | zoxide frecency jump |
| `..` / `...` / `....` | `cd ../..` etc. |
| `mkcd dir` | `mkdir -p && cd` |
| `Alt-C` | fzf dir picker |
| `Ctrl-T` | fzf file picker (insert) |

## Listing & viewing

| Cmd | Action |
| --- | --- |
| `ls` / `ll` / `la` / `lt` / `ltt` | eza variants |
| `cat` | bat |
| `top` | btop |
| `ps` | procs |
| `du` | dust |
| `diff` | delta |
| `tree` | eza --tree |

## Git

| Cmd | Action |
| --- | --- |
| `gs` / `gst` | status (short / full) |
| `ga` / `gap` | add / patch-add |
| `gc` / `gcm` / `gcs` | commit / -m / -s |
| `gca` / `gcan` | amend / amend --no-edit |
| `gd` / `gdc` | diff / diff --cached |
| `gdt` | structural diff (difftastic) |
| `gl` / `gla` / `glo` | log graph / + all / last 20 |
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

## Jujutsu (jj), git-compatible

| Cmd | Action |
| --- | --- |
| `jjs` / `jjl` / `jjll` | status / log / log no-pager |
| `jjn` / `jje` / `jjd` | new / edit / diff |
| `jjp` / `jjf` | git push / git fetch --all-remotes |
| `jjsq` / `jjab` | squash / abandon |

Initialise jj inside an existing git repo (colocated):

```bash
cd <repo> && jj git init --colocate
```

## Git + fzf

| Cmd | Action |
| --- | --- |
| `gcof` | fzf branch checkout (log preview) |
| `gwt` | fzf worktree jump |
| `repo` / `g` | ghq + fzf repo jump |

## GitHub CLI

| Cmd | Action |
| --- | --- |
| `ghco` | fzf PR checkout |
| `ghpr` | `gh pr create --web` |
| `ghprl` / `ghprv` | PR list / view web |
| `ghd` | `gh dash` |

## Docker

| Cmd | Action |
| --- | --- |
| `d` | docker |
| `dc` / `dcu` / `dcd` | compose / up -d / down |
| `dcl` / `dcb` / `dcr` | logs -f / build / restart |
| `dps` / `dpsa` / `dimg` | formatted ps / ps -a / images |
| `dprune` | system prune -af --volumes |
| `ld` | lazydocker |

## Kubernetes

| Cmd | Action |
| --- | --- |
| `k` | kubecolor (color kubectl) |
| `ktx` / `kns` / `kkn` | kubectx / kubens / set ns |
| `kgp` / `kgpa` | get pods / -A |
| `kgs` / `kgd` / `kgi` / `kgn` / `kga` | get svc / deploy / ing / nodes / all |
| `kge` | events sorted by time |
| `kdp` / `kds` / `kdd` | describe pod / svc / deploy |
| `kl` / `klf` / `klp` | logs / -f / --previous |
| `kex` / `kpf` | exec -it / port-forward |
| `kaf` / `kdf` | apply -f / delete -f |
| `kw` | watch pods |
| `k9` | k9s TUI |
| `kex-fzf` / `klog-fzf` | fzf pod picker → exec / logs |

## Runtime / package managers

| Cmd | Action |
| --- | --- |
| `m` / `mr` / `mt` / `mu` / `ml` | mise / run / tasks ls / use / ls |
| `uvr` / `uva` / `uvs` / `uvi` / `uvp` | uv run / add / sync / init / pip |
| `br` / `bi` / `ba` / `bre` / `bd` / `bt` | bun run / install / add / remove / dev / test |

## Hooks + bench

| Cmd | Action |
| --- | --- |
| `lh` | lefthook |
| `glk` | gitleaks git (redacted) |
| `hf` | hyperfine benchmark |
| `onef` | onefetch repo summary |
| `ast` | atuin stats |

## Functions

| Cmd | Action |
| --- | --- |
| `mkcd <dir>` | mkdir + cd |
| `groot` | jump to git toplevel |
| `extract <file>` | auto-detect archive extractor (tar/zip/zst/7z/…) |
| `port <num>` | who's listening on a port |
| `killport <num>` | kill the listener |
| `gi <stack>` | gitignore.io fetcher |
| `fkill` | fzf process killer |
| `avg [path]` | open in Antigravity |

## System

| Cmd | Action |
| --- | --- |
| `ports` | listening ports |
| `myip` / `localip` | global / en0 IP |
| `path` | `$PATH` one-per-line |
| `pbjson` | format clipboard JSON |
| `flushdns` | macOS DNS cache flush |
| `showfiles` / `hidefiles` | Finder hidden toggle |
| `reload` / `sz` / `ez` | reload shell / source / edit zshrc |

## Key bindings

| Key | Action |
| --- | --- |
| `Ctrl-R` | Atuin full-text history |
| `Ctrl-T` | fzf file insert |
| `Alt-C` | fzf cd |
| `Ctrl-/` | fzf preview toggle |
| `↑` / `↓` | prefix-search history |
| `Ctrl-←` / `Ctrl-→` | word-jump |
| `Ctrl-X Ctrl-E` | edit current command line in `$EDITOR` |
| `Caps Lock` (tap) | Escape (Karabiner) |
| `Caps Lock` (hold) | Hyper Key (cmd+ctrl+opt+shift) |
| `Hyper + h/j/k/l` | arrow keys |
