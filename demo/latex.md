# Writing LaTeX in Kitty and Ghostty

![micro, the build and the PDF in one Kitty window](latex_kitty_spacemacs.png)

I write LaTeX in one tab with three splits. The source is open in [micro](https://micro-editor.github.io/), the build runs below it, and the PDF is shown in [bookokrat](https://github.com/bugzmanov/bookokrat) on the right. Each time the source is saved the PDF is built again, and with SyncTeX one can go from a line of the source to its place on the page and back.

As an example we use `ringdown.tex`, an eight-page note in REVTeX on the photon sphere and the ringdown of a black hole.

## Start

1. Open a tab with Cmd+T and build the note once. `--bib` also fetches the references.

   ```bash
   cd ~/dotfiles_macos/demo
   ./build.sh --bib
   ```

2. The last line of the build names the PDF. Press Shift+Cmd+O and type the letter or number on that name, which opens bookokrat in a split on the right. Press Space W there, so that it reloads the PDF when it changes.

   If you type `bookokrat ringdown.pdf` in a split of your own instead, the padding of Kitty stays around the page as a translucent frame.

3. Press Cmd+1 to go back to the first split and start `micro ringdown.tex`. Then press Cmd+E for a split below it, and start the build there.

   ```bash
   ./build.sh --watch
   ```

4. Press Cmd+1 again and write. Ctrl+S saves, and the new page appears about two seconds later.

The steps are written for Kitty. In Ghostty the PDF is opened with `book ringdown.pdf` at the prompt instead of Shift+Cmd+O, Shift+Cmd+D opens a split below, and Option+Cmd with an arrow key goes to another split. The first time bookokrat or `book` controls Ghostty, macOS may ask for permission.

## Between source and PDF

| Where | Key | Action |
|---|---|---|
| micro | Option+J (left Option) | show the line of the cursor in the PDF |
| bookokrat | Ctrl+click, or a right click | go to this place in the source |
| bookokrat | N, then G D | the same from the keyboard; Esc leaves this mode |

To go from the PDF to the source, micro must be in the same tab with the file open. This does not work for a document of several files, because micro goes to the line number in the file that it shows.

Option+J is defined in `micro/init.lua` and `micro/bindings.json`. The other direction is handled by `to_source.py`, which exists once in `kitty/` and once in `ghostty/`. bookokrat calls the one for its terminal through the setting `synctex_editor` in `bookokrat/config.yaml`.

## The build script

| Command | Action |
|---|---|
| `./build.sh` | build once, and print undefined references and overfull lines |
| `./build.sh --bib` | write `references.bib` first |
| `./build.sh --watch` | build at each save, until Ctrl+C |
| `./build.sh --clean` | delete the files of earlier builds first |

The script runs `latexmk` and keeps the auxiliary files in `build/`.

The entries of `references.bib` come from [INSPIRE](https://inspirehep.net). To cite another paper, add its arXiv number or DOI to the list in `build.sh`, run `./build.sh --bib`, and use the key that it prints, such as `\cite{Cardoso:2008bp}`. An entry that INSPIRE does not have, here Darwin's paper of 1959, is written out at the end of the list.

## Figures

The figures are PDF files in `plots/`, drawn in the style [amore](https://github.com/subhodeeps/amore.mplstyle). LaTeX finds them there because the preamble sets `\graphicspath` to this folder.

## End

Q closes bookokrat, Ctrl+Q closes micro, and Ctrl+C stops the build. In Kitty, Shift+Cmd+D closes a split and Cmd+W the tab with all of them. In Ghostty, Cmd+W closes a split and Shift+Cmd+W the window. The other keys are listed for [Kitty](../kitty/SHORTCUTS.md) and for [Ghostty](../ghostty/SHORTCUTS.md).

## Themes

Space T in bookokrat changes the theme. The PDF has a solid background, while the other splits are translucent. To see through the PDF too, set `transparent_background: true` in `bookokrat/config.yaml` and start bookokrat again. This suits only the dark themes.

The following picture shows the light theme Snow, in Ghostty.

![micro, the build and the PDF in the theme Snow in one Ghostty window](latex_ghostty_snow.png)

Both pictures are taken with `utils/screenshot-latex.py`.
