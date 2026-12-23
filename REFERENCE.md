# gtk4 egg: reference

Made from `gtk4.scm` by `tools/make-reference.scm`. Please change the source, not this file.

How to read it:

- `object` is a widget or any other GTK object. `[x]` may be left out. `[x: x]` is a keyword
  argument.
- `→` says what comes back. Nothing there means no useful result, or a procedure written in Scheme.
- A name such as `gtk-label-set-text` is GTK's own `gtk_label_set_text`, so
  [GTK's documentation](https://docs.gtk.org/gtk4/) explains the details.
- Orientations, alignments and similar values can be symbols: `'vertical`, `'center`.

## GValue <-> Scheme

```scheme
(gvalue->scheme v)

;; Store X into the (already typed) GValue V.  Returns #t on success.
(scheme->gvalue! v x)
```

## GObject core

```scheme
(g-object-ref object) → object
(g-object-ref-sink object) → object
(g-object-unref object)
(g-type-name-of object) → string
(g-is-a? obj type-name)
(set-property! obj name value)
(set-properties! obj name/values ...)
(get-property obj name)

;; (g-object-new "GtkButton" 'label "Hi" 'hexpand #t)
(g-object-new type-name name/values ...)
```

## Signals

```scheme
;; The handler receives the emitting instance followed by the signal args.
(g-signal-connect obj signal proc)
(g-signal-connect-after obj signal proc)

;; Another name for `g-signal-connect`.
on
(g-signal-handler-disconnect object integer)
(g-signal-handler-block object integer)
(g-signal-handler-unblock object integer)
```

## Main loop, timeouts

```scheme
;; PROC is called with no arguments; return #t to keep the source running.
(g-timeout-add ms proc)
(g-idle-add proc)
(g-source-remove integer) → boolean
(g-main-context-iteration [may-block]) → boolean
(g-main-context-pending) → boolean
(gtk-init)
(gtk-main)
(gtk-main-quit)
```

## Constants

Constants: `g-application-default-flags`, `g-application-non-unique`, `gtk-orientation-horizontal`, `gtk-orientation-vertical`, `gtk-align-fill`, `gtk-align-start`, `gtk-align-end`, `gtk-align-center`, `gtk-align-baseline`, `gtk-policy-always`, `gtk-policy-automatic`, `gtk-policy-never`, `gtk-policy-external`, `gtk-wrap-none`, `gtk-wrap-char`, `gtk-wrap-word`, `gtk-wrap-word-char`, `gdk-shift-mask`, `gdk-control-mask`, `gdk-alt-mask`, `gdk-super-mask`, `cairo-font-slant-normal`, `cairo-font-slant-italic`, `cairo-font-weight-normal`, `cairo-font-weight-bold`.

## Applications

```scheme
(gtk-application-new id [flags]) → object
(g-application-run app) → integer
(g-application-quit object)

;; Convenience: create an app, call (ACTIVATE app) on "activate", run it.
(gtk-run app-id activate [flags])
```

## Actions and menus

```scheme
(g-simple-action-new string) → object
(g-simple-action-set-enabled object boolean)
(g-action-map-add-action object object)

;; (gtk-application-set-accels-for-action app "app.quit" '("<Control>q"))
(gtk-application-set-accels-for-action app action accels)

;; Add an app-level action named NAME (use "app.NAME" in menus).
(gtk-application-add-action app name proc [accels])
(g-menu-new) → object
(g-menu-append object string string)
(g-menu-append-submenu object string object)
(g-menu-append-section object string object)
(gtk-application-set-menubar object object)
(gtk-application-window-set-show-menubar object boolean)
(gtk-popover-menu-bar-new-from-model object) → object
(gtk-menu-button-new) → object
(gtk-menu-button-set-menu-model object object)
(gtk-menu-button-set-icon-name object string)
(gtk-menu-button-set-label object string)
```

## Windows

```scheme
(gtk-window-new) → object
(gtk-application-window-new object) → object
(gtk-window-set-title object string)
(gtk-window-get-title object) → string
(gtk-window-set-default-size object integer integer)
(gtk-window-set-child object object)
(gtk-window-set-titlebar object object)
(gtk-window-set-resizable object boolean)
(gtk-window-set-modal object boolean)
(gtk-window-set-transient-for object object)
(gtk-window-set-application object object)
(gtk-window-present object)
(gtk-window-close object)
(gtk-window-destroy object)
(gtk-window-maximize object)
(gtk-window-fullscreen object)
(gtk-window-unfullscreen object)
```

## GtkWidget

```scheme
(gtk-widget-set-visible object boolean)
(gtk-widget-get-visible object) → boolean
(gtk-widget-set-sensitive object boolean)
(gtk-widget-get-sensitive object) → boolean
(gtk-widget-set-hexpand object boolean)
(gtk-widget-set-vexpand object boolean)
(gtk-widget-set-halign w a)
(gtk-widget-set-valign w a)
(gtk-widget-set-margin-start object integer)
(gtk-widget-set-margin-end object integer)
(gtk-widget-set-margin-top object integer)
(gtk-widget-set-margin-bottom object integer)
(gtk-widget-set-margins w top [end] [bottom] [start])
(gtk-widget-set-size-request object integer integer)
(gtk-widget-get-width object) → integer
(gtk-widget-get-height object) → integer
(gtk-widget-add-css-class object string)
(gtk-widget-remove-css-class object string)
(gtk-widget-set-name object string)
(gtk-widget-get-name object) → string
(gtk-widget-set-tooltip-text object string)
(gtk-widget-set-cursor-from-name object string)
(gtk-widget-grab-focus object) → boolean
(gtk-widget-queue-draw object)
(gtk-widget-get-parent object) → object
(gtk-widget-get-root object) → object
(gtk-widget-get-first-child object) → object
(gtk-widget-get-next-sibling object) → object
(gtk-widget-add-controller object object)
```

## Containers

```scheme
(gtk-box-new orientation [spacing]) → object
(gtk-box-append object object)
(gtk-box-prepend object object)
(gtk-box-remove object object)
(gtk-box-set-homogeneous object boolean)
(gtk-box-append* box children ...)
(gtk-grid-new) → object
(gtk-grid-attach grid child col row [width] [height])
(gtk-grid-set-row-spacing object integer)
(gtk-grid-set-column-spacing object integer)
(gtk-grid-set-row-homogeneous object boolean)
(gtk-grid-set-column-homogeneous object boolean)
(gtk-center-box-new) → object
(gtk-center-box-set-start-widget object object)
(gtk-center-box-set-center-widget object object)
(gtk-center-box-set-end-widget object object)
(gtk-scrolled-window-new) → object
(gtk-scrolled-window-set-child object object)
(gtk-scrolled-window-set-policy sw h v)
(gtk-frame-new string) → object
(gtk-frame-set-child object object)
(gtk-expander-new string) → object
(gtk-expander-set-child object object)
(gtk-expander-set-expanded object boolean)
(gtk-paned-new o) → object
(gtk-paned-set-start-child object object)
(gtk-paned-set-end-child object object)
(gtk-paned-set-position object integer)
(gtk-overlay-new) → object
(gtk-overlay-set-child object object)
(gtk-overlay-add-overlay object object)
(gtk-stack-new) → object
(gtk-stack-add-titled object object string string) → object
(gtk-stack-set-visible-child-name object string)
(gtk-stack-get-visible-child-name object) → string
(gtk-stack-switcher-new) → object
(gtk-stack-switcher-set-stack object object)
(gtk-notebook-new) → object
(gtk-notebook-append-page object object object) → integer
(gtk-notebook-get-current-page object) → integer
(gtk-notebook-set-current-page object integer)
(gtk-header-bar-new) → object
(gtk-header-bar-pack-start object object)
(gtk-header-bar-pack-end object object)
(gtk-header-bar-set-title-widget object object)
(gtk-list-box-new) → object
(gtk-list-box-append object object)
(gtk-list-box-remove object object)
(gtk-list-box-get-selected-row object) → object
(gtk-list-box-row-get-index object) → integer
```

## Display widgets

```scheme
(gtk-label-new string) → object
(gtk-label-set-text object string)
(gtk-label-get-text object) → string
(gtk-label-set-markup object string)
(gtk-label-set-wrap object boolean)
(gtk-label-set-selectable object boolean)
(gtk-label-set-xalign object number)
(gtk-image-new-from-icon-name string) → object
(gtk-image-new-from-file string) → object
(gtk-image-set-pixel-size object integer)
(gtk-picture-new-for-filename string) → object
(gtk-separator-new o) → object
(gtk-spinner-new) → object
(gtk-spinner-start object)
(gtk-spinner-stop object)
(gtk-progress-bar-new) → object
(gtk-progress-bar-set-fraction object number)
(gtk-progress-bar-get-fraction object) → number
(gtk-progress-bar-pulse object)
(gtk-progress-bar-set-text object string)
(gtk-progress-bar-set-show-text object boolean)
```

## Buttons and input widgets

```scheme
(gtk-button-new) → object
(gtk-button-new-with-label string) → object
(gtk-button-new-with-mnemonic string) → object
(gtk-button-new-from-icon-name string) → object
(gtk-button-set-label object string)
(gtk-button-get-label object) → string
(gtk-button-set-child object object)
(gtk-button-set-icon-name object string)

;; (button "Label" (lambda () ...)) -- quick clickable button
(gtk-button label [on-click])
(gtk-link-button-new-with-label string string) → object
(gtk-toggle-button-new-with-label string) → object
(gtk-toggle-button-get-active object) → boolean
(gtk-toggle-button-set-active object boolean)
(gtk-check-button-new-with-label string) → object
(gtk-check-button-get-active object) → boolean
(gtk-check-button-set-active object boolean)
(gtk-check-button-set-group object object)
(gtk-switch-new) → object
(gtk-switch-get-active object) → boolean
(gtk-switch-set-active object boolean)
(gtk-entry-new) → object
(gtk-password-entry-new) → object
(gtk-search-entry-new) → object
(gtk-entry-set-placeholder-text object string)
(gtk-entry-set-visibility object boolean)
(gtk-editable-get-text object) → string
(gtk-editable-set-text object string)
(gtk-editable-set-editable object boolean)
(gtk-spin-button-new-with-range number number number) → object
(gtk-spin-button-get-value object) → number
(gtk-spin-button-get-value-as-int object) → integer
(gtk-spin-button-set-value object number)
(gtk-scale-new-with-range o min max step) → object
(gtk-scale-set-draw-value object boolean)
(gtk-range-get-value object) → number
(gtk-range-set-value object number)
(gtk-string-list-append object string)
(gtk-string-list-get-string object integer) → string
(gtk-string-list-new [strings]) → object
(gtk-drop-down-new object object) → object
(gtk-drop-down-new-from-strings strings)
(gtk-drop-down-get-selected object) → integer
(gtk-drop-down-set-selected object integer)
(gtk-drop-down-get-model object) → object
(gtk-drop-down-get-selected-string dd)
```

## Text view

```scheme
(gtk-text-view-new) → object
(gtk-text-view-get-buffer object) → object
(gtk-text-view-set-editable object boolean)
(gtk-text-view-set-monospace object boolean)
(gtk-text-view-set-wrap-mode tv m)
(gtk-text-buffer-set-text buf text)
(gtk-text-buffer-get-text object) → string
(gtk-text-view-get-text tv)
(gtk-text-view-set-text tv s)
```

## Event controllers

```scheme
(gtk-gesture-click-new) → object
(gtk-gesture-single-set-button object integer)
(gtk-event-controller-key-new) → object
(gtk-event-controller-motion-new) → object
(gtk-event-controller-scroll-new integer) → object
(gdk-keyval-name integer) → string
(gdk-keyval-from-name string) → integer

;; (on-key-press win (lambda (keyname state) ... #t-if-handled))
(on-key-press widget proc)

;; (on-click widget (lambda (n-press x y) ...) #!optional button)
(on-click widget proc [button])
```

## Drawing area + a small cairo subset

```scheme
(gtk-drawing-area-new) → object
(gtk-drawing-area-set-content-width object integer)
(gtk-drawing-area-set-content-height object integer)

;; PROC is called as (proc area cairo width height)
(gtk-drawing-area-set-draw-func area proc)
(cairo-set-source-rgb object number number number)
(cairo-set-source-rgba object number number number number)
(cairo-set-line-width object number)
(cairo-move-to object number number)
(cairo-line-to object number number)
(cairo-rel-line-to object number number)
(cairo-rectangle object number number number number)
(cairo-arc object number number number number number)
(cairo-new-path object)
(cairo-close-path object)
(cairo-stroke object)
(cairo-stroke-preserve object)
(cairo-fill object)
(cairo-fill-preserve object)
(cairo-paint object)
(cairo-save object)
(cairo-restore object)
(cairo-translate object number number)
(cairo-scale object number number)
(cairo-rotate object number)
(cairo-select-font-face cr family [slant] [weight])
(cairo-set-font-size object number)
(cairo-show-text object string)
```

## CSS

```scheme
;; Must be called after the display is open (e.g. inside "activate").
(gtk-load-css string)
```

## Dialogs (GTK >= 4.10 async API)

```scheme
;; (gtk-message parent "Saved." #!optional detail)
(gtk-message parent message [detail])

;; (gtk-choose parent "Quit?" '("Cancel" "Quit") (lambda (index-or-#f) ...))
(gtk-choose parent message buttons proc [detail: detail])

;; PROC receives the chosen path, or #f if cancelled.
;; (gtk-file-open win proc title: "Open" filters: '(("Text" "txt") ("All" "*"))
;;                initial-folder: "/home/me/puzzles")
(gtk-file-open parent proc [title: title] [filters: filters] [initial-folder: initial-folder])
(gtk-file-save parent proc [title: title] [initial-name: initial-name] [filters: filters] [initial-folder: initial-folder])
(gtk-folder-select parent proc [title: title] [initial-folder: initial-folder])
```

## Additions in 1.1

```scheme
;; widget tree
(gtk-widget-set-parent object object)
(gtk-widget-unparent object)
(gtk-widget-get-last-child object) → object
(gtk-widget-set-focusable object boolean)

;; the widget with keyboard focus in a window (or other GtkRoot), or #f
(gtk-root-get-focus object) → object

;; (gtk-widget-get-color w) -> (red green blue alpha), the theme's text colour
(gtk-widget-get-color w)

;; popovers.  A popover attached to an ordinary widget needs
;; (gtk-widget-set-parent pop widget), and gtk-widget-unparent before that
;; widget goes away.
(gtk-popover-new) → object
(gtk-popover-set-child object object)
(gtk-popover-popup object)
(gtk-popover-popdown object)
(gtk-popover-present object)
(gtk-popover-set-has-arrow object boolean)
(gtk-popover-set-pointing-to pop x y [w] [h])

;; event controllers
(gtk-gesture-single-get-current-button object) → integer
(gtk-event-controller-get-widget object) → object
(gtk-event-controller-set-propagation-phase ctl phase)

;; Inside a "key-pressed" handler: the keyval the same physical key gives
;; without modifiers (so Shift+1 -> the keyval of "1"); 0 if unknown.
(gdk-key-base-keyval object integer) → integer

;; (cairo-text-extents cr "text")
;;   -> #f64(x-bearing y-bearing width height x-advance y-advance)
(cairo-text-extents cr s)

;; (cairo-set-dash cr '(4.0))  dashes on;  (cairo-set-dash cr '())  solid
(cairo-set-dash cr dashes [offset])

;; Replace a GtkDropDown's items with STRINGS.
(gtk-drop-down-set-strings dd strings)

;; File drag-and-drop: PROC receives the dropped file's local path, or #f
;; for a file with no local path.  Returns the controller.
(gtk-add-file-drop widget proc)
```

Constants: `gtk-phase-none`, `gtk-phase-capture`, `gtk-phase-bubble`, `gtk-phase-target`.

## Additions in 1.3

```scheme
;; The desktop's own beep.  Silent if the desktop has beeps turned off.
(gdk-beep)

;; The character code a key types, or 0 for a key such as Shift.
(gdk-keyval-to-unicode integer) → integer

;; Copy text.  WIDGET says which display's clipboard to use.
(gtk-clipboard-set-text object string)

;; Paste: PROC receives the text, or #f if there is none.  It is called
;; later, because the text may have to come from another program.
(gtk-clipboard-get-text widget proc)

;; A style sheet whose rules can be replaced while the program runs:
;;   (define sheet (gtk-style-sheet-new))      ; after the display is open
;;   (gtk-style-sheet-load! sheet "label { color: red; }")
;; Loading returns #f, or the first error as a pair: (line . message).
;; The rules without errors are used in any case.
(gtk-style-sheet-new) → object
(gtk-style-sheet-load! sheet css)
```

<sub>v1.3 · made by Claude AI</sub>
