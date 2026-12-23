# ~/.zshrc — macOS (MBP M5 / MBA M1). Linked from ~/dotfiles_macos/zsh/.zshrc

# --- PATH ---
typeset -U path fpath   # no duplicates
typeset +x FPATH        # keep it out of child shells (see .zprofile)
path=("$HOME/.local/bin" "$HOME/.juliaup/bin" $path)
[[ -d /opt/homebrew/share/zsh/site-functions ]] && fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
export PATH

# --- Greeting: starts first and draws while the rest of this file loads ---
[[ -t 1 ]] && exec {_greeting}< <(fastfetch </dev/null >$TTY 2>/dev/null)

# --- Oh My Zsh ---
export ZSH="$HOME/.oh-my-zsh"
zstyle ':omz:update' mode reminder
ZSH_DISABLE_COMPFIX=true
ZSH_AUTOSUGGEST_MANUAL_REBIND=1     # bind widgets once, not before every prompt
ZSH_COMPDUMP="$HOME/.cache/zsh/zcompdump-$ZSH_VERSION"
[[ -d $HOME/.cache/zsh ]] || mkdir -p "$HOME/.cache/zsh"
# Trust the completion cache (-C) unless a completion folder changed since it was written.
compinit() {
  local d fast=-C
  for d in $fpath; do [[ $d -nt $ZSH_COMPDUMP ]] && fast= && command rm -f "$ZSH_COMPDUMP" && break; done
  unfunction compinit; autoload -Uz compinit; compinit $fast "$@"
}
plugins=(
  git
  zsh-autosuggestions
  zsh-interactive-cd
  zsh-navigation-tools
  zsh-syntax-highlighting
)
source $ZSH/oh-my-zsh.sh

# --- Environment ---
export EDITOR=micro

# --- Modern replacements ---
alias ls='lsd'
alias l='lsd -l'
alias la='lsd -a'
alias ll='lsd -la'
alias lt='lsd --tree'
alias cat='bat --paging=never'
alias less='bat'
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"

# --- ThinkPad remote access ---
thinkpad-vnc() {
    ssh -fNT -M -S ~/.ssh/thinkpad-vnc.sock \
        -o ExitOnForwardFailure=yes \
        -L 127.0.0.1:5901:127.0.0.1:5900 \
        thinkpad || return 1
    open 'vnc://127.0.0.1:5901'
}
thinkpad-vnc-stop() {
    ssh thinkpad 'loginctl lock-session "$(loginctl show-user "$USER" -p Display --value)"'
    ssh -S ~/.ssh/thinkpad-vnc.sock -O exit thinkpad
}
thinkpad-stream() {
    ssh thinkpad 'systemctl --user start app-dev.lizardbyte.app.Sunshine' || return 1
    open -a Moonlight
}
thinkpad-stream-stop() {
    ssh thinkpad 'systemctl --user stop app-dev.lizardbyte.app.Sunshine; loginctl lock-session "$(loginctl show-user "$USER" -p Display --value)"'
}
thinkpad-web() {
    ssh -fNT -M -S ~/.ssh/thinkpad-web.sock \
        -o ExitOnForwardFailure=yes \
        -L 127.0.0.1:4000:127.0.0.1:4000 \
        -L 127.0.0.1:35729:127.0.0.1:35729 \
        -L 127.0.0.1:8080:127.0.0.1:8080 \
        thinkpad
}
thinkpad-web-stop() {
    ssh -S ~/.ssh/thinkpad-web.sock -O exit thinkpad
}

# --- Tool init (cached; the file name carries the tool's version and date, so upgrades refresh it) ---
zmodload -F zsh/stat b:zstat
_cache_init() {  # _cache_init <name> <command...>
  local bin=${commands[$1]} dir="$HOME/.cache/zsh" f
  local -a mtime
  [[ -n $bin ]] && zstat -A mtime +mtime -- "$bin" || return
  f="$dir/$1-init-${bin:A:h:h:t}-$mtime[1].zsh"
  if [[ ! -s $f ]]; then
    command rm -f "$dir/$1-init"*(N)
    "${@:2}" >| "$f.$$" && command mv -f "$f.$$" "$f" && zcompile "$f"
  fi
  [[ -s $f ]] && source "$f"
}
_cache_init zoxide   zoxide init zsh
# Work out the continuation prompt when it is needed, not at every start (~10 ms).
_starship_init() { starship init zsh | sed "s/^PROMPT2=\"\(.*\)\"\$/PROMPT2='\1'/" }
_cache_init starship _starship_init
# The path in the prompt: whole up to 22 characters, else .../ and the last folders that fit. 22 fits half of the screen.
_prompt_path() {
  local limit=22 whole="${PWD/#$HOME/~}" short longer rest
  short=$whole
  if (( $#whole > limit )); then
    short=${whole:t} rest=${whole:h}
    while longer=${rest:t}/$short; (( $#longer + 4 <= limit )); do short=$longer rest=${rest:h}; done
    short=.../$short
  fi
  export PROMPT_PATH=$short
}
chpwd_functions+=(_prompt_path); _prompt_path
_cache_init fzf      fzf --zsh   # replaces the slower Oh My Zsh fzf plugin

# thefuck is slow (Python) — load it on first use only.
fuck() { unfunction fuck; eval "$(thefuck --alias)"; fuck "$@"; }
[ -f "$HOME/.julia/juliaup/completions/zsh.zsh" ] && source "$HOME/.julia/juliaup/completions/zsh.zsh"

# --- LaTeX: in Claude Code, and at the prompt (type $E = mc^2$ and press Enter) ---
(( $+commands[purrtex] )) && alias claude='purrtex claude'
[[ -r ~/Documents/purrtex/purrtex.zsh ]] && source ~/Documents/purrtex/purrtex.zsh

# --- Per-machine overrides (git-ignored) ---
[ -f "$HOME/dotfiles_macos/zsh/local.zsh" ] && source "$HOME/dotfiles_macos/zsh/local.zsh"

# --- Let the greeting finish before the first prompt ---
[[ -n $_greeting ]] && { read -ru $_greeting; exec {_greeting}<&-; unset _greeting }
