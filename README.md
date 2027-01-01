# Scriptorium

A Linux desktop after the first printed books: engraved foliage, black ink, one red, and paper. Window borders, a quill pointer, desktop widgets and terminal pieces, for **KDE Plasma 6** and **Cinnamon**.

![Vellum on Cinnamon](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/desktop.jpg)

![Marian by night](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/marian.jpg)

![Requiem](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/requiem.jpg)

![Lent](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/lent.jpg)

![Marian by night on KDE Plasma](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/kde.jpg)

<details><summary>The others, by day and by night</summary>

![Vellum by night](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/desktop-dark.jpg)

![Marian by day](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/marian-light.jpg)

![Lent by night](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/lent-dark.jpg)

![Requiem by day](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/requiem-light.jpg)

</details>

## What is in it

- **Four themes, each light and dark**: Vellum in black and red, Marian in lapis and gold, Lent in violet and ashes, Requiem in black and silver. Each hangs its own wallpaper. One command switches everything together.
- **Engraved borders everywhere**: windows, widgets, taskbar, notifications and menus, with the desktop's own text set in Garamond. The foliage fills the title bar and the title hangs on it on a small sign.
- **A lock screen**: an open prayer book on KDE, engraved plates on Cinnamon. On KDE also a **login** where the book opens at the Creation, and for both a **boot menu** for GRUB and Limine set as a page of 1493.
- **Movement that belongs here**: windows open and close as a codex, menus unroll like a scroll, notifications are let down like a letter, and changing desktops turns the leaf.
- **The Vulgate** with English (Douay-Rheims) or Portuguese (Figueiredo) beside it, offline, as a widget and as the `biblia` command. Now and then a verse is written in small letters on a free part of the desktop, and fades again.
- **A launcher on Alt+Space**: an open book that starts your programs, changes the theme and hangs wallpapers, made with [rofi](https://github.com/davatorium/rofi).
- **A window for all of it**: pick a theme, a wallpaper, the borders, the widgets, the languages and your town, look at the lock screen and put on the boot menu. It is "Scriptorium" in the menu.
- **Small remarks on what is happening**: the hour, the feast, the season, the rain, a battery running low, a crowded Downloads folder.
- **The weather as the abbey's chronicler would set it down**, as a widget and the `tempestas` command.
- **Icons**: folders are bound books, files are leaves, apps are heraldic tiles; in the tray the battery is a candle that burns down and Wi-Fi a thurible, whose smoke rises in one, two or three waves.
- **The liturgical colour of the day** on a ribbon in the widgets and, if you like, on the borders, panel and wallpaper. It changes by itself.
- **Window borders**, engraved or plain. The foliage is Frederic Goudy's, cut in 1918 after Renaissance models.
- **Canonical hours**, with the full texts and the Mass of the day in Latin, English and Portuguese, offline. Also available [on its own](https://github.com/williamdasilvazoia8-blip/canonical-hours).
- **Clock and calendar.** Click a date to see its feast, rank and colour. And a **Spotify** widget that also works with other players.
- **A quill pointer.** The vane turns red over links.
- **For the terminal:** light and dark palettes for Konsole and kitty, a ℣ prompt that answers ℟ when a command fails, a fastfetch layout, and `horae` with a rosary, the Angelus and a votive candle.
- **Panel, menu and colours** to match, with a small cross for the menu button.
- **[Sixteen wallpapers of real art](docs/WALLPAPERS.md)**, up to 8K, from a gospel book of 870 to Burne-Jones, plus one for ultrawide screens.

![The wallpapers](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/wallpapers.jpg)

## Install

In one step:

```sh
curl -fsSL https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/main/get.sh | bash
# the blue theme, dark:
curl -fsSL https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/main/get.sh | bash -s -- --marian --dark
```

Or by hand:

```sh
git clone --depth 1 https://github.com/williamdasilvazoia8-blip/medieval-desktop
cd medieval-desktop
./install.sh --apply
```

It writes only inside your home folder and remembers your current look, so `./install.sh --uninstall` puts it back.

The launcher needs rofi, a small program from your system's own shop: `sudo apt install rofi`, `sudo pacman -S rofi` or `sudo dnf install rofi`. Everything else works without it.

The wallpapers are not part of the download: each is fetched from this repository, a few MB, when you first choose it. `--wallpapers` fetches them all at once.

| Option | |
|---|---|
| none | install the files, switch nothing on |
| `--apply` | switch on the engraved borders, pointer, colours and panel |
| `--apply --plain` | the same with thin double-rule borders |
| `--apply --dark` | the same in bone on black |
| `--apply --marian`, `--lent`, `--requiem` | the same in the other themes |
| `--apply --compact` | engraved borders at two-thirds size |
| `--wallpapers` | fetch all the wallpapers now (120 MB) into `~/.local/share/wallpapers/scriptorium` |
| `--bells` | Notre-Dame's great bell when you log in; `--bells FILE` for your own sound |
| `--angelus` | a notification at 6, 12 and 18 o'clock |
| `--seasons` | borders, panel, KDE accent and wallpaper follow the liturgical colour and season |
| `--accent` | only the KDE accent follows the colour |

Then add the widgets: right-click the desktop, choose **Add Widgets** (KDE) or **Add Desklets** (Cinnamon), and look for "Scriptorium". On KDE, the title bar lettering may need you to log out and in once.

### Updating

```sh
scriptorium-update
```

It fetches what is new, installs it over what you have and reloads the desktop. The look you have switched on stays as it is. Without the command yet: `curl -fsSL https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/main/update.sh | bash`. By hand it is `git pull && ./install.sh`, then log out and in.

### The launcher

![The launcher in the four themes](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/launcher.jpg)

**Alt+Space** opens it and closes it again. On the left page you type and choose, on the right is a picture of what you are about to get. Ctrl+Tab turns to the next list:

- **Programs**: everything in your menu.
- **Themes**: the eight pages of the theme. Choosing one changes the desktop and hangs the wallpaper that belongs to it. The last line opens the Scriptorium window, for borders, widgets and the rest.
- **Wallpapers**: the pictures of this repository, each fetched when you first choose it. Pictures you put in `wallpapers/` of your copy of the repository, or in `~/.local/share/wallpapers/scriptorium`, are listed first.

`scriptorium-rofi themes` or `scriptorium-rofi wallpapers` opens it at that list. Alt+Space belonged to the window menu on Cinnamon and to KRunner on KDE; KRunner still opens with Alt+F2, and uninstalling gives both their key back. To use another key, change "Scriptorium" in the keyboard shortcuts; updates leave it as you set it.

### The Scriptorium window

![The window: themes, wallpapers, desk](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/window.jpg)

Open **Scriptorium** from the menu, or run `scriptorium window`. It has three pages:

- **Themes**: a click on a page changes the whole desktop, widgets included. Below are the borders, the colours of the liturgical year and the movements.
- **Wallpapers**: the sixteen of the theme, or any picture of yours.
- **Desk**: a switch for each widget, the languages of the texts and of the window itself, the town for the weather, the lock screen and the boot menu.

A right-click on its icon in the menu or panel has the themes too.

### Vellum, Marian, Lent and Requiem

```sh
scriptorium marian      # lapis and gold on white, or gold on lapis
scriptorium lent        # violet on ashes, or violet and bone on a dark veil
scriptorium requiem     # black on silver, or silver on black
scriptorium vellum      # black and red on paper, or bone on black
scriptorium marian dark # both at once
scriptorium borders engraved | compact | plain
scriptorium wallpaper   # list them; add a name or a file to hang one, --tidy to delete those you don't use
scriptorium languages la,pt
```

Borders, title signs, switches, icons, taskbar, widgets, terminals and the lock screen change together. The wallpaper changes too: the view of Nuremberg and Dürer's Saint Jerome for Vellum by day and by night, and the Coronations of the Virgin by Fra Angelico and Gentile da Fabriano for Marian. Lent hangs a Crucifixion from a Bohemian missal by day and Zurbarán's House at Nazareth by night; Requiem hangs Castiglione's Raising of Lazarus and Legros's Triumph of Death. Hang another afterwards if you like; it stays until you next change the theme. Uninstalling brings back the one you had before.

### Lock screen, login and boot menu

![The lock screen on KDE](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/lock.jpg)

On KDE the lock screen shows the time, the hour of prayer with its text, the feast, the hours and the month, and a remark on the hour or the day at the foot of the page. The password box and everything that checks it are KDE's own; only the scenery is changed. Its picture follows the season if `--seasons` is on, and can be changed in System Settings > Screen Locking > Appearance.

![The lock screen on Cinnamon](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/lock-cinnamon.jpg)

On Cinnamon the clock and the password box are set in engraved plates over your wallpaper, with the date and a verse of Compline. The verse is the "default message" under Screensaver in the settings, so you can write another.

![The boot menu](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/boot.jpg)

The boot menu is separate, because it needs your password. Press **Put it on** in the Scriptorium window, on the page Desk, or:

```sh
./boot/boot.sh --preview        # see it in a window first (needs grub2-theme-preview and QEMU)
sudo ./boot/boot.sh             # GRUB or Limine, whichever you have; add --marian, --lent, --requiem or --dark
sudo ./boot/boot.sh --uninstall
```

Mint, Ubuntu and others hide the GRUB menu; it is shown for 5 seconds from then on, or add `--keep-hidden` to leave that as it was. systemd-boot draws only text and cannot be themed. The page is set with Goudy's plates and faces a woodcut of the seventh day from the Nuremberg Chronicle of 1493.

### Movement

![Windows, menus and notifications](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/movement.gif)

Windows open and close as a codex (a quarter of a second), menus unroll, notifications are let down like a letter, a minimised window is rolled up, and the leaf turns when you change desktops. The picture shows them slowed down. There is a switch for it in the Scriptorium window.

On KDE it is a KWin effect. It replaces KDE's scale, fade and slide effects while it is on, and `--uninstall` puts those back. Speed follows System Settings > Animation speed. On Cinnamon it is the extension "Scriptorium: movement"; it needs the desktop's effects to be on, and the installer turns them on once. For Alt+Tab as leaves of a book, choose "Scriptorium" under Window Management > Task Switcher.

### The Bible

```sh
biblia Jo 3:16          # names in Latin, English or Portuguese
biblia Ps 22            # the Vulgate's numbering: this is "The Lord is my shepherd"
biblia search lumen lucet
biblia -l pt Gn 1
```

The widget "Biblia Sacra" shows a chapter with the translation beside it; press the name of the book or the number of the chapter to choose another from a table. With "Passing verses" on, one of some three hundred chosen verses is written on the desktop in small letters: the first about a minute after the widget is loaded, then one about every 20 minutes. It looks for a place clear of the widgets and windows, lies under the windows, takes no clicks and fades after some seconds; while windows cover everything it waits. Right-click the widget to see one now.

### The remarks

`titivillus`, named after the demon who collects the mistakes of scribes, has a remark about what is happening now. You meet him on the lock screen, in the player while nothing plays, in the Scriptorium window and, one time in three, in place of a passing verse. He looks only at this computer: the clock and calendar, the battery, the load, how full the disk and Downloads are, and the last weather report. His lines are in `data/quips.json`, sorted by occasion.

### The weather

```sh
tempestas place Porto, Portugal
tempestas
```

Or name the town in the Scriptorium window or in the settings of the weather widget. This is the one part that uses the Internet: it asks [open-meteo.com](https://open-meteo.com) for the weather of that place every half hour, and nothing before you name a town. `tempestas off` stops it.

### Colours for other apps

Installed where each app looks, if you have it: kitty, Konsole, Alacritty, foot, Ghostty, btop, Neovim (`:colorscheme scriptorium-vellum`), VS Code ("Scriptorium" themes), and GTK 4 apps. Files for Obsidian are in `apps/`. Terminals that include `~/.local/share/scriptorium/kitty.conf` and its like follow `scriptorium toggle` by themselves.

### Light and dark

```sh
scriptorium toggle      # or: scriptorium dark, scriptorium light
```

It turns the borders, panel, colours, wallpaper, widgets, reading window and kitty at once, without logging out. The app menu has it too, as "Scriptorium: light or dark". For a key, add that entry under Shortcuts in KDE's System Settings, or `~/.local/bin/scriptorium toggle` under Keyboard, Shortcuts in Cinnamon. On Cinnamon it also uses the dark version of your app theme, if there is one.

A widget can keep its own colours: right-click it, choose Configure, and pick Light or Dark. It keeps them until you next choose a theme for the whole desktop.

### Size and transparency

Every widget can be made larger, smaller, tall or wide. The lettering grows and shrinks with it, and the layout follows the shape: the hours turn into three columns, the calendar moves beside the clock, and the cover sits above the title.

- **KDE:** hold the left button on the widget for a second and drag one of its handles.
- **Cinnamon:** point at the widget and drag its bottom right corner. "Normal size" in its right-click menu undoes it.

**Transparent**, in the right-click menu, lets the wallpaper show through the paper. How much paper is left is set under Configure, down to none. If the lettering is hard to read over your wallpaper, pick Light or Dark there too.

### The colour of the day

![Lent, Laetare Sunday, Saints Peter and Paul, Good Friday](https://raw.githubusercontent.com/wizo-zizo/medieval-desktop/pictures/docs/colours.jpg)

The ribbon on the hours and in the reading window has the colour of the day, and so does the mark under each date in the calendar. White is shown as gold. The colour changes when an hour begins, so a feast that starts with first Vespers changes it the evening before.

To let the rest of the desktop follow:

```sh
./install.sh --seasons     # or, once installed: scriptorium seasons on
scriptorium seasons off                 # back to how it was
```

The corners of the engraved borders, the line along the Cinnamon panel and the KDE accent take the colour. Good Friday and All Souls keep the plain black engraving. The thin double-rule borders have no corners to colour. Nothing goes online or stays running: a timer runs at login and when each hour begins. If you change the times of the hours in `horae.json`, run `scriptorium seasons on` again.

The wallpaper changes with the season, and is fetched when its season begins:

| Season | Wallpaper |
|---|---|
| Advent | Tree of Jesse, Spinola Hours |
| Christmas | Adoration of the Magi, Burne-Jones |
| after Epiphany, and after Pentecost | World map, Nuremberg Chronicle |
| Septuagesima | View of Nuremberg, Nuremberg Chronicle |
| Lent | Crucifixion from a Bohemian missal |
| Passiontide | The House at Nazareth, Zurbarán |
| Easter | Rosa Celeste, Doré |
| Assumption and its octave | Coronation of the Virgin, Gentile da Fabriano |
| November | Adoration of the Lamb, Van Eyck |

A wallpaper you pick yourself stays until the next season begins.

### The calendar

Click a date and its feast and rank take the place of today's above the calendar. The arrows turn the months. Click the name of the month to come back to today. To hide the clock and keep only the calendar, right-click the widget and choose Configure.

### The hours from the keyboard

Press **Super+H** anywhere to bring the hours up over your windows, on the present one.

| Key | |
|---|---|
| arrows, Tab, Home, End | move through the hours, the Mass and the languages |
| Enter or Space | open the hour, or turn a language on or off |
| 1 to 8, and 9 | open that hour at once, 9 being the Mass |
| Escape | close |

In the reading window, Space and the arrows scroll, Ctrl with + or - changes the size, and Escape closes. On KDE you can also click the widget and use the same keys there. To change the shortcut, right-click the widget and choose Configure; on KDE it is under Keyboard Shortcuts.

### Bells at login

```sh
./install.sh --bells                       # three strokes of Emmanuel, the great bell of Notre-Dame de Paris
./install.sh --bells ~/Downloads/mine.oga  # or a sound of your own
```

The recording was made on Christmas Day 2011, as the bells rang for evening Mass. For your own sound, Ogg Vorbis and WAV files are copied as they are. Other formats need `ffmpeg` and are cut to 8 seconds with a fade. `--uninstall` puts your old login sound back.

### Choosing the border by hand on KDE

Plasma stretches a border that doesn't match its size setting, so pick the pair in System Settings, Window Decorations:

| Theme | Border size |
|---|---|
| Scriptorium | Large |
| Scriptorium Engraved | Very Huge |
| Scriptorium Engraved Compact | Huge |

The Dark versions use the same sizes.

### Terminal

Everything below is optional and lives in `~/.local/share/scriptorium`.

```sh
echo 'source ~/.local/share/scriptorium/prompt.bash' >> ~/.bashrc       # or prompt.zsh and ~/.zshrc
echo 'include ~/.local/share/scriptorium/kitty.conf' >> ~/.config/kitty/kitty.conf   # follows light and dark
fastfetch -c ~/.local/share/scriptorium/fastfetch.jsonc
```

In Konsole, choose Scriptorium Vellum (light) or Scriptorium Tenebrae (dark) under Appearance; Konsole has to be switched by hand. Run `horae --help` for the prayers.

## Weight

Borders, frames and icons are static pictures. The widgets call a script that takes about 40 ms and exits. Nothing runs between: the clock wakes once a minute, and the effects cost something only while a window opens. The download is about 23 MB, of which 9 MB are two years of liturgical texts and three Bibles and 4 MB the boot pages. Wallpapers come one by one, when chosen. Where the disk allows, the installed pictures and texts are the very files of the download, not copies, and `scriptorium-update` drops old versions, so neither grows.

## Limits

- Apps that draw their own title bar, such as many GNOME apps and browsers, keep it. In Firefox and Chrome, turn on the system title bar.
- The hours follow the traditional Office under the 1960 rubrics. Texts run from 30 December 2026 to 31 December 2028; `tools/texts-generate.py` extends them.
- About 2% of the Portuguese lines appear in English, because the source has no Portuguese for them. Most are in Matins and the Mass, and they are more frequent in Holy Week.
- The prayer-book lock screen, the login book and the Alt+Tab book are KDE only.
- Tested on Plasma 6.6 (X11) and Cinnamon 6.0 in a virtual machine. The widgets, verses and window were tried on Wayland too. Not yet tried: the movements on Wayland, the Alt+Tab switcher, the boot menu on real hardware (it was checked in QEMU with GRUB), Limine, and the movements and lock screen on Cinnamon 6.4 and later, which were only checked against its source.
- The Portuguese Bible is version 0.9 of its edition: about 4% of its verses are still being checked against the printed page by its editors.

## Changing it

The scripts in `tools/` rebuild the borders, pointer, icons, pages and texts. All colours are in `tools/palette.py`; sizes are at the top of `borders.py`. The movements are four small shaders in `motion/`. The sign behind a title is a font whose letters carry their own piece of the board; `tools/titulus.py` makes it.

## Licence

Code and original artwork: MIT. Fonts, ornament and texts keep their own free licences: see [CREDITS.md](CREDITS.md).
