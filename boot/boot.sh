#!/usr/bin/env bash
# The boot menu, for GRUB and Limine. This part changes files outside your home folder, so it is separate and asks for sudo.
#
#   ./boot/boot.sh --preview          see it in a window, without restarting and without root (needs grub2-theme-preview)
#   sudo ./boot/boot.sh               put it on the boot loader you have
#   sudo ./boot/boot.sh --uninstall   put everything back
#
# Add --marian, --lent or --requiem for the other themes and --dark for the dark side.
# Many systems (Mint and Ubuntu too) hide the GRUB menu; it is shown for 5 seconds from now on. --keep-hidden leaves that as it was.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"; root="$here/.."
pal=vellum ink="" act=install show=1 res=""; root_dir="${SCRIPTORIUM_ROOT:-}"      # the variable is for testing on a copy
for a in "$@"; do case "$a" in --preview) act=preview;; --uninstall) act=remove;; --marian) pal=marian;; --lent) pal=lent;; --requiem) pal=requiem;; --vellum) pal=vellum;; --dark) ink=-dark;; --light) ink="";; --show) show=1;; --keep-hidden) show=0;; --resolution=*) res="${a#*=}";;
  -h|--help) sed -n '2,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0;; *) echo "Unknown option: $a (try --help)" >&2; exit 2;; esac; done
have() { command -v "$1" >/dev/null 2>&1; }
first() { local c; for c in "$@"; do have "$c" && { echo "$c"; return; }; done; return 1; }
colour() { sed -n "s/^$1 = \(#[0-9a-f]*\)$/\1/p" "$here/colours/$pal$ink"; }
M="# --- Scriptorium boot menu, added by boot.sh ---"; E="# --- end of Scriptorium ---"; OFF="#scriptorium# "
unblock() { [[ -f "$1" ]] && sed -i -e "/^$M\$/,/^$E\$/d" -e "s/^$OFF//" "$1"; }

screen() {   # the largest screen connected, as WIDTH HEIGHT
  local w=0 h=0 m f a b; for f in /sys/class/drm/*/modes; do m="$(head -1 "$f" 2>/dev/null || true)"; [[ "$m" =~ ^([0-9]+)x([0-9]+) ]] || continue; a=${BASH_REMATCH[1]} b=${BASH_REMATCH[2]}; (( b > h )) && { w=$a; h=$b; }; done
  (( h >= 600 && w > h )) || { w=1920; h=1080; }; echo "$w $h"; }
. "$here/bind.sh"
build() {   # build FOLDER WIDTH HEIGHT
  local out="$1" w="$2" h="$3" mk; mk="$(first grub-mkfont grub2-mkfont)" || { echo "grub-mkfont is missing; it comes with GRUB." >&2; exit 1; }
  rm -rf "${out:?}"; mkdir -p "$out"; cp "$here/theme.txt.in" "$out/theme.txt"; local page="$here/pages/$pal$ink-$( (( w * 100 / h > 169 )) && echo 16x9 || echo 16x10).png"
  # GRUB wants one picture; without a program to join the two halves the page stands alone
  bind "$page" "$here/pages/woodcut.jpg" "$here/pages/gutter.png" "$out/page.jpg" || { cp "$page" "$out/page.png"; sed -i 's/page\.jpg/page.png/; s/"stretch"/"fitheight"\ndesktop-image-h-align: "left"/' "$out/theme.txt"; }
  font() { local px=$(( $4 * h / 1080 )); "$mk" -s "$px" -n "Scriptorium $1" -r 0x20-0x17f,0x2013-0x2026 -o "$out/$1.pf2" "$root/fonts/Scriptorium$2.otf"; set_ "$3" "Scriptorium $1 $5 $px"; }
  set_() { sed -i "s|@$1@|$2|g" "$out/theme.txt"; }
  font Verse Garamond-Italic verse 34 Italic; font Item Garamond-Regular item 32 Regular; font Chosen Garamond-Italic chosen 35 Italic
  local mono; mono="$(for f in /usr/share/grub/unicode.pf2 /usr/share/grub2/unicode.pf2 /boot/grub*/fonts/unicode.pf2 /boot/grub*/unicode.pf2; do [[ -f "$f" ]] && { echo "$f"; break; }; done)"
  [[ -n "$mono" ]] && cp "$mono" "$out/unicode.pf2"; set_ mono "Unifont Regular 16"
  for k in page ink accent dim; do set_ $k "$(colour $k)"; done
  set_ h $(( 44 * h / 1080 )); set_ s $(( 4 * h / 1080 )); local pw=$(( w * $( (( w * 100 / h > 169 )) && echo 552 || echo 502 ) / 1000 )); set_ in $(( 110 * h / 1080 )); set_ menu_w $(( pw - 220 * h / 1080 )); set_ term "46%"
}

if [[ $act == preview ]]; then
  have grub2-theme-preview || { echo "The preview needs grub2-theme-preview, QEMU and mtools:"; echo "  Arch, CachyOS:  sudo pacman -S --needed qemu-desktop mtools libisoburn && paru -S grub2-theme-preview"; echo "  Mint, Ubuntu:   sudo apt install qemu-system-x86 mtools xorriso grub-common grub-pc-bin ovmf pipx && pipx install grub2-theme-preview"; exit 1; }
  t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT; res="${res:-1920x1080}"; build "$t/scriptorium" "${res%x*}" "${res#*x}"
  printf 'menuentry "CachyOS" { true }\nmenuentry "CachyOS, with the LTS kernel" { true }\nmenuentry "Snapshots" { true }\nmenuentry "Windows Boot Manager" { true }\nmenuentry "UEFI firmware settings" { true }\n' > "$t/grub.cfg"
  kvm=(); [[ -w /dev/kvm ]] || kvm=(--no-kvm)
  echo "This is only a picture of the menu in a window; its entries start nothing. Close the window when you are done."
  grub2-theme-preview --resolution "$res" --timeout 60 --grub-cfg "$t/grub.cfg" ${kvm[@]+"${kvm[@]}"} ${PREVIEW_ARGS:-} "$t/scriptorium"; exit
fi

[[ -n "$root_dir" || $EUID -eq 0 ]] || { echo "This changes the boot menu, so run it with sudo. To see it first: ./boot/boot.sh --preview" >&2; exit 1; }
gd="$root_dir/etc/default/grub"; late="$root_dir/etc/default/grub.d/zzz-scriptorium.cfg"; done_=0      # files in grub.d are read after the main one, and Mint sets a theme of its own there
for d in "$root_dir/boot/grub" "$root_dir/boot/grub2"; do [[ -f "$d/grub.cfg" ]] && gb="$d"; done
refresh() { [[ -n "$root_dir" ]] && return; if have update-grub; then update-grub; else "$(first grub-mkconfig grub2-mkconfig)" -o "$gb/grub.cfg"; fi; }
limine=""; for f in boot/limine.conf boot/limine/limine.conf boot/EFI/limine/limine.conf boot/efi/limine.conf boot/efi/EFI/limine/limine.conf efi/limine.conf efi/EFI/limine/limine.conf; do [[ -f "$root_dir/$f" ]] && { limine="$root_dir/$f"; break; }; done

if [[ $act == remove ]]; then
  if [[ -f "$gd" ]] && grep -qF -- "$M" "$gd"; then unblock "$gd"; rm -f "$late"; refresh; rm -rf "${gb:?}/themes/scriptorium"; echo "GRUB is as it was."; done_=1; fi
  if [[ -n "$limine" ]] && grep -qF -- "$M" "$limine"; then unblock "$limine"; rm -f "$(dirname "$limine")/scriptorium.jpg"; echo "Limine is as it was."; done_=1; fi
  (( done_ )) || echo "Nothing to put back."; exit 0
fi

if [[ -f "$gd" && -n "${gb:-}" ]]; then
  read -r sw sh <<< "$([[ -n "$res" ]] && echo "${res/x/ }" || screen)"; build "$gb/themes/scriptorium" "$sw" "$sh"
  [[ -f "$gd.before-scriptorium" ]] || cp -p "$gd" "$gd.before-scriptorium"
  unblock "$gd"; k='GRUB_THEME|GRUB_BACKGROUND|GRUB_TERMINAL|GRUB_TERMINAL_OUTPUT'; (( show )) && k="$k|GRUB_TIMEOUT|GRUB_TIMEOUT_STYLE|GRUB_HIDDEN_TIMEOUT"
  hidden=0; grep -qE '^GRUB_TIMEOUT_STYLE="?hidden|^GRUB_TIMEOUT="?0"?$' "$gd" && hidden=1
  sed -i -E "s/^(export )?($k)=/$OFF&/" "$gd"; [[ -z "$(tail -c1 "$gd")" ]] || echo >> "$gd"
  set_lines() { echo "$M"; echo "GRUB_THEME=\"${gb#"$root_dir"}/themes/scriptorium/theme.txt\""; echo 'GRUB_TERMINAL_OUTPUT="gfxterm"'; echo 'GRUB_TERMINAL=""'; (( show )) && printf 'GRUB_TIMEOUT_STYLE=menu\nGRUB_TIMEOUT=5\nunset GRUB_HIDDEN_TIMEOUT GRUB_HIDDEN_TIMEOUT_QUIET\n'; echo "$E"; }
  set_lines >> "$gd"; if [[ -d "$(dirname "$late")" ]]; then set_lines > "$late"; fi
  refresh; done_=1
  if [[ -z "$root_dir" ]] && ! grep -q "themes/scriptorium/theme.txt" "$gb/grub.cfg"; then echo "GRUB: the settings are in, but $gb/grub.cfg doesn't mention the theme. To see why: sudo grub-mkconfig -o /dev/null"; exit 1; fi
  echo "GRUB: the menu is on, and you will see it at the next start. To undo it: sudo bash $0 --uninstall"
  if (( hidden && ! show )); then echo "Your GRUB hides its menu, so you will only see it if you hold Shift or press Esc at startup."; fi
  if [[ -z "$root_dir" ]] && have mokutil && mokutil --sb-state 2>/dev/null | grep -qi enabled; then echo "Secure Boot is on. If the menu comes up with plain letters, that is GRUB refusing fonts that aren't signed; the picture and the colours stay."; fi
fi
if [[ -n "$limine" ]]; then
  [[ -f "$limine.before-scriptorium" ]] || cp -p "$limine" "$limine.before-scriptorium"
  dir="$(dirname "$limine")"; mp="$([[ -n "$root_dir" ]] && echo "$root_dir/boot" || findmnt -no TARGET -T "$limine")"; rel="${dir#"$mp"}"; [[ "$mp" == / ]] && rel="$dir"
  cp "$here/limine-1868.jpg" "$dir/scriptorium.jpg"; unblock "$limine"
  sed -i -E "s/^(wallpaper|wallpaper_style|backdrop|term_palette|term_palette_bright|term_background|term_foreground|term_background_bright|term_foreground_bright|term_margin|term_margin_gradient|interface_branding|interface_branding_colou?r):/$OFF&/" "$limine"
  c() { local h; h="$(colour "$1")"; echo "${h#\#}"; }; pal8() { local o="" i; for i in $1; do o+="${o:+;}$(c "ansi$i")"; done; echo "$o"; }
  { echo "$M"; echo "interface_branding: In principio creavit Deus caelum et terram"; echo "interface_branding_colour: 1"; echo "wallpaper: boot():$rel/scriptorium.jpg"; echo "wallpaper_style: stretched"
    echo "term_palette: $(pal8 "0 1 2 3 4 5 6 7")"; echo "term_palette_bright: $(pal8 "8 9 10 11 12 13 14 15")"; echo "term_background: 18$(c page)"; echo "term_foreground: $(c ink)"; echo "term_background_bright: 18$(c tint)"; echo "term_foreground_bright: $(c accent)"; echo "term_margin: 110"; echo "term_margin_gradient: 0"; echo "$E"; cat "$limine"; } > "$limine.new"
  cat "$limine.new" > "$limine"; rm -f "$limine.new"; echo "Limine: the menu is on. To undo it: sudo bash $0 --uninstall"; done_=1
fi
if (( ! done_ )); then
  if [[ -d /boot/loader/entries || -d /efi/loader/entries || -d /boot/efi/loader/entries ]]; then echo "You have systemd-boot, which can't be themed. Its menu is plain text."; else echo "No GRUB or Limine found. Nothing was changed."; fi; exit 1
fi
