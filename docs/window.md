# The window

`redtape-gui` does the same check as the command line and shows both outputs side by side.

<p>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="window-dark.png">
  <img alt="The window marks the version number that changed and offers to update the README" src="window-light.png" width="700">
</picture>
</p>

```sh
redtape-gui README.md
redtape-gui README.md --path build --dark
```

1. Type or paste the path of a README. The window lists its marked commands. Nothing runs yet.
2. **Check README** (or Enter) runs them. **Cancel** (or Esc) ends the running command.
3. A command that printed something else gets a card: on the left what the README says, on the right
   what the command printed, with the changed piece marked.
4. **Update README** writes the new output and the images. Then the commands run once more, so the
   window only says that everything matches after it has seen it.

Below the cards is a preview of every block as an image, light and dark. It is drawn with the window's
own text, so bold, italic and underlined text looks plain there, and only the first 200 lines are shown.
The SVG files are not affected, see [images.md](images.md).

The update is not offered while a command fails: its output would be wrong in the README. It is also
not offered when it is unclear which lines a `...` stands for now; the window names its line.

## Build it

The window is a package of its own in [`gui`](../gui), so the command line does not depend on
graphics libraries.

```sh
blood build redtape.gui.main -o redtape-gui
```

CI builds it on Windows and macOS. On Linux the `ui` package needs more libraries of the system, so
CI only runs the tests there, which need no screen.
