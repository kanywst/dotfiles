#!/usr/bin/env bash
# install.sh — stow-based dotfiles installer.
#
# Each subdirectory listed in $STOW_PACKAGES is treated as a stow package whose
# contents mirror $HOME. Run from any directory; uses $0 to locate the repo.
#
# Usage:
#   ./install.sh              # link everything
#   ./install.sh --restow     # unlink & relink (recover from drift)
#   ./install.sh --delete     # unlink everything (uninstall)

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STOW_PACKAGES=(zsh git starship atuin ghostty jj karabiner bin homebrew vscode bun tmux herdr)

# Homebrew resolves its trust store to "$XDG_CONFIG_HOME/homebrew/trust.json",
# but the nix-darwin activation runs `brew bundle` under
# `sudo --set-home env ...`, which drops XDG_CONFIG_HOME, so there brew reads
# and *writes* ~/.homebrew/trust.json instead. Both paths have to reach the one
# file this repo tracks, and both have to be writable: `brew bundle` records
# every `trusted: true` Brewfile entry by rewriting the store.
#
# Homebrew's write_trust_store() follows exactly one symlink and refuses if what
# it lands on is another symlink ("Refusing to write insecure trust store:
# target is a symlink"). So ~/.homebrew/trust.json cannot be stowed: stow would
# point it at a symlink inside the repo, a two-hop chain that aborts the brew
# step of every `darwin-rebuild switch`. Shipping two real copies instead just
# trades the abort for silent drift, since each context writes only its own
# copy. One regular file, one direct symlink.
BREW_TRUST_FILE="$DOTFILES_DIR/homebrew/.config/homebrew/trust.json"
BREW_TRUST_ALIAS="$HOME/.homebrew/trust.json"

err()  { printf '\e[31m✗\e[0m %s\n' "$*" >&2; }
info() { printf '\e[34m▸\e[0m %s\n' "$*"; }
ok()   { printf '\e[32m✓\e[0m %s\n' "$*"; }

require_stow() {
    if ! command -v stow &>/dev/null; then
        info "GNU stow not found; attempting 'brew install stow'..."
        if command -v brew &>/dev/null; then
            brew install stow
        else
            err "Homebrew not available. Install stow manually: https://www.gnu.org/software/stow/"
            exit 1
        fi
    fi
}

# True when stow would skip $2 (a path relative to package $1) because of the
# package's .stow-local-ignore. Approximates stow's rule: a pattern containing
# "/" is matched against the path, any other against the whole basename (stow
# anchors those). Bash regex is ERE, not Perl, so keep patterns to ERE. The
# ignore file itself is never linked either.
stow_ignored() {
    local pkg="$1" rel="$2" ignore="$DOTFILES_DIR/$1/.stow-local-ignore" pat
    [[ "$rel" == .stow-local-ignore ]] && return 0
    [[ -f "$ignore" ]] || return 1
    while IFS= read -r pat || [[ -n "$pat" ]]; do
        pat="${pat%%#*}"
        pat="${pat//[[:space:]]/}"
        [[ -n "$pat" ]] || continue
        if [[ "$pat" == */* ]]; then
            [[ "$rel" =~ $pat ]] && return 0
        else
            [[ "${rel##*/}" =~ ^($pat)$ ]] && return 0
        fi
    done <"$ignore"
    return 1
}

# Never overwrite an earlier backup: it may hold the only copy of the original.
backup_path() {
    local bak="$1.backup" n=1
    while [[ -e "$bak" || -L "$bak" ]]; do
        bak="$1.backup.$n"; n=$((n + 1))
    done
    printf '%s' "$bak"
}

# Put everything adopt_conflicts moved back where it was.
restore_moved() {
    local i
    for i in "${!MOVED[@]}"; do
        # A link stow made before failing: mv would follow it if it is a directory.
        [[ -L "${MOVED[$i]}" ]] && rm "${MOVED[$i]}"
        if [[ -e "${MOVED[$i]}" ]] || ! mv "${BACKUPS[$i]}" "${MOVED[$i]}"; then
            err "could not restore ${MOVED[$i]} from ${BACKUPS[$i]}"
        fi
    done
}

# Move aside conflicting non-symlink files so stow can take over. Files stow
# ignores are skipped: they never get linked, so moving $HOME's copy aside
# would only displace it.
adopt_conflicts() {
    local pkg="$1"
    while IFS= read -r -d '' src; do
        local rel="${src#"$DOTFILES_DIR/$pkg/"}"
        stow_ignored "$pkg" "$rel" && continue
        local target="$HOME/$rel" bak
        # Already this file, through a direct or a folded (directory) symlink.
        [[ "$target" -ef "$src" ]] && continue
        [[ -e "$target" || -L "$target" ]] || continue
        bak="$(backup_path "$target")"
        info "Backing up $target → $bak"
        mv "$target" "$bak" || { restore_moved; err "nothing was linked"; exit 1; }
        MOVED+=("$target"); BACKUPS+=("$bak")
        # -type l too: catch any package file that is itself a symlink (plain
        # -type f skips those, leaving a real conflict at the target un-adopted).
    done < <(find "$DOTFILES_DIR/$pkg" \( -type f -o -type l \) -print0)
}

# Reject any trust-store path Homebrew would refuse to write, here and instantly,
# rather than three minutes into a `bump` run. Mirrors trust.rb's write guard.
assert_trust_store_writable() {
    local link="$1" target
    if [[ ! -L "$link" ]]; then
        [[ -f "$link" ]] || { err "Homebrew trust store missing: $link"; exit 1; }
        return 0
    fi
    target="$(readlink "$link")"
    [[ "$target" == /* ]] || target="$(dirname "$link")/$target"
    if [[ -L "$target" ]]; then
        err "$link resolves to another symlink ($target)."
        err "Homebrew refuses to write a trust store behind two symlinks."
        exit 1
    fi
    [[ -f "$target" ]] || { err "$link does not resolve to a regular file ($target)"; exit 1; }
}

link_brew_trust_store() {
    local dir; dir="$(dirname "$BREW_TRUST_ALIAS")"
    mkdir -p "$dir"
    chmod go-w "$dir"   # trust.rb rejects a group/world-writable store directory
    if [[ -e "$BREW_TRUST_ALIAS" && ! -L "$BREW_TRUST_ALIAS" ]]; then
        local bak; bak="$(backup_path "$BREW_TRUST_ALIAS")"
        info "Backing up $BREW_TRUST_ALIAS → $bak"
        mv "$BREW_TRUST_ALIAS" "$bak"
    fi
    ln -sfn "$BREW_TRUST_FILE" "$BREW_TRUST_ALIAS"
    assert_trust_store_writable "$BREW_TRUST_ALIAS"
    assert_trust_store_writable "$HOME/.config/homebrew/trust.json"
    ok "Homebrew trust store: $BREW_TRUST_ALIAS → $BREW_TRUST_FILE"
}

unlink_brew_trust_store() {
    [[ -L "$BREW_TRUST_ALIAS" && "$BREW_TRUST_ALIAS" -ef "$BREW_TRUST_FILE" ]] || return 0
    rm "$BREW_TRUST_ALIAS"
    ok "Unlinked $BREW_TRUST_ALIAS"
}

# `git config --global` writes to ~/.config/git/config when ~/.gitconfig does not
# exist, and that is a symlink into this public repo. Give it somewhere else to put
# the identity and credential helpers before the link appears. An existing
# ~/.config/git/config is about to be moved aside, so carry its settings over.
ensure_gitconfig() {
    [[ -e "$HOME/.gitconfig" || -L "$HOME/.gitconfig" ]] && return 0
    local xdg="$HOME/.config/git/config"
    if [[ -f "$xdg" && ! "$xdg" -ef "$DOTFILES_DIR/git/.config/git/config" ]]; then
        info "Copying $xdg → $HOME/.gitconfig"
        cp "$xdg" "$HOME/.gitconfig"
    else
        : >"$HOME/.gitconfig"
    fi
}

action="${1:-link}"
stow_flags=(--target="$HOME" --dir="$DOTFILES_DIR" --no-folding -v)

case "$action" in
    link)
        require_stow
        # Before ensure_gitconfig, which may create it.
        had_gitconfig=false; [[ -e "$HOME/.gitconfig" || -L "$HOME/.gitconfig" ]] && had_gitconfig=true
        ensure_gitconfig
        MOVED=(); BACKUPS=()
        for pkg in "${STOW_PACKAGES[@]}"; do
            adopt_conflicts "$pkg"
        done
        if ! stow "${stow_flags[@]}" --restow "${STOW_PACKAGES[@]}"; then
            restore_moved
            err "stow failed; the files moved aside were put back"
            exit 1
        fi
        ok "Stowed: ${STOW_PACKAGES[*]}"
        for i in "${!MOVED[@]}"; do
            if $had_gitconfig && [[ "${MOVED[$i]}" == "$HOME/.config/git/config" ]]; then
                err "Git no longer reads ${BACKUPS[$i]}. Copy what you still need into ~/.gitconfig."
            fi
        done
        link_brew_trust_store
        ;;
    --restow|restow)
        require_stow
        ensure_gitconfig
        stow "${stow_flags[@]}" --restow "${STOW_PACKAGES[@]}"
        ok "Restowed: ${STOW_PACKAGES[*]}"
        link_brew_trust_store
        ;;
    --delete|delete|uninstall)
        require_stow
        stow "${stow_flags[@]}" --delete "${STOW_PACKAGES[@]}"
        ok "Unstowed: ${STOW_PACKAGES[*]}"
        unlink_brew_trust_store
        ;;
    *)
        err "Unknown action: $action"
        echo "Usage: $0 [link|--restow|--delete]" >&2
        exit 2
        ;;
esac

echo
ok "Done. Reload your shell: exec zsh -l"
