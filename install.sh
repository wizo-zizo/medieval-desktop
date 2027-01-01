#!/usr/bin/env bash
# Scriptorium installer. Writes only inside your home folder; no root needed.
#
#   ./install.sh                  install the files; a look that is already switched on is kept and brought up to date
#   ./install.sh --apply          install and switch the look on (engraved borders)
#   ./install.sh --apply --plain  the same with thin double-rule borders
#   ./install.sh --apply --dark   the same in bone on black; switch later with: scriptorium toggle
#   ./install.sh --apply --marian the blue theme, lapis and gold; switch later with: scriptorium marian, scriptorium vellum
#   ./install.sh --apply --lent   violet and ashes, with a wallpaper to match; switch later with: scriptorium lent
#   ./install.sh --apply --requiem   black and silver, with a wallpaper to match; switch later with: scriptorium requiem
#   ./install.sh --apply --keep-fonts   leave the desktop's own letters as they are (otherwise menus and notifications are set in Garamond)
#   ./install.sh --compact        engraved borders at two-thirds size (add --apply to switch on)
#   ./install.sh --angelus        a notification at 6, 12 and 18 o'clock
#   ./install.sh --bells [FILE]   three strokes of Notre-Dame's great bell when you log in, or your own sound file
#   ./install.sh --wallpapers     fetch all the wallpapers now (120 MB); otherwise each is fetched when you choose it
#   ./install.sh --accent         KDE: accent colour follows the liturgical day
#   ./install.sh --seasons        borders, panel, accent and wallpaper follow the liturgical year (add --apply the first time)
#   ./install.sh --uninstall      remove everything and restore the previous look
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
data="${XDG_DATA_HOME:-$HOME/.local/share}"; conf="${XDG_CONFIG_HOME:-$HOME/.config}"; bin="$HOME/.local/bin"
state="${XDG_STATE_HOME:-$HOME/.local/state}/scriptorium"
apply=0 plain=0 compact=0 angelus=0 accent=0 walls=0 dark=0 light=0 vellum=0 fonts=1 seasons=0 marian=0 lent=0 requiem=0 bells="" want=0 remove=0
for a in "$@"; do
  if (( want )); then want=0; if [[ "$a" != --* ]]; then bells="$a"; continue; fi; fi
  case "$a" in
  --bells) want=1; bells="$here/sounds/notre-dame-emmanuel.oga";; --bells=*) bells="${a#*=}";;
  --apply) apply=1;; --plain) plain=1;; --compact) compact=1;; --angelus) angelus=1;; --accent) accent=1;; --wallpapers) walls=1;; --no-wallpapers) walls=0;; --dark) dark=1;; --light) light=1;; --marian) marian=1;; --lent) lent=1;; --requiem) requiem=1;; --vellum) vellum=1;; --keep-fonts) fonts=0;; --seasons) seasons=1;; --uninstall) remove=1;;
  -h|--help) sed -n '2,19p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0;; *) echo "Unknown option: $a (try --help)" >&2; exit 2;; esac; done
if [[ -n "$bells" && ! -f "$bells" ]]; then echo "--bells: no such file: $bells" >&2; exit 2; fi
say() { printf '  %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }
first() { local c; for c in "$@"; do have "$c" && { echo "$c"; return; }; done; return 1; }
have python3 || { echo "python3 is needed." >&2; exit 1; }

kde=0 cinnamon=0
case "${XDG_CURRENT_DESKTOP:-}" in *KDE*) kde=1;; *Cinnamon*) cinnamon=1;; esac
if (( ! kde && ! cinnamon )); then
  first kwin_wayland kwin_x11 plasmashell >/dev/null && kde=1
  first cinnamon muffin >/dev/null && cinnamon=1
fi

deco=(--file kwinrc --group org.kde.kdecoration2)
kw() { local c; c="$(first kwriteconfig6 kwriteconfig5)" && "$c" "$@"; }
kr() { local c; c="$(first kreadconfig6 kreadconfig5)" && "$c" "$@"; }
kreload() { local q; q="$(first qdbus6 qdbus-qt6 qdbus)" && "$q" org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
  have dbus-send && dbus-send --session --type=signal /KDEPlatformTheme org.kde.KDEPlatformTheme.refreshFonts >/dev/null 2>&1 || true; }
CI=org.cinnamon.desktop.interface; CW=org.cinnamon.desktop.wm.preferences; CT=org.cinnamon.theme
gget() { gsettings get "$1" "$2" 2>/dev/null | sed "s/^'//; s/'$//"; }
NK=(--file plasma_workspace.notifyrc --group Event/startkde); CS=org.cinnamon.sounds
# windows, Alt+Tab and the login of KDE: file, group, key, value
MOTION=("kwinrc Plugins scriptorium_leavesEnabled true" "kwinrc Plugins scaleEnabled false" "kwinrc Plugins glideEnabled false" "kwinrc Plugins fadeEnabled false" "kwinrc Plugins fadingpopupsEnabled false" "kwinrc Plugins slidingpopupsEnabled false" "kwinrc Plugins squashEnabled false" "kwinrc Plugins magiclampEnabled false" "kwinrc Plugins slideEnabled false" "kwinrc Plugins fadedesktopEnabled false" "ksplashrc KSplash Engine KSplashQML" "ksplashrc KSplash Theme org.scriptorium.splash")
extension() {   # extension on|off: the movements of Cinnamon, in the list of what is switched on
  python3 - "$1" <<'PY' || true
import ast, re, subprocess, sys
K = ("org.cinnamon", "enabled-extensions"); U = "motus@scriptorium"
r = subprocess.run(("gsettings", "get", *K), capture_output=True, text=True)
if r.returncode == 0:
    was = ast.literal_eval(re.sub(r"^@as ", "", r.stdout.strip())); now = [x for x in was if x != U] + ([U] if sys.argv[1] == "on" else [])
    if now != was: subprocess.run(("gsettings", "set", *K, str(now)))
PY
}
launcher_key() {   # launcher_key on|off: Alt+Space opens the launcher. Cinnamon has the window menu on it and KDE has KRunner, which keeps Alt+F2
  python3 - "$1" "$bin/scriptorium-rofi" "$state" "$data" "$conf" "$cinnamon" "$kde" <<'PY' || true
import ast, json, os, re, shutil, subprocess, sys
on, cmd, state, data, conf = sys.argv[1] == "on", *sys.argv[2:6]; cinnamon, kde = (x == "1" for x in sys.argv[6:8])
def run(*a):
    try: r = subprocess.run(a, capture_output=True, text=True, timeout=20)
    except (OSError, subprocess.TimeoutExpired): return None
    return r.stdout.strip() if r.returncode == 0 else None
def lst(s): return ast.literal_eval(re.sub(r"^@as ", "", s)) if s else []
def saved(n):
    try:
        with open(os.path.join(state, n)) as f: return json.load(f)
    except (OSError, ValueError): return None
def save(n, v):
    with open(os.path.join(state, n), "w") as f: json.dump(v, f)
def drop(n): os.path.exists(os.path.join(state, n)) and os.remove(os.path.join(state, n))
K, WM, KEY = "org.cinnamon.desktop.keybindings", "org.cinnamon.desktop.keybindings.wm", "activate-window-menu"
at = lambda i: f"{K}.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings/{i}/"
if (cinnamon or saved("key-cinnamon")) and shutil.which("gsettings") and run("gsettings", "get", K, "custom-list") is not None:
    had, now = saved("key-cinnamon"), lst(run("gsettings", "get", K, "custom-list"))
    if on and had is None:      # once: a key changed later in the keyboard settings stays changed
        i = next(f"custom{n}" for n in range(999) if f"custom{n}" not in now); menu = lst(run("gsettings", "get", WM, KEY))
        for k, v in (("name", "Scriptorium"), ("command", cmd), ("binding", "['<Alt>space']")): run("gsettings", "set", at(i), k, v)
        run("gsettings", "set", WM, KEY, str([x for x in menu if x.lower() != "<alt>space"]) if any(x.lower() != "<alt>space" for x in menu) else "[]"); run("gsettings", "set", K, "custom-list", str(now + [i])); save("key-cinnamon", {"id": i, "menu": menu})
    elif not on and had:
        run("gsettings", "set", K, "custom-list", str([x for x in now if x != had["id"]]) if now != [had["id"]] else "[]"); run("gsettings", "reset-recursively", at(had["id"])); run("gsettings", "set", WM, KEY, str(had["menu"]) if had["menu"] else "[]"); drop("key-cinnamon")
if kde or saved("key-kde"):
    kw, kr = (shutil.which(x + "6") or shutil.which(x + "5") for x in ("kwriteconfig", "kreadconfig")); had = saved("key-kde"); ME, KR = "scriptorium-rofi.desktop", "org.kde.krunner.desktop"; ALT, F2, FIND = 0x08000020, 0x09000031, 0x01000092
    def live(app, name, keys):      # the running session
        G = ("gdbus", "call", "--session", "--dest", "org.kde.kglobalaccel", "--object-path", "/kglobalaccel", "--method", "org.kde.KGlobalAccel."); G, M = G[:-1], G[-1]; act = str([app, "_launch", name, name])
        if app == ME: run(*G, M + "doRegister", act)
        return run(*G, M + "setForeignShortcut", act, "@ai " + str(keys))
    def keep(app, v): kw and run(kw, "--file", "kglobalshortcutsrc", "--group", "services", "--group", app, "--key", "_launch", *([v] if v else ["--delete", ""]))
    if on and had is None:
        was = kr and run(kr, "--file", "kglobalshortcutsrc", "--group", "services", "--group", KR, "--key", "_launch"); save("key-kde", {"krunner": was or ""})
        keep(KR, "Alt+F2\tSearch"); keep(ME, "Alt+Space"); live(KR, "KRunner", [F2, FIND]); live(ME, "Scriptorium", [ALT])
    elif not on and had: run("gdbus", "call", "--session", "--dest", "org.kde.kglobalaccel", "--object-path", "/kglobalaccel", "--method", "org.kde.KGlobalAccel.unregister", ME, "_launch"); keep(ME, None); keep(KR, had["krunner"]); live(KR, "KRunner", [ALT, F2, FIND]); drop("key-kde")
PY
}
relock() {   # the lock screen of Cinnamon runs from login on and keeps the theme files it read then: start it again, unless the screen is locked
  if have cinnamon-screensaver-command && [[ "$(gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus --method org.freedesktop.DBus.NameHasOwner org.cinnamon.ScreenSaver 2>/dev/null)" == "(true,)" ]] && [[ "$(gdbus call --session --dest org.cinnamon.ScreenSaver --object-path /org/cinnamon/ScreenSaver --method org.cinnamon.ScreenSaver.GetActive 2>/dev/null)" == "(false,)" ]]; then
    cinnamon-screensaver-command --exit >/dev/null 2>&1 || true; sleep 1; (setsid cinnamon-screensaver </dev/null >/dev/null 2>&1 &); fi; }
timer_off() { have systemctl && systemctl --user disable --now "$1.timer" >/dev/null 2>&1 || true; rm -f "$conf/systemd/user/$1".{timer,service}; }

if (( remove )); then
  [[ -x "$bin/scriptorium" ]] && "$bin/scriptorium" seasons off >/dev/null 2>&1 || true
  "$bin/scriptorium" wallpaper --first >/dev/null 2>&1 || true      # the wallpaper from before
  launcher_key off
  hung=""; if [[ "$(gget org.cinnamon.desktop.background picture-uri)" == *wallpapers/scriptorium/* ]] || grep -qs "wallpapers/scriptorium/" "$conf/plasma-org.kde.plasma.desktop-appletsrc"; then hung=1; fi
  if [[ -f "$state/cinnamon" ]] && have gsettings; then
    while IFS=$'\t' read -r s k v; do gsettings set "$s" "$k" "$v" || true; done < "$state/cinnamon"; fi
  if [[ -f "$state/portal" ]] && have gsettings; then gsettings set org.x.apps.portal color-scheme "$(cat "$state/portal")" 2>/dev/null || true; fi
  if [[ -f "$state/kde" ]]; then
    while IFS=$'\t' read -r k v; do kw "${deco[@]}" --key "$k" "$v" || true; done < "$state/kde"
    if [[ -f "$state/kde-accent" ]]; then for k in AccentColor LastUsedCustomAccentColor; do kw --file kdeglobals --group General --key $k --delete "" || true; done; fi
    [[ -f "$state/kde-colors" ]] && have plasma-apply-colorscheme && plasma-apply-colorscheme "$(cat "$state/kde-colors")" >/dev/null 2>&1 || true
    [[ -f "$state/kde-cursor" ]] && have plasma-apply-cursortheme && plasma-apply-cursortheme "$(cat "$state/kde-cursor")" >/dev/null 2>&1 || true
    if grep -q "#" "$state/kde-accent" 2>/dev/null && have plasma-apply-colorscheme; then c="$(cat "$state/kde-accent")"; kw --file kdeglobals --group General --key AccentColor "$((16#${c:1:2})),$((16#${c:3:2})),$((16#${c:5:2}))" || true; plasma-apply-colorscheme --accent-color "$c" >/dev/null 2>&1 || true; fi
    if [[ -f "$state/kde-font" ]]; then f="$(cat "$state/kde-font")"; if [[ -n "$f" ]]; then kw --file kdeglobals --group WM --key activeFont "$f"; else kw --file kdeglobals --group WM --key activeFont --delete ""; fi || true; fi
    if [[ -f "$state/kde-extra" ]]; then GR=(--file kscreenlockerrc --group Greeter)
      while IFS=$'\t' read -r k v; do case "$k" in
        style) if have plasma-apply-desktoptheme; then plasma-apply-desktoptheme "$v" >/dev/null 2>&1 || true; else kw --file plasmarc --group Theme --key name "$v" || true; fi;;
        icons) kw --file kdeglobals --group Icons --key Theme "$v" || true;; lock) kw "${GR[@]}" --key WallpaperPlugin "$v" || true;; clock) kw "${GR[@]}" --group LnF --group General --key alwaysShowClock "$v" || true;; esac; done < "$state/kde-extra"
      kw "${GR[@]}" --group Wallpaper --group org.scriptorium.lock --group General --key Image --delete "" || true; fi
    if [[ -f "$state/kde-letters" ]]; then while IFS=$'\t' read -r k v; do if [[ -n "$v" ]]; then kw --file kdeglobals --group General --key "$k" "$v"; else kw --file kdeglobals --group General --key "$k" --delete ""; fi || true; done < "$state/kde-letters"; fi
    if [[ -f "$state/kde-motion" ]]; then while IFS=$'\t' read -r x v; do read -r f g k <<< "$x"; if [[ -n "$v" ]]; then kw --file "$f" --group "$g" --key "$k" "$v"; else kw --file "$f" --group "$g" --key "$k" --delete ""; fi || true; done < "$state/kde-motion"; kw --file kwinrc --group Effect-scriptorium_leaves --key Paper --delete "" || true; fi
    kreload; fi
  if [[ -f "$state/cinnamon-letters" ]] && have gsettings; then while IFS=$'\t' read -r s k v; do gsettings set "$s" "$k" "$v" 2>/dev/null || true; done < "$state/cinnamon-letters"; fi
  if [[ -f "$state/cinnamon-lock" ]] && have gsettings; then while IFS=$'\t' read -r s k v; do gsettings set "$s" "$k" "$v" 2>/dev/null || true; done < "$state/cinnamon-lock"; fi
  if [[ -f "$state/cinnamon-extra" ]] && have gsettings; then while IFS=$'\t' read -r s k v; do gsettings set "$s" "$k" "$v" 2>/dev/null || true; done < "$state/cinnamon-extra"; fi
  if [[ -f "$state/cinnamon-motion" ]] && have gsettings; then while IFS=$'\t' read -r s k v; do gsettings set "$s" "$k" "$v" 2>/dev/null || true; done < "$state/cinnamon-motion"; fi
  if grep -qs "added by Scriptorium" "$conf/gtk-4.0/gtk.css"; then rm -f "$conf/gtk-4.0/gtk.css"; fi
  rm -f "$conf"/nvim/colors/scriptorium-*.lua "$conf"/btop/themes/scriptorium-*.theme "$conf"/ghostty/themes/scriptorium-*; rm -rf "$HOME/.vscode/extensions/scriptorium.scriptorium-1.0.0" "$HOME/.vscode-oss/extensions/scriptorium.scriptorium-1.0.0"
  rm -rf "$data"/icons/Scriptorium{,-Marian,-Lent,-Requiem}{,-Dark} "$data"/plasma/desktoptheme/Scriptorium{,-Marian,-Lent,-Requiem}{,-Dark} "$data/plasma/wallpapers/org.scriptorium.lock" "$data/plasma/look-and-feel/org.scriptorium.splash" "$data"/kwin{,-wayland,-x11}/effects/scriptorium_leaves "$data"/kwin{,-wayland,-x11}/tabbox/scriptorium_codex "$data"/aurorae/themes/Scriptorium{,-Engraved,-Engraved-Compact}-{Marian,Lent,Requiem}{,-Dark} "$HOME"/.themes/Scriptorium{,-Engraved,-Engraved-Compact}-{Marian,Lent,Requiem}{,-Dark}
  if [[ -f "$state/bells-cinnamon" ]] && have gsettings; then while IFS=$'\t' read -r k v; do gsettings set $CS "$k" "$v" || true; done < "$state/bells-cinnamon"; fi
  if [[ -f "$state/bells-kde" ]]; then while IFS=$'\t' read -r k v; do if [[ -n "$v" ]]; then kw "${NK[@]}" --key "$k" "$v"; else kw "${NK[@]}" --key "$k" --delete ""; fi || true; done < "$state/bells-kde"; fi
  if have gsettings; then extension off; fi
  timer_off scriptorium-angelus; timer_off scriptorium-accent
  rm -rf "$data"/aurorae/themes/Scriptorium{,-Engraved,-Engraved-Compact}{,-Dark} "$HOME"/.themes/Scriptorium{,-Engraved,-Engraved-Compact}{,-Dark} "$HOME/.icons/Scriptorium-Quill" \
         "$data"/plasma/plasmoids/org.scriptorium.{horae,clock,spotify,biblia,tempestas,marginalia} "$data"/cinnamon/desklets/{horae,clock,spotify,biblia,tempestas,marginalia}@scriptorium "$data"/color-schemes/Scriptorium{,-Marian,-Lent,-Requiem}{,-Dark}.colors "$data/applications/scriptorium-toggle.desktop" \
         "$data"/konsole/Scriptorium{,-Marian,-Lent,-Requiem}{,-Dark}.colorscheme "$data"/icons/hicolor/scalable/apps/scriptorium{,-symbolic}.svg "$data/fonts/scriptorium" "$data/scriptorium" "$data/sounds/scriptorium-login.oga" "$data/sounds/scriptorium-login.wav" "$bin/horae" "$bin/horae-reader" "$bin/biblia" "$bin/tempestas" "$bin/titivillus" "$bin/scriptorium" "$bin/scriptorium-window" "$data/applications/scriptorium.desktop" "$bin/scriptorium-update" "$bin/scriptorium-rofi" "$data/applications/scriptorium-rofi.desktop" "$data/cinnamon/extensions/motus@scriptorium" "$state"
  have fc-cache && fc-cache "$data/fonts" >/dev/null 2>&1 || true
  if [[ -n "$hung" ]]; then echo "The wallpapers stay in $data/wallpapers/scriptorium, as one of them hangs on your desktop."; else rm -rf "$data/wallpapers/scriptorium"; fi
  echo "Scriptorium removed. Your settings in $conf/scriptorium were left alone."; exit 0
fi

put() { rm -rf "$2"; mkdir -p "$(dirname "$2")"; cp -r "$1" "$2"; }          # replace a folder whole
share() { rm -rf "$2"; mkdir -p "$(dirname "$2")"; cp -rl "$1" "$2" 2>/dev/null || { rm -rf "$2"; cp -r "$1" "$2"; }; }      # the same for pictures and texts: not a copy but the very files of the repository, where both are on one disk
old=0; [[ -d "$data/plasma/plasmoids/org.scriptorium.horae" || -d "$data/cinnamon/desklets/horae@scriptorium" ]] && old=1
echo "Scriptorium"
mkdir -p "$state" "$bin" "$data/scriptorium" "$data/fonts/scriptorium" "$HOME/.icons"
cp "$here"/fonts/*.otf "$data/fonts/scriptorium/"; python3 "$here/fonts/tinge.py" "$here/fonts" "$data/fonts/scriptorium"; have fc-cache && fc-cache "$data/fonts" >/dev/null 2>&1 || true
for f in "$here"/data/*.db; do share "$f" "$data/scriptorium/${f##*/}"; done; cp "$here"/data/*.{json,txt} "$here"/terminal/cross.txt "$here"/terminal/prompt.* "$here"/terminal/fastfetch.jsonc "$here"/terminal/kitty-*.conf "$data/scriptorium/"; rm -f "$data/scriptorium/kitty-tenebrae.conf"
share "$here/borders/dyes" "$data/scriptorium/dyes"; share "$here/plasma/plates" "$data/scriptorium/plates"
# the marginalia of earlier versions are gone, on the desktop too
if [[ -d "$data/plasma/plasmoids/org.scriptorium.marginalia" ]]; then
  q="$(first qdbus6 qdbus-qt6 qdbus || true)"; [[ -z "$q" ]] || "$q" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'desktops().concat(panels()).forEach(c => c.widgets("org.scriptorium.marginalia").forEach(w => w.remove()))' >/dev/null 2>&1 || true; fi
rm -rf "$data/plasma/plasmoids/org.scriptorium.marginalia" "$data/scriptorium/marginalia"; rmdir "$conf/scriptorium/marginalia" 2>/dev/null || true
rm -rf "$data"/aurorae/themes/Scriptorium*-{White,Red,Green,Purple,Rose,Black}{,-Dark} "$HOME"/.themes/Scriptorium*-{White,Red,Green,Purple,Rose,Black}{,-Dark}      # made again below, from the new files
install -m755 "$here"/bin/{horae,horae-reader,biblia,tempestas,titivillus,scriptorium,scriptorium-window,scriptorium-rofi} "$bin/"; install -m755 "$here/update.sh" "$bin/scriptorium-update"
[[ -f "$data/scriptorium/kitty.conf" ]] || cp "$here/terminal/kitty-vellum.conf" "$data/scriptorium/kitty.conf"
mkdir -p "$data/applications"; printf '[Desktop Entry]\nType=Application\nName=Scriptorium: launcher\nName[pt]=Scriptorium: lançador\nExec="%s"\nIcon=scriptorium\nNoDisplay=true\nStartupNotify=false\nX-KDE-Shortcuts=Alt+Space\n' "$bin/scriptorium-rofi" > "$data/applications/scriptorium-rofi.desktop"
mkdir -p "$data/applications"; printf '[Desktop Entry]\nType=Application\nName=Scriptorium: light or dark\nName[pt]=Scriptorium: claro ou escuro\nName[pt_BR]=Scriptorium: claro ou escuro\nComment=Switch the desktop between paper and black\nExec="%s" toggle\nIcon=scriptorium\nCategories=Utility;\n' "$bin/scriptorium" > "$data/applications/scriptorium-toggle.desktop"
cat > "$data/applications/scriptorium.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Scriptorium
Comment=Themes, wallpapers, borders and widgets of the medieval desktop
Comment[pt]=Temas, papéis de parede, bordas e widgets do desktop medieval
Exec="$bin/scriptorium-window"
Icon=scriptorium
Categories=Settings;DesktopSettings;
Keywords=theme;tema;dark;light;escuro;claro;marian;lent;quaresma;requiem;vellum;medieval;wallpaper;
StartupWMClass=scriptorium
Actions=toggle;vellum;marian;lent;requiem;

[Desktop Action toggle]
Name=Light or dark
Name[pt]=Claro ou escuro
Exec="$bin/scriptorium" toggle

[Desktop Action vellum]
Name=Vellum, black and red
Name[pt]=Velino, preto e vermelho
Exec="$bin/scriptorium" vellum

[Desktop Action marian]
Name=Marian, blue and gold
Name[pt]=Mariano, azul e ouro
Exec="$bin/scriptorium" marian

[Desktop Action lent]
Name=Lent, violet and ashes
Name[pt]=Quaresma, roxo e cinzas
Exec="$bin/scriptorium" lent

[Desktop Action requiem]
Name=Requiem, black and silver
Name[pt]=Réquiem, preto e prata
Exec="$bin/scriptorium" requiem
EOF
mkdir -p "$data/icons/hicolor/scalable/apps"; cp "$here"/icons/*.svg "$data/icons/hicolor/scalable/apps/"
put "$here/cursors/Scriptorium-Quill" "$HOME/.icons/Scriptorium-Quill"
put "$here/apps" "$data/scriptorium/apps"; w="$data/wallpapers/scriptorium"; share "$here/wallpapers/small" "$w/small"
if [[ -f "$w/gentile-coronation-of-the-virgin-1420.jpg" ]]; then share "$w/gentile-coronation-of-the-virgin-1420.jpg" "$data/scriptorium/lock.jpg"; else share "$here/plasma/lock.jpg" "$data/scriptorium/lock.jpg"; fi
if (( walls )); then say "fetching the wallpapers"; "$bin/scriptorium" wallpaper --all || true; fi
share "$here/rofi" "$data/scriptorium/rofi"; echo "$here" > "$data/scriptorium/rofi/repository"
share "$here/boot" "$data/scriptorium/boot"; mkdir -p "$data/scriptorium/fonts"; cp "$here"/fonts/ScriptoriumGaramond-{Italic,Regular}.otf "$data/scriptorium/fonts/"      # for the boot menu, from the window
# colour schemes go where each app looks for them, if you have the app; nothing is switched on in it
for kv in "nvim=nvim/colors=nvim/colors/." "btop=btop/themes=btop/." "ghostty=ghostty/themes=ghostty/."; do IFS== read -r app to from <<< "$kv"; if [[ -d "$conf/$app" ]]; then mkdir -p "$conf/$to"; cp -r "$here/apps/$from" "$conf/$to/"; fi; done
for d in "$HOME/.vscode/extensions" "$HOME/.vscode-oss/extensions"; do if [[ -d "$d" ]]; then put "$here/apps/vscode" "$d/scriptorium.scriptorium-1.0.0"; fi; done
# the icons in each of the eight inks; whatever the set lacks comes from the icons you have now
gi="$(gget $CI icon-theme 2>/dev/null || true)"; [[ "$gi" == Scriptorium* && -f "$state/gicons" ]] && gi="$(cat "$state/gicons")"; [[ "$gi" == Scriptorium* ]] && gi=""; echo "${gi:-Adwaita}" > "$state/gicons"
ki="$(kr --file kdeglobals --group Icons --key Theme 2>/dev/null || true)"; [[ "$ki" == Scriptorium* ]] && ki=""
for kv in "Scriptorium==vellum=#8e2a1e" "Scriptorium-Dark=-dark=vellum-dark=#d8755f" "Scriptorium-Marian==marian=#1f4fa8" "Scriptorium-Marian-Dark=-dark=marian-dark=#d9b65e" "Scriptorium-Lent==lent=#653076" "Scriptorium-Lent-Dark=-dark=lent-dark=#b98acb" "Scriptorium-Requiem==requiem=#3f4a57" "Scriptorium-Requiem-Dark=-dark=requiem-dark=#c3cbd5"; do
  IFS== read -r n d ink red <<< "$kv"; o="$data/icons/$n"; put "$here/icons/theme" "$o"; find "$o" -name '*.svg' -type f -exec sed -i -f "$here/icons/inks/$ink.sed" {} +; sed "s/#b4503e/$red/g" "$here/icons/scriptorium.svg" > "$o/apps/scriptorium.svg"
  sed -i "s/@NAME@/${n//-/ }/; s/@INHERITS@/$(for x in "$( (( kde )) && echo "breeze$d")" "$( (( cinnamon )) && echo "$gi")" "$ki" breeze$d Adwaita hicolor; do [[ -n "$x" ]] && echo "$x"; done | awk '!s[$0]++' | paste -sd,)/" "$o/index.theme"
done
say "fonts, quill pointer, icons, app colours and the horae command installed"
case ":$PATH:" in *":$bin:"*) ;; *) say "note: add $bin to your PATH to type 'horae' in a terminal";; esac

# what is switched on now, if anything: an update keeps it
now="$(kr "${deco[@]}" --key theme 2>/dev/null || true)"; now="${now#__aurorae__svg__}"
if [[ "$now" != Scriptorium* ]] && have gsettings; then now="$(gget $CI gtk-theme || true)"; now="${now%/}"; fi
if [[ "$now" == Scriptorium* ]]; then
  if (( ! apply )); then apply=1; say "the look is switched on: keeping it up to date"; fi
  if (( ! plain && ! compact )); then if [[ "$now" == Scriptorium-Engraved-Compact* ]]; then compact=1; elif [[ "$now" != Scriptorium-Engraved* ]]; then plain=1; fi; fi
  if (( ! dark && ! light )) && [[ "$now" == *-Dark ]]; then dark=1; fi
  if (( ! marian && ! vellum && ! lent && ! requiem )); then if [[ "$now" == *-Marian* ]]; then marian=1; elif [[ "$now" == *-Lent* ]]; then lent=1; elif [[ "$now" == *-Requiem* ]]; then requiem=1; fi; fi
fi
name=Scriptorium-Engraved size=VeryHuge
(( compact )) && { name=Scriptorium-Engraved-Compact; size=Huge; }
(( plain )) && { name=Scriptorium; size=Large; }

if (( kde )); then
  for t in "$here"/borders/kde/*/; do share "${t%/}" "$data/aurorae/themes/$(basename "$t")"; done
  for t in "$here"/widgets/plasma/*/; do put "${t%/}" "$data/plasma/plasmoids/$(basename "$t")"; done; put "$here/widgets/weather" "$data/plasma/plasmoids/org.scriptorium.tempestas/contents/ui/sky"
  mkdir -p "$data/color-schemes" "$data/konsole"; cp "$here"/color/*.colors "$data/color-schemes/"; cp "$here"/terminal/*.colorscheme "$data/konsole/"; rm -f "$data"/konsole/Scriptorium{,-Marian,-Lent,-Requiem}{,-Dark}.colorscheme
  for t in "$here"/plasma/desktoptheme/*/; do share "${t%/}" "$data/plasma/desktoptheme/$(basename "$t")"; done
  put "$here/plasma/wallpapers/org.scriptorium.lock" "$data/plasma/wallpapers/org.scriptorium.lock"
  put "$here/plasma/splash/org.scriptorium.splash" "$data/plasma/look-and-feel/org.scriptorium.splash"
  for k in kwin kwin-wayland kwin-x11; do      # one folder or the other, by version
    put "$here/plasma/effects/scriptorium_leaves" "$data/$k/effects/scriptorium_leaves"; put "$here/plasma/tabbox/scriptorium_codex" "$data/$k/tabbox/scriptorium_codex"; done
  while IFS= read -r f; do ln -sfn "$data/scriptorium/plates" "$(dirname "$f")/plates"; done < <(find "$data"/plasma "$data"/kwin* -name Plate.qml)
  rm -rf "$data/scriptorium/pages"; ln -sfn "$data/scriptorium/boot/pages" "$data/plasma/look-and-feel/org.scriptorium.splash/contents/splash/pages"
  say "KDE: borders, widgets, taskbar and notification style, lock screen, colours and Konsole schemes installed"
  if (( apply )); then
    # Plasma 6 has a rewritten border engine under its own name; use it when present
    lib=org.kde.kwin.aurorae
    for d in /usr/lib64/qt6/plugins /usr/lib/qt6/plugins /usr/lib/*/qt6/plugins; do
      if compgen -G "$d/org.kde.kdecoration*/org.kde.kwin.aurorae.v2.so" >/dev/null; then lib=org.kde.kwin.aurorae.v2; fi; done
    if [[ ! -f "$state/kde" ]]; then
      for kv in library=org.kde.breeze theme=Breeze BorderSize=Normal BorderSizeAuto=true; do printf '%s\t%s\n' "${kv%%=*}" "$(kr "${deco[@]}" --key "${kv%%=*}" --default "${kv#*=}")" >> "$state/kde"; done
      kr --file kdeglobals --group General --key ColorScheme --default BreezeLight > "$state/kde-colors"
      kr --file kcminputrc --group Mouse --key cursorTheme --default breeze_cursors > "$state/kde-cursor"
      kr --file kdeglobals --group WM --key activeFont --default "" > "$state/kde-font"
    fi
    kw "${deco[@]}" --key library "$lib"; kw "${deco[@]}" --key theme "__aurorae__svg__$name"; kw "${deco[@]}" --key BorderSize "$size"; kw "${deco[@]}" --key BorderSizeAuto false
    if have plasma-apply-colorscheme; then plasma-apply-colorscheme Scriptorium >/dev/null 2>&1 || true; fi
    if have plasma-apply-cursortheme; then plasma-apply-cursortheme Scriptorium-Quill >/dev/null 2>&1 || true; fi
    PS=(--file plasmarc --group Theme --key name); GR=(--file kscreenlockerrc --group Greeter); LW=("${GR[@]}" --group Wallpaper --group org.scriptorium.lock --group General); IC=(--file kdeglobals --group Icons --key Theme)
    if [[ ! -f "$state/kde-extra" ]]; then      # what these were, to put back later
      { printf 'style\t%s\n' "$(kr "${PS[@]}" --default default)"; printf 'icons\t%s\n' "$(kr "${IC[@]}" --default breeze)"; printf 'lock\t%s\n' "$(kr "${GR[@]}" --key WallpaperPlugin --default org.kde.image)"; printf 'clock\t%s\n' "$(kr "${GR[@]}" --group LnF --group General --key alwaysShowClock --default true)"; } > "$state/kde-extra"; fi
    if [[ "$(kr "${PS[@]}" || true)" != Scriptorium* ]]; then if have plasma-apply-desktoptheme; then plasma-apply-desktoptheme Scriptorium >/dev/null 2>&1 || true; else kw "${PS[@]}" Scriptorium; fi; fi
    [[ "$(kr "${IC[@]}" || true)" == Scriptorium* ]] || kw "${IC[@]}" Scriptorium
    if [[ ! -f "$state/kde-motion" ]]; then for x in "${MOTION[@]}"; do read -r f g k v <<< "$x"; printf '%s %s %s\t%s\n' "$f" "$g" "$k" "$(kr --file "$f" --group "$g" --key "$k" || true)"; done > "$state/kde-motion"; fi
    for x in "${MOTION[@]}"; do read -r f g k v <<< "$x"; kw --file "$f" --group "$g" --key "$k" "$v"; done
    if (( fonts )); then FG=(--file kdeglobals --group General)      # menus, lists and notifications in the book face
      [[ -f "$state/kde-letters" ]] || for k in font menuFont toolBarFont smallestReadableFont; do printf '%s\t%s\n' "$k" "$(kr "${FG[@]}" --key $k || true)"; done > "$state/kde-letters"
      for kv in font=12 menuFont=12 toolBarFont=11 smallestReadableFont=10; do kw "${FG[@]}" --key "${kv%=*}" "Scriptorium Garamond,${kv#*=},-1,5,400,0,0,0,0,0,0,0,0,0,0,1"; done; fi
    kw "${GR[@]}" --key WallpaperPlugin org.scriptorium.lock; kw "${GR[@]}" --group LnF --group General --key alwaysShowClock false      # the sheet has the time
    if [[ -f "$data/scriptorium/lock.jpg" && -z "$(kr "${LW[@]}" --key Image || true)" ]]; then kw "${LW[@]}" --key Image "file://$data/scriptorium/lock.jpg"; fi
    kreload; say "KDE: $name switched on, with taskbar, notifications, icons, lock screen, login book and window movements"
    say "KDE: for Alt+Tab as leaves of a book, choose 'Scriptorium' in System Settings > Window Management > Task Switcher"
  fi
  say "KDE: right-click the desktop > Add Widgets, or open Scriptorium in the menu to put the widgets out and change the theme"
fi

if (( cinnamon )); then
  # Cinnamon paints borders from the GTK theme, so each border theme wraps the one you already use
  cur="$(gget $CI gtk-theme || true)"
  if [[ "$cur" == Scriptorium* && -f "$state/base" ]]; then cur="$(cat "$state/base")"; fi
  echo "${cur:-Adwaita}" > "$state/base"
  dir_of() { local d; for d in "$HOME/.themes" "$data/themes" /usr/share/themes; do [[ -n "$1" && -f "$d/$1/gtk-3.0/gtk.css" ]] && { echo "$d/$1"; return; }; done; return 1; }
  # the light and dark sisters of the theme in use: Mint-Y-Aqua and Mint-Y-Dark-Aqua, Foo and Foo-Dark
  bright="$(sed -E 's/[-_ ]?[Dd]ark(er)?//' <<< "$cur")"
  lightbase="$(dir_of "$bright" || dir_of "$cur" || true)"
  darkbase="$( { [[ "$cur" == *[Dd]ark* && "$cur" != *[Dd]arker* ]] && dir_of "$cur"; } || dir_of "$(sed -E 's/^(Mint-[A-Z])/\1-Dark/' <<< "$bright")" || dir_of "$bright-Dark" || dir_of "$bright-dark" || dir_of "$cur" || true)"
  for t in "$here"/borders/cinnamon/*/; do
    n="$(basename "$t")"; o="$HOME/.themes/$n"; share "${t%/}" "$o"; cp --remove-destination "$t/gtk-3.0/scriptorium.css" "$o/gtk-3.0/"; base="$lightbase" ink="" hue="" pal=vellum
    [[ "$n" == *-Dark ]] && { base="$darkbase"; ink=-dark; }
    [[ "$n" == *-Marian* ]] && { hue=-marian; pal=marian; }
    [[ "$n" == *-Lent* ]] && { hue=-lent; pal=lent; }
    [[ "$n" == *-Requiem* ]] && { hue=-requiem; pal=requiem; }
    cp "$here/borders/cinnamon-apps/$pal$ink.css" "$o/gtk-3.0/apps.css"; for x in panel dial notice; do share "$here/borders/cinnamon-apps/$pal$ink-$x.png" "$o/gtk-3.0/assets/lock-$x.png"; done
    for v in gtk gtk-dark; do
      want=$v; [[ -n "$ink" ]] && want=gtk-dark
      if [[ -n "$base" ]]; then f="$base/gtk-3.0/$want.css"; [[ -f "$f" ]] || f="$base/gtk-3.0/gtk.css"; src="file://${f// /%20}"
      else src="resource:///org/gtk/libgtk/theme/Adwaita/gtk-contained${want#gtk}.css"; fi
      printf '@import url("%s");\n@import url("scriptorium.css");\n@import url("apps.css");\n' "$src" > "$o/gtk-3.0/$v.css"
    done
    if [[ -n "$base" ]]; then for g in gtk-2.0 gtk-4.0; do if [[ -d "$base/$g" ]]; then ln -s "$base/$g" "$o/$g"; fi; done; fi
    mkdir -p "$o/cinnamon"; { echo '@import url("/usr/share/cinnamon/theme/cinnamon.css");'; cat "$here/borders/cinnamon-shell/scriptorium$hue$ink.css"; } > "$o/cinnamon/cinnamon.css"
    share "$here/borders/cinnamon-apps/$pal$ink-shell-panel.png" "$o/cinnamon/lock-panel.png"; for x in on off; do cp "$here/borders/cinnamon-apps/$pal$ink-toggle-$x.svg" "$o/cinnamon/toggle-$x.svg"; done
    printf '[Desktop Entry]\nType=X-GNOME-Metatheme\nName=%s\nComment=After early printed books\n\n[X-GNOME-Metatheme]\nGtkTheme=%s\nCursorTheme=Scriptorium-Quill\n' "$n" "$n" > "$o/index.theme"
  done
  for t in "$here"/widgets/cinnamon/*/; do put "${t%/}" "$data/cinnamon/desklets/$(basename "$t")"; done; put "$here/widgets/weather" "$data/cinnamon/desklets/tempestas@scriptorium/sky"
  put "$here/motion/cinnamon/motus@scriptorium" "$data/cinnamon/extensions/motus@scriptorium"
  say "Cinnamon: borders (over ${cur:-Adwaita}), panel theme, movements and desklets installed"
  if (( apply )) && have gsettings; then
    if [[ ! -f "$state/cinnamon" ]]; then
      printf '%s\t%s\t%s\n' $CI gtk-theme "${cur:-Adwaita}" $CI cursor-theme "$(gget $CI cursor-theme)" $CW titlebar-font "$(gget $CW titlebar-font)" $CT name "$(gget $CT name)" org.cinnamon app-menu-icon-name "$(gget org.cinnamon app-menu-icon-name)" > "$state/cinnamon"; fi
    # programs that are open keep the theme they read when they started (the desktop's own window too): switching away and back makes them read the new files
    if [[ "$(gget $CI gtk-theme)" == "$name" ]]; then gsettings set $CI gtk-theme "$([[ "$name" == Scriptorium ]] && echo Scriptorium-Engraved || echo Scriptorium)"; sleep 1; fi      # one of ours, as the lock screen falls back on its own plain look for good once it has seen a theme that says nothing about it
    gsettings set $CI gtk-theme "$name"; gsettings set $CI cursor-theme Scriptorium-Quill; gsettings set $CT name "$name"; gsettings set org.cinnamon app-menu-icon-name scriptorium-symbolic || true
    CL=org.cinnamon.desktop.screensaver
    if [[ ! -f "$state/cinnamon-extra" ]]; then printf '%s\t%s\t%s\n' $CI icon-theme "$(cat "$state/gicons")" $CL font-time "$(gget $CL font-time)" $CL font-date "$(gget $CL font-date)" $CL font-message "$(gget $CL font-message)" > "$state/cinnamon-extra"; fi
    [[ "$(gget $CI icon-theme)" == Scriptorium* ]] || gsettings set $CI icon-theme Scriptorium
    gsettings set $CL font-time "Scriptorium Garamond 66" 2>/dev/null || true; gsettings set $CL font-date "Scriptorium Garamond 19" 2>/dev/null || true; gsettings set $CL font-message "Scriptorium Garamond 15" 2>/dev/null || true
    if [[ ! -f "$state/cinnamon-lock" ]]; then      # the time, the date and a verse on the plate of the lock screen
      for k in use-custom-format time-format date-format default-message; do printf '%s\t%s\t%s\n' $CL $k "$(gget $CL $k)"; done > "$state/cinnamon-lock"
      if [[ "$(gget $CL use-custom-format)" == false ]]; then gsettings set $CL time-format "$([[ "$(gget $CI clock-use-24h)" == false ]] && echo '%-I:%M %p' || echo '%H:%M')"; gsettings set $CL date-format '%A, %-e %B'; gsettings set $CL use-custom-format true; fi 2>/dev/null || true
      [[ -n "$(gget $CL default-message)" ]] || gsettings set $CL default-message "In pace in idipsum dormiam et requiescam. Ps 4" 2>/dev/null || true; fi
    if (( fonts )); then [[ -f "$state/cinnamon-letters" ]] || printf '%s\t%s\t%s\n' $CI font-name "$(gget $CI font-name)" org.nemo.desktop font "$(gget org.nemo.desktop font)" > "$state/cinnamon-letters"
      gsettings set $CI font-name "Scriptorium Garamond 12" 2>/dev/null || true; gsettings set org.nemo.desktop font "Scriptorium Garamond 12" 2>/dev/null || true; fi
    # GTK 4 apps read their colours from here; an own file is left alone
    if [[ ! -e "$conf/gtk-4.0/gtk.css" ]]; then mkdir -p "$conf/gtk-4.0"; printf '/* added by Scriptorium */\n@import url("file://%s");\n' "$data/scriptorium/gtk4.css" > "$conf/gtk-4.0/gtk.css"; fi
    if [[ ! -f "$state/cinnamon-motion" ]]; then      # the first time only: whoever turns the movements off keeps them off
      printf 'org.cinnamon\tdesktop-effects-workspace\t%s\n' "$(gget org.cinnamon desktop-effects-workspace)" > "$state/cinnamon-motion"; gsettings set org.cinnamon desktop-effects-workspace true 2>/dev/null || true; extension on; fi
    say "Cinnamon: $name switched on, with panel, notifications, icons, lock screen and window movements"
  fi
  say "Cinnamon: right-click the desktop > Add Desklets, or open Scriptorium in the menu to put the widgets out and change the theme"
fi

if (( apply || dark || marian || lent || requiem )); then
  mode=(light); (( dark )) && mode=(dark); (( vellum )) && mode+=(vellum); (( marian )) && mode+=(marian); (( lent )) && mode+=(lent); (( requiem )) && mode+=(requiem)
  keep=1; [[ -f "$state/unpinned" ]] || keep=""      # once, for widgets that an earlier version left light or dark on their own; after that an update leaves them as they are
  if out="$(SCRIPTORIUM_KEEP=$keep "$bin/scriptorium" "${mode[@]}" 2>&1)"; then touch "$state/unpinned"; say "inks: $out. To switch: scriptorium toggle"; elif (( kde || cinnamon )); then say "$out"; fi
fi

if (( cinnamon && apply )); then relock; fi
if (( apply )); then launcher_key on
  if have rofi; then say "Alt+Space opens the launcher: programs, themes and wallpapers"
  else c="your system's package manager"; have apt && c="sudo apt install rofi"; have pacman && c="sudo pacman -S rofi"; have dnf && c="sudo dnf install rofi"; norofi="One thing is missing: the launcher on Alt+Space needs rofi. To install it: $c"; fi; fi

timer() {   # name, schedule, command, description
  mkdir -p "$conf/systemd/user"
  printf '[Unit]\nDescription=%s\n\n[Service]\nType=oneshot\nExecStart=%s\n' "$4" "$3" > "$conf/systemd/user/$1.service"
  printf '[Unit]\nDescription=%s\n\n[Timer]\n%b\n\n[Install]\nWantedBy=timers.target\n' "$4" "$2" > "$conf/systemd/user/$1.timer"
  if have systemctl && systemctl --user daemon-reload 2>/dev/null; then systemctl --user enable --now "$1.timer" >/dev/null 2>&1 || true; fi
}
if (( angelus )); then timer scriptorium-angelus 'OnCalendar=*-*-* 06,12,18:00:00\nAccuracySec=10s' "%h/.local/bin/horae notify" "The Angelus at six, noon and six"; say "Angelus notifications on"; fi
if (( accent )); then [[ -f "$state/kde-accent" ]] || { c="$(kr --file kdeglobals --group General --key AccentColor || true)"; if [[ "$c" == *,*,* ]]; then printf '#%02x%02x%02x\n' $(cut -d, -f1-3 --output-delimiter=" " <<< "$c"); fi; } > "$state/kde-accent"
  timer scriptorium-accent 'OnCalendar=hourly\nOnStartupSec=20s\nPersistent=true' "%h/.local/bin/horae accent" "Accent colour of the liturgical day"; say "accent colour of the day on"; fi
if [[ -n "$bells" ]]; then      # the desktops play Ogg Vorbis and WAV; anything else is converted
  mkdir -p "$data/sounds"; rm -f "$data"/sounds/scriptorium-login.{oga,wav}; out="$data/sounds/scriptorium-login.oga"
  case "${bells,,}" in
    *.oga|*.ogg) cp "$bells" "$out";; *.wav) out="${out%.oga}.wav"; cp "$bells" "$out";;
    *) have ffmpeg || { echo "ffmpeg is needed to convert ${bells##*/}. Install it, or give an .oga or .wav file." >&2; exit 1; }
       ffmpeg -v error -y -i "$bells" -vn -t 8 -af "afade=t=out:st=7:d=1" -c:a libvorbis -q:a 5 "$out" < /dev/null; say "converted to Ogg, first 8 seconds at most";;
  esac
  if (( cinnamon )) && have gsettings; then
    [[ -f "$state/bells-cinnamon" ]] || printf '%s\t%s\n' login-enabled "$(gget $CS login-enabled)" login-file "$(gget $CS login-file)" > "$state/bells-cinnamon"
    gsettings set $CS login-file "$out"; gsettings set $CS login-enabled true; fi
  if (( kde )); then
    [[ -f "$state/bells-kde" ]] || for k in Action Sound; do printf '%s\t%s\n' "$k" "$(kr "${NK[@]}" --key "$k" || true)" >> "$state/bells-kde"; done
    kw "${NK[@]}" --key Action Sound; kw "${NK[@]}" --key Sound "$out"
    [[ "$(kr --file kdeglobals --group Sounds --key Enable --default true || true)" == false ]] && say "note: system sounds are off in System Settings, so turn them on to hear it" || true; fi
  say "login sound set to ${bells##*/}"
fi
if (( seasons )); then "$bin/scriptorium" seasons on | sed "s/^/  /"; elif [[ -f "$state/seasons.json" ]]; then "$bin/scriptorium" seasons now >/dev/null 2>&1 || true; fi
(( kde || cinnamon )) || say "No KDE or Cinnamon session found: only the pointer, fonts and terminal parts were installed."
(( apply )) || say "Nothing switched on yet. Run ./install.sh --apply when you are ready."
# the copy of the repository that scriptorium-update keeps: drop the old versions, which once held the wallpapers. Left alone if there is anything of yours in it
slim() { local d="$here"; [[ "$d" == "${SCRIPTORIUM_SRC:-$HOME/.local/src}/medieval-desktop" && -d "$d/.git" ]] && (( $(du -sm "$d/.git" | cut -f1) > 60 )) || return 0
  [[ -z "$(git -C "$d" status --porcelain)$(git -C "$d" stash list)" && "$(git -C "$d" for-each-ref refs/heads refs/tags | wc -l)" == 1 ]] || return 0
  git -C "$d" fetch -q --depth 1 origin main 2>/dev/null && [[ "$(git -C "$d" rev-parse HEAD)" == "$(git -C "$d" rev-parse FETCH_HEAD)" ]] || return 0
  git -C "$d" config remote.origin.fetch "+refs/heads/main:refs/remotes/origin/main"; git -C "$d" for-each-ref --format="%(refname)" refs/remotes | while read -r r; do case "$r" in */main|*/HEAD) ;; *) git -C "$d" update-ref -d "$r";; esac; done      # the branch with the pictures isn't needed here
  git -C "$d" reflog expire --expire=now --all && git -C "$d" gc -q --prune=now 2>/dev/null && say "old versions dropped: the download is now $(du -sm "$d/.git" | cut -f1) MB" || true; }
slim
if [[ -n "${norofi:-}" ]]; then echo; echo "$norofi"; fi
# the desktop keeps running the widgets it loaded at login, so an update only shows after it restarts
if (( old )); then
  echo; echo "Updated. Your desktop keeps showing the old widgets until you log out and in."
  if pgrep -x plasmashell >/dev/null 2>&1; then echo "To load the new ones now: systemctl --user restart plasma-plasmashell"; fi
  if pgrep -x cinnamon >/dev/null 2>&1; then echo "To load the new ones now, press Ctrl+Alt+Esc. Your windows stay open."; fi
fi
