# 60-functions.zsh — shell functions

# mkdir + cd
mkcd() { mkdir -p "$1" && cd "$1"; }

# jump to the git toplevel of the current tree
groot() {
    local root
    root="$(git rev-parse --show-toplevel 2>/dev/null)" || {
        echo "groot: not inside a git repo" >&2
        return 1
    }
    cd -- "$root"
}

# Extract any archive
extract() {
    if [[ ! -f "$1" ]]; then
        echo "extract: '$1' is not a valid file" >&2
        return 1
    fi
    case "$1" in
        *.tar.bz2|*.tbz2) tar xjf "$1" ;;
        *.tar.gz|*.tgz)   tar xzf "$1" ;;
        *.tar.xz)         tar xJf "$1" ;;
        *.tar.zst|*.tzst) zstd -dc "$1" | tar -xf - ;;  # works on BSD tar (macOS) too
        *.tar)            tar xf  "$1" ;;
        # `-k` (keep) so the original archive survives — tar/unzip behave
        # the same way; bunzip2/gunzip/unzstd default to deleting the input.
        *.bz2)            bunzip2 -k "$1" ;;
        *.gz)             gunzip  -k "$1" ;;
        *.zst)            unzstd  -k "$1" ;;
        *.zip)            unzip   "$1" ;;
        *.7z|*.rar)       unar    "$1" ;;
        *) echo "extract: unknown archive type '$1'" >&2; return 1 ;;
    esac
}

# Find process listening on a port: `port 3000`
port() {
    if [[ -z "$1" ]]; then echo "usage: port <number>" >&2; return 1; fi
    lsof -nP -iTCP:"$1" -sTCP:LISTEN
}

# Kill the listener on a port: `killport 3000`
# LISTEN only: without it lsof also returns the clients, e.g. the browser that
# has the dev server open.
killport() {
    if [[ -z "$1" ]]; then echo "usage: killport <number>" >&2; return 1; fi
    local -a pids
    pids=(${(f)"$(lsof -nP -t -iTCP:"$1" -sTCP:LISTEN)"})
    if (( $#pids )); then
        kill -9 $pids && echo "killed $pids on :$1"
    else
        echo "nothing on :$1"
    fi
}

# .gitignore from gitignore.io: `gi go node`
gi() {
    curl -fsSL "https://www.toptal.com/developers/gitignore/api/${(j:,:)@}"
}

# fzf-powered process killer. `command ps` bypasses the ps→procs alias from
# 30-modern-cli.zsh; procs lacks the BSD `-ef` flags this picker needs.
# `--header-lines=1` pins the ps column header in fzf instead of dropping it.
fkill() {
    local pid
    pid="$(command ps -ef | fzf -m --header-lines=1 --header='[kill:process]' | awk '{print $2}')"
    [[ -n "$pid" ]] && echo "$pid" | xargs kill -"${1:-9}"
}

# fzf git-branch checkout with log preview
gcof() {
    local branch
    branch="$(git for-each-ref --format='%(refname)' refs/heads refs/remotes/origin \
        | sed 's|^refs/heads/||;s|^refs/remotes/origin/||;/^HEAD$/d' | sort -u \
        | fzf --preview 'git log --oneline --color=always {} | head -30')"
    [[ -n "$branch" ]] && git checkout "$branch"
}

# fzf worktree jump
gwt() {
    local wt
    # --porcelain: the path column of the plain list cannot be split when it has spaces
    wt="$(git worktree list --porcelain | sed -n 's/^worktree //p' | fzf)"
    [[ -n "$wt" ]] && cd "$wt"
}

# fzf-pick a pod and exec into it
kex-fzf() {
    local pod
    pod="$(kubectl get pods --no-headers | fzf | awk '{print $1}')"
    [[ -n "$pod" ]] && kubectl exec -it "$pod" -- /bin/sh
}

# fzf-pick a pod and tail logs
klog-fzf() {
    local pod
    pod="$(kubectl get pods --no-headers | fzf | awk '{print $1}')"
    [[ -n "$pod" ]] && kubectl logs -f "$pod"
}

# Strip all image metadata (EXIF / XMP / C2PA) by re-encoding: `declean a.jpg b.png`
# Writes <name>_clean.<ext> next to each input and checks no c2pa/jumbf survived.
# `-auto-orient` bakes rotation into pixels first, so stripping EXIF can't flip the image.
declean() {
    if (( $# == 0 )); then echo "usage: declean <image>..." >&2; return 1; fi
    local f out rc=0
    for f in "$@"; do
        [[ -n "${f:e}" ]] || { echo "declean: no extension, skipping $f" >&2; rc=1; continue; }
        out="${f:r}_clean.${f:e}"
        magick "$f" -auto-orient -strip -quality 95 "$out" || { rc=1; continue; }
        if exiftool -a "$out" | grep -qiE 'c2pa|jumbf'; then
            echo "declean: provenance still present in $out" >&2
            rc=1
        else
            echo "ok: $out"
        fi
    done
    return $rc
}
