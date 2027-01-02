# Changelog

## [Unreleased]

### Commands

### Values that may vary

### Marks and the action

- A comment that is almost the mark is an error: `<!-- Redtape -->`, `<!-- redtape: timeout=3s -->` or a tab after
  `redtape`. Before, it was skipped, and the check passed without running the block.
- The GitHub Action warns when no command of the README is marked. The job still passes.

## [0.1.2]

- `redtape update` keeps the `...` lines of a block that is out of date. Before, it replaced them with the
  full output, dates and paths included. When it is not clear what a `...` stands for now, nothing is
  written and its line is named.
- JSON: in an outdated command, the lines that a `...` stands for are `same` instead of `printed`.

## [0.1.1]

- The GitHub Action can unpack the release on Windows. In 0.1.0 it stops with `unzip: command not found`.

## [0.1.0]

- `redtape check` runs the marked commands of a README and shows every line that differs. Commands
  run without a shell, in an empty folder, with a time limit and without the caller's secrets. `files=` starts them with a copy of
  an example folder.
- `redtape update` writes the new output after asking and leaves every other byte alone.
- `redtape image` and the marks `image=` and `animate=` draw the terminal as SVG, light and dark,
  from the same run.
- `redtape list` shows what would run.
- `--json`, `--report` and `--progress json` for other programs.
- `redtape-gui` shows both outputs side by side (Windows and macOS).
- A GitHub Action that marks the lines of the README in a pull request.
