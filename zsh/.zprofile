# ~/.zprofile — linked from ~/dotfiles_macos/zsh/.zprofile
# Same result as `eval "$(brew shellenv zsh)"`, written out to save ~20 ms per terminal.
# FPATH is deliberately NOT exported: child shells would inherit it, and every switch
# between a nested and a fresh shell would rebuild the completion cache (~370 ms).
if [[ -d /opt/homebrew ]]; then
  export HOMEBREW_PREFIX=/opt/homebrew
  export HOMEBREW_CELLAR=/opt/homebrew/Cellar
  export HOMEBREW_REPOSITORY=/opt/homebrew
  export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
  export INFOPATH="/opt/homebrew/share/info:${INFOPATH:-}"
  [[ -z ${MANPATH-} ]] || export MANPATH=":${MANPATH##:#}"
fi
export PATH="$HOME/.local/bin:$PATH"
