<!-- redtape timeout=1s -->
```console
$ fixture version
fixture 1.0.0
$ fixture lines 3
line 1
line 3
$ fixture exit 4
bye
$ fixture hang
waiting
$ no-such-program --help
```

<!-- redtape -->
```console
$ fixture args one \
    two
[one]
[old]
```
