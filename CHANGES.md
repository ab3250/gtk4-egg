# Changes in the gtk4 egg

**1.3**: `gdk-beep`, `gdk-keyval-to-unicode`, `gtk-clipboard-set-text`,
`gtk-clipboard-get-text`, and style sheets that can be replaced while the program
runs: `gtk-style-sheet-new` and `gtk-style-sheet-load!`.

**1.2**: File dialogs (`gtk-file-open`, `gtk-file-save`, `gtk-folder-select`)
take an `initial-folder:` option, the folder the dialog opens in. Anything
written for 1.1 still works.

**1.1**: Only additions; anything written for 1.0 still works.
- Popovers: `gtk-popover-new`, `-set-child`, `-popup`, `-popdown`, `-present`,
  `-set-has-arrow`, `-set-pointing-to`
- Widget tree: `gtk-widget-set-parent`, `gtk-widget-unparent`,
  `gtk-widget-get-last-child`, `gtk-widget-set-focusable`, `gtk-root-get-focus`
- `gtk-widget-get-color` returns the theme's text colour as `(r g b a)`
- Input: `gtk-gesture-single-get-current-button`, `gtk-event-controller-get-widget`,
  `gtk-event-controller-set-propagation-phase` (`'capture` etc.),
  `gdk-key-base-keyval` (Shift+1 → the keyval of "1")
- Cairo: `cairo-text-extents`, `cairo-set-dash`
- `gtk-drop-down-set-strings`
- Files: a `filters:` option for `gtk-file-open` and `gtk-file-save`, and
  `gtk-add-file-drop` for drag-and-drop

**1.0**: First release.

<sub>v1.3 · made by Claude AI</sub>
