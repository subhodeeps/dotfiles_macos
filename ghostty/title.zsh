#!/bin/zsh -f
# The title of a split in Ghostty. Without the title bar Ghostty shows none, so frame.glsl draws it. A shader cannot read
# the title, only the palette: the title goes there as 3 letters in each of 23 colors that programs hardly use.
#     title.zsh TEXT    shows TEXT; zsh/.zshrc loads the file and shows the folder or the running command
_title_slots=(53 54 55 56 57 89 90 91 92 93 95 96 97 125 126 127 128 129 131 132 133 134 163)
_title_send() {
  local text=${1//[^ -~]/?} out color i k
  text=${text[1,69]}
  printf -v out '4;164;rgb:a7/5b/%02x' $#text   # a mark and the length
  for ((i = 1, k = 1; i <= $#text; i += 3, k++)); do
    local a=$text[i] b=${text[i+1]:- } c=${text[i+2]:- }
    printf -v color ';%d;rgb:%02x/%02x/%02x' $_title_slots[k] $((#a)) $((#b)) $((#c)); out+=$color
  done
  print -rn -- $'\e]'$out$'\a'
}
if [[ $ZSH_EVAL_CONTEXT == toplevel ]]; then
  _title_send "$1"
else
  _title_folder() { _title_send "${(%):-%n@%m:%~}" }
  _title_command() { _title_send "${1%%$'\n'*}" }
  precmd_functions+=(_title_folder) preexec_functions+=(_title_command)
fi
