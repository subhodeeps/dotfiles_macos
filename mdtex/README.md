# mdtex

Shows LaTeX and Markdown in [Kitty](https://sw.kovidgoyal.net/kitty/), with typeset maths and pictures. One Python script, no packages to install.

![mdtex in Kitty](../screenshot/latex.png)

## Usage

```bash
mdtex -e 'E = mc^2'         # a formula (use single quotes)
mdtex -e 'a^2' 'b^2'        # several
mdtex paper.tex             # a whole LaTeX document, or a file of formulas
mdtex notes.md              # Markdown
pbpaste | mdtex             # Markdown from the clipboard
mdtex --claude              # Claude Code's last reply in this folder
```

`--wait` keeps the window open until a key is pressed.

In Kitty, <kbd>Cmd</kbd>+<kbd>Shift</kbd>+<kbd>M</kbd> opens Claude Code's last reply over the current window. The shortcut is set in `kitty/kitty.conf`. Claude often writes maths as plain text in a terminal, so ask it to use LaTeX.

## Requirements

* Kitty
* Python 3.9 or newer (the one from Apple's Command Line Tools works)
* `latex` and `dvipng`, from [MacTeX](https://www.tug.org/mactex/) or TeX Live
* `bat`, for coloured code blocks (optional)

`install.sh` links the script to `~/.local/bin/mdtex`.

## What it draws

* Maths: `$...$`, `$$...$$`, `\(...\)` and `\[...\]`, with `amsmath`, `amssymb` and `bm`
* Headings, bold, italic, links, lists, tables and code blocks
* Local pictures on a line of their own: `![](figure.png)`

A formula LaTeX cannot typeset is shown as its source. Prices such as $5 and maths inside code are left alone.

## How the maths is sized

* **Size.** Maths is scaled until its lowercase letters are as tall as the text's, the rule [MathJax](https://docs.mathjax.org/en/v4.0/options/output/chtml.html) uses. JetBrains Mono's are 0.55 of the font size and Computer Modern's 0.43, so maths is set 1.28 times larger.
* **Weight.** [MLModern](https://ctan.org/pkg/mlmodern), a sturdier Computer Modern, is used when installed. The original is thin on screens.
* **Subscripts.** 80% and 60% of the full size, the values the [OpenType MATH table](https://learn.microsoft.com/en-us/typography/opentype/spec/math) suggests. TeX's own are 70% and 50%.
* **Tall formulas.** Inline fractions keep their size and reach slightly into the lines around them. If they need more room, the line gets a blank row.

The settings are at the top of the script. With another terminal font, change `FONT_LINE`, `FONT_ASCENT` and `FONT_XHEIGHT`. `INK` is the maths colour.

## How it works

LaTeX typesets every formula in one run, `dvipng` turns each into a transparent picture, and Kitty's [graphics protocol](https://sw.kovidgoyal.net/kitty/graphics-protocol/) places it on the text's baseline. Main headings use Kitty's [text-sizing protocol](https://sw.kovidgoyal.net/kitty/text-sizing-protocol/).

LaTeX runs without shell access, and formulas that try to read or write files are not typeset.

## Limits

* Formulas do not rescale when the window or font size changes. Run it again.
* `.tex` documents go through `latex`, so they cannot include PDF or PNG figures.

## Similar projects

* [latexrenderer](https://github.com/ArbitRandomUser/latexrenderer): the same idea inside Neovim
* [glow with LaTeX](https://mil.ad/blog/2026/latex-in-markdown.html): a Markdown viewer that uses an online renderer
* [TFormula](https://github.com/mikewang817/TFormula): draws formulas over a running command-line agent
