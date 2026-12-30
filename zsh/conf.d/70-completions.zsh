# 70-completions.zsh — compinit (rebuilds dump at most once a day)

autoload -Uz compinit
ZSH_COMPDUMP="${ZSH_COMPDUMP:-$XDG_CACHE_HOME/zsh/zcompdump-$ZSH_VERSION}"
[[ -d "${ZSH_COMPDUMP:h}" ]] || mkdir -p "${ZSH_COMPDUMP:h}"

if [[ -n "$ZSH_COMPDUMP"(#qN.mh+24) ]]; then
    compinit -d "$ZSH_COMPDUMP"
    # compinit leaves an unchanged dump alone, so without this every shell after
    # the first 24 h would take the slow path again.
    touch "$ZSH_COMPDUMP"
else
    compinit -C -d "$ZSH_COMPDUMP"
fi

# Case-insensitive / partial / substring completion
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu no        # fzf-tab draws the menu; `select` would hide the common prefix from it
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '[%d]'   # plain: fzf-tab ignores escapes here
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# kubecolor → reuse kubectl completion
command -v kubecolor &>/dev/null && compdef kubecolor=kubectl
