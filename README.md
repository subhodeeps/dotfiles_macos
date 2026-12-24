# Dotfiles

<img src="kitty/icon/header.png" align="left" width="84" alt="The Kitty icon: a cat winking with a terminal prompt">

This repository contains the configuration files for the terminal on my two Apple Silicon Macs, a MacBook Pro M5 and a MacBook Air M1. I use Kitty and Ghostty with the same font, colors and window settings, and zsh with the Starship prompt. The title bar of macOS is hidden in both terminals, and each split has its own title and, when it is active, a border. Both terminals can also display LaTeX, which is drawn by `purrtex`.

![Kitty with fastfetch, lsd, a plot of quasinormal modes, bat, Julia and mactop](screenshot/leaver.png)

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

The keyboard shortcuts, including those that open and close splits, are listed for [Kitty](kitty/SHORTCUTS.md) and for [Ghostty](ghostty/SHORTCUTS.md).

## Repository layout

```
dotfiles_macos/
├── Brewfile                    # Packages, font and apps
├── install.sh                  # Links the configs into place
├── kitty/                      # ~/.config/kitty
│   ├── kitty.conf
│   ├── current-theme.conf
│   ├── paste.py                # Cmd+V for text and images
│   ├── book.py                 # Cmd+Shift+O for PDF and EPUB files
│   ├── to_source.py            # From the PDF to the LaTeX source
│   ├── window_title_bar.py     # Gives the title of a PDF the color of its page
│   ├── SHORTCUTS.md            # Keys in Kitty
│   ├── kitty.app.icns          # App icon
│   └── icon/                   # Icon source and variants
├── ghostty/                    # ~/.config/ghostty
│   ├── config.ghostty
│   ├── frame.glsl              # The border around the active split, and its title
│   ├── title.zsh               # Sends the title to frame.glsl
│   ├── title-font.swift        # Makes the letters for it
│   ├── book                    # The command book: a PDF or EPUB file in a split
│   ├── to_source.py            # From the PDF to the LaTeX source
│   ├── SHORTCUTS.md            # Keys in Ghostty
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
├── demo/                       # A Markdown note and a LaTeX note with its build script, to try the setup with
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

`install.sh` installs Oh My Zsh and its plugins if they are missing, and then links each config. If a file already exists in its place, it is renamed to `<name>.bak.<timestamp>`.

## Management

Since the configs are symlinks into this repository, git tracks every edit.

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

[`purrtex`](https://github.com/subhodeeps/purrtex) draws LaTeX in Kitty and Ghostty, in the replies of Claude Code as well as in Markdown files and at the prompt. It works without a LaTeX installation, and `install.sh` builds it with Rust. The [screenshots](https://github.com/subhodeeps/purrtex/tree/main/screenshots) in its repository show each terminal alone and both side by side.

```
claude                      draws the formulas in the conversation
$E = mc^2$                  typed at the prompt
purrtex demo/logistic.md    a Markdown file
```

In `zsh/.zshrc`, `claude` is an alias for `purrtex claude`, and `command claude` starts Claude Code without it. If a session was started without `purrtex`, <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> still shows its last reply with the formulas drawn.

## Images in Claude Code

Since a terminal pastes only text, Claude Code normally needs <kbd>Ctrl</kbd>+<kbd>V</kbd> for an image. In this setup <kbd>Cmd</kbd>+<kbd>V</kbd> works for both. If the clipboard has no text, Kitty (`kitty/paste.py`) and Ghostty pass the key on to Claude Code, which then attaches the image. The key is defined in `claude/keybindings.json`.

## Demo

The folder [`demo/`](demo/README.md) contains two notes that can be used to try the setup, namely a Markdown [note](demo/logistic.md) on the logistic map and an eight-page LaTeX note on the photon sphere and the ringdown of a black hole, with its figures, references and build script. The bifurcation diagram of the logistic map can be computed on the CPU or on the GPU with the code in [compy_phys_julia](https://github.com/subhodeeps/compy_phys_julia).

```bash
purrtex demo/logistic.md
kitten icat demo/bifurcation.png
```

![Kitty with the bifurcation diagram, the Julia program that computes it on the CPU and the GPU, and mactop](screenshot/bifurcation.png)

## PDF and EPUB files

[bookokrat](https://github.com/bugzmanov/bookokrat) shows PDF and EPUB files in Kitty and Ghostty, with the pages in the colors of the terminal. Press <kbd>Shift</kbd>+<kbd>I</kbd> to see a PDF in its own colors, and <kbd>Q</kbd> to quit.

```bash
bookokrat demo/ringdown.pdf
```

In Kitty, <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>O</kbd> puts a number or a letter on each PDF and EPUB file whose name is on the screen, and typing it opens the file in a split on the right. This works in a Claude Code conversation as well. A name with spaces is found only if it is between quotes, and a relative path is taken from the folder of the program in the window. In Ghostty, the command `book FILE` opens the file in such a split.

The themes are listed with <kbd>Space</kbd> <kbd>T</kbd>. Besides Spacemacs, `bookokrat/config.yaml` contains the six themes of [zotero-reader](https://github.com/subhodeeps/zotero-reader), namely Mist, Dracula, Dark, Black, Snow and Sepia. Since bookokrat paints its own background, its split is solid while the other splits are translucent. To make it translucent too, set `transparent_background: true`.

![A LaTeX source in micro, its build and the PDF in bookokrat with the theme Snow, in three Kitty splits](demo/latex_kitty_snow.png)

The picture shows a LaTeX source in micro, its build, and the PDF in the theme Snow. With SyncTeX one can go from a line of the source to its place on the page and back. The setup is explained in [demo/latex.md](demo/latex.md), which also has a picture in the Spacemacs theme.

`kitten icat` shows pictures but cannot read PDF files. To see a single page of a PDF at the prompt, convert it first with `pdftocairo` from Poppler:

```bash
pdftocairo -png -singlefile -r 150 -f 3 paper.pdf - | kitten icat     # page 3
```

## Icons

### Kitty

<p align="center"><img src="kitty/icon/strip.png" width="480" alt="The Kitty icon in use and its three variants"></p>

Kitty applies `kitty/kitty.app.icns` when it starts, so quit it once with <kbd>Cmd</kbd>+<kbd>Q</kbd> and open it again. If the old icon is still there, restart the app that shows it:

```bash
rm /var/folders/*/*/*/com.apple.dock.iconcache; killall Dock   # Dock
killall Finder                                                 # Applications folder
killall "Siri AI"                                              # Search (macOS 27)
```

### Ghostty

<p align="center"><img src="ghostty/icon/strip.png" width="480" alt="The Ghostty icon in use and its three variants"></p>

Ghostty applies `ghostty/Ghostty.icns` when it starts, and the icon also changes in the Finder. To use another icon, copy it from `ghostty/icon/variants/` over `ghostty/Ghostty.icns` and restart Ghostty. All of them are drawn by `swift icons.swift` in `ghostty/icon/`.

The icon of `purrtex` is in [its repository](https://github.com/subhodeeps/purrtex/tree/main/icon).

## Credits

* The colors of Kitty, Ghostty, `btop` and `bookokrat` are the Spacemacs theme from [kitty-themes](https://github.com/kovidgoyal/kitty-themes).
* The background and text colors of the other `bookokrat` themes are from the [Zotero reader](https://github.com/zotero/reader) (Dark, Black, Snow, Sepia), from Zotero (Mist) and from [Dracula](https://draculatheme.com). The text of Snow is darker here than in the Zotero reader.
* The Fastfetch configuration is adapted from a [post by Princess-Sunset-Shimmer](https://github.com/fastfetch-cli/fastfetch/pull/1025#issuecomment-2177566138).
* The colors of `mactop` are its Dracula theme, after [Dracula](https://draculatheme.com).
* The projects that `purrtex` learned from are listed in its [README](https://github.com/subhodeeps/purrtex#related-projects).

The programs, plugins and fonts named above belong to their authors and keep their own licenses. This repository contains only their configuration. The icons are not the official icons of Kitty and Ghostty.

The author wrote the LaTeX note and developed the codes that produce its figures, and used Generative AI in setting up and organizing this repository. The configurations are written for two particular Macs and come without any warranty, so read `install.sh` before you run it.
