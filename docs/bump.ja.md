# bump

[English](bump.md) | **日本語** | [README](../README.ja.md)

`bump` は、このマシンのものを 1 回で全部更新する。`bin` の stow パッケージが `~/.local/bin/bump` に link する。システム側は `nix flake update` と `darwin-rebuild switch` で、そのあとに nix が管理しないものを更新する。

| Cmd | 動作 |
| --- | --- |
| `bump` | 全部更新: flake → nix-darwin → brew → casks → rustup/mise/npm-g/krew/gh/atuin/cargo/go/uv |
| `bump -n` | 実行計画と skip 理由だけ表示、何も実行しない |
| `bump --only flake,brew` | 指定ステップだけ実行 |
| `bump --skip atuin` | 指定ステップ以外を実行 |
| `bump -l` | ステップ名一覧 |
| `bump -V` | バージョンと由来リビジョンを表示 |
| `bump -v` | 各コマンドの出力をライブ表示 (直列になる) |
| `bump -h` | ヘルプ |

## 順序

`flake`、`darwin`、`brew`、`brew-cask` が先に 1 つずつ走る。残りは並列。ただし `cargo` は `rustup` を、`npm`、`gup`、`uv` は `mise` を待つ。

どのディレクトリで起動しても、各ステップは `$HOME` から起動したのと同じ状態で走る。そこで mise と direnv が読み込んだものは元に戻す。nix shell はこの方法で戻せないので、その中で起動すると警告を出す。

出力は `~/.cache/bump/<timestamp>-<pid>/<step>.log` に入る。失敗したステップはログの末尾も画面に出る。直近 20 回分を残す。

## root 権限

パスワードを聞くのは最初の 1 回だけで、root が要るステップが選ばれているときに限る。断ると `darwin` と `brew-cask` を飛ばし、残りは走る。

Homebrew はその権限を捨てるので、root が要る cask の installer は macOS のパスワードダイアログでもう一度聞いてくる (brew 1 回につき最大 1 回)。キャンセルするか 5 分放置するとその installer は失敗し、手で入れるか上げる cask がサマリに出る。ターミナルから普通に `darwin-rebuild switch` を実行したときは、いつものプロンプトが出る。

## タイムアウト

各ステップは `BUMP_TIMEOUT` 秒 (既定 `1800`、`0` で無効) で打ち切り、残りのステップは続ける。`coreutils` の `timeout(1)` が必要で、Homebrew の bundle に入れてある。ないときは警告を出し、上限なしで走る。nix-darwin のステップが root で動かしている子プロセスは止められない。

## ステップごとの補足

- `cargo` と `gup` は、入れてあるバイナリを更新する。[`cargo-update`](https://github.com/nabijaczleweli/cargo-update) と [`gup`](https://github.com/nao1215/gup) がなければ飛ばす。
- `brew-cask` は、自分で更新すると宣言している cask (`auto_updates true`) も調べる。実際には更新しないものが複数あったため。古いまま起動中のアプリ (Ghostty など) は、閉じずに報告だけする。
- `mise` は、このリポジトリの `mise.toml` も上げる。
- `uv` は `uv tool upgrade --all` を実行する。

サマリのあとに、`PATH` で Homebrew のものより前にある同名のバイナリを並べる。これはどのステップも更新しない。

## テスト

- `tests/bump.test.sh` は、偽のパッケージマネージャを相手に `bump` を試す。実機には触らず、ネットワークも要らない。`mise run test` は 2 回走らせ、2 回目は macOS の bash 3.2 を使う。pre-push と CI でも走る。`BUMP_TEST_SLOW=1` を付けると、watchdog の SIGKILL など、数分かかる分岐も試す。
- `tests/trust-coverage.sh` は、`flake.nix` にある第三者の `owner/tap/name` が、`taps` の一覧と、このリポジトリの Homebrew trust store にもあることを確かめる。
- `tests/mutation.sh` は、`bump` の挙動を 1 つずつ壊して、テストが気づくかを見る。テストが通る状態でないと始まらない。`--show` で変更の中身が出る。
