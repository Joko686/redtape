# Everything here matches

<!-- redtape -->
```console
$ fixture version
fixture 2.0.0
$ fixture args one "two words" ''
[one]
[two words]
[]
$ fixture colour
green bold red plain
```

A command can go on in the next line, with and without a shell:

<!-- redtape -->
```console
$ fixture args one \
    "two words" \
    three
[one]
[two words]
[three]
```

<!-- redtape shell=sh -->
```console
$ fixture args one \
    two | sort -r
[two]
[one]
```

Commands of one block share a folder, and it starts empty:

<!-- redtape -->
```console
$ fixture ls
$ fixture touch note.txt
$ fixture ls
note.txt
```

Another block gets a new one:

<!-- redtape -->
```console
$ fixture ls
```

<!-- redtape exit=3 -->
```console
$ fixture exit 3
bye
```

<!-- redtape ignore=number -->
```console
$ fixture lines 2
line 7
line 8
$ fixture lines 40
line 1
...
line 40
```

Not marked, so it must never run:

```console
$ fixture touch SHOULD-NOT-EXIST
```
