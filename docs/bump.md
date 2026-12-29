# bump

**English** | [日本語](bump.ja.md) | [README](../README.md)

`bump` updates everything on this machine in one run. The `bin` stow package links it to `~/.local/bin/bump`. The system part is `nix flake update` and `darwin-rebuild switch`, and the managers that nix does not own are updated after it.

| Cmd | Action |
| --- | --- |
| `bump` | update everything: flake → nix-darwin → brew → casks → rustup/mise/npm-g/krew/gh/atuin/cargo/go/uv |
| `bump -n` | show the plan and what would be skipped, run nothing |
| `bump --only flake,brew` | run only these steps |
| `bump --skip atuin` | run everything except these |
| `bump -l` | list the step names |
| `bump -V` | print the version and the revision it came from |
| `bump -v` | stream every command's output live (forces serial) |
| `bump -h` | help |

## Order

`flake`, `darwin`, `brew` and `brew-cask` run first, one after another. The rest run at the same time, except that `cargo` waits for `rustup`, and `npm`, `gup` and `uv` wait for `mise`.

The steps run as if from `$HOME`, whatever directory you start in: mise and direnv undo what they loaded there. A nix shell cannot be undone that way, so `bump` warns when it is started inside one.

Output goes to `~/.cache/bump/<timestamp>-<pid>/<step>.log`. A failing step also prints the end of its log. The last 20 runs are kept.

## Root access

`bump` asks for your password once at the start, and only when a selected step needs root. If you refuse, `darwin` and `brew-cask` are skipped and the rest run.

Homebrew drops that grant, so a cask installer that needs root asks again in a macOS password dialog, at most once per brew run. If you cancel it, or leave it for 5 minutes, that installer fails and the summary names the cask to install or upgrade by hand. A plain `darwin-rebuild switch` in a terminal keeps the normal prompt.

## Timeout

Each step stops after `BUMP_TIMEOUT` seconds (default `1800`, `0` turns it off), and the remaining steps still run. This needs `timeout(1)` from `coreutils`, which is in the Homebrew bundle. Without it `bump` prints a warning and runs without a limit. The limit cannot stop the root-owned child of the nix-darwin step.

## Notes on single steps

- `cargo` and `gup` update installed binaries. They are skipped unless [`cargo-update`](https://github.com/nabijaczleweli/cargo-update) and [`gup`](https://github.com/nao1215/gup) are installed.
- `brew-cask` also checks casks that claim to update themselves (`auto_updates true`), because several never did. An app that is behind but running, such as Ghostty, is reported and not closed.
- `mise` also upgrades the `mise.toml` in this repository.
- `uv` runs `uv tool upgrade --all`.

After the summary, `bump` lists binaries that come before Homebrew's copy of the same tool on `PATH`. No step updates those.

## Tests

- `tests/bump.test.sh` tests `bump` against fake package managers. It touches nothing real and needs no network. `mise run test` runs it twice, the second time with macOS's bash 3.2. It also runs on pre-push and in CI. `BUMP_TEST_SLOW=1` adds the branches that take minutes, such as the watchdog's SIGKILL.
- `tests/trust-coverage.sh` checks that every third-party `owner/tap/name` in `flake.nix` is also in the `taps` list and in the Homebrew trust store of this repository.
- `tests/mutation.sh` breaks one behavior of `bump` at a time and checks that the tests notice. It needs a passing test run to start from. `--show` prints each change.
