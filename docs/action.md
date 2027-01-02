# The GitHub Action

```yaml
name: README
on: [push, pull_request]
permissions:
  contents: read
jobs:
  readme:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - run: cargo build --release
      - uses: Joko686/redtape@v0.1.2
        with:
          path: target/release
```

The job fails when a command prints something else than the README says, and the pull request shows
the difference beside the line of the README.

When no command is marked, nothing was checked. The job passes, with a warning that says so.

| Input | Meaning | Default |
| --- | --- | --- |
| `readme` | The README to check | `README.md` |
| `path` | Folders to search for programs before `PATH`, one per line | none |
| `version` | The release of redtape to use | the one that fits the action |
| `program` | Path of a redtape program to use instead of a release, for example one you built | none |

It runs on Linux (x86-64 and ARM), macOS (Apple silicon) and Windows (x86-64). The download is
compared with the checksum of the release. Beside the lines only appears what `jq` can read from the
report, so a self-hosted runner needs `jq` for that; the log has the same text without it.

The action only reads. To update a README, run `redtape update` on your computer and look at what
changes.
