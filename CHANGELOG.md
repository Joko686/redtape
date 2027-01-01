# Changelog

## Unreleased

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
