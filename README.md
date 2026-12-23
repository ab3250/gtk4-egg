# gtk4: GTK 4 for CHICKEN Scheme 5

Write desktop programs with windows, buttons, drawing and dialogs in Scheme.

```scheme
(import gtk4)

(gtk-run "org.example.Hello"
         (lambda (app)
           (let ((window (gtk-application-window-new app)))
             (gtk-window-set-title window "Hello")
             (gtk-window-set-child
              window
              (gtk-button "Quit" (lambda () (gtk-window-destroy window))))
             (gtk-window-present window))))
```

Save it as `hello.scm` and run it with `csi -s hello.scm`, or build a program with
`csc hello.scm`.

## Install

You need CHICKEN 5, `pkg-config`, and GTK 4.12 or newer with its development files:

| System | Package |
|---|---|
| Gentoo | `gui-libs/gtk:4` |
| Debian, Ubuntu | `libgtk-4-dev` |
| Fedora | `gtk4-devel` |
| Arch | `gtk4` |

Then:

```sh
git clone https://github.com/ab3250/gtk4-egg
cd gtk4-egg
chicken-install -s        # -s installs with sudo
csi -e '(import gtk4) (print "gtk4 ok")'
```

To remove it: `chicken-uninstall -s gtk4`.

## Learn it

Run the examples from this folder, for instance `csi -s examples/hello.scm`:

| Example | Shows |
|---|---|
| [hello.scm](examples/hello.scm) | a window, a label and buttons |
| [drawing.scm](examples/drawing.scm) | drawing with cairo, animation and the mouse |
| [files.scm](examples/files.scm) | a small text editor with file dialogs |
| [clipboard.scm](examples/clipboard.scm) | copy, paste and the keyboard |
| [styles.scm](examples/styles.scm) | changing colors while the program runs |

- [REFERENCE.md](REFERENCE.md) lists every procedure.
- [CHANGES.md](CHANGES.md) says what is new.
- [hp41c-scheme](https://github.com/ab3250/hp41c-scheme) is a complete program that uses this egg.

## How it works

**GTK's names.** `gtk_label_set_text(label, "Hi")` in C is `(gtk-label-set-text label "Hi")` here, so
[GTK's own documentation](https://docs.gtk.org/gtk4/) applies.

**Objects are plain pointers,** and NULL is `#f`.

**Signals.** `g-signal-connect` works for any signal of any object. Your procedure gets the object and
then the signal's arguments. What it returns goes back to GTK:

```scheme
(g-signal-connect window "close-request"
                  (lambda (window)
                    #t))                ; #t keeps the window open
```

**Properties** cover everything that has no procedure of its own here:

```scheme
(set-property! label 'max-width-chars 20)
(set-property! label 'ellipsize "end")          ; choices are given by name
(get-property label 'label)
(g-object-new "GtkButton" 'label "Hi" 'hexpand #t)
```

**Mistakes in your procedures** are printed and the program goes on. They never crash GTK.

## Good to know

- `gtk-load-css`, `gtk-style-sheet-new` and `gdk-beep` need an open display, so call them inside the
  procedure you give to `gtk-run`.
- File dialogs and the clipboard answer later. You give them a procedure, and it is called with the
  answer, or with `#f` if there is none.
- `gtk-run` starts a second copy of your program by showing the first one again. For independent
  copies, use `(gtk-run id procedure g-application-non-unique)`.
- A program needs GTK's compiler flags only if it declares foreign functions of its own.

## Working on the egg

```sh
chicken-install -s -test                               # install, then run the tests
csi -s tools/make-reference.scm > REFERENCE.md         # after changing gtk4.scm
```

The tests open real windows, so they need a display. Without one: `xvfb-run csi -s tests/run.scm`.

## License

BSD, see [LICENSE](LICENSE).

<sub>v1.3 · made by Claude AI</sub>
