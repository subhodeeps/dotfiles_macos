# ~/.zshrc — macOS (MBP M5 / MBA M1). Linked from ~/dotfiles_macos/zsh/.zshrc

# The folder as the title at once; until a program sets one, Ghostty shows a ghost.
[[ $TERM == xterm-ghostty ]] && print -Pn "\e]2;%~\a"
# Ghostty has no title bar: the title in the frame of a split
[[ $TERM == xterm-ghostty && -r ~/.config/ghostty/title.zsh ]] && source ~/.config/ghostty/title.zsh

# --- PATH ---
typeset -U path fpath   # no duplicates
typeset +x FPATH        # keep it out of child shells (see .zprofile)
path=("$HOME/.local/bin" "$HOME/.juliaup/bin" $path)
[[ -d /opt/homebrew/share/zsh/site-functions ]] && fpath=(/opt/homebrew/share/zsh/site-functions $fpath)
export PATH

# --- Greeting: starts first and draws while the rest of this file loads ---
# It needs 85 columns, and 25 lines with the prompt below. A smaller window starts without it,
# and so does the terminal of VS Code.
_greeting_fits() { [[ $TERM_PROGRAM != vscode ]] && (( COLUMNS >= 85 && LINES >= 30 )) }
[[ -t 1 ]] && _greeting_fits && exec {_greeting}< <(fastfetch </dev/null >$TTY 2>/dev/null)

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
# Run Starship once for each prompt, the left and the right side at the same time, and keep the text. zsh builds the
# prompt again at each step of a resize, and with Starship in it the prompt was missing for 40 ms each time.
_starship_left=$PROMPT _starship_right=$RPROMPT
_starship_run() {
  local right
  exec {right}< <(print -r -- "${(e)_starship_right}")
  _prompt_left=${(e)_starship_left}
  _prompt_right=$(<&$right); exec {right}<&-
}
precmd_functions+=(_starship_run)
PROMPT='$_prompt_left' RPROMPT='$_prompt_right'
_cache_init fzf      fzf --zsh   # replaces the slower Oh My Zsh fzf plugin

# thefuck is slow (Python) — load it on first use only.
fuck() { unfunction fuck; eval "$(thefuck --alias)"; fuck "$@"; }
[ -f "$HOME/.julia/juliaup/completions/zsh.zsh" ] && source "$HOME/.julia/juliaup/completions/zsh.zsh"

# --- LaTeX: in Claude Code, and at the prompt (type $E = mc^2$ and press Enter) ---
(( $+commands[purrtex] )) && alias claude='purrtex claude'
# book FILE: a PDF or EPUB file in bookokrat, in Ghostty in a split on the right (Kitty has Cmd+Shift+O for that)
book() { [[ $TERM_PROGRAM == ghostty ]] && ~/.config/ghostty/book ${1:A} || bookokrat --zen-mode $1 }
[[ -r ~/Documents/purrtex/purrtex.zsh ]] && source ~/Documents/purrtex/purrtex.zsh

# --- Per-machine overrides (git-ignored) ---
[ -f "$HOME/dotfiles_macos/zsh/local.zsh" ] && source "$HOME/dotfiles_macos/zsh/local.zsh"

# --- Let the greeting finish before the first prompt ---
# If the window becomes too small for it, clear it, because the terminal would wrap the logo and the text.
# Draw it again when it fits. The first command removes it, because later it cannot be cleared without the output.
if [[ -t 1 ]]; then
  if [[ -n $_greeting ]]; then
    read -ru $_greeting; exec {_greeting}<&-; _greeting=1
  elif _greeting_fits; then   # the first window of Ghostty starts small and has its size only now
    fastfetch </dev/null 2>/dev/null; _greeting=1
  else
    _greeting=0
  fi
  # The screen and the history, before the prompt: in Kitty 3J clears both.
  _greeting_clear() { zle && zle -I; print -n '\e[H\e[J\e[3J' }
  # Draw when the size has not changed for 0.15 s, so once after a drag.
  _greeting_wait() {
    _greeting_size=$COLUMNS.$LINES
    exec {_greeting_timer}< <(sleep 0.15); zle -F $_greeting_timer _greeting_draw
  }
  _greeting_draw() {
    zle -F $1; exec {_greeting_timer}<&-; unset _greeting_timer
    (( ! _greeting )) && _greeting_fits || return 0
    [[ $_greeting_size == $COLUMNS.$LINES ]] || { _greeting_wait; return 0 }
    _greeting=1; _greeting_clear
    print -n '\e]133;C\a'   # output starts: otherwise Ghostty takes it for the prompt and erases it at the next resize
    fastfetch </dev/null 2>/dev/null
    zle -R
  }
  TRAPWINCH() {
    if _greeting_fits; then
      (( _greeting || ${+_greeting_timer} )) || _greeting_wait
    elif (( _greeting )); then
      _greeting=0; _greeting_clear; zle && zle -R
    fi
    return 0
  }
  # Enter: the prompt and the command move to the top.
  _greeting_finish() {
    (( _greeting )) && [[ -n $BUFFER ]] || return 0
    _greeting=0; _greeting_clear; zle -R
  }
  _greeting_end() {
    add-zle-hook-widget -d line-finish _greeting_finish
    unfunction TRAPWINCH; preexec_functions=(${preexec_functions:#_greeting_end})
    (( ${+_greeting_timer} )) && { zle -F $_greeting_timer; exec {_greeting_timer}<&-; unset _greeting_timer }
    return 0
  }
  autoload -Uz add-zle-hook-widget && add-zle-hook-widget line-finish _greeting_finish
  preexec_functions+=(_greeting_end)
  TRAPWINCH
fi
