"""The icons: folders are bound books, files are leaves of parchment, applications are small heraldic tiles.
The drawings on them come from game-icons.net (CC BY 3.0). Colours are written as {names} and filled in when installing.
usage: icons.py PATH/TO/game-icons (git clone https://github.com/game-icons/icons)"""
import glob, os, re, shutil, sys
SRC = sys.argv[1]; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "icons", "theme"); used = {}
def art(n):
    if "/" in n:      # the cloud of "sun-cloud" without the sun
        a = art(n.split("/")[0]); return '<g transform="translate(0 -55)">' + re.sub(r' d="[^"]*?z(M[^"]*)"', r' d="\1"', a, count=1) + "</g>"
    f = sorted(glob.glob(f"{SRC}/*/{n}.svg") + glob.glob(f"{SRC}/*/*/{n}.svg")); assert f, n; used[n] = os.path.relpath(f[0], SRC).split("/")[0]
    s = open(f[0]).read().split(">", 1)[1].rsplit("</svg>", 1)[0]; s = re.sub(r'<path d="M0 0h512v512H0z"[^>]*/>', "", s); return re.sub(r'\s(fill|stroke|fill-opacity)="[^"]*"', "", s)
def put(n, x, y, s, c): return f'<g transform="translate({x} {y}) scale({s / 512:.5f})" fill="{{{c}}}">{art(n)}</g>'
SVG = lambda b, v=48: f'<svg xmlns="http://www.w3.org/2000/svg" width="{v}" height="{v}" viewBox="0 0 {v} {v}">{b}</svg>'
def book(emblem=None, cover="leather"):
    """a codex seen from the front: the block of leaves shows on the right and below, raised bands on the spine"""
    b = '<path d="M9 5.5h31.5v37H9z" fill="{page}" stroke="{ink}"/><path d="M40.5 41H11M39 7v35" stroke="{thin}" stroke-width=".8" fill="none"/>'
    b += f'<path d="M7.5 4.5h30v35h-30z" fill="{{{cover}}}" stroke="{{ink}}"/><path d="M7.5 4.5h5.2v35H7.5z" fill="{{spine}}" stroke="{{ink}}"/>'
    b += "".join(f'<path d="M7 {y}h6.2" stroke="{{gold}}" stroke-width="1.3"/>' for y in (11, 18, 26, 33)) + '<path d="M15 7h20.2v30H15z" fill="none" stroke="{gold}" stroke-width=".8"/>'
    b += '<path d="M37.5 13.2h3.4v2.6h-3.4zM37.5 28.2h3.4v2.6h-3.4z" fill="{gold}" stroke="{ink}" stroke-width=".7"/>'
    return SVG(b + (put(emblem, 16.6, 13.4, 17, "gold") if emblem else '<path d="M25.1 15.5l5 6.5-5 6.5-5-6.5z" fill="none" stroke="{gold}" stroke-width="1.2"/>'))
def leaf(emblem=None, tone="ink"):
    """a leaf of parchment, a little uneven at the foot, with a rubric and lines, or with a drawing"""
    b = '<path d="M9.5 4.5h29v38.2l-3.6-1.4-4.2 1.7-4.5-1.5-4.4 1.6-4.3-1.7-4 1.5-4-1.2z" fill="{page}" stroke="{ink}"/><path d="M12.4 7.4h23.2v31H12.4z" fill="none" stroke="{thin}" stroke-width=".6"/>'
    if emblem: return SVG(b + put(emblem, 14.6, 12.4, 18.8, tone))
    return SVG(b + '<path d="M15 11h6v6h-6z" fill="{gules}"/><path d="M23 12h10M23 16h10M15 20.5h18M15 24.5h18M15 28.5h18M15 32.5h11" stroke="{ink}" stroke-width="1.3" fill="none"/>')
def tile(charge, field):
    return SVG(f'<path d="M3.5 3.5h41v41h-41z" fill="{{{field}}}" stroke="{{ink}}"/><path d="M6 6h36v36H6z" fill="none" stroke="{{charge}}" stroke-width=".9"/>' + put(charge, 8.6, 8.6, 30.8, "charge"))
def sign(n): return f'<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="-16 -16 544 544"><style id="current-color-scheme" type="text/css">.ColorScheme-Text{{color:{{ink}}}}</style><g class="ColorScheme-Text" fill="currentColor">{art(n)}</g></svg>'

shutil.rmtree(OUT, ignore_errors=True)
def write(d, names, svg):
    names = names.split(); os.makedirs(f"{OUT}/{d}", exist_ok=True); open(f"{OUT}/{d}/{names[0]}.svg", "w").write(svg)
    for n in names[1:]:
        if not os.path.lexists(f"{OUT}/{d}/{n}.svg"): os.symlink(names[0] + ".svg", f"{OUT}/{d}/{n}.svg")
# ---------------------------------------------------------------- folders
P = "places"
write(P, "folder inode-directory folder-blue folder-red folder-brown folder-grey folder-black folder-cyan folder-green folder-magenta folder-orange folder-violet folder-yellow folder-new stock_folder gtk-directory", book())
write(P, "folder-open folder-drag-accept folder-visiting", book("open-book"))
for n, e in {"user-home folder-home folder_home": "castle", "user-desktop desktop": "quill-ink", "folder-documents folder-text folder-txt": "scroll-unfurled", "folder-download folder-downloads": "open-chest", "folder-music folder-sound": "lyre", "folder-pictures folder-images folder-image folder-picture": "mona-lisa", "folder-videos folder-video": "film-strip", "folder-templates": "wax-tablet",
             "folder-publicshare folder-public": "church", "folder-games folder-game": "chess-knight", "folder-development folder-script folder-git folder-code": "gear-hammer", "folder-remote folder-network network-workgroup network-server": "compass", "folder-cloud folder-gdrive folder-onedrive folder-owncloud folder-dropbox folder-nextcloud": "eagle-emblem", "folder-favorites folder-important folder-bookmark": "fleur-de-lys", "folder-locked folder-private folder-encrypted": "padlock", "folder-mail": "wax-seal", "folder-saved-search folder-recent folder-temp": "hourglass", "folder-library folder-book folder-books folder-calibre": "bookshelf", "folder-fonts folder-font": "quill", "folder-tar folder-archive folder-backup": "knapsack", "folder-root": "stone-block"}.items(): write(P, n, book(e))
write(P, "user-trash", tile("barrel", "sable")); write(P, "user-trash-full", tile("barrel", "gules"))
# ---------------------------------------------------------------- files
M = "mimetypes"
write(M, "text-x-generic text-plain text-x-readme text-markdown text-x-log text-x-copying text-x-authors unknown application-x-generic application-octet-stream text-x-generic-template application-x-zerosize application-msword application-vnd.openxmlformats-officedocument.wordprocessingml.document application-vnd.oasis.opendocument.text x-office-document application-rtf text-rtf", leaf())
for n, e, t in (("application-pdf x-office-document-pdf gnome-mime-application-pdf", "scroll-unfurled", "gules"), ("audio-x-generic audio-mpeg audio-mp3 audio-flac audio-x-flac audio-ogg audio-x-vorbis+ogg audio-x-wav audio-wav audio-mp4 audio-x-m4a audio-x-opus+ogg audio-midi audio-x-mpegurl", "lyre", "ink"), ("image-x-generic image-png image-jpeg image-gif image-webp image-svg+xml image-bmp image-tiff image-avif image-x-xcf application-x-krita", "mona-lisa", "ink"), ("video-x-generic video-mp4 video-x-matroska video-webm video-mpeg video-x-msvideo video-quicktime", "film-strip", "ink"),
                ("package-x-generic application-zip application-x-tar application-x-compressed-tar application-x-7z-compressed application-vnd.rar application-x-rar application-gzip application-x-xz-compressed-tar application-zstd application-x-zstd-compressed-tar application-x-archive application-vnd.debian.binary-package application-x-rpm application-x-deb application-vnd.flatpak application-vnd.android.package-archive application-java-archive", "knapsack", "ink"), ("text-x-script application-x-shellscript text-x-python text-x-csrc text-x-c++src text-x-chdr text-x-rust text-x-go text-x-java text-x-lua text-x-makefile application-javascript text-javascript text-x-typescript application-typescript application-json application-x-yaml text-x-yaml application-toml text-css text-x-qml text-x-cmake text-x-patch application-x-php application-xml text-xml application-sql", "gear-hammer", "ink"), ("text-html application-xhtml+xml", "compass", "azure"),
                ("x-office-spreadsheet application-vnd.ms-excel application-vnd.openxmlformats-officedocument.spreadsheetml.sheet application-vnd.oasis.opendocument.spreadsheet text-csv", "abacus", "vert"), ("x-office-presentation application-vnd.ms-powerpoint application-vnd.openxmlformats-officedocument.presentationml.presentation application-vnd.oasis.opendocument.presentation", "public-speaker", "ink"), ("application-x-executable application-x-sharedlib application-x-pie-executable application-vnd.appimage application-x-ms-dos-executable application-x-desktop", "gears", "ink"), ("font-x-generic font-ttf font-otf application-x-font-ttf application-x-font-otf font-woff", "quill", "ink"), ("application-epub+zip application-x-mobipocket-ebook application-x-fictionbook+xml", "open-book", "gules"),
                ("application-x-cd-image application-x-iso9660-image application-x-raw-disk-image application-vnd.efi.iso", "locked-chest", "ink"), ("application-pgp-keys application-pgp-signature application-x-x509-ca-cert application-certificate application-x-keepass2", "skeleton-key", "gules"), ("message-rfc822 text-calendar text-vcard x-office-address-book x-office-calendar", "wax-seal", "gules")): write(M, n, leaf(e, t))
# ---------------------------------------------------------------- things
for n, e in {"drive-harddisk drive-harddisk-system drive-harddisk-solidstate drive-multidisk": "locked-chest", "drive-removable-media drive-removable-media-usb media-removable media-flash drive-harddisk-usb": "skeleton-key", "computer computer-laptop video-display": "quill-ink", "media-optical drive-optical": "sundial", "camera-photo camera": "photo-camera", "network-wireless network-wired": "compass", "audio-headphones audio-card audio-speakers multimedia-player": "lyre"}.items(): write("devices", n, tile(e, "sable"))
# ---------------------------------------------------------------- applications: charge, field, names
A = """fox|or|firefox firefox-esr org.mozilla.firefox firefox-developer-edition firefox-nightly firefox-beta firefox-default-browser
wolf-head|azure|librewolf io.gitlab.librewolf-community
lion|gules|brave brave-browser brave-desktop com.brave.Browser brave-origin
astrolabe|vert|google-chrome google-chrome-stable com.google.Chrome chrome google-chrome-beta google-chrome-unstable
compass|azure|chromium chromium-browser org.chromium.Chromium ungoogled-chromium io.github.ungoogled_software.ungoogled_chromium thorium-browser cachy-browser helium
drakkar|vert|microsoft-edge microsoft-edge-stable com.microsoft.Edge microsoft-edge-dev
crown-of-thorns|gules|opera com.opera.Opera opera-gx
violin|gules|vivaldi vivaldi-stable com.vivaldi.Vivaldi
cowled|purpure|tor-browser torbrowser torbrowser-launcher org.torproject.torbrowser-launcher mullvad-browser net.mullvad.MullvadBrowser
lotus|sable|zen-browser zen app.zen_browser.zen zen-twilight
owl|azure|floorp one.ablaze.floorp waterfox net.waterfox.waterfox
globe|azure|web-browser internet-web-browser browser www-browser applications-internet org.gnome.Epiphany epiphany konqueror org.kde.konqueror falkon org.kde.falkon qutebrowser org.qutebrowser.qutebrowser midori webapp-manager
peace-dove|azure|telegram telegram-desktop org.telegram.desktop telegramdesktop org.telegram.desktop-tray ayugram ayugram-desktop com.ayugram.desktop io.github.kotatogram kotatogram-desktop 64gram io.github.tdesktop_x64.TDesktop materialgram paper-plane
jester-hat|purpure|discord com.discordapp.Discord discord-canary com.discordapp.DiscordCanary discord-ptb vesktop dev.vencord.Vesktop webcord io.github.spacingbat3.webcord legcord app.legcord.Legcord armcord equibop org.equicord.equibop
hunting-horn|vert|whatsapp whatsapp-desktop com.rtosta.zapzap zapzap com.github.eneshecan.WhatsAppForLinux whatsie
raven|azure|signal signal-desktop org.signal.Signal
conversation|vert|element element-desktop im.riot.Riot slack com.slack.Slack fractal org.gnome.Fractal org.gajim.Gajim nheko teams-for-linux com.github.IsmaelMartinez.teams_for_linux zulip hexchat
wax-seal|gules|thunderbird org.mozilla.Thunderbird mail-client internet-mail evolution org.gnome.Evolution kmail geary org.gnome.Geary betterbird net.betterbird.Betterbird
lyre|vert|spotify com.spotify.Client spotify-client spotify-launcher spotify-qt
harp|gules|multimedia-audio-player rhythmbox org.gnome.Rhythmbox3 org.kde.elisa elisa strawberry org.strawberrymusicplayer.strawberry clementine audacious lollypop org.gnome.Music tidal-hifi feishin youtube-music
quill-ink|sable|utilities-terminal terminal org.kde.konsole konsole gnome-terminal org.gnome.Terminal org.gnome.Console org.gnome.Ptyxis kitty Alacritty alacritty com.mitchellh.ghostty foot org.wezfurlong.wezterm xterm yakuake tilix com.gexperts.Tilix xfce4-terminal org.codeberg.dnkl.foot
bookshelf|gules|system-file-manager org.kde.dolphin dolphin nemo org.gnome.Nautilus org.gnome.Files nautilus thunar org.xfce.thunar pcmanfm pcmanfm-qt caja krusader folder-manager
quill|sable|accessories-text-editor text-editor org.kde.kate kate kwrite org.kde.kwrite xed gedit org.gnome.gedit org.gnome.TextEditor mousepad notepadqq featherpad
scroll-quill|azure|code visual-studio-code com.visualstudio.code vscodium com.vscodium.codium code-oss com.visualstudio.code-oss cursor zed dev.zed.Zed sublime-text jetbrains-idea intellij-idea org.kde.kdevelop windsurf
feather|vert|nvim neovim vim gvim emacs neovide helix
crystal-growth|purpure|obsidian md.obsidian.Obsidian logseq joplin
skeleton-key|gules|keepassxc org.keepassxc.KeePassXC keepass bitwarden com.bitwarden.desktop org.gnome.World.Secrets kwalletmanager seahorse org.gnome.seahorse.Application 1password
clockwork|sable|steam com.valvesoftware.Steam steam-launcher steam-native
chess-knight|vert|applications-games lutris net.lutris.Lutris heroic com.heroicgameslauncher.hgl org.prismlauncher.PrismLauncher prismlauncher minecraft bottles com.usebottles.bottles retroarch org.libretro.RetroArch
gears|sable|preferences-system systemsettings org.kde.systemsettings cinnamon-settings org.gnome.Settings gnome-control-center preferences-desktop system-settings csd-settings kcontrol
abacus|vert|accessories-calculator org.kde.kcalc kcalc org.gnome.Calculator gnome-calculator galculator libreoffice-calc
sundial|or|office-calendar org.kde.merkuro.calendar korganizer org.gnome.Calendar gnome-calendar org.gnome.clocks preferences-system-time kalarm
palette|purpure|gimp org.gimp.GIMP krita org.kde.krita applications-graphics kolourpaint org.kde.kolourpaint drawing com.github.maoschanz.drawing pinta com.github.PintaProject.Pinta
paint-brush|azure|inkscape org.inkscape.Inkscape blender org.blender.Blender darktable org.darktable.Darktable figma-linux
scroll-unfurled|azure|libreoffice-writer libreoffice-startcenter libreoffice-main libreoffice applications-office onlyoffice-desktopeditors org.onlyoffice.desktopeditors wps-office-wpsmain
public-speaker|or|libreoffice-impress
open-book|gules|okular org.kde.okular xreader evince org.gnome.Evince org.gnome.Papers org.pwmt.zathura document-viewer foliate com.github.johnfactotum.Foliate accessories-dictionary
book-pile|sable|anki net.ankiweb.Anki calibre calibre-gui com.calibre_ebook.calibre org.gnome.Books zotero org.zotero.Zotero
mona-lisa|or|gwenview org.kde.gwenview xviewer eog org.gnome.eog org.gnome.Loupe image-viewer shotwell pix nomacs org.nomacs.ImageLounge digikam qimgv
film-projector|sable|vlc org.videolan.VLC mpv io.mpv.Mpv org.kde.haruna haruna celluloid io.github.celluloid_player.Celluloid totem org.gnome.Totem multimedia-video-player hypnotix smplayer org.kde.dragonplayer
video-camera|gules|obs com.obsproject.Studio kdenlive org.kde.kdenlive openshot shotcut org.shotcut.Shotcut
photo-camera|sable|applets-screenshooter spectacle org.kde.spectacle flameshot org.flameshot.Flameshot accessories-screenshot org.gnome.Screenshot
hourglass|sable|utilities-system-monitor org.kde.plasma-systemmonitor ksysguard org.gnome.SystemMonitor gnome-system-monitor btop htop io.missioncenter.MissionCenter
barrel|or|system-software-install mintinstall plasmadiscover org.kde.discover org.gnome.Software pamac-manager octopi shelly bauh gdebi mintupdate system-software-update cachyos-hello org.cachyos.hello
knapsack|or|ark org.kde.ark file-roller org.gnome.FileRoller utilities-file-archiver peazip qbittorrent org.qbittorrent.qBittorrent transmission com.transmissionbt.Transmission deluge
locked-chest|sable|gnome-disks org.gnome.DiskUtility partitionmanager org.kde.partitionmanager gparted org.kde.filelight filelight baobab org.gnome.baobab timeshift btrfs-assistant
spyglass|sable|system-search kfind catfish org.kde.krunner krunner edit-find
whale-tail|azure|docker docker-desktop podman-desktop io.podman_desktop.PodmanDesktop portainer
castle|sable|mullvad-vpn net.mullvad.MullvadVPN firewall-config gufw security-high protonvpn protonvpn-gui
bee|or|bazaar io.github.kolunmi.Bazaar dbeaver io.dbeaver.DBeaverCommunity postman com.getpostman.Postman insomnia"""
for l in A.split("\n"): c, f, n = l.split("|"); write("apps", n, tile(c, f))
# ---------------------------------------------------------------- one-colour signs for sidebars and lists; the desktop tints them
for n, e in {"folder folder-open": "white-book", "user-home go-home": "castle", "user-desktop": "quill-ink", "folder-documents": "scroll-unfurled", "folder-download folder-downloads": "open-chest", "folder-music": "lyre", "folder-pictures": "mona-lisa", "folder-videos": "film-strip", "folder-templates": "wax-tablet", "folder-publicshare": "church", "folder-remote network-workgroup network-server": "compass", "user-trash user-trash-full": "barrel", "drive-harddisk drive-harddisk-system drive-harddisk-solidstate": "locked-chest", "drive-removable-media drive-removable-media-usb media-removable": "skeleton-key", "document-open-recent folder-recent": "hourglass", "user-bookmarks bookmark-new": "bookmarklet", "starred user-favorites xapp-user-favorites emblem-favorite": "fleur-de-lys", "computer": "quill-ink", "edit-find system-search folder-saved-search": "spyglass"}.items(): write("symbolic", " ".join(x + "-symbolic" for x in n.split()), sign(e))

# ---------------------------------------------------------------- the panel: Wi-Fi is a thurible and its smoke, the battery a candle, Bluetooth the helmet of King Harald
import itertools, math
S = "status"; BARE = lambda b: f'<svg xmlns="http://www.w3.org/2000/svg" width="22" height="22" viewBox="0 0 22 22"><style id="current-color-scheme" type="text/css">.ColorScheme-Text{{color:{{ink}}}}</style><g class="ColorScheme-Text" fill="currentColor">{b}</g></svg>'
def at(n, x, y, s, o=1): return f'<g transform="translate({x} {y}) scale({s / 512:.5f})"' + (f' opacity="{o}"' if o != 1 else "") + f'>{art(n)}</g>'
def arc(cx, cy, r, w, a, b, o=1):      # a filled piece of a ring, because GTK tints fills and leaves strokes alone
    q = lambda R, t: f"{cx + R * math.cos(math.radians(t)):.2f} {cy + R * math.sin(math.radians(t)):.2f}"
    return f'<path d="M{q(r, a)}A{r} {r} 0 0 1 {q(r, b)}L{q(r - w, b)}A{r - w} {r - w} 0 0 0 {q(r - w, a)}Z"' + (f' opacity="{o}"' if o != 1 else "") + "/>"
STRUCK = '<path d="M2.2 18.4L18.4 2.2l1.5 1.5L3.7 19.9z"/>'
# a thurible: the bowl on its foot, the pierced lid, and the chains held apart. The smoke goes up from it in the three waves everyone knows
THURIBLE = '<path d="M6.900 15.500h8.200c0 2.300-1.300 3.700-2.900 4.200v.7h1.700v1.100H8.100v-1.100h1.700v-.7c-1.600-.5-2.900-1.900-2.900-4.200z"/><path fill-rule="evenodd" d="M7.300 14.700c.1-1.700 1.300-2.500 2.900-2.800V11h1.600v.9c1.600.3 2.800 1.100 2.900 2.800zm1.900-.7h1v-.9c-.6.1-.9.4-1 .9zm2.600 0h1c-.1-.5-.4-.8-1-.9z"/>' + ''.join(f'<path d="M{11 + d * (4.5 + 1.52 * i) - .62:.2f} {14.3 - .92 * i:.2f}a.62.62 0 1 0 1.240 0a.62.62 0 1 0-1.240 0z"/>' for d in (-1, 1) for i in range(4)) + ''
def smoke(r, w, o=1, half=41, n=36):
    """one wave: an arc that swells in the middle, wavers a little, and curls over at its ends"""
    cx, cy = 11, 13.4; up, down = [], []
    for i in range(n + 1):
        t = -1 + 2 * i / n; a = math.radians(-90 + half * t); q = r + .34 * math.sin(t * math.pi * 2.0) * (r / 9) - .5 * max(0, abs(t) - .8) / .2; h = w / 2 * (1 - .62 * abs(t) ** 2.4)
        for R_, l in ((q + h, up), (q - h, down)): l.append(f"{cx + R_ * math.cos(a):.2f} {cy + R_ * math.sin(a):.2f}")
    return f'<path d="M{"L".join(up + down[::-1])}Z"' + (f' opacity="{o}"' if o != 1 else "") + "/>"
def thurible(n, extra="", dim=.25, last=1): return THURIBLE + "".join(smoke(r, 1.75, (last if i == n - 1 else 1) if i < n else dim) for i, r in enumerate((4.9, 8.2, 11.500))) + extra
LOCK = '<path d="M15.500 15v-1.300a2 2 0 0 1 4 0V15h.8v5h-5.600v-5zm1.200 0h1.600v-1.300a.8.8 0 0 0-1.600 0z"/>'
def candle(v, lit=False, mark=""):      # what is left of the wax out of thirteen, in its holder; the flame burns while it is being filled
    h = 10.5 * v / 100; top = 18 - h
    b = '<path d="M3 18h16v1.200l-2 1.600H5L3 19.200z"/><path d="M19 17.400a2 2 0 1 0 0-3.800 2 2 0 0 0 0 3.800zm0-1a1 1 0 1 1 0-1.800 1 1 0 0 1 0 1.800z"/><path d="M7.500 7.500h7V18h-7z" opacity=".25"/>'
    b += f'<path d="M7.500 {top + .6:.2f}q1.700-1.400 3.500-.5t3.500.3V18h-7z"/>' if v > 4 else ""
    if lit: b += f'<path d="M11 {max(.4, top - 7.2):.2f}c2.600 2.600 2.800 4.200 1.900 5.500a2.400 2.400 0 0 1-3.800 0c-.9-1.300.4-3 1.900-5.500z"/>'
    else: b += f'<path d="M10.600 {top - 2:.2f}h.8v2.400h-.8z"/>'
    return BARE(b + mark)
def horn(n, struck=False): return BARE(at("hunting-horn", .2, 2.8, 15.500, .45 if struck else 1) + (STRUCK if struck else "".join(arc(9.500, 11, r, 1.300, -34, 34, 1 if i < n else .25) for i, r in enumerate((8, 10.300, 12.300)))))
def voice(n, struck=False): return BARE(at("sing", 0, 2.500, 16, .45 if struck else 1) + (STRUCK if struck else "".join(arc(8, 12, r, 1.300, -30, 30, 1 if i < n else .25) for i, r in enumerate((8.500, 10.800, 13)))))
def status(names, svg):      # each name with and without the suffix, and as Cinnamon's own set calls it
    n = names.split(); write(S, " ".join(n + [x + "-symbolic" for x in n] + [f"xsi-{x}-symbolic" for x in n]), svg)
def plain(n, struck=False, o=1, extra=""): return BARE(at(n, 1, 1, 20, o) + (STRUCK if struck else "") + extra)
for lv, n, last in ((0, 0, 1), (20, 1, 1), (25, 1, 1), (40, 2, .55), (50, 2, 1), (55, 2, 1), (60, 2, 1), (75, 3, .55), (80, 3, 1), (100, 3, 1)):
    q = [f"network-wireless-{lv}", f"network-wireless-connected-{lv:02d}", f"nm-signal-{lv}"] + ([] if lv else ["network-wireless-connected-00"])
    status(" ".join(dict.fromkeys(q)), BARE(thurible(n, last=last))); status(f"network-wireless-{lv}-locked nm-signal-{lv}-secure network-wireless-{lv}-limited", BARE(thurible(n, LOCK, last=last)))
for k, n in (("none", 0), ("weak", 1), ("ok", 2), ("good", 3), ("excellent", 3)): status(f"network-wireless-signal-{k}", BARE(thurible(n))); status(f"network-wireless-signal-{k}-secure", BARE(thurible(n, LOCK)))
status("network-wireless network-wireless-on network-wireless-connected network-wireless-available network-wireless-hotspot network-wireless-activated", BARE(thurible(3))); status("network-wireless-encrypted network-wireless-connected-locked", BARE(thurible(3, LOCK)))
status("network-wireless-disconnected network-wireless-off network-wireless-disabled network-wireless-offline network-wireless-hardware-disabled network-wireless-no-route network-offline network-disconnected network-error", BARE(thurible(0, STRUCK, .2))); status("network-wireless-acquiring network-idle network-transmit network-receive network-transmit-receive", BARE(thurible(1)))
status("network-wired network-wired-activated network-wired-on network-connect network-card nm-device-wired network-wired-available", plain("rope-coil")); status("network-wired-disconnected network-wired-offline network-wired-unavailable network-wired-no-route network-disconnect", plain("rope-coil", True, .5)); status("network-wired-acquiring", plain("rope-coil", o=.5))
status("network-vpn network-vpn-connected network-wired-activated-locked", plain("drawbridge")); status("network-vpn-disconnected network-vpn-disabled network-vpn-acquiring", plain("drawbridge", o=.45)); status("network-flightmode-on flightmode-on airplane-mode network-flightmode-off flightmode-off", plain("angel-wings"))
for g in (0, 20, 25, 40, 50, 60, 75, 80, 100): status(" ".join(f"network-mobile-{g}{t}{l}" for t in ("", "-lte", "-5g", "-umts", "-hspa", "-hsdpa", "-hsupa", "-edge", "-gprs") for l in ("", "-locked")), BARE(thurible(0 if g < 20 else 1 if g < 50 else 2 if g < 80 else 3)))
status("network-mobile-on network-mobile-available network-cellular network-mobile", BARE(thurible(3))); status("network-mobile-off", BARE(thurible(0, STRUCK)))
status("network-bluetooth-activated bluetooth-active bluetooth network-bluetooth blueman blueman-tray blueman-active preferences-system-bluetooth preferences-system-bluetooth-activated bluetooth-connected bluetooth-paired bluetooth-acquiring", plain("viking-helmet")); status("network-bluetooth-inactive network-bluetooth-disconnected bluetooth-disconnected preferences-system-bluetooth-inactive", plain("viking-helmet", o=.55)); status("bluetooth-disabled blueman-disabled network-bluetooth-disabled bluetooth-hardware-disabled bluetooth-off", plain("viking-helmet", True, .5)); status("network-bluetooth-activated-locked", plain("viking-helmet", extra=LOCK))
PR = ("", "-profile-powersave", "-profile-performance", "-profile-balanced")
for v in range(0, 101, 10):
    status(" ".join([f"battery-{v:03d}{x}" for x in PR] + [f"battery-level-{v}"]), candle(v)); status(" ".join([f"battery-{v:03d}-charging{x}" for x in PR] + [f"battery-level-{v}-charging"]), candle(v, True))
for k, v in (("empty", 0), ("caution", 10), ("low", 20), ("good", 60), ("full", 100)): status(f"battery-{k}", candle(v)); status(f"battery-{k}-charging", candle(v, True))
status("battery battery-full-charged battery-level-100-charged battery-level-100-plugged-in battery-ac-adapter ac-adapter battery-profile-balanced", candle(100, True)); status("battery-missing battery-disabled", candle(0)); status("battery-profile-performance power-profile-performance", plain("torch")); status("battery-profile-powersave power-profile-power-saver", plain("candle-flame")); status("power-profile-balanced", plain("lantern-flame"))
status("audio-volume-muted audio-off audio-volume-muted-blocking audio-volume-muted-blocked", horn(0, True)); status("audio-volume-low", horn(1)); status("audio-volume-medium", horn(2)); status("audio-volume-high audio-volume-high-warning audio-volume-high-danger audio-volume-overamplified audio-on audio-ready multimedia-volume-control", horn(3))
status("microphone-sensitivity-muted mic-off microphone-disabled microphone-hardware-disabled", voice(0, True)); status("microphone-sensitivity-low", voice(1)); status("microphone-sensitivity-medium", voice(2)); status("microphone-sensitivity-high mic-on mic-ready audio-input-microphone microphone", voice(3)); status("audio-headphones audio-headset", plain("lute" if glob.glob(f"{SRC}/*/lute.svg") else "lyre"))
status("office-calendar view-calendar x-office-calendar view-calendar-day view-calendar-month calendar-month calendar", BARE('<path d="M6 1.500h1.800V4H6zM14.200 1.500H16V4h-1.800z"/><path d="M2.500 3h17v17h-17zm1.300 5.800v9.900h14.400V8.800z" fill-rule="evenodd"/><path d="M10.100 10h1.800v2.300h2.500v1.800h-2.500v3.700h-1.800v-3.700H7.600v-1.800h2.500z"/><path d="M4.900 9.900h1.200v1.200H4.900zM15.900 9.900h1.200v1.200h-1.200zM4.900 16.400h1.200v1.200H4.900zM15.900 16.400h1.200v1.200h-1.200z"/>'))      # a leaf of the calendar with a feast on it
for n, e in {"preferences-system-time clock appointment-soon alarm-symbolic": "hourglass", "display-brightness display-brightness-high brightness-high low-brightness high-brightness brightness-low display-brightness-medium display-brightness-low": "eclipse-flare", "redshift-status-on night-light night-light-on redshift-status-day": "candles", "redshift-status-off night-light-disabled": "candle-light", "weather-clear-night-status": "night-sky",
             "notifications notification-active notification-inactive preferences-desktop-notification preferences-desktop-notification-bell notification-new empty-notif new-notification notification-progress-active notification-progress-inactive": "wax-seal", "notifications-disabled notification-disabled notifications-dnd do-not-disturb": "silenced", "klipper edit-paste clipboard gpaste": "wax-tablet", "kdeconnect kdeconnect-tray phone smartphone kdeconnect-tray-on smartphoneconnected": "raven", "device-notifier drive-removable-media-usb-pendrive": "skeleton-key",
             "update-none update-low update-medium update-high system-software-update software-update-available software-updates-updates mintupdate-up-to-date mintupdate-updates-available mintupdate mintupdate-checking software-update-urgent": "scroll-quill", "input-keyboard input-keyboard-virtual input-keyboard-virtual-on input-keyboard-virtual-off": "quill", "input-caps-on caps-lock caps-lock-on": "jewel-crown", "input-touchpad-on input-touchpad touchpad": "feather", "input-touchpad-off touchpad-disabled": "feathered-wing",
             "system-shutdown system-shutdown-panel application-exit": "candle-flame", "system-reboot system-restart view-refresh-reboot": "ouroboros", "system-log-out": "exit-door", "system-lock-screen object-locked": "padlock", "system-suspend system-suspend-inhibited": "sleepy", "system-suspend-hibernate system-hibernate": "bear-head", "system-switch-user user-identity user user-info user-symbolic system-users user-available avatar-default": "monk-face", "printer printer-printing printer-info": "abbot-meeple", "preferences-desktop-accessibility": "prayer", "media-playback-status plasma-media-controller": "lyre", "camera-on camera-ready camera-web": "photo-camera", "applets-colorpicker": "drop",
             "weather-clear weather-clear-wind": "sun-priest", "weather-clear-night weather-clear-wind-night": "night-sky", "weather-few-clouds weather-few-clouds-night weather-clouds weather-clouds-night weather-few-clouds-wind": "sun-cloud", "weather-overcast weather-many-clouds weather-many-clouds-wind": "sun-cloud/cloud", "weather-fog weather-mist": "fog", "weather-showers weather-showers-scattered weather-showers-day weather-showers-night weather-showers-scattered-day weather-showers-scattered-night": "raining", "weather-freezing-rain weather-hail weather-snow-rain": "heavy-rain", "weather-snow weather-snow-scattered weather-snow-scattered-day weather-snow-scattered-night": "snowing", "weather-storm weather-storm-day weather-storm-night weather-severe-alert": "lightning-storm", "weather-windy": "wind-slap", "weather-none-available": "rooster"}.items(): status(n, plain(e))
status("camera-off camera-disabled", plain("photo-camera", True, .5)); status("network-mobile-off-locked", BARE(thurible(0, STRUCK)))
W = os.path.join(OUT, "..", "..", "widgets", "weather"); shutil.rmtree(W, ignore_errors=True); os.makedirs(W)      # the same drawings for the weather widget, which colours them itself
for n, e in {"clear": "sun-priest", "night": "night-sky", "partly": "sun-cloud", "cloud": "sun-cloud/cloud", "fog": "fog", "drizzle": "umbrella", "rain": "raining", "heavy": "heavy-rain", "snow": "snowing", "storm": "lightning-storm", "cock": "rooster"}.items(): open(f"{W}/{n}-symbolic.svg", "w").write(sign(e).replace("{ink}", "#000"))
D = dict(apps="Applications", devices="Devices", mimetypes="MimeTypes", places="Places", symbolic="Places", status="Status")
open(f"{OUT}/index.theme", "w").write("[Icon Theme]\nName=@NAME@\nComment=Bound books, parchment and heraldic tiles\nInherits=@INHERITS@\nExample=folder\nDirectories=" + ",".join(D) + "\n" + "".join(f"\n[{d}]\nContext={c}\nSize={ {'symbolic': 16, 'status': 22}.get(d, 48)}\nMinSize=8\nMaxSize=512\nType=Scalable\n" for d, c in D.items()))
who = {}; [who.setdefault(a, []).append(n) for n, a in sorted(used.items())]
open(f"{OUT}/CREDITS.txt", "w").write("The drawings on these icons are from https://game-icons.net, licence CC BY 3.0 (https://creativecommons.org/licenses/by/3.0/).\nThey were placed on books, leaves and tiles and coloured for this theme.\n\n" + "".join(f"{a}: {', '.join(n)}\n" for a, n in who.items())); print(len(used), "drawings", {a: len(n) for a, n in who.items()})
