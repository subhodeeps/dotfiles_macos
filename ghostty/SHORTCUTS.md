# Shortcuts in Ghostty

The keys of Ghostty, and of the programs in it, on macOS. Those of Kitty are in [kitty/SHORTCUTS.md](../kitty/SHORTCUTS.md). "Own" marks a key or command that is set here; the others are the defaults of the program.

## Splits and windows

A split is one of several terminals inside a window.

| Key | Action |
|---|---|
| Cmd+D | open a split on the right |
| Shift+Cmd+D | open a split below (in Kitty this key closes a split) |
| Cmd+W | close the split, and the window with its last split |
| Ctrl+D, or `exit` | end the shell, which also closes its split |
| Cmd+] and Cmd+[ | next and previous split |
| Option+Cmd+arrow | go to the split in this direction |
| Shift+Cmd+Enter | show only this split, or all of them again |
| Cmd+N or Cmd+T | new window |
| Shift+Cmd+W | close the window with all its splits |
| Cmd+M | minimize the window |
| Cmd+Q | quit Ghostty: everything closes |

Ghostty has no tabs here, because its title bar is hidden (`macos-titlebar-style` in `config.ghostty`). The title of each split is drawn by `frame.glsl`. Ghostty does not ask before it closes a running program (`confirm-close-surface` in `config.ghostty`).

## Text and tools

| Key or command | Action |
|---|---|
| Cmd+V | paste text, or an image into Claude Code (own) |
| `book FILE` | open a PDF or EPUB file in bookokrat, in a split on the right (own) |
| `purrtex --claude` | the last reply of Claude Code with typeset math |
| Shift+Cmd+Up and Shift+Cmd+Down | previous and next prompt |
| Cmd+Home and Cmd+End | start and end of the history |
| Cmd+K | clear the screen |
| Cmd++ and Cmd+- | larger and smaller font; Cmd+0 resets it |
| Cmd+Enter | full screen |
| Shift+Cmd+P | list of all commands |
| Shift+Cmd+, | read `config.ghostty` again |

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
