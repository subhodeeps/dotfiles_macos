# Writing LaTeX in Kitty

![micro, the build and the PDF in one Kitty window](latex_spacemacs.png)

One Kitty tab has three splits: the source in [micro](https://micro-editor.github.io/), the build below it, and the PDF in [bookokrat](https://github.com/bugzmanov/bookokrat) on the right. Saving the source rebuilds the PDF, and SyncTeX connects a line of the source with its place on the page.

The example is a two-page note on the photon sphere of a black hole, `photon_sphere.tex`, in REVTeX.

## Start

1. Open a tab with Cmd+T and build the note once. `--bib` also fetches the references.

   ```bash
   cd ~/dotfiles_macos/demo
   ./build.sh --bib
   ```

2. The last line of the build names the PDF. Press Shift+Cmd+O and type the letter or number on that name: bookokrat opens in a split on the right. Press Space W there, so that it reloads the PDF when it changes.

   If you type `bookokrat photon_sphere.pdf` in a split of your own instead, the padding of Kitty stays around the page as a translucent frame.

3. Press Cmd+1 to go back to the first split and start `micro photon_sphere.tex`. Then press Cmd+E for a split below it, and start the build there.

   ```bash
   ./build.sh --watch
   ```

4. Press Cmd+1 again and write. Ctrl+S saves, and the new page appears about two seconds later.

## Between source and PDF

| Where | Key | Action |
|---|---|---|
| micro | Option+J (left Option) | show the line of the cursor in the PDF |
| bookokrat | Ctrl+click, or a right click | go to this place in the source |
| bookokrat | N, then G D | the same from the keyboard; Esc leaves this mode |

For the way back, micro must be in the same tab with the file open. A document of several files is not handled: micro goes to the line number in the file that it shows.

The parts are `micro/init.lua` and `micro/bindings.json` for Option+J, and `kitty/to_source.py` for the way back, which `synctex_editor` in `bookokrat/config.yaml` calls.

## The build script

| Command | Action |
|---|---|
| `./build.sh` | build once, and print undefined references and overfull lines |
| `./build.sh --bib` | write `references.bib` first |
| `./build.sh --watch` | build at each save, until Ctrl+C |
| `./build.sh --clean` | delete the files of earlier builds first |

It runs `latexmk` and keeps the auxiliary files in `build/`.

`references.bib` comes from [INSPIRE](https://inspirehep.net). To cite another paper, add its arXiv number or DOI to the list in `build.sh`, run `./build.sh --bib`, and use the key that it prints, such as `\cite{Cardoso:2008bp}`. An entry that INSPIRE does not have, here Darwin's paper of 1959, is written out at the end of the list.

## Figures

`photon_sphere.py` draws the figures in `figures/`, in the style [amore](https://github.com/subhodeeps/amore.mplstyle):

```bash
uv run --with git+https://github.com/subhodeeps/amore.mplstyle photon_sphere.py
```

## End

Q closes bookokrat, Ctrl+Q closes micro, and Ctrl+C stops the build. Shift+Cmd+D closes a split, and Cmd+W closes the tab with all of them. [SHORTCUTS.md](../SHORTCUTS.md) has the other keys.

## Themes

Space T in bookokrat changes the theme. The PDF has a solid background, while the other splits are translucent. To see through the PDF too, set `transparent_background: true` in `bookokrat/config.yaml` and start bookokrat again; this suits only the dark themes.

This is Snow:

![The same window with the PDF in the theme Snow](latex_snow.png)

`utils/screenshot-latex.py` takes both pictures.
