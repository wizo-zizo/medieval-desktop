#!/usr/bin/env bash
# Brings Scriptorium up to date: fetches what is new, installs it over what you have, and reloads the desktop.
# The look you have switched on stays as it is (borders, light or dark, vellum or Marian, seasons).
#
#   scriptorium-update                 after the first install, from anywhere
#   ./update.sh                        from the folder of the repository
#   curl -fsSL https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/main/update.sh | bash
#
#   --no-restart     don't reload the desktop; the new widgets show after you log in again
#   any other option is passed to install.sh (--marian, --dark, --lent, --requiem, --seasons ...)
set -euo pipefail
main=medieval-desktop                      # the repository this copy of the script belongs to
src="${SCRIPTORIUM_SRC:-$HOME/.local/src}"; from="${SCRIPTORIUM_FROM:-https://github.com/wizo-zizo}"
restart=1 pass=()
for a in "$@"; do case "$a" in --no-restart) restart=0;; -h|--help) sed -n '2,11p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0;; *) pass+=("$a");; esac; done
command -v git >/dev/null 2>&1 || { echo "git is needed." >&2; exit 1; }
# read to the end before anything runs: the installer replaces this very file
{
mkdir -p "$src"
# this repository always; the other one only if you have it
for repo in medieval-desktop canonical-hours; do
  d="$src/$repo"
  if [[ -d "$d/.git" ]]; then
    before="$(git -C "$d" rev-parse --short HEAD)"
    git -C "$d" pull --ff-only --quiet origin main || { echo "$repo: could not update $d. If you changed files there, put them aside (git -C $d stash) and run this again." >&2; exit 1; }
    after="$(git -C "$d" rev-parse --short HEAD)"; if [[ "$before" == "$after" ]]; then echo "$repo: already up to date ($after)"; else echo "$repo: $before -> $after"; fi
  elif [[ "$repo" == "$main" ]]; then echo "$repo: fetching into $d"; git clone --quiet --depth 1 "$from/$repo" "$d"
  else continue; fi
  if [[ "$repo" == medieval-desktop ]]; then "$d/install.sh" ${pass[@]+"${pass[@]}"}; else "$d/install.sh"; fi | grep -v "^To load the new ones\|^Updated\. Your desktop\|^$" || true
done
(( restart )) || { echo "Done. Log out and in to see the new widgets."; exit 0; }
# the desktop keeps the widgets it loaded at login, so it is started again; your windows stay open
if pgrep -x plasmashell >/dev/null 2>&1; then
  if systemctl --user is-active --quiet plasma-plasmashell.service 2>/dev/null; then systemctl --user restart plasma-plasmashell.service
  else (kquitapp6 plasmashell >/dev/null 2>&1 || pkill -x plasmashell || true; sleep 1; setsid plasmashell >/dev/null 2>&1 &) fi
  echo "Done. Plasma has been reloaded."
elif pgrep -x cinnamon >/dev/null 2>&1; then
  # the same restart as Alt+F2, r: Cinnamon starts itself again in place
  gdbus call --session --dest org.Cinnamon --object-path /org/Cinnamon --method org.Cinnamon.RestartCinnamon false >/dev/null 2>&1 || (setsid cinnamon --replace >/dev/null 2>&1 &)
  echo "Done. Cinnamon has been reloaded."
else echo "Done."; fi
exit 0
}
