# Changelog

## [Unreleased]

### Commands

### Values that may vary

- Spaces beside a value that `ignore=` names do not count, because many programs fill up a shorter value with
  them. With `ignore=number`, `  9 files` matches ` 10 files` and `[  5%]` matches `[100%]`.
- `ignore=date` knows dates with the name of the month: `Fri Jan 2 14:05:09 2027 +0100` and
  `Fri, 2 Jan 2027 14:05:09 +0100` of git, `Jan  2 14:05` of ls. The time and the zone in them belong to the date.
- `ignore=time` takes a zone after a space with it, as in `14:05:09 +0100`.
- `ignore=size` for amounts of data such as `12KB`, `1.5MiB`, `3 GB`, `512 bytes` and `4.0K`. The unit may change
  too.
- `ignore=uuid` for values such as `0190163d-8694-739b-aea5-966c26f8ad91`.

### Marks and the action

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
