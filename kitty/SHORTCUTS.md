# Shortcuts in Kitty

The keys of Kitty, and of the programs in it, on macOS. Those of Ghostty are in [ghostty/SHORTCUTS.md](../ghostty/SHORTCUTS.md). "Own" marks a key that is set here; the others are the defaults of the program.

## Splits, tabs, windows

A split is one of several terminals inside a tab.

| Key | Action |
|---|---|
| Cmd+D | open a split on the right (own) |
| Cmd+E | open a split below (own) |
| Shift+Cmd+D | close the split |
| Ctrl+D, or `exit` | end the shell, which also closes its split |
| Cmd+1 to Cmd+9 | go to split 1 to 9 |
| Shift+Ctrl+] and Shift+Ctrl+[ | next and previous split |
| Cmd+R | change the size of the split, with the keys shown on the screen |
| Shift+Ctrl+L | next layout, which arranges the splits in another way |
| Cmd+T | new tab |
| Cmd+W | close the tab with all its splits |
| Shift+Cmd+] and Shift+Cmd+[ | next and previous tab |
| Cmd+N | new window |
| Shift+Cmd+W | close the window with all its tabs |
| Cmd+Q | quit Kitty: everything closes |

Kitty asks before Cmd+W, Shift+Cmd+W or Cmd+Q ends a running program. Shift+Cmd+D does not ask.

## Text and tools

| Key | Action |
|---|---|
| Cmd+V | paste text, or an image into Claude Code (own) |
| Shift+Cmd+O | open a PDF or EPUB file named on the screen in bookokrat (own) |
| Shift+Cmd+M | the last reply of Claude Code with typeset math (own) |
| Cmd+F | search in the history |
| Cmd+Up and Cmd+Down | scroll by a line |
| Cmd+Home and Cmd+End | start and end of the history |
| Cmd+K | clear the screen |
| Cmd++ and Cmd+- | larger and smaller font; Cmd+0 resets it |
| Ctrl+Cmd+F | full screen |
| Cmd+M | minimize the window |
| Ctrl+Cmd+, | read `kitty.conf` again |

## bookokrat

| Key | Action |
|---|---|
| Q | quit, which closes its split |
| J and K | scroll down and up |
| L and H | next and previous page |
| G G and Shift+G | start and end |
| Space G | go to a page number |
| + and - | zoom; Shift+Z fits the width, Z the height |
| / | search |
| Shift+I | colors of the theme or of the PDF itself |
| Space T | list of themes |
| Space W | reload the PDF when it changes, on or off |
| Space S | settings |
| ? | help |

## LaTeX

[demo/latex.md](../demo/latex.md) explains the setup.

| Where | Key | Action |
|---|---|---|
| micro | Option+J | show the line in the PDF (own) |
| micro | Ctrl+S and Ctrl+Q | save and quit |
| bookokrat | Ctrl+click, or N and then G D | go to the source |

## btop

| Key | Action |
|---|---|
| Q | quit |
| Ctrl+R | read the config and the theme again |
