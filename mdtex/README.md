# mdtex

`mdtex` shows LaTeX and Markdown in [Kitty](https://sw.kovidgoyal.net/kitty/), with typeset math and pictures. It is one Python script and needs no Python packages.

![Formulas and a Markdown note drawn by mdtex](../screenshot/latex.png)

## Usage

At the zsh prompt, type LaTeX between dollar signs and press Enter:

```
$E = mc^2$                                 inline style
$$\int_0^\infty e^{-x^2}\,dx$$             display style
mdtex The energy is $E = mc^2$             text with math
```

No quotes are needed. The line stays in the history as it was typed. Other commands, such as `echo $HOME`, are passed to zsh unchanged.

Files and pipes work in any shell:

```bash
mdtex -e 'E = mc^2'         # a formula without dollar signs, in single quotes
mdtex paper.tex             # a LaTeX document, or a file of formulas
mdtex notes.md              # a Markdown file
pbpaste | mdtex             # Markdown from the clipboard
mdtex --claude              # the last reply of Claude Code in this folder
mdtex --claude 2            # the reply before it
```

With `--wait`, `mdtex` waits for a key before it exits.

In Kitty, <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> shows the last reply of Claude Code over the current window. The shortcut is defined in `kitty/kitty.conf`. Claude Code often writes math as plain text, so ask it for LaTeX.

## Other formats and viewers

A file that ends in `.rst`, `.adoc` or `.txt` keeps its layout, and only the math is replaced. `--plain` does the same for any other text, and text with color codes is recognized without it:

```bash
mdtex notes.rst                   # :math:`...` and .. math::
mdtex notes.adoc                  # stem:[...], latexmath:[...] and [stem] blocks
claude -p 'Derive E = mc^2' | mdtex
some-command | mdtex --plain
```

Another program can lay out the Markdown:

```bash
mdtex --with glow notes.md
mdtex --with mdcat notes.md
mdtex --with 'pandoc -t plain' notes.md
```

With `--with`, `mdtex` replaces each formula by a placeholder of the same width, runs the viewer, and draws the formula where the placeholder ends up. Tables stay aligned. A pipe such as `glow -s dark notes.md | mdtex` also works for simple formulas, but glow removes some backslashes and breaks long formulas over lines. The program mdcat replaces math by Unicode characters, so it needs `--with`.

## Requirements

* Kitty
* Python 3.9 or later; the version in Apple's Command Line Tools works
* `latex` and `dvipng`, from [MacTeX](https://www.tug.org/mactex/) or TeX Live
* `bat`, optional, to color code blocks

`install.sh` links the script to `~/.local/bin/mdtex`, and `zsh/.zshrc` loads `mdtex.zsh`, which reads LaTeX at the prompt.

## Supported input

* Math in `$...$`, `$$...$$`, `\(...\)` and `\[...\]`, and environments such as `align` without delimiters, with the packages `amsmath`, `amssymb` and `bm`. A `\tag` is printed after the equation. The forms of GitHub, `` $`...`$ `` and a code block with the language `math`, are typeset too.
* Greek letters and symbols typed directly, as in `$α ≤ β$`
* Headings, bold, italic, links, lists, quotations, tables and code blocks
* Local pictures on a line of their own, `![](figure.png)`

If LaTeX cannot typeset a formula, `mdtex` prints its source. Prices such as $5 and dollar signs in code (between backticks or in a code block) are not read as math.

## Size of the math

Math is scaled until its lowercase letters are as tall as those of the text, as in [MathJax](https://docs.mathjax.org/en/v4.0/options/output/chtml.html). The x-height is 0.55 of the font size in JetBrains Mono and 0.43 in Computer Modern, so the scale is 1.28.

Computer Modern has thin strokes on a screen. If [MLModern](https://ctan.org/pkg/mlmodern) is installed, `mdtex` uses it: the design is the same and the strokes are heavier.

Subscripts are set at 80% of the full size and second-order subscripts at 60%, the values suggested for the [OpenType MATH table](https://learn.microsoft.com/en-us/typography/opentype/spec/math). The TeX defaults are 70% and 50%.

An inline fraction keeps its full size and may extend slightly into the lines above and below. If it needs more space, `mdtex` adds a blank row.

These values are set at the top of the script. For another terminal font, change `FONT_LINE`, `FONT_ASCENT` and `FONT_XHEIGHT`. The color of the math is `INK`.

## Method

LaTeX typesets all formulas in one run, and `dvipng` converts each to a transparent picture. The [graphics protocol](https://sw.kovidgoyal.net/kitty/graphics-protocol/) of Kitty then places the picture on the baseline of the text. Each picture is tied to a character cell (a Unicode placeholder), so it moves with the text when the window is resized or scrolled, and Ctrl+L clears it. Main headings use the [text-sizing protocol](https://sw.kovidgoyal.net/kitty/text-sizing-protocol/).

LaTeX runs without shell access. A formula with a command that reads or writes files is printed as source.

## Limitations

* A table wider than the window is wrapped by Kitty, and its formulas can end up beyond the right edge.
* Formulas do not rescale when the font size changes. Run `mdtex` again.
* A `.tex` document is compiled with `latex`, which cannot include PDF or PNG figures.

## Related projects

* [latexrenderer](https://github.com/ArbitRandomUser/latexrenderer) draws LaTeX in Neovim.
* A [fork of glow](https://mil.ad/blog/2026/latex-in-markdown.html) draws displayed equations with an online renderer.
* [termtex](https://github.com/buun-ch/termtex) draws math in any text on stdin and ties each picture to the text. `mdtex` follows it in this; no code was copied.
* [TFormula](https://github.com/mikewang817/TFormula) draws formulas over the output of a command-line agent.
