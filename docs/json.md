# JSON report and progress

For programs that run redtape: the report goes to stdout, progress goes to stderr.

```sh
redtape check README.md --json --progress json
```

`--report FILE` writes the same JSON to a file and keeps the readable text on stdout. Each option
also works alone. The exit codes stay the same: `0` everything matches, `1` something
is out of date or failed (images count too), `2` redtape could not do its work. With exit code `2` stdout is empty
and stderr says why in plain text.

## Report

One JSON document. Secrets and private names in commands and output are replaced as
[design.md](design.md#masking) describes. `file` is the path that was passed in, unchanged.

| Field | Meaning |
| --- | --- |
| `tool`, `version` | `redtape` and its version |
| `format` | Number of this format. It rises when a change could break a reader. New fields do not raise it. |
| `file` | The README |
| `total`, `current`, `outdated`, `failed` | Number of marked commands, in total and by status |
| `commands` | The marked commands in the order of the README |
| `unmarked` | `line` and `command` of every command that looks like one but has no mark and was not run |
| `images` | `line` of the block, `file` and `status` (`current`, `missing` or `outdated`) of every image the marks ask for |

An entry of `commands`:

| Field | Meaning |
| --- | --- |
| `line` | Line of the command in the README, counted from 1. Its first line, if it has several |
| `command` | The command without its prompt, always in one line |
| `status` | `current`, `outdated` (the output differs) or `failed` (wrong exit code, time limit, not started, too much output) |
| `reason` | Why it failed, otherwise `null` |
| `changes` | The difference, only for `outdated` |
| `output` | The printed lines without colours |

An entry of `changes` has a `kind`, the `text` of the line and `line`. `kind` is `readme` for a line
that only the README has, `printed` for one that only the command printed, and `same` for a line
that both have, or that a `...` of the README stands for. `line` is set for `readme`, otherwise `null`.

## Progress

One JSON object per line:

```json
{"event":"step","name":"check","done":1,"total":5,"message":"mytool --help"}
```

| Field | Meaning |
| --- | --- |
| `event` | `started` once, `step` before every command, `finished` once after the report is written |
| `name` | `check` |
| `done` | Commands that are finished |
| `total` | Marked commands |
| `message` | Text to show: the command that starts now, or the file for `started` and `finished` |

Without `finished` the run failed. Error messages also go to stderr as plain text, so skip lines
that are not JSON. Read stderr to its end, otherwise a full pipe can hold redtape up.
