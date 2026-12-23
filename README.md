# Dotfiles

Configuration files for the terminal on two Apple Silicon Macs, a MacBook Pro M5 and a MacBook Air M1.

![Kitty with fastfetch, lsd, bat and mactop](screenshot/screenshot.png)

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
├── demo/                       # Logistic map: code, data, figure, note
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

In Claude Code, <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> shows the last reply with its math typeset.

## Demo

`demo/` computes the bifurcation diagram of the logistic map with code from [compy_phys_julia](https://github.com/subhodeeps/compy_phys_julia). The [note](demo/logistic.md) explains the map.

```bash
julia demo/bifurcation.jl     # writes bifurcation.csv
python demo/plot.py           # draws bifurcation.png from it
kitten icat demo/bifurcation.png
```

## Kitty icon

Kitty applies `kitty/kitty.app.icns` when it starts. Quit it with <kbd>Cmd</kbd>+<kbd>Q</kbd> and reopen it once. If the old icon still shows, restart the app showing it:

```bash
rm /var/folders/*/*/*/com.apple.dock.iconcache; killall Dock   # Dock
killall Finder                                                 # Applications folder
killall "Siri AI"                                              # Search (macOS 27)
```
