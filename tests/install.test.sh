#!/usr/bin/env bash
# install.sh and bootstrap against a throwaway $HOME. Each case is a way they once
# lost a file or reported a failure as success.
#
# Usage: tests/install.test.sh   (INSTALL_TEST_SHELL=/bin/bash for macOS's bash 3.2)

# shellcheck disable=SC2329  # the helpers are called through check()
set -uo pipefail

ROOT="$(cd -P "$(dirname "$0")/.." && pwd)"
SH="${INSTALL_TEST_SHELL:-bash}"
command -v stow >/dev/null || { echo "stow is needed for this test" >&2; exit 1; }
TMP="$(mktemp -d "${TMPDIR:-/tmp}/install-test.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
FAIL=0
check() { # name, then a command that must succeed
    local name="$1"; shift
    if "$@"; then printf '  ✓ %s\n' "$name"; else printf '  ✗ %s\n' "$name"; FAIL=1; fi
}
fresh() { # a new $HOME holding a committed copy of the working tree
    H="$TMP/$1"; mkdir -p "$H/dotfiles"
    (cd "$ROOT" && tar cf - --exclude .git .) | tar xf - -C "$H/dotfiles"
    git -C "$H/dotfiles" init -q && git -C "$H/dotfiles" add -A
}
inst() { env -u XDG_CONFIG_HOME HOME="$H" "$SH" "$H/dotfiles/install.sh" >"$H/log" 2>&1; }
untouched() { git -C "$H/dotfiles" diff --quiet; }
has() { [[ "$(cat "$1" 2>/dev/null)" == "$2" ]]; }

fresh clean; echo mine >"$H/.zshrc"
check "a clean install succeeds" inst
check "the file in the way is backed up" has "$H/.zshrc.backup" mine
check "the config is linked" test "$H/.zshrc" -ef "$H/dotfiles/zsh/.zshrc"
check "a second run succeeds" inst
check "git config --global stays out of the repo" env -u XDG_CONFIG_HOME HOME="$H" git config --global a.b c
check "the repo is untouched" untouched

fresh folded; mkdir -p "$H/.config"; ln -s ../dotfiles/ghostty/.config/ghostty "$H/.config/ghostty"
check "a directory already linked into the repo is accepted" inst
check "its files are not renamed inside the repo" untouched

fresh abort; mkdir -p "$H/.config" "$H/other"; ln -s "$H/other" "$H/.config/ghostty"; echo mine >"$H/.zshrc"; echo cfg >"$H/other/config"
not_inst() { ! inst; }
check "an unusable target fails the install" not_inst
check "stow's own error is shown" grep -q "not owned by stow" "$H/log"
check "the files moved aside come back" has "$H/.zshrc" mine
check "so do the ones behind a foreign link" has "$H/other/config" cfg

fresh readonly; mkdir -p "$H/.config/ghostty"; echo mine >"$H/.zshrc"; echo cfg >"$H/.config/ghostty/config"; chmod a-w "$H/.config/ghostty"
check "a file that cannot be moved fails the install" not_inst
check "the ones already moved come back" has "$H/.zshrc" mine
chmod u+w "$H/.config/ghostty"

fresh trust; mkdir "$H/.homebrew"; echo A >"$H/.homebrew/trust.json"; inst
rm "$H/.homebrew/trust.json"; echo B >"$H/.homebrew/trust.json"; inst
check "an earlier trust-store backup survives" has "$H/.homebrew/trust.json.backup" A
rm "$H/.homebrew/trust.json"; echo C >"$H/.homebrew/trust.json"; inst
check "so does the second one" has "$H/.homebrew/trust.json.backup.1" B

fresh xdg; mkdir -p "$H/.config/git"; printf '[user]\n\tname = me\n' >"$H/.config/git/config"
check "an install over ~/.config/git/config succeeds" inst
name() { [[ "$(env -u XDG_CONFIG_HOME HOME="$H" git config user.name)" == me ]]; }
check "the identity kept there still applies" name
pager() {
    [[ "$(echo hi | PATH=/usr/bin:/bin sh -c "$(git config -f "$H/dotfiles/git/.config/git/config" core.pager)")" == hi ]]
}
check "the pager works without delta" pager

fresh both; mkdir -p "$H/.config/git"; echo '[a]' >"$H/.config/git/config"; echo '[b]' >"$H/.gitconfig"; inst
check "a displaced git config is pointed out" grep -q "no longer reads" "$H/log"

fresh boot; mkdir "$H/bin"
for t in mise rustup kubectl gh code; do printf '#!/bin/sh\nexit 1\n' >"$H/bin/$t"; chmod +x "$H/bin/$t"; done
boot() { HOME="$H" PATH="$H/bin:/usr/bin:/bin" "$SH" "$H/dotfiles/bin/.local/bin/bootstrap" >"$H/log" 2>&1; }
not_boot() { ! boot; }
check "bootstrap fails when its steps fail" not_boot

exit "$FAIL"
