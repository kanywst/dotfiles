<img src="assets/logo.png" alt="額の斑点が 1 つだけ赤いヒョウ" width="150" align="right">

# kanywst / dotfiles

[English](README.md) | **日本語**

[![lint](https://github.com/kanywst/dotfiles/actions/workflows/lint.yml/badge.svg)](https://github.com/kanywst/dotfiles/actions/workflows/lint.yml)

自分の macOS 環境。zsh、Homebrew のパッケージ、macOS の設定、アプリの設定を GNU stow で `$HOME` に link する。そのまま公開しているだけで、サポートはない。予告なく変わるし、壊れることもある。MIT の範囲で好きに持っていってよい。

![kanywst / dotfiles - synthwave macOS, 2026](assets/banner.png)

## インストール

```bash
git clone https://github.com/kanywst/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install.sh
exec zsh -l
```

`install.sh` は `STOW_PACKAGES` に並べたパッケージを `$HOME` に link し、ぶつかるファイルは `*.backup` にリネームする。`./install.sh --restow` で貼り直し、`./install.sh --delete` でアンインストール。

新しい Mac で必要な残りの手順 (nix-darwin、ツール、ランタイム、VS Code、トラブルシューティング) は [docs/setup.ja.md](docs/setup.ja.md) にある。

## 構成

- `zsh/.zshrc` が `zsh/conf.d/NN-*.zsh` をファイル名順に読む。プラグインマネージャは使わない。
- `flake.nix` に Homebrew の bundle と macOS の設定を書き、nix-darwin で反映する。
- node、python、go、rust のバージョンは `mise` で固定する。
- `bump` で全部まとめて更新する。[docs/bump.ja.md](docs/bump.ja.md) を参照。
- ツール、エイリアス、関数、キーバインドの一覧は [docs/reference.ja.md](docs/reference.ja.md) にある。

## 秘匿情報

API キーは `~/.zshrc.local` に書く。最後に読み込まれるファイルで、このリポジトリには入っていない。`chmod 600` しておく。

`mise run hooks` を実行すると、commit ごとに gitleaks と kwangmyong で調べる git フックが入る。

## ライセンス

[MIT](LICENSE)
