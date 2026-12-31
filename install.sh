#!/usr/bin/env bash
# Scriptorium installer. Writes only inside your home folder; no root needed.
#
#   ./install.sh                  install the files, change no settings
#   ./install.sh --apply          install and switch the look on (engraved borders)
#   ./install.sh --apply --plain  the same with thin double-rule borders
#   ./install.sh --apply --dark   the same in bone on black; switch later with: scriptorium toggle
#   ./install.sh --compact        engraved borders at two-thirds size (add --apply to switch on)
#   ./install.sh --angelus        a notification at 6, 12 and 18 o'clock
#   ./install.sh --bells [FILE]   three strokes of Notre-Dame's great bell when you log in, or your own sound file
#   ./install.sh --wallpapers     copy the wallpapers too (100 MB)
#   ./install.sh --accent         KDE: accent colour follows the liturgical day
#   ./install.sh --seasons        borders, panel, accent and wallpaper follow the liturgical year (add --apply the first time)
#   ./install.sh --uninstall      remove everything and restore the previous look
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
data="${XDG_DATA_HOME:-$HOME/.local/share}"; conf="${XDG_CONFIG_HOME:-$HOME/.config}"; bin="$HOME/.local/bin"
state="${XDG_STATE_HOME:-$HOME/.local/state}/scriptorium"
apply=0 plain=0 compact=0 angelus=0 accent=0 walls=0 dark=0 seasons=0 bells="" want=0 remove=0
for a in "$@"; do
  if (( want )); then want=0; if [[ "$a" != --* ]]; then bells="$a"; continue; fi; fi
  case "$a" in
  --bells) want=1; bells="$here/sounds/notre-dame-emmanuel.oga";; --bells=*) bells="${a#*=}";;
  --apply) apply=1;; --plain) plain=1;; --compact) compact=1;; --angelus) angelus=1;; --accent) accent=1;; --wallpapers) walls=1;; --dark) dark=1;; --seasons) seasons=1;; --uninstall) remove=1;;
  -h|--help) sed -n '2,14p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0;; *) echo "Unknown option: $a (try --help)" >&2; exit 2;; esac; done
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
timer_off() { have systemctl && systemctl --user disable --now "$1.timer" >/dev/null 2>&1 || true; rm -f "$conf/systemd/user/$1".{timer,service}; }

if (( remove )); then
  [[ -x "$bin/scriptorium" ]] && "$bin/scriptorium" seasons off >/dev/null 2>&1 || true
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
    kreload; fi
  if [[ -f "$state/bells-cinnamon" ]] && have gsettings; then while IFS=$'\t' read -r k v; do gsettings set $CS "$k" "$v" || true; done < "$state/bells-cinnamon"; fi
  if [[ -f "$state/bells-kde" ]]; then while IFS=$'\t' read -r k v; do if [[ -n "$v" ]]; then kw "${NK[@]}" --key "$k" "$v"; else kw "${NK[@]}" --key "$k" --delete ""; fi || true; done < "$state/bells-kde"; fi
  timer_off scriptorium-angelus; timer_off scriptorium-accent
  rm -rf "$data"/aurorae/themes/Scriptorium{,-Engraved,-Engraved-Compact}{,-Dark} "$HOME"/.themes/Scriptorium{,-Engraved,-Engraved-Compact}{,-Dark} "$HOME/.icons/Scriptorium-Quill" \
         "$data"/plasma/plasmoids/org.scriptorium.{horae,clock,spotify} "$data"/cinnamon/desklets/{horae,clock,spotify}@scriptorium "$data"/color-schemes/Scriptorium{,-Dark}.colors "$data/applications/scriptorium-toggle.desktop" \
         "$data"/konsole/Scriptorium-{Vellum,Tenebrae}.colorscheme "$data"/icons/hicolor/scalable/apps/scriptorium{,-symbolic}.svg "$data/fonts/scriptorium" "$data/scriptorium" "$data/wallpapers/scriptorium" "$data/sounds/scriptorium-login.oga" "$data/sounds/scriptorium-login.wav" "$bin/horae" "$bin/horae-reader" "$bin/scriptorium" "$state"
  have fc-cache && fc-cache "$data/fonts" >/dev/null 2>&1 || true
  echo "Scriptorium removed. Your settings in $conf/scriptorium were left alone."; exit 0
fi

put() { rm -rf "$2"; mkdir -p "$(dirname "$2")"; cp -r "$1" "$2"; }          # replace a folder whole
old=0; [[ -d "$data/plasma/plasmoids/org.scriptorium.horae" || -d "$data/cinnamon/desklets/horae@scriptorium" ]] && old=1
echo "Scriptorium"
mkdir -p "$state" "$bin" "$data/scriptorium" "$data/fonts/scriptorium" "$HOME/.icons"
cp "$here"/fonts/* "$data/fonts/scriptorium/"; have fc-cache && fc-cache "$data/fonts" >/dev/null 2>&1 || true
cp "$here"/data/* "$here"/terminal/cross.txt "$here"/terminal/prompt.* "$here"/terminal/fastfetch.jsonc "$here"/terminal/kitty-*.conf "$data/scriptorium/"
put "$here/borders/dyes" "$data/scriptorium/dyes"
rm -rf "$data"/aurorae/themes/Scriptorium*-{White,Red,Green,Purple,Rose}{,-Dark} "$HOME"/.themes/Scriptorium*-{White,Red,Green,Purple,Rose}{,-Dark}      # made again below, from the new files
install -m755 "$here"/bin/horae "$here"/bin/horae-reader "$here"/bin/scriptorium "$bin/"
[[ -f "$data/scriptorium/kitty.conf" ]] || cp "$here/terminal/kitty-vellum.conf" "$data/scriptorium/kitty.conf"
mkdir -p "$data/applications"; printf '[Desktop Entry]\nType=Application\nName=Scriptorium: light or dark\nName[pt]=Scriptorium: claro ou escuro\nName[pt_BR]=Scriptorium: claro ou escuro\nComment=Switch the desktop between paper and black\nExec="%s" toggle\nIcon=scriptorium\nCategories=Utility;\n' "$bin/scriptorium" > "$data/applications/scriptorium-toggle.desktop"
mkdir -p "$data/icons/hicolor/scalable/apps"; cp "$here"/icons/*.svg "$data/icons/hicolor/scalable/apps/"
put "$here/cursors/Scriptorium-Quill" "$HOME/.icons/Scriptorium-Quill"
say "fonts, quill pointer and the horae command installed"
case ":$PATH:" in *":$bin:"*) ;; *) say "note: add $bin to your PATH to type 'horae' in a terminal";; esac

name=Scriptorium-Engraved size=VeryHuge fs=13
(( compact )) && { name=Scriptorium-Engraved-Compact; size=Huge; fs=10; }
(( plain )) && { name=Scriptorium; size=Large; fs=13; }

if (( kde )); then
  for t in "$here"/borders/kde/*/; do put "${t%/}" "$data/aurorae/themes/$(basename "$t")"; done
  for t in "$here"/widgets/plasma/*/; do put "${t%/}" "$data/plasma/plasmoids/$(basename "$t")"; done
  mkdir -p "$data/color-schemes" "$data/konsole"; cp "$here"/color/*.colors "$data/color-schemes/"; cp "$here"/terminal/*.colorscheme "$data/konsole/"
  say "KDE: borders, widgets, colours and Konsole schemes installed"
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
    kw --file kdeglobals --group WM --key activeFont "Scriptorium Textura,$fs,-1,5,400,0,0,0,0,0,0,0,0,0,0,1"
    if have plasma-apply-colorscheme; then plasma-apply-colorscheme Scriptorium >/dev/null 2>&1 || true; fi
    if have plasma-apply-cursortheme; then plasma-apply-cursortheme Scriptorium-Quill >/dev/null 2>&1 || true; fi
    kreload; say "KDE: $name switched on"
  fi
  say "KDE: right-click the desktop > Add Widgets, and search for Scriptorium"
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
    n="$(basename "$t")"; o="$HOME/.themes/$n"; put "${t%/}" "$o"; base="$lightbase" ink=""
    [[ "$n" == *-Dark ]] && { base="$darkbase"; ink=-dark; }
    for v in gtk gtk-dark; do
      want=$v; [[ -n "$ink" ]] && want=gtk-dark
      if [[ -n "$base" ]]; then f="$base/gtk-3.0/$want.css"; [[ -f "$f" ]] || f="$base/gtk-3.0/gtk.css"; src="file://${f// /%20}"
      else src="resource:///org/gtk/libgtk/theme/Adwaita/gtk-contained${want#gtk}.css"; fi
      printf '@import url("%s");\n@import url("scriptorium.css");\n' "$src" > "$o/gtk-3.0/$v.css"
    done
    if [[ -n "$base" ]]; then for g in gtk-2.0 gtk-4.0; do if [[ -d "$base/$g" ]]; then ln -s "$base/$g" "$o/$g"; fi; done; fi
    mkdir -p "$o/cinnamon"; { echo '@import url("/usr/share/cinnamon/theme/cinnamon.css");'; cat "$here/borders/cinnamon-shell/scriptorium$ink.css"; } > "$o/cinnamon/cinnamon.css"
    printf '[Desktop Entry]\nType=X-GNOME-Metatheme\nName=%s\nComment=After early printed books\n\n[X-GNOME-Metatheme]\nGtkTheme=%s\nCursorTheme=Scriptorium-Quill\n' "$n" "$n" > "$o/index.theme"
  done
  for t in "$here"/widgets/cinnamon/*/; do put "${t%/}" "$data/cinnamon/desklets/$(basename "$t")"; done
  say "Cinnamon: borders (over ${cur:-Adwaita}), panel theme and desklets installed"
  if (( apply )) && have gsettings; then
    if [[ ! -f "$state/cinnamon" ]]; then
      printf '%s\t%s\t%s\n' $CI gtk-theme "${cur:-Adwaita}" $CI cursor-theme "$(gget $CI cursor-theme)" $CW titlebar-font "$(gget $CW titlebar-font)" $CT name "$(gget $CT name)" org.cinnamon app-menu-icon-name "$(gget org.cinnamon app-menu-icon-name)" > "$state/cinnamon"; fi
    gsettings set $CI gtk-theme "$name"; gsettings set $CI cursor-theme Scriptorium-Quill; gsettings set $CW titlebar-font "Scriptorium Textura $fs"; gsettings set $CT name "$name"; gsettings set org.cinnamon app-menu-icon-name scriptorium-symbolic || true
    say "Cinnamon: $name switched on"
  fi
  say "Cinnamon: right-click the desktop > Add Desklets, and look for Scriptorium"
fi

if (( apply || dark )); then
  mode=light; (( dark )) && mode=dark
  if out="$("$bin/scriptorium" $mode 2>&1)"; then say "inks: $out. To switch: scriptorium toggle"; elif (( kde || cinnamon )); then say "$out"; fi
fi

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
if (( walls )); then
  if compgen -G "$here/wallpapers/*.jpg" >/dev/null; then
    mkdir -p "$data/wallpapers/scriptorium"; cp "$here"/wallpapers/*.jpg "$data/wallpapers/scriptorium/"; say "wallpapers copied to $data/wallpapers/scriptorium"
  else say "no wallpapers in this copy of the repository"; fi
fi
if (( seasons )); then "$bin/scriptorium" seasons on | sed "s/^/  /"; elif [[ -f "$state/seasons.json" ]]; then "$bin/scriptorium" seasons now >/dev/null 2>&1 || true; fi
(( kde || cinnamon )) || say "No KDE or Cinnamon session found: only the pointer, fonts and terminal parts were installed."
(( apply )) || say "Nothing switched on yet. Run ./install.sh --apply when you are ready."
# the desktop keeps running the widgets it loaded at login, so an update only shows after it restarts
if (( old )); then
  echo; echo "Updated. Your desktop keeps showing the old widgets until you log out and in."
  if pgrep -x plasmashell >/dev/null 2>&1; then echo "To load the new ones now: systemctl --user restart plasma-plasmashell"; fi
  if pgrep -x cinnamon >/dev/null 2>&1; then echo "To load the new ones now, press Ctrl+Alt+Esc. Your windows stay open."; fi
fi
