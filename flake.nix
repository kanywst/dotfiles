{
  description = "kanywst macOS - nix-darwin glue (macOS defaults + declarative Homebrew). Shell/zsh stays stow-managed.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # home-manager is additive: stow still owns the dotfiles today, but the
    # input is wired up so you can migrate modules (`programs.zsh`, `git`, …)
    # incrementally. Run with `home-manager switch --flake .#$(whoami)`.
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nix-darwin, nixpkgs, home-manager }:
  let
    system = "aarch64-darwin";
    # Resolved from $USER at eval time (needs `--impure`) so this public repo
    # carries no account name. Under pure eval getEnv returns "", so fall back
    # to "user" - that keeps `nix flake check` green in CI. Real switches use
    # `--impure` + `#"$(whoami)"` to pick up the actual user.
    username = let u = builtins.getEnv "USER"; in if u == "" then "user" else u;

    # Mac App Store apps, by `mas list` id.
    masApps = {
      "Keynote" = 409183694;
      "LINE" = 539883307;
    };

    # `brew bundle` decides whether a `mas` entry is already installed by parsing
    # `mas list`, and mas 7 answers that from the Spotlight index. On a machine
    # where /Applications isn't indexed, `mas list` returns nothing, EVERY masApps
    # entry looks missing, and each activation re-runs `mas install` on all of
    # them: on 2026-08-09 that re-downloaded LINE and hard-failed on Keynote, so
    # `darwin-rebuild switch` exited non-zero after 23 minutes - every run.
    # The apps are install-once, so skip the mas section by default and keep the
    # list above as the declaration. On a fresh Mac, where they really are
    # missing, run the switch with DARWIN_MAS=1 to let mas install them.
    masSkip =
      if builtins.getEnv "DARWIN_MAS" == "1" then
        { }
      else
        {
          HOMEBREW_BUNDLE_MAS_SKIP =
            builtins.concatStringsSep " " (map toString (builtins.attrValues masApps));
        };
    # Set by `bump` (do_darwin): a helper that asks for a sudo password in a
    # macOS dialog (and refuses if that is cancelled), so a pkg cask that
    # `brew bundle` installs during activation doesn't hang on a terminal
    # prompt nobody can answer. Homebrew passes
    # `sudo -A` whenever SUDO_ASKPASS is set. A plain `darwin-rebuild switch`
    # from a terminal leaves it unset and keeps the normal prompt.
    askpassEnv =
      let p = builtins.getEnv "DARWIN_SUDO_ASKPASS"; in
      if p == "" then { } else { SUDO_ASKPASS = p; };
  in {
    homeConfigurations.${username} = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.${system};
      modules = [
        ({ pkgs, ... }: {
          home.username = username;
          home.homeDirectory = "/Users/${username}";
          home.stateVersion = "25.11";
          programs.home-manager.enable = true;
          # Migrate gradually: enable programs.zsh / programs.git / programs.starship
          # here and remove the matching files from stow once verified.
        })
      ];
    };

    darwinConfigurations.${username} = nix-darwin.lib.darwinSystem {
      inherit system;
      modules = [
        ({ pkgs, ... }: {
          # Determinate Nix manages the Nix daemon + flake settings itself, so
          # opt nix-darwin out of touching them. Flakes / nix-command are
          # already enabled by Determinate's installer.
          nix.enable = false;
          nixpkgs.config.allowUnfree = true;

          # Don't build the offline HTML manual. nix-darwin's manual builder
          # hardcodes `nixos-render-docs manual html --toc-depth`, which
          # nixpkgs-unstable (2026-07 onward) removed in favour of --sidebar-depth,
          # so the build fails the switch until upstream nix-darwin catches up.
          # `doc.enable` drops it from our own system-path; the uninstaller app
          # embeds a defaults-built darwin-system that rebuilds the same manual,
          # so it has to go too. man pages / info / package doc outputs are
          # unaffected, and `darwin-rebuild`/the flake still uninstall fine.
          documentation.doc.enable = false;
          system.tools.darwin-uninstaller.enable = false;

          # The user nix-darwin manages on this Mac
          system.primaryUser = username;
          users.users.${username} = {
            name = username;
            home = "/Users/${username}";
          };

          # zsh/conf.d runs its own cached compinit and starship draws the prompt.
          # The defaults put a second, uncached compinit and `prompt suse` in
          # /etc/zshrc, about 35 ms of every shell start (163 -> 129 ms).
          programs.zsh.enableGlobalCompInit = false;
          programs.zsh.promptInit = "";

          # Tiny system-level package set. Most software comes via Homebrew
          # below; only put things here that you want present even before brew
          # bootstraps.
          environment.systemPackages = with pkgs; [ vim git ];

          # macOS preferences
          system.defaults = {
            dock.autohide = true;
            dock.show-recents = false;
            dock.mineffect = "scale";
            NSGlobalDomain.KeyRepeat = 2;
            NSGlobalDomain.InitialKeyRepeat = 15;
            NSGlobalDomain.AppleShowAllExtensions = true;
            NSGlobalDomain.AppleInterfaceStyle = "Dark";
            NSGlobalDomain.AppleICUForce24HourTime = true;
            # Stop macOS from autocorrecting / capitalising code-y text.
            NSGlobalDomain.NSAutomaticSpellingCorrectionEnabled = false;
            NSGlobalDomain.NSAutomaticCapitalizationEnabled = false;
            NSGlobalDomain.NSAutomaticDashSubstitutionEnabled = false;
            NSGlobalDomain.NSAutomaticQuoteSubstitutionEnabled = false;
            NSGlobalDomain.NSAutomaticPeriodSubstitutionEnabled = false;
            # Disable press-and-hold accent menu so key repeat works in every app.
            NSGlobalDomain.ApplePressAndHoldEnabled = false;
            finder.AppleShowAllFiles = true;
            finder.FXPreferredViewStyle = "Nlsv";
            finder.ShowPathbar = true;
            finder.ShowStatusBar = true;
            screencapture.location = "~/Downloads";
            screencapture.type = "png";
            screencapture.disable-shadow = true;
            loginwindow.GuestEnabled = false;
          };

          # Declarative Homebrew. nix-darwin keeps brew in sync with this list
          # on every `darwin-rebuild switch`. This list mirrors `brew leaves` /
          # `brew list --cask` / `mas list` on the live machine, so a fresh Mac
          # reconciles to the same set. `cleanup = "zap"` removes anything not
          # listed - keep that off ("none") until you're ready to let the flake
          # be the sole authority, otherwise it will uninstall packages.
          homebrew = {
            enable = true;
            onActivation = {
              autoUpdate = false;
              upgrade = false;
              cleanup = "none";
              # Activation runs `brew bundle` through
              # `sudo --preserve-env=PATH --user=... --set-home env`, so NOTHING
              # from the interactive shell (zsh/conf.d/00-env.zsh) reaches it.
              # Every HOMEBREW_* knob brew needs here has to be re-declared.
              extraEnv = {
                HOMEBREW_NO_ANALYTICS = "1";
                HOMEBREW_NO_ENV_HINTS = "1";
              } // masSkip // askpassEnv;
            };
            # External taps referenced by the brews / casks below.
            taps = [
              "anomalyco/tap"        # opencode
              "charmbracelet/tap"    # crush
              "hashicorp/tap"        # terraform
              "kanywst/tap"          # own tools: mcp-opa-authz, wtfi*, y509, prpr, ...
              "ory/tap"              # ory cli
              "oven-sh/bun"          # bun
              "tursodatabase/tap"    # turso
            ];
            brews = [
              # homebrew/core (bare name resolves against core)
              "actionlint"
              "age"
              "ansible"
              "ast-grep"
              "atuin"
              "awscli"
              "bat"
              "binwalk"
              "btop"
              "caddy"
              "carapace"
              "cmake"
              "codespell"
              "coreutils"     # `timeout`, which bin/bump's step watchdog needs
              "cosign"
              "d2"
              "diffoscope"
              # Structural (tree-sitter) diff. Complements git-delta rather than
              # replacing it: delta highlights syntax in a line diff, difftastic
              # ignores reformatting/reindentation. Reading only — it can't emit
              # an applyable patch, so `git diff` stays delta's.
              "difftastic"
              "direnv"
              "dust"
              "envoy"
              "exiftool"
              "eza"
              "fd"
              "ffmpeg"
              "flock"
              "foremost"
              "fswatch"
              "fzf"
              "fzf-tab"
              "gh"
              "ghq"
              "gifsicle"
              "git"
              "git-delta"
              "git-filter-repo"
              "gitleaks"
              "glab"
              "glow"
              "go"
              "golangci-lint"
              "goreleaser"
              "grpcurl"
              "grype"
              "gum"
              "helm"
              # Wired by zsh/conf.d/35-herdr.zsh. Was hand-installed from core and
              # never declared, so a fresh Mac got the aliases but not the binary.
              "herdr"
              "hubble"
              "hyperfine"
              "imagemagick"
              "istioctl"
              "jj"
              # lazygit for jj. The obvious alternative, lazyjj, is effectively
              # stopped (last release 2025-09-10, last commit 2026-03-02) while
              # jjui ships monthly. Needs jj >= 0.37.
              "jjui"
              # Replaces jqp, whose default branch last moved 2025-09-28. jnv
              # embeds jaq so it needs no external jq.
              "jnv"
              "jq"
              "k9s"
              "kind"
              "krew"
              "kubebuilder"
              "kubecolor"
              "kubectx"
              "kubernetes-cli"
              "kustomize"
              "lazydocker"
              "lazygit"
              "lefthook"
              "lima"
              "lychee"
              "mas"
              "maven"
              "mcp-publisher"
              "mise"
              "mkp224o"
              "mysql"
              "nginx"
              "node"
              "node_exporter"
              "onefetch"
              "opa"
              "openblas"
              "openjdk@17"
              "openjdk@21"
              "opentofu"
              "operator-sdk"
              "osv-scanner"
              "php"
              "pillow"
              "plantuml"
              "pngcheck"
              "pngquant"
              "podman"
              "podman-compose"
              "poppler"
              "procs"
              "prometheus"
              "protobuf"
              "protoc-gen-go"
              "protoc-gen-go-grpc"
              "python@3.11"
              "qemu"
              "ripgrep"
              "ruby"
              "rustup"
              "sd"
              "shellcheck"
              "starship"
              "step"
              "stow"
              "syft"
              "terminal-notifier"   # herdr's toasts go through it when present
              "tlrc"
              "tmux"
              "tokei"
              "tor"
              "traefik"
              "tree"
              "unar"
              "unzip"
              "uv"
              "vhs"
              "vegeta"
              "vexctl"
              "wget"
              # On trial (2026-10): "why is this running" for a PID/port/service.
              # Stars far outrun installs, so drop it if it stays unused.
              "witr"
              # On trial (2026-10): `wt` wraps git worktree for running several
              # agents side by side. Overlaps `jj workspace` in jj-first repos.
              "worktrunk"
              "xh"
              "yamllint"
              "yazi"
              "yq"
              "zig"
              "zizmor"        # GitHub Actions security lint, see lefthook.yml
              "zoxide"
              "zsh-autosuggestions"
              "zsh-syntax-highlighting"
              "zstd"
              # third-party taps (tap declared above)
              # Stay on the tap: it ships upstream's published release binaries
              # (v1.18.x). homebrew/core's `opencode` builds the unreleased v2.0.x
              # tags from source instead (checked 2026-10-05).
              "anomalyco/tap/opencode"
              "charmbracelet/tap/crush"
              "hashicorp/tap/terraform"
              "kanywst/tap/mcp-opa-authz"
              "kanywst/tap/wtfi2"
              "kanywst/tap/wtfi3"
              "ory/tap/cli"
              "oven-sh/bun/bun"
              "tursodatabase/tap/turso"
            ];
            casks = [
              # No "claude-code": Claude Code comes from its native installer
              # (~/.local/bin/claude, self-updating). The cask shipped alongside
              # it lagged behind and lost the PATH race anyway.
              "blender"
              "codex"
              "copilot-cli"
              "font-hack-nerd-font"
              "ghostty"
              "karabiner-elements"
              "multipass"
              # third-party taps. All own tools; the ones above y509 were installed
              # and trusted by hand but never declared, so a fresh Mac lost them.
              "kanywst/tap/agentroi"
              "kanywst/tap/kwangmyong"
              "kanywst/tap/onyou"
              "kanywst/tap/prpr"
              "kanywst/tap/respell"
              "kanywst/tap/y509"
            ];
            # App Store apps (needs `mas`, declared above). Declared in the `let`
            # above so `masSkip` can derive the skip list from the same ids.
            inherit masApps;
          };

          system.stateVersion = 6;
        })
      ];
    };
  };
}
