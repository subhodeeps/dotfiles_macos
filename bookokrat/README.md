# Reading PDF files

A PDF is read in bookokrat, in a split on the right of the terminal. The commands are for Kitty.

## Open and close

| Action | Key or command |
|---|---|
| open a split on the right | Cmd+D |
| open a file in it | `book FILE.pdf` |
| both in one step, if the name of the file is on the screen | Shift+Cmd+O |
| open a file at a page | `bookokrat --zen-mode --page 4 FILE.pdf` |
| go to the other split | Cmd+1, Cmd+2 |
| close the file | Q |
| close the split | Shift+Cmd+D |

The name of a file can be shortened with a star, as in `book papers/hashimoto*.pdf`, if only one file fits. The keys inside bookokrat are in the [list for Kitty](../kitty/SHORTCUTS.md#bookokrat).

## Theme

Space T shows the themes, and Shift+I changes between the colors of the theme and those of the file. bookokrat has no option for the theme on the command line, but this command sets it:

```bash
sed -i '' 's/^theme: .*/theme: "Snow"/' \
  ~/.config/bookokrat/config.yaml
```

Kitty does not fade a split without focus (`inactive_text_alpha 1.0` in `kitty/kitty.conf`), so the page stays readable while one types in the other split.

## Patch for light themes

bookokrat 0.3.14 paints each bright pixel of a title blue. On a dark theme this is the text, but on a light theme such as Snow it is the page, so the title is in a blue box. `light-themes.patch` turns this off for light themes, and there it also gives links the color of the text. Dark themes stay as they are.

```bash
~/dotfiles_macos/bookokrat/build.sh
```

This builds the patched version into `~/.local/bin`. Kitty and Ghostty use it if it is there, and the version of Homebrew if not. It does not follow the updates of Homebrew.
