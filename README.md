# redtape

Runs the commands in your README and checks that the output still matches.

[![CI](https://github.com/Joko686/redtape/actions/workflows/ci.yml/badge.svg)](https://github.com/Joko686/redtape/actions/workflows/ci.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-2f81f7)](LICENSE)

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/demo-dark.svg">
  <img alt="redtape check finds an old version number in a README and shows the line" src="docs/demo-light.svg">
</picture>
</p>

In many READMEs the example output is older than the program. redtape runs the commands you mark,
compares what they print with what the README says, and points at the line that is out of date. Then
it can write the new output for you, and draw the terminal image above it from the same run.

## Use

Put a comment above a code block. Readers of the README never see it:

````markdown
<!-- redtape -->
```console
$ hello --version
hello 1.0.0
$ hello Ada
Hello Ada, nice to see you!
```
````

Blocks without the comment never run. Now the program has moved on:

<!-- redtape files=docs/example animate=docs/demo exit=1 -->
```console
$ redtape check
outdated  README.md:5  hello --version
             6 - hello 1.0.0
               + hello 2.0.0
ok        README.md:7  hello Ada

1 of 2 commands does not match the README.
redtape update writes the new output after asking.
```

`redtape update` shows the same, asks, and writes the new output. Nothing else in the file changes.

```sh
redtape check                       # compare, exit code 1 if something is out of date
redtape check --path target/release # with the program you just built
redtape update                      # write the new output and images after asking
redtape list                        # which commands would run?
redtape-gui                         # both outputs side by side in a window
```

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/window-dark.png">
  <img alt="The window marks the version number that changed and offers to update the README" src="docs/window-light.png" width="700">
</picture>
</p>

Options go into the comment:

```markdown
<!-- redtape timeout=30s ignore=date,duration image=docs/demo -->
```

| Option | Meaning |
| --- | --- |
| `timeout=30s` | End the command after this time. Default: 10 seconds |
| `exit=1` | The exit code the command must have. Default: 0 |
| `ignore=date,duration` | Parts that may differ: `date`, `time`, `duration`, `number`, `hex`, `uuid`, `size` |
| `files=docs/example` | Start with a copy of these files instead of an empty folder |
| `shell=sh` | Run the line through a shell, for pipes and variables |
| `width=100` | Columns of the terminal. Default: 80 |
| `image=docs/demo` | Keep an SVG of the terminal, light and dark |
| `animate=docs/demo` | The same, with the commands being typed |

A line `...` in the output stands for any number of lines. An update keeps it, or stops and names the
line if it is no longer clear what it stands for.

More: [how it works](docs/design.md), [images](docs/images.md), [the window](docs/window.md),
[JSON](docs/json.md).

## In CI

```yaml
- run: cargo build --release
- uses: Joko686/redtape@v0.1.2
  with:
    path: target/release
```

A difference fails the job and is shown beside the line of the README. [All inputs](docs/action.md).

## Install

Download a program for Linux, macOS (Apple silicon) or Windows from the
[releases](https://github.com/Joko686/redtape/releases). Or build it with
[Blood](https://github.com/anomalyco/blood) 0.0.30, see [below](#build).

- The Linux program needs glibc 2.38 or newer, as in Ubuntu 24.04.
- The programs are not signed, so macOS and Windows warn before the first start.

## What it does for your safety

A README is text that other people can change, so its commands are not trusted more than needed:

- Only marked blocks run, without a shell unless you ask for one.
- They run in a new folder, with a time limit that ends everything they started.
- They get a short list of variables, not your tokens. Secrets, your user name and your home folder
  are replaced before anything is compared, shown, saved or drawn.

This is not a sandbox. A command can still read and write your files and use the network. Look at the
marked commands of a README you did not write, `redtape list` shows them without running any.

## Limits

- Output is compared as text. A change of colour alone is not reported, but the image changes with it.
- Commands that wait for input are not supported. Full-screen programs show their last screen.
- A command can go on in the next line after ` \`, but not inside quotes and not with `shell=cmd` or PowerShell.
- On Windows npm and similar programs are `.cmd` scripts. They need `shell=cmd`, and the same block then
  does not run on Linux and macOS.
- The output of one command may have up to 1000 lines.
- An animated image shows how a command is typed and then its whole output. It does not replay the
  timing of the real run.
- The image uses the reader's monospace font. Lines keep their width, letters can look different.
- The window runs on Windows and macOS. On macOS it is built and its logic is tested, but nobody has
  looked at it yet.
- Blood is a young language without a stable version. redtape pins the compiler to 0.0.30.

## Other tools

What their documentation says, read on 1 January 2027. "–" means that it is not documented there.

| | Commands come from | Compares the output | Writes new output | Terminal image |
| --- | --- | --- | --- | --- |
| redtape | marked blocks in a README | yes | into the README | SVG, still or animated, light and dark |
| [scrut](https://github.com/facebookincubator/scrut) | Markdown or Cram files | yes, with patterns | into the file | – |
| [trycmd](https://github.com/assert-rs/snapbox/tree/main/crates/trycmd) | Markdown or its own files, from a Rust test | yes | into its own files | – |
| [term-transcript](https://github.com/slowli/term-transcript) | Rust code or arguments | yes, with the saved SVG | a new SVG | SVG, still or scrolling |
| [cram](https://github.com/aiiie/cram) | its own test files | yes | into the test file | – |
| [markcheck](https://github.com/rauschma/markcheck) | Markdown | yes | – | – |
| [pytest-codeblocks](https://github.com/nschloe/pytest-codeblocks) | Markdown, Python and shell blocks | yes | – | – |
| [VHS](https://github.com/charmbracelet/vhs) | its own tape files | as text files for a diff | – | GIF, MP4, WebM, PNG, needs FFmpeg |
| [bloodshot](https://github.com/evalexpr/bloodshot) | VHS tape files | – | – | GIF, video, PNG, needs FFmpeg |
| [termsvg](https://github.com/MrMarble/termsvg) | a recorded session | – | – | animated SVG, GIF, WebM |

Take VHS or termsvg to show a session with keys and timing. Take scrut, trycmd or cram to test a
program in depth. redtape is for the few examples in a README that must stay true.

## Build

```sh
blood test
blood build redtape.main -o redtape
blood build redtape.gui.main -o redtape-gui
```

The end-to-end tests run the built program on real READMEs (on Windows, add `.exe` to both names):

```sh
mkdir -p build
blood build redtape.main -o build/redtape
blood build redtape.fixture.main -o build/fixture
bash tests/e2e.sh
```

## License

MIT
