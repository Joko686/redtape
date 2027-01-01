# Design

redtape runs the commands a README shows and compares what they print with what the
README says they print. The terminal image in the README is drawn from the same run.

## Marking a command

Only marked blocks run. The mark is an HTML comment on the line before a fenced block,
so readers of the README never see it:

````markdown
<!-- redtape -->
```console
$ mytool --version
mytool 2.0.0
```
````

- A line that starts with `$ ` is a command. The lines after it, up to the next `$ ` or the
  end of the block, are its expected output.
- A block without the mark is never run, whatever language it names.
- A mark that is not directly followed by a fenced block is an error, not a silent skip.

Options go into the mark:

| Option | Meaning | Default |
|---|---|---|
| `timeout=30s` | End the command after this time. | `10s` |
| `exit=1` | The exit code the command must have. | `0` |
| `ignore=date,duration` | Parts that may differ, see below. | none |
| `shell=sh` | Run the line through a shell. | no shell |
| `width=100` | Columns of the terminal. | `80` |

An unknown option is an error, so a typo cannot switch a check off.

## Running

- Every block gets a new, empty folder. Commands of one block share it, in order. The folder
  is removed afterwards.
- A command gets a real terminal (a pseudo-terminal on Linux and macOS, ConPTY on Windows),
  so programs print what a reader would see, colours included.
- Without `shell=` the line is split into words with quotes, and nothing else is special. A
  line that needs a pipe or a variable is refused with a hint instead of being run wrongly.
- At the time limit the whole process tree is ended.
- The environment is a short list (`PATH` and what the system needs), not a copy of yours.

## Comparing

Both sides are compared as text, line by line, without colours and without spaces at the end
of a line. `ignore=` names parts that change from run to run: `date`, `time`, `duration`,
`number`, `hex`. They must still be there, only their value is free. A line that is just `...`
in the README stands for any number of lines.

## Masking

Replaced on both sides before anything is compared, printed, saved or drawn:

| What | Shown as |
|---|---|
| Values of variables named like `*TOKEN*`, `*SECRET*`, `*PASSWORD*`, `*API_KEY*`, from 6 characters | `***` |
| Well-known token formats, such as `ghp_…`, `github_pat_…`, `AKIA…`, JSON web tokens | `***` |
| Lines of a private key | `***` |
| The folder the commands run in | `.` |
| The home folder | `~` |
| The user name as a whole word, unless it is an ordinary word such as `runner` | `user` |

A secret that a program prints in another form, such as Base64, is not recognised.

## Exit codes

`0` everything matches, `1` something is out of date, `2` redtape could not do its work.

## Progress for other programs

`--progress json` writes one JSON object per line to stderr with `event` (`started`, `step`,
`finished`), `name`, `done`, `total` and `message`. The report of `--json` goes to stdout.
[json.md](json.md) describes every field.
