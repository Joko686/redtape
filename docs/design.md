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

- A line that starts with `$ ` is a command, and a ` \` at its end continues it in the next line. The lines
  after it, up to the next `$ ` or the end of the block, are its expected output.
- A block without the mark is never run, whatever language it names.
- A mark that is not directly followed by a fenced block is an error, not a silent skip. The same
  holds for a mark that shares its line with other text or goes over two lines, and for a comment that is
  almost the mark, such as `<!-- Redtape -->` or `<!-- redtape: exit=1 -->`.

Options go into the mark:

| Option | Meaning | Default |
|---|---|---|
| `timeout=30s` | End the command after this time. | `10s` |
| `exit=1` | The exit code the command must have. | `0` |
| `ignore=date,duration` | Parts that may differ, see below. | none |
| `shell=sh` | Run the line through a shell. | no shell |
| `width=100` | Columns of the terminal. | `80` |
| `files=docs/demo` | Start with a copy of what is in this folder instead of an empty one. | none |
| `image=docs/demo` | Keep an image of the block in `docs/demo-light.svg` and `docs/demo-dark.svg`. | none |
| `animate=docs/demo` | The same, but the commands are typed and their output follows. | none |

An unknown option is an error, so a typo cannot switch a check off.

## Running

- Every block gets a new, empty folder, or with `files=` a copy of an example folder with up to
  1000 files and no links. Commands of one block share it, in order. The folder
  is removed afterwards.
- A command gets a real terminal (a pseudo-terminal on Linux and macOS, ConPTY on Windows),
  so programs print what a reader would see, colours included.
- Without `shell=` the line is split into words with quotes, and nothing else is special. A
  line that needs a pipe, a variable, a pattern such as `*.md`, the home folder (`~`) or a list (`{a,b}`) is
  refused with a hint instead of being run wrongly. `[` goes to the program, as it is often plain text.
- A backslash at the end continues the command in the next line. The lines become one before it runs, and
  `list`, the report and the images show them as they are in the README. With
  `cmd`, `pwsh` and `powershell` it does not, because there it means something else.
- The backslash stays what it is at the end of a Windows path (`C:\x\`), in quotes and in a comment. Without
  `shell=` one that directly follows another name, as in `tool src\`, is refused: it could be a folder, and
  then the next line would be output. Single quotes make it a folder, a space before it continues the line.
- At the time limit the whole process tree is ended.
- The environment is a short list (`PATH` and what the system needs), not a copy of yours.

## Comparing

Both sides are compared as text, line by line, without colours and without spaces at the end
of a line. `ignore=` names parts that change from run to run: `date`, `time`, `duration`,
`number`, `hex`, `uuid`, `size`. They must still be there, only their value is free. Spaces right beside such a
value do not count, because programs that line up their columns fill a shorter value with them.
A `date` may have the name of its month in English, as in `Fri Jan 2 14:05:09 2027 +0100`, and then its time
and zone are a part of it. A line that is just `...` in the README stands for any number of lines.

An image counts as out of date when it shows something else than the run. If the block has
`ignore=` or `...`, every run could give another image, so the old one stays as long as the text
matches.

## Updating

`redtape update` shows the same report as `check`, asks, and then writes. `--yes` writes without
asking; without an answer nothing is written.

- Only the outdated lines are replaced. Everything else keeps its bytes, also line endings and
  spaces at the end of a line.
- If a command fails, nothing is written at all.
- The new README is read again before it is written. Output that looks like a command or closes
  the code block is refused, because the next check would run or miss it.
- A `...` stays where the lines around it say what it stands for. If a line right beside it changed,
  a new line could belong to either, so nothing is written and the line of the `...` is named. Change
  such a block by hand.
- A line that only differs in what `ignore=` names keeps its old value.
- The README is replaced in one step, so a crash leaves the old or the new file. If it was changed
  while the commands ran, it is left alone.
- An image the README does not show yet is added as `<picture>` below its block.

Image paths are relative to the README and cannot leave its folder, also not through a link.
The same holds for `files=`.

## Masking

Replaced on both sides before anything is compared, printed, saved or drawn:

| What | Shown as |
|---|---|
| Values of variables named like `*TOKEN*`, `*SECRET*`, `*PASSWORD*`, `*API_KEY*`, from 6 characters | `***` |
| Well-known token formats, such as `ghp_…`, `github_pat_…`, `AKIA…`, JSON web tokens | `***` |
| Lines of a private key | `***` |
| The folder the commands run in | `.` |
| The home folder | `~` |
| The user name as a whole word, unless it is an ordinary word such as `runner` or the README shows it in this command | `user` |

The report says when it hid the user name in an output that changed. The output of other people would
have another name there, so the example is better without it.

Control characters in the commands and lines of a README are written out, as in `\u{1b}`, so that
`redtape list` shows what would run.

A secret that a program prints in another form, such as Base64, is not recognised.

## Exit codes

`0` everything matches, `1` something is out of date, `2` redtape could not do its work.

## Progress for other programs

`--progress json` writes one JSON object per line to stderr with `event` (`started`, `step`,
`finished`), `name`, `done`, `total` and `message`. The report of `--json` goes to stdout.
[json.md](json.md) describes every field.
