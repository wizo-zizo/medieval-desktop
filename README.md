# Scriptorium

A Linux desktop after the first printed books: engraved foliage, black ink, one red, and paper. Window borders, a quill pointer, desktop widgets and terminal pieces, for **KDE Plasma 6** and **Cinnamon**.

![Scriptorium on Cinnamon, light](docs/desktop.jpg)

![Scriptorium on Cinnamon, dark](docs/desktop-dark.jpg)

## What is in it

- **Light and dark**, switched together with one command.
- **Window borders**, engraved or plain. The foliage is Frederic Goudy's, cut in 1918 after Renaissance models.
- **Canonical hours**, with the full texts and the Mass of the day in Latin, English and Portuguese, offline. Also available [on its own](https://github.com/williamdasilvazoia8-blip/canonical-hours).
- **Clock and calendar** with feast days, and a **Spotify** widget that also works with other players.
- **A quill pointer.** The vane turns red over links.
- **For the terminal:** light and dark palettes for Konsole and kitty, a ℣ prompt that answers ℟ when a command fails, a fastfetch layout, and `horae` with a rosary, the Angelus and a votive candle.
- **Panel, menu and colours** to match, with a small cross for the menu button.
- **[Twelve wallpapers of real art](docs/WALLPAPERS.md)**, up to 8K, from a gospel book of 870 to Burne-Jones, plus one for ultrawide screens.

![The wallpapers](docs/wallpapers.jpg)

## Install

```sh
git clone https://github.com/williamdasilvazoia8-blip/medieval-desktop
cd medieval-desktop
./install.sh --apply
```

It writes only inside your home folder and remembers your current look, so `./install.sh --uninstall` puts it back.

The wallpapers make up most of the download. To leave them out:

```sh
git clone --depth 1 --filter=blob:none --no-checkout https://github.com/williamdasilvazoia8-blip/medieval-desktop
cd medieval-desktop
git sparse-checkout set --no-cone '/*' '!/wallpapers/'
git checkout
```

| Option | |
|---|---|
| none | install the files, switch nothing on |
| `--apply` | switch on the engraved borders, pointer, colours and panel |
| `--apply --plain` | the same with thin double-rule borders |
| `--apply --dark` | the same in bone on black |
| `--apply --compact` | engraved borders at two-thirds size |
| `--wallpapers` | copy the wallpapers to `~/.local/share/wallpapers/scriptorium` |
| `--bells` | Notre-Dame's great bell when you log in; `--bells FILE` for your own sound |
| `--angelus` | a notification at 6, 12 and 18 o'clock |
| `--accent` | KDE accent colour follows the liturgical day |

Then add the widgets: right-click the desktop, choose **Add Widgets** (KDE) or **Add Desklets** (Cinnamon), and look for "Scriptorium". On KDE, the title bar lettering may need you to log out and in once.

### Light and dark

```sh
scriptorium toggle      # or: scriptorium dark, scriptorium light
```

It turns the borders, panel, colours, widgets, reading window and kitty at once, without logging out. The app menu has it too, as "Scriptorium: light or dark". For a key, add that entry under Shortcuts in KDE's System Settings, or `~/.local/bin/scriptorium toggle` under Keyboard, Shortcuts in Cinnamon. On Cinnamon it also uses the dark version of your app theme, if there is one.

A widget can keep its own colours: right-click it, choose Configure, and pick Light or Dark.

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

Borders are static images drawn by the window manager. The hours widget calls a script that takes about 40 ms and exits; nothing keeps running. Without the wallpapers the pack is about 12 MB, and about half of that is two years of liturgical texts. The wallpapers add 100 MB.

## Limits

- Apps that draw their own title bar, such as many GNOME apps and browsers, keep it. In Firefox and Chrome, turn on the system title bar.
- The hours follow the traditional Office under the 1960 rubrics. Texts run from 30 December 2026 to 31 December 2028; `tools/texts-generate.py` extends them.
- Tested on Plasma 6.6 and Cinnamon 6.0.

## Changing it

The scripts in `tools/` rebuild the borders, pointer and texts. Colours and sizes are at the top of `borders.py`.

## Licence

Code and original artwork: MIT. Fonts, ornament and texts keep their own free licences: see [CREDITS.md](CREDITS.md).
