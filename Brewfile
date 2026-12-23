# Everything these dotfiles need. Install with:  brew bundle --file ~/dotfiles_macos/Brewfile

# Shell and prompt
brew "starship"   # prompt
brew "zoxide"     # z: jump to folders
brew "fzf"        # Ctrl+R / Ctrl+T search
brew "thefuck"    # fix the last command

# Command-line tools
brew "lsd"        # ls
brew "bat"        # cat, less and man pages
brew "fastfetch"  # greeting
brew "micro"      # editor
brew "mactop"     # system monitor
brew "btop"       # system monitor with a list of processes
brew "bookokrat"  # PDF and EPUB files, Cmd+Shift+O in Kitty
brew "poppler"    # pdftocairo: PDF pages as pictures
brew "rust"       # builds purrtex

# Terminal and font
cask "font-jetbrains-mono-nerd-font"
# Skipped when kitty was installed from its website, since Homebrew refuses to overwrite it.
cask "kitty" unless File.exist?("/Applications/kitty.app") && !Dir.exist?("/opt/homebrew/Caskroom/kitty")
cask "ghostty"
