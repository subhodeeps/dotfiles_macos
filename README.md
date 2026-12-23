# Dotfiles

Configuration files for the terminal on two Apple Silicon Macs, a MacBook Pro M5 and a MacBook Air M1.

![Kitty with fastfetch, lsd, bat, a Julia program on the CPU and the GPU, and mactop](screenshot/screenshot.png)

![A plot, formulas and a Markdown note in Kitty](screenshot/latex.png)

## Components

* Terminal: [Kitty](https://sw.kovidgoyal.net/kitty/) (Spacemacs theme, custom icon)
* Font: [JetBrainsMonoNL Nerd Font](https://www.nerdfonts.com/)
* Shell: [Zsh](https://www.zsh.org/) (plugins from [Oh My Zsh](https://ohmyz.sh/))
* Prompt: [Starship](https://starship.rs/)
* System information: [Fastfetch](https://github.com/fastfetch-cli/fastfetch)
* System monitor: [mactop](https://github.com/metaspartan/mactop) (Dracula theme)
* Math and images: [mdtex](mdtex/README.md), `kitten icat`
* Editor: [Micro](https://micro-editor.github.io/)
* Command line: [lsd](https://github.com/lsd-rs/lsd), [bat](https://github.com/sharkdp/bat), [zoxide](https://github.com/ajeetdsouza/zoxide), [fzf](https://github.com/junegunn/fzf), [thefuck](https://github.com/nvbn/thefuck)
* Packages: [Homebrew](https://brew.sh/) (`Brewfile`)

## Repository layout

```
dotfiles_macos/
├── Brewfile                    # Packages, font and apps
├── install.sh                  # Links the configs into place
├── kitty/                      # ~/.config/kitty
│   ├── kitty.conf
│   ├── current-theme.conf
│   ├── kitty.app.icns          # App icon
│   └── icon/                   # Icon source and variants
├── zsh/                        # ~/.zshrc and ~/.zprofile
├── starship/                   # ~/.config/starship.toml
├── fastfetch/                  # ~/.config/fastfetch
├── mactop/                     # ~/.mactop/config.json
├── mdtex/                      # LaTeX and Markdown viewer
├── demo/                       # Logistic map: CPU and GPU code, data, figure, note
├── wallpaper/                  # Desktop wallpaper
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

[`mdtex`](mdtex/README.md) shows LaTeX and Markdown with typeset math. It needs [TeX Live](https://www.tug.org/mactex/).

```
$E = mc^2$                 typed at the prompt
mdtex demo/logistic.md     a Markdown file
```

It also draws the math in reStructuredText, AsciiDoc and plain text, and in the output of [glow](https://github.com/charmbracelet/glow) and [mdcat](https://github.com/BIRSAx2/mdcat).

In Claude Code, <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> shows the last reply with its math typeset.

## Demo

[`demo/`](demo/README.md) computes the bifurcation diagram of the logistic map with code from [compy_phys_julia](https://github.com/subhodeeps/compy_phys_julia), on the CPU and on the GPU with [Metal.jl](https://metal.juliagpu.org/stable/). The [note](demo/logistic.md) explains the map.

```bash
julia demo/bifurcation.jl     # writes bifurcation.csv
python demo/plot.py           # draws bifurcation.png from it
kitten icat demo/bifurcation.png
```

## PDF files

`kitten icat` shows pictures. It cannot read PDF files, so convert a page first, with `pdftocairo` from [Poppler](https://poppler.freedesktop.org/) (`brew install poppler`):

```bash
pdftocairo -png -singlefile -r 150 -f 3 paper.pdf - | kitten icat     # page 3
```

## Kitty icon

Kitty applies `kitty/kitty.app.icns` when it starts. Quit it with <kbd>Cmd</kbd>+<kbd>Q</kbd> and reopen it once. If the old icon still shows, restart the app showing it:

```bash
rm /var/folders/*/*/*/com.apple.dock.iconcache; killall Dock   # Dock
killall Finder                                                 # Applications folder
killall "Siri AI"                                              # Search (macOS 27)
```

## Credits

* The colors of Kitty are the Spacemacs theme from [kitty-themes](https://github.com/kovidgoyal/kitty-themes).
* The Fastfetch configuration is adapted from a [post by Princess-Sunset-Shimmer](https://github.com/fastfetch-cli/fastfetch/pull/1025#issuecomment-2177566138).
* The colors of `mactop` are its Dracula theme, after [Dracula](https://draculatheme.com).
* The projects that `mdtex` learned from are listed in its [README](mdtex/README.md#related-projects).

The programs, plugins and fonts named above belong to their authors and keep their own licenses. This repository contains only their configuration. The icon is not the official icon of Kitty.

The author used Generative AI in setting up and organizing this repository. The configurations are written for two particular Macs and come without any warranty, so read `install.sh` before you run it.

<p align="center"><img src="kitty/icon/strip.png" width="480" alt="The Kitty icon in use and its three variants"></p>
