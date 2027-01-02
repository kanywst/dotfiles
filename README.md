<img src="assets/logo.png" alt="A leopard with one red spot on its forehead" width="150" align="right">

# kanywst / dotfiles

**English** | [日本語](README.ja.md)

[![lint](https://github.com/kanywst/dotfiles/actions/workflows/lint.yml/badge.svg)](https://github.com/kanywst/dotfiles/actions/workflows/lint.yml)

My macOS environment: zsh, Homebrew packages, macOS settings and app configs, linked into `$HOME` with GNU stow. I publish it as it is. There is no support, and it can change or break without notice. Take what you like under MIT.

![kanywst / dotfiles - synthwave macOS, 2026](assets/banner.png)

## Install

```bash
git clone https://github.com/kanywst/dotfiles.git ~/dotfiles
cd ~/dotfiles && ./install.sh
exec zsh -l
```

`install.sh` links each package in its `STOW_PACKAGES` list into `$HOME` and renames any file in the way to `*.backup`. `./install.sh --restow` links again, and `./install.sh --delete` uninstalls.

[docs/setup.md](docs/setup.md) covers the rest of a new Mac: nix-darwin, tools, runtimes, VS Code and troubleshooting.

## How it fits together

- `zsh/.zshrc` loads `zsh/conf.d/NN-*.zsh` in filename order. There is no plugin manager.
- `flake.nix` declares the Homebrew bundle and the macOS settings. nix-darwin applies them.
- `mise` pins the node, python, go and rust versions.
- `bump` updates everything in one run. See [docs/bump.md](docs/bump.md).
- [docs/reference.md](docs/reference.md) lists the tools, aliases, functions and key bindings.

## Secrets

API keys go in `~/.zshrc.local`, which is loaded last and is not in this repository. Run `chmod 600` on it.

`mise run hooks` installs git hooks that scan each commit with gitleaks and kwangmyong.

## License

[MIT](LICENSE)
