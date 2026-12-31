#!/usr/bin/env bash
# Installs Scriptorium in one step: fetches the repository into ~/.local/src and switches the look on.
#
#   curl -fsSL https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/main/get.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/main/get.sh | bash -s -- --marian --dark
#
# Options are those of install.sh; --apply is added for you. Everything goes into your home folder and no root is needed.
# To look before you run it: read this file and install.sh in the repository. To remove it all: ~/.local/src/medieval-desktop/install.sh --uninstall
set -euo pipefail
src="${SCRIPTORIUM_SRC:-$HOME/.local/src}"; d="$src/medieval-desktop"; from="${SCRIPTORIUM_FROM:-https://github.com/wizo-zizo}"
for c in git python3; do command -v $c >/dev/null 2>&1 || { echo "$c is needed. Install it with your package manager and run this again." >&2; exit 1; }; done
mkdir -p "$src"
if [[ -d "$d/.git" ]]; then git -C "$d" pull --ff-only --quiet; else echo "Fetching Scriptorium into $d (about 130 MB with the wallpapers)"; git clone --quiet --depth 1 "$from/medieval-desktop" "$d"; fi
"$d/install.sh" --apply "$@"
echo; echo "To update later: scriptorium-update      To remove: $d/install.sh --uninstall"
echo "The boot menu is separate and needs your password: open Scriptorium in the menu, page Desk, or run: sudo bash $d/boot/boot.sh"
