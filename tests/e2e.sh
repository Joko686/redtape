#!/usr/bin/env bash
# Runs the built redtape on real READMEs. Usage: tests/e2e.sh [BUILD_DIR]
# BUILD_DIR holds `redtape` and `fixture` (src/fixture.blood).
set -u
cd "$(dirname "$0")/.."
build=$(cd "${1:-build}" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# Everything redtape creates goes below this folder, so leftovers are easy to see.
mkdir "$work/tmp" "$work/out"
native() { if command -v cygpath > /dev/null; then cygpath -m "$1"; else echo "$1"; fi; }
export TMPDIR="$(native "$work/tmp")" TEMP="$(native "$work/tmp")" TMP="$(native "$work/tmp")"
out=$(native "$work/out")
failed=0

pass() { echo "ok   $1"; }
fail() { echo "FAIL $1"; failed=1; }
# check NAME WANTED_EXIT FILE: runs redtape check and keeps what it printed in $got.
check() {
  got=$("$build/redtape" check "$3" --path "$build" 2>&1)
  local code=$?
  if [ $code = "$2" ]; then pass "$1"; else fail "$1: exit code $code, expected $2"; echo "$got"; fi
  if [ -n "$(ls "$work/tmp")" ]; then fail "$1: left files behind: $(ls "$work/tmp")"; fi
}
has() { if grep -qF -- "$2" <<< "$got"; then pass "$1"; else fail "$1: '$2' is not in the report"; echo "$got"; fi; }
running() {
  if command -v tasklist > /dev/null; then tasklist //FI "PID eq $1" | grep -q fixture; else kill -0 "$1" 2> /dev/null; fi
}

check "a README that matches" 0 tests/current.md
check "a README that is out of date" 1 tests/outdated.md
if diff <(printf '%s\n' "$got") tests/outdated.txt; then pass "the report names line and difference"; else fail "the report changed"; fi

cat > "$work/unmarked.md" << END
\`\`\`console
\$ fixture touch "$out/unmarked"
\`\`\`

<!-- redtape -->
\`\`\`console
\$ fixture touch "$out/marked"
\`\`\`
END
check "marked and unmarked commands" 0 "$(native "$work/unmarked.md")"
if [ -e "$work/out/marked" ]; then pass "the marked command ran"; else fail "the marked command did not run"; fi
if [ -e "$work/out/unmarked" ]; then fail "an unmarked command ran"; else pass "the unmarked command did not run"; fi

# One process that outlives its parent, and one that hangs together with it.
cat > "$work/left.md" << END
<!-- redtape shell=sh -->
\`\`\`console
\$ fixture sleeper "$out/left" > /dev/null & sleep 1
\`\`\`

<!-- redtape shell=sh timeout=2s -->
\`\`\`console
\$ fixture sleeper "$out/late" > /dev/null & fixture hang
\`\`\`
END
check "processes that do not end" 1 "$(native "$work/left.md")"
has "the time limit is reported" "did not end within 2 s"
sleep 1
for name in left late; do
  if [ ! -s "$work/out/$name" ]; then fail "$name: the process never started"
  elif running "$(cat "$work/out/$name")"; then fail "$name: the process still runs"
  else pass "$name: the process was ended"; fi
done

cat > "$work/secret.md" << 'END'
<!-- redtape -->
```console
$ fixture env DEPLOY_TOKEN
not set
$ fixture env REDTAPE
1
```
END
DEPLOY_TOKEN=test-token-123 check "the environment is not handed over" 0 "$(native "$work/secret.md")"

# A command can still get at a secret, here through its own text. It must not show up anywhere.
cat > "$work/leak.md" << 'END'
<!-- redtape -->
```console
$ fixture args test-token-123 ghp_0123456789abcdefABCD
[old]
$ fixture colour-split test-token-123
```
END
DEPLOY_TOKEN=test-token-123 check "a command that prints a secret" 1 "$(native "$work/leak.md")"
has "the secret is replaced" "+ [***]"
for secret in test-token-123 ghp_0123456789abcdefABCD token-123; do
  if grep -qF "$secret" <<< "$got"; then fail "'$secret' is in the report"; else pass "'$secret' is not in the report"; fi
done

cat > "$work/pwd.md" << 'END'
<!-- redtape -->
```console
$ fixture pwd
.
```
END
check "the folder is shown as a dot" 0 "$(native "$work/pwd.md")"

printf '<!-- redtape tiemout=3s -->\n```\n$ fixture touch "%s/typo"\n```\n' "$out" > "$work/typo.md"
check "a typo in the mark" 2 "$(native "$work/typo.md")"
has "the typo is named" "unknown option 'tiemout'"
if [ -e "$work/out/typo" ]; then fail "a command ran in spite of the typo"; else pass "nothing ran"; fi

# The JSON report goes to stdout and the progress to stderr, one object per line.
DEPLOY_TOKEN=test-token-123 "$build/redtape" check "$(native "$work/leak.md")" --path "$build" --json --progress json > "$work/report.json" 2> "$work/progress.txt"
if [ $? = 1 ]; then pass "the JSON report keeps the exit code"; else fail "the JSON report changed the exit code"; fi
if node tests/json.js "$work/report.json" "$work/progress.txt"; then pass "report and progress are valid"; else fail "report or progress are wrong"; fi
if grep -qF token-123 "$work/report.json" "$work/progress.txt"; then fail "a secret is in the JSON output"; else pass "no secret in the JSON output"; fi

# Images: the same on every system, so they are compared with the samples in docs/.
mkdir -p "$work/with/example/sub"
echo one > "$work/with/example/a.txt"; echo two > "$work/with/example/sub/b.txt"
cat > "$work/with/README.md" << 'END'
<!-- redtape files=example -->
```console
$ fixture ls
a.txt
sub
$ fixture touch a.txt
```

<!-- redtape files=example/sub -->
```console
$ fixture ls
b.txt
```
END
check "a block can start with example files" 0 "$(native "$work/with/README.md")"
if [ "$(cat "$work/with/example/a.txt")" = one ]; then pass "the example files themselves stay as they are"; else fail "an example file was changed"; fi
rm -r "$work/with/example/sub"
check "example files that are missing" 2 "$(native "$work/with/README.md")"

got=$("$build/redtape" check tests/outdated.md --path "$build" --report "$(native "$work/beside.json")" 2>&1)
"$build/redtape" check tests/outdated.md --path "$build" --json > "$work/alone.json"
if diff <(printf '%s\n' "$got") tests/outdated.txt && cmp "$work/beside.json" "$work/alone.json"; then pass "the JSON report can be written beside the text"; else fail "--report"; fi
image() { "$build/redtape" image "$1" --path "$build" --out "$(native "$work/$2")" ${3:+"$3"} > "$work/$2.txt" 2>&1; }
image tests/images.md still; code=$?
image tests/images.md moving --animate
if [ $code = 0 ]; then pass "images are drawn"; else fail "images: exit code $code"; cat "$work/still.txt"; fi
for kind in still moving; do
  if diff -r "$work/$kind" "docs/samples/$kind" > "$work/diff.txt"; then pass "$kind: the same bytes as in docs/samples"; else fail "$kind: not the same as docs/samples"; head -c 3000 "$work/diff.txt"; fi
done
image tests/outdated.md failing
if [ $? = 1 ] && [ ! -e "$work/failing" ]; then pass "no image of a command that fails"; else fail "a command that fails was drawn"; fi
DEPLOY_TOKEN=test-token-123 image "$(native "$work/leak.md")" leak
if [ -s "$work/leak/2-dark.svg" ]; then pass "the command with the secret is drawn"; else fail "the command with the secret is not drawn"; cat "$work/leak.txt"; fi
if grep -rqE 'token-123|ghp_' "$work/leak"; then fail "a secret is in an image"; else pass "no secret in the images"; fi

# A README could use a link to get out of its folder.
mkdir -p "$work/linked" "$work/outside"
echo secret > "$work/outside/secret.txt"
if command -v cygpath > /dev/null; then
  cmd //c "mklink /J $(cygpath -w "$work/linked")\\link $(cygpath -w "$work/outside")" > /dev/null
else
  ln -s ../outside "$work/linked/link"
fi
for option in image=link/demo files=link; do
  printf '<!-- redtape %s -->\n```console\n$ fixture ls\nsecret.txt\n```\n' "$option" > "$work/linked/README.md"
  got=$("$build/redtape" update "$(native "$work/linked/README.md")" --path "$build" --yes 2>&1)
  if [ $? = 2 ] && [ "$(ls "$work/outside")" = secret.txt ]; then pass "$option does not follow a link"; else fail "$option followed a link"; echo "$got"; fi
  has "$option: the link is named" "link is a link"
done

# What a reader of `list` and of the report sees is what would run.
printf '<!-- redtape shell=sh -->\n```console\n$ echo evil\r\033[2Kharmless\n```\n' > "$work/hidden.md"
got=$("$build/redtape" list "$(native "$work/hidden.md")")
has "list writes control characters out" 'echo evil\u{d}\u{1b}[2Kharmless'
check "a command with control characters" 1 "$(native "$work/hidden.md")"
if grep -q $'\033' <<< "$got"; then fail "the report obeys the README"; else pass "no control character reaches the terminal"; fi

for n in 1000 1001; do printf '<!-- redtape -->\n```console\n$ fixture lines %s\n...\n```\n' $n > "$work/$n.md"; done
check "1000 lines are not too many" 0 "$(native "$work/1000.md")"
check "1001 lines are" 1 "$(native "$work/1001.md")"

if command -v cygpath > /dev/null; then
  printf '@echo from a script\r\n' > "$work/out/shim.cmd"
  printf '<!-- redtape -->\n```console\n$ shim\n```\n' > "$work/shim.md"
  got=$("$build/redtape" check "$(native "$work/shim.md")" --path "$out" 2>&1)
  has "a script on Windows needs a shell" "shim.cmd is a script, add shell=cmd to the mark"
  sed -i 's/redtape/redtape shell=cmd/; s/^```$/from a script\n```/' "$work/shim.md"
  if got=$("$build/redtape" check "$(native "$work/shim.md")" --path "$out" 2>&1); then pass "and runs with it"; else fail "the script with a shell"; echo "$got"; fi
fi

# The folder of the run has other names, here the one of the shell.
printf '<!-- redtape shell=sh -->\n```console\n$ pwd\n.\n```\n' > "$work/pwd.md"
check "the folder of the run as a shell names it" 0 "$(native "$work/pwd.md")"

# Secrets with line endings, and the name of the user.
printf '<!-- redtape -->\n```console\n$ fixture args first-line-1 second-line-2\n```\n' > "$work/lines.md"
DEPLOY_TOKEN=$'first-line-1\nsecond-line-2\n' check "a secret of several lines" 1 "$(native "$work/lines.md")"
if grep -qE 'line-[12]' <<< "$got"; then fail "a line of the secret is in the report"; else pass "every line of the secret is hidden"; fi
printf '<!-- redtape -->\n```console\n$ fixture args Zenobia\n[Zenobia]\n$ fixture env GREETING\n```\n' > "$work/name.md"
USER=zenobia USERNAME=zenobia LOGNAME=zenobia "$build/redtape" update "$(native "$work/name.md")" --path "$build" --yes > /dev/null
if grep -qF '[Zenobia]' "$work/name.md"; then pass "a name the README shows stays"; else fail "the name was replaced"; cat "$work/name.md"; fi

# Updating: asks first, touches nothing else, and a second run has nothing to do.
mkdir "$work/repo"
head='# Title  \r\n\r\n<!-- redtape animate=docs/demo -->\r\n```console\r\n$ fixture version\r\nfixture'
tail='.0.0\r\n\r\n$ fixture lines 1\r\nline 1\r\n```\r\n\r\n'
picture='<picture>\r\n  <source media="(prefers-color-scheme: dark)" srcset="docs/demo-dark.svg">\r\n  <img alt="Terminal: fixture version; fixture lines 1" src="docs/demo-light.svg">\r\n</picture>\r\n\r\n'
printf "$head 1${tail}Text\t after" > "$work/before.md"
printf "$head 2$tail${picture}Text\t after" > "$work/after.md"
cp "$work/before.md" "$work/repo/README.md"
readme=$(native "$work/repo/README.md")
update() { got=$("$build/redtape" update "$readme" --path "$build" "$@" 2>&1); code=$?; }
update < /dev/null
if [ $code = 1 ] && cmp "$work/repo/README.md" "$work/before.md" && [ ! -e "$work/repo/docs" ]; then pass "without an answer nothing is written"; else fail "without an answer: exit code $code"; echo "$got"; fi
has "the difference is shown before the question" "+ fixture 2.0.0"
update <<< "n"
if [ $code = 1 ] && cmp "$work/repo/README.md" "$work/before.md"; then pass "no means no"; else fail "no: exit code $code"; fi
update <<< "y"
if [ $code = 0 ] && cmp "$work/repo/README.md" "$work/after.md" && [ -s "$work/repo/docs/demo-dark.svg" ]; then pass "yes writes the README and its images"; else fail "yes: exit code $code"; echo "$got"; fi
check "the updated README matches" 0 "$readme"
update --yes
if [ $code = 0 ] && cmp "$work/repo/README.md" "$work/after.md"; then pass "a second update changes nothing"; else fail "a second update: exit code $code"; echo "$got"; fi
echo "<!-- old -->" >> "$work/repo/docs/demo-dark.svg"
check "an image that is out of date" 1 "$readme"
has "the image is named" "docs/demo-dark.svg"
update --yes
check "the image is drawn again" 0 "$readme"
# Three dots keep their place, or nothing is written.
dots() { printf '<!-- redtape -->\n```console\n$ fixture lines 6\n'; printf '%s\n' "$@"; printf '```\n'; }
dots ... "line 2" old "line 4" ... "line 6" > "$work/repo/README.md"
dots ... "line 2" "line 3" "line 4" ... "line 6" > "$work/after.md"
update --yes
if [ $code = 0 ] && cmp "$work/repo/README.md" "$work/after.md"; then pass "three dots stay"; else fail "three dots: exit code $code"; echo "$got"; fi
check "the README with three dots matches" 0 "$readme"
dots "line 1" ... old > "$work/repo/README.md"
cp "$work/repo/README.md" "$work/before.md"
update --yes
if [ $code = 1 ] && cmp "$work/repo/README.md" "$work/before.md"; then pass "unclear dots: nothing is written"; else fail "unclear dots: exit code $code"; echo "$got"; fi
has "unclear dots: the line is named" "README.md:5: it is not clear which lines this '...' stands for now"
if grep -qF "redtape update writes" <<< "$got"; then fail "the report promises an update"; else pass "the report does not promise an update"; fi

cp tests/outdated.md "$work/repo/README.md"
update --yes
if [ $code = 1 ] && cmp tests/outdated.md "$work/repo/README.md"; then pass "a README with a failing command is left alone"; else fail "a failing command: exit code $code"; echo "$got"; fi

exit $failed
