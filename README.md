# Dotfiles

<img src="kitty/icon/header.png" align="left" width="84" alt="The Kitty icon: a cat winking with a terminal prompt">

Configuration files for the terminal on two Apple Silicon Macs, a MacBook Pro M5 and a MacBook Air M1. Kitty and Ghostty have the same font, colors and window settings. The shell is zsh with the Starship prompt, and `purrtex` draws LaTeX in both terminals.

![Kitty with fastfetch, lsd, a plot, bat, a Julia program on the CPU and the GPU, and mactop](screenshot/screenshot.png)

![Typeset formulas in three Kitty windows and one Ghostty window (top right)](screenshot/latex.png)

## Components

* Terminal: [Kitty](https://sw.kovidgoyal.net/kitty/) (Spacemacs theme, custom icon), and [Ghostty](https://ghostty.org) with the same font, colors and window settings and an icon of the same kind
* Font: [JetBrainsMonoNL Nerd Font Mono](https://www.nerdfonts.com/)
* Shell: [Zsh](https://www.zsh.org/) (plugins from [Oh My Zsh](https://ohmyz.sh/))
* Prompt: [Starship](https://starship.rs/)
* System information: [Fastfetch](https://github.com/fastfetch-cli/fastfetch)
* System monitors: [mactop](https://github.com/metaspartan/mactop) (Dracula theme), [btop](https://github.com/aristocratos/btop) (Spacemacs theme)
* Math and images: [purrtex](https://github.com/subhodeeps/purrtex), `kitten icat`
* PDF and EPUB files: [bookokrat](https://github.com/bugzmanov/bookokrat) (Spacemacs theme), [Poppler](https://poppler.freedesktop.org/)
* Editor: [Micro](https://micro-editor.github.io/), with SyncTeX to bookokrat
* Command line: [lsd](https://github.com/lsd-rs/lsd), [bat](https://github.com/sharkdp/bat), [zoxide](https://github.com/ajeetdsouza/zoxide), [fzf](https://github.com/junegunn/fzf), [thefuck](https://github.com/nvbn/thefuck)
* Packages: [Homebrew](https://brew.sh/) (`Brewfile`)

[SHORTCUTS.md](SHORTCUTS.md) lists the keys, also those that open and close splits.

## Repository layout

```
dotfiles_macos/
├── Brewfile                    # Packages, font and apps
├── install.sh                  # Links the configs into place
├── SHORTCUTS.md                # Keys of Kitty, bookokrat and btop
├── kitty/                      # ~/.config/kitty
│   ├── kitty.conf
│   ├── current-theme.conf
│   ├── paste.py                # Cmd+V for text and images
│   ├── book.py                 # Cmd+Shift+O for PDF and EPUB files
│   ├── to_source.py            # From the PDF to the LaTeX source
│   ├── kitty.app.icns          # App icon
│   └── icon/                   # Icon source and variants
├── ghostty/                    # ~/.config/ghostty
│   ├── config.ghostty
│   ├── Ghostty.icns            # App icon
│   └── icon/                   # Icon source and variants
├── claude/                     # ~/.claude/keybindings.json
├── zsh/                        # ~/.zshrc and ~/.zprofile
├── starship/                   # ~/.config/starship.toml
├── fastfetch/                  # ~/.config/fastfetch
├── mactop/                     # ~/.mactop/config.json
├── btop/                       # ~/.config/btop, with the theme
├── bookokrat/                  # ~/.config/bookokrat, with the theme
├── micro/                      # ~/.config/micro: from the LaTeX source to the PDF
├── demo/                       # Logistic map: CPU and GPU code, data, figure, note; a LaTeX note with its build script
├── wallpaper/                  # Desktop wallpaper
├── utils/                      # Scripts for the screenshots and the link previews
└── screenshot/
```

## Install

Install [Homebrew](https://brew.sh/) and clone this repository to `~/dotfiles_macos`. Then run

```bash
cd ~/dotfiles_macos
brew bundle
./install.sh
```

`install.sh` installs Oh My Zsh and its plugins if they are missing, then links each config. An existing file is renamed to `<name>.bak.<timestamp>`.

## Management

The configs are symlinks into this repository, so git tracks every edit.

```bash
# Review what changed (check for tokens or passwords before pushing)
git status
git diff

# Commit and push
git add .
git commit -m "Update configurations"
git push
```

### Settings for one machine

These files are optional and ignored by git:

* `kitty/local.conf`: Kitty settings for one Mac, such as `font_size 13.0`
* `zsh/local.zsh`: extra variables, aliases and paths

## LaTeX in the terminal

[`purrtex`](https://github.com/subhodeeps/purrtex) draws LaTeX in Kitty and Ghostty: in the replies of Claude Code, in Markdown files and at the prompt. It does not need LaTeX. `install.sh` builds it with Rust. Its [screenshots](https://github.com/subhodeeps/purrtex/tree/main/screenshots) show each terminal alone and both side by side.

```
claude                      draws the formulas in the conversation
$E = mc^2$                  typed at the prompt
purrtex demo/logistic.md    a Markdown file
```

In `zsh/.zshrc`, `claude` is an alias for `purrtex claude`; `command claude` starts Claude Code without it. <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> shows the last reply of a Claude Code session that was started without `purrtex`.

## Images in Claude Code

A terminal pastes only text, so Claude Code normally needs <kbd>Ctrl</kbd>+<kbd>V</kbd> for an image. Here <kbd>Cmd</kbd>+<kbd>V</kbd> does both: if the clipboard has no text, Kitty (`kitty/paste.py`) and Ghostty pass the key on, and Claude Code attaches the image. Claude Code reads `claude/keybindings.json` for this.

## Demo

[`demo/`](demo/README.md) computes the bifurcation diagram of the logistic map with code from [compy_phys_julia](https://github.com/subhodeeps/compy_phys_julia), on the CPU and on the GPU with [Metal.jl](https://metal.juliagpu.org/stable/). The [note](demo/logistic.md) explains the map. The folder also has a two-page LaTeX note on the photon sphere of a black hole, with its figures, references and build script.

```bash
julia demo/bifurcation.jl     # writes bifurcation.csv
python demo/plot.py           # draws bifurcation.png from it
kitten icat demo/bifurcation.png
```

## PDF and EPUB files

[bookokrat](https://github.com/bugzmanov/bookokrat) shows PDF and EPUB files in Kitty and Ghostty, with the pages in the colors of the terminal. <kbd>I</kbd> (with <kbd>Shift</kbd>) switches a PDF to its own colors, and <kbd>Q</kbd> quits.

```bash
bookokrat demo/photon_sphere.pdf
```

In Kitty, <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>O</kbd> puts a number or letter on each PDF and EPUB file named on the screen, also in a Claude Code conversation. Type it to open the file in a split on the right. A name with spaces is found only between quotes, and a relative path starts at the folder of the program in the window.

<kbd>Space</kbd> <kbd>T</kbd> lists the themes. Besides Spacemacs, `bookokrat/config.yaml` has the six of [zotero-reader](https://github.com/subhodeeps/zotero-reader): Mist, Dracula, Dark, Black, Snow and Sepia. bookokrat paints its own background, so its split is solid while the others stay translucent; `transparent_background: true` changes that.

![A LaTeX source in micro, its build and the PDF in bookokrat with the theme Snow, in three Kitty splits](demo/latex_snow.png)

The picture shows a LaTeX source in micro, its build, and the PDF in the theme Snow. SyncTeX leads from a line of the source to its place on the page and back. [demo/latex.md](demo/latex.md) explains the setup and has a picture in the Spacemacs theme.

`kitten icat` shows pictures. It cannot read PDF files, so for a single page at the prompt convert it first with `pdftocairo` from Poppler:

```bash
pdftocairo -png -singlefile -r 150 -f 3 paper.pdf - | kitten icat     # page 3
```

## Icons

### Kitty

<p align="center"><img src="kitty/icon/strip.png" width="480" alt="The Kitty icon in use and its three variants"></p>

Kitty applies `kitty/kitty.app.icns` when it starts. Quit it with <kbd>Cmd</kbd>+<kbd>Q</kbd> and reopen it once. If the old icon still shows, restart the app showing it:

```bash
rm /var/folders/*/*/*/com.apple.dock.iconcache; killall Dock   # Dock
killall Finder                                                 # Applications folder
killall "Siri AI"                                              # Search (macOS 27)
```

### Ghostty

<p align="center"><img src="ghostty/icon/strip.png" width="480" alt="The Ghostty icon in use and its three variants"></p>

Ghostty applies `ghostty/Ghostty.icns` when it starts, also to the app in the Finder. To use another icon, copy it from `ghostty/icon/variants/` over `ghostty/Ghostty.icns` and restart Ghostty. `swift icons.swift` in `ghostty/icon/` draws all of them.

The icon of `purrtex` is in [its repository](https://github.com/subhodeeps/purrtex/tree/main/icon).

## Credits

* The colors of Kitty, Ghostty, `btop` and `bookokrat` are the Spacemacs theme from [kitty-themes](https://github.com/kovidgoyal/kitty-themes).
* The background and text colors of the other `bookokrat` themes are from the [Zotero reader](https://github.com/zotero/reader) (Dark, Black, Snow, Sepia), from Zotero (Mist) and from [Dracula](https://draculatheme.com).
* The Fastfetch configuration is adapted from a [post by Princess-Sunset-Shimmer](https://github.com/fastfetch-cli/fastfetch/pull/1025#issuecomment-2177566138).
* The colors of `mactop` are its Dracula theme, after [Dracula](https://draculatheme.com).
* The projects that `purrtex` learned from are listed in its [README](https://github.com/subhodeeps/purrtex#related-projects).

The programs, plugins and fonts named above belong to their authors and keep their own licenses. This repository contains only their configuration. The icons are not the official icons of Kitty and Ghostty.

The author used Generative AI in setting up and organizing this repository. The configurations are written for two particular Macs and come without any warranty, so read `install.sh` before you run it.
