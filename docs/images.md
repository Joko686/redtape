# Images

`redtape image` runs the marked commands of a README and draws what the terminal showed:

```sh
redtape image README.md --out docs/images
```

Every marked block gives two files, named after the line of the block: `12-light.svg` and
`12-dark.svg`. With `--animate` the commands are typed and their output follows. If a command
fails, no file is written.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="samples/moving/9-dark.svg">
  <img alt="Two commands are typed, each followed by its output" src="samples/moving/9-light.svg">
</picture>

## In a README

GitHub picks the file that fits the reader's colours:

```html
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/12-dark.svg">
  <img alt="What the command prints" src="docs/images/12-light.svg">
</picture>
```

## How they are drawn

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="samples/still/4-dark.svg">
  <img alt="Colours, text styles, wide characters and boxes" src="samples/still/4-light.svg">
</picture>

- Text stays text, so it is sharp at every size. The reader's own monospace font is used, and
  every piece of text is placed on the grid of the terminal, so columns line up in any font.
- Boxes, lines and blocks are shapes. They join without gaps.
- The 16 terminal colours have one set per theme. Other colours stay as they are unless they could
  not be read on their background; then they are made darker or lighter until the contrast is 4.5.
- The same output gives the same bytes on Linux, macOS and Windows. The timing of an animation
  comes from the length of the text and not from the run.
- Animations are plain CSS without scripts. Readers who asked their system for less motion, and
  viewers that do not animate, get the finished picture.
- Secrets and private names are replaced before anything is drawn, see
  [design.md](design.md#masking).

Not drawn: blinking, the colour and shape of underlines, links and pictures in the terminal.
