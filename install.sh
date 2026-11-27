#!/usr/bin/env bash
# csb installer. Safe to re-run: re-running is also how you update.
#   curl -fsSL https://raw.githubusercontent.com/lennca/csb/main/install.sh | bash
set -euo pipefail

BASE_URL="${CSB_BASE_URL:-https://raw.githubusercontent.com/lennca/csb/main}"
BIN_DIR="$HOME/.local/bin"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/csb"
SBX_DOCS="https://docs.docker.com/ai/sandboxes/install/"

say() { echo "csb-install: $*"; }
die() { echo "csb-install: $*" >&2; exit 1; }
confirm() { local r; read -r -p "$1 [y/N] " r </dev/tty; [[ "$r" =~ ^[Yy]$ ]]; }
is_apt() { command -v apt-get >/dev/null; }

# --- prerequisites -----------------------------------------------------------
if ! command -v sbx >/dev/null; then
  if is_apt; then
    say "sbx (Docker Sandboxes) is not installed."
    if confirm "Install it now with sudo (adds Docker's apt repo, installs docker-sbx)?"; then
      curl -fsSL https://get.docker.com | sudo REPO_ONLY=1 sh
      sudo apt install -y docker-sbx
    else
      die "sbx is required. See $SBX_DOCS"
    fi
  else
    die "sbx is required and I can only install it on apt-based systems. See $SBX_DOCS"
  fi
fi

if ! command -v gh >/dev/null; then
  if is_apt; then
    say "gh (GitHub CLI) is not installed."
    if confirm "Install it now with sudo (apt install gh)?"; then
      sudo apt install -y gh
    else
      die "gh is required. See https://cli.github.com/"
    fi
  else
    die "gh is required. See https://cli.github.com/"
  fi
fi

# --- files -------------------------------------------------------------------
mkdir -p "$BIN_DIR" "$CONFIG_DIR"
src_dir=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "$(dirname "${BASH_SOURCE[0]}")/csb" ]]; then
  src_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi
fetch() { # fetch <name> <dest>
  if [[ -n "$src_dir" ]]; then cp "$src_dir/$1" "$2"; else curl -fsSL "$BASE_URL/$1" -o "$2"; fi
}
fetch csb "$BIN_DIR/csb"
chmod +x "$BIN_DIR/csb"
fetch settings.json "$CONFIG_DIR/settings.json"
say "installed $BIN_DIR/csb and $CONFIG_DIR/settings.json"

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) say "note: $BIN_DIR is not on your PATH; add it to your shell profile." ;;
esac

# --- GitHub secret (host proxy injects the token; sandbox never sees it) -------
if gh auth status >/dev/null 2>&1; then
  if sbx secret set github --command 'gh auth token'; then
    say "GitHub secret set."
  else
    say "could not set the GitHub secret. Run 'sbx login' first, then:"
    say "  sbx secret set github --command 'gh auth token'"
  fi
else
  say "gh is not logged in. Then run:"
  say "  gh auth login"
  say "  sbx secret set github --command 'gh auth token'"
fi

cat <<'EOF'

Next steps (the installer does not do these for you):
  1. sbx login                 (opens a browser; skip if already done)
  2. Make sure your user can use KVM (see the sbx install docs)
  3. cd into a repo and run:   csb
     On first run, type /login inside Claude to sign in.
EOF
