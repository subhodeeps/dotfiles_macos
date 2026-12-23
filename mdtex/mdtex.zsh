# Type LaTeX at the zsh prompt and press Enter to see it typeset:
#   $E = mc^2$            inline style
#   $$\int_0^1 x\,dx$$    display style
#   mdtex The energy is $E = mc^2$
# zsh would expand $E as a variable, so these lines are caught before it reads them.

_mdtex_enter() {
  local text=
  if [[ $BUFFER =~ '^[[:space:]]*\$.*[^$[:space:]].*\$[[:space:]]*$' ]]; then
    text=$BUFFER
  elif [[ $BUFFER =~ '^[[:space:]]*mdtex[[:space:]]+([^-"'\''[:space:]].*)$' ]]; then
    text=$match[1]
    [[ $text =~ '\$[^$]+\$([^A-Za-z0-9_({]|$)' ]] || text=
  fi
  if [[ -n $text ]] && (( $+commands[mdtex] )); then
    # keep it in the history as typed, unless it starts with a space
    [[ -o hist_ignore_space && $BUFFER == " "* ]] || print -rs -- "$BUFFER"
    _mdtex_text=$text
    PREDISPLAY=$BUFFER BUFFER=    # still shown, but zsh runs an empty line
  fi
  zle accept-line
}

_mdtex_draw() {
  [[ -n $_mdtex_text ]] || return 0
  mdtex <<< "$_mdtex_text"
  unset _mdtex_text
}

zle -N _mdtex_enter
bindkey '^M' _mdtex_enter
autoload -Uz add-zsh-hook
add-zsh-hook precmd _mdtex_draw
