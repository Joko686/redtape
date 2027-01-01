# redtape

Runs the commands in your README and checks that the output still matches.

[![CI](https://github.com/Joko686/redtape/actions/workflows/ci.yml/badge.svg)](https://github.com/Joko686/redtape/actions/workflows/ci.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-2f81f7)](LICENSE)

In many READMEs the example output is older than the program. redtape runs the commands
you mark, compares what they print with what the README says, and points at the line that
is out of date.

**In development.** There is no release yet. So far `redtape list` shows which commands of a
README are marked. [docs/design.md](docs/design.md) describes what
is being built.

redtape is written in [Blood](https://github.com/anomalyco/blood), a young language without a
stable version. The compiler version is pinned to 0.0.30.

## Build

With Blood 0.0.30 installed:

```sh
blood test
blood build -o redtape
```

## License

MIT
