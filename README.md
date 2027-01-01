# redtape

Runs the commands in your README and checks that the output still matches.

[![CI](https://github.com/Joko686/redtape/actions/workflows/ci.yml/badge.svg)](https://github.com/Joko686/redtape/actions/workflows/ci.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-2f81f7)](LICENSE)

In many READMEs the example output is older than the program. redtape runs the commands
you mark, compares what they print with what the README says, and points at the line that
is out of date.

**In development.** There is no release yet. `redtape check`, `redtape update`,
`redtape list`, `redtape image` and the [window](docs/window.md) work. [docs/design.md](docs/design.md) describes what is being
built.

Put a comment above a code block to have it checked:

````markdown
<!-- redtape -->
```console
$ mytool --version
mytool 1.0.0
```
````

Blocks without the comment never run. When the program has moved on, the check fails:

```
outdated  README.md:5  mytool --version
             6 - mytool 1.0.0
               + mytool 2.0.0

1 of 1 command does not match the README.
```

`redtape update` shows the difference, asks, and writes the new output into the README.

With `<!-- redtape image=docs/demo -->` the same run also gives an SVG image of the terminal, in light
and dark, see [docs/images.md](docs/images.md).
`--json` writes the report for other programs, see [docs/json.md](docs/json.md).

redtape is written in [Blood](https://github.com/anomalyco/blood), a young language without a
stable version. The compiler version is pinned to 0.0.30.

## Build

With Blood 0.0.30 installed:

```sh
blood test
blood build redtape.main -o redtape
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
