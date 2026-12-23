;;;; tests/run.scm -- tests for the gtk4 egg
;;;; gtk4 egg, version 1.3 -- made by Claude AI
;;;
;;; These open a real window for a moment, so they need a display.
;;; Without one:  xvfb-run csi -s tests/run.scm

(import scheme (chicken base) (chicken process-context) srfi-4 test gtk4)

(define (environment? name)
  (let ((value (get-environment-variable name)))
    (and value (not (string=? value "")))))

(unless (or (environment? "DISPLAY") (environment? "WAYLAND_DISPLAY"))
  (print "No display, so the gtk4 tests are skipped.")
  (exit 0))

;; The test egg wants an expression to test, not just a variable.
(define (value x) x)

;;; --- Things that work at once ------------------------------------------

(define (test-properties)
  (test-group "properties"
    (let ((label (gtk-label-new "one")))
      (test "get" "one" (get-property label 'label))
      (set-property! label 'label "two")
      (test "set" "two" (gtk-label-get-text label))
      (set-property! label 'hexpand #t)
      (test "boolean" #t (get-property label 'hexpand))
      (set-property! label 'margin-top 7)
      (test "integer" 7 (get-property label 'margin-top))
      (set-property! label 'xalign 0.25)
      (test "number" 0.25 (get-property label 'xalign)))
    (let ((button (g-object-new "GtkButton" 'label "Hi" 'hexpand #t)))
      (test "g-object-new" "Hi" (gtk-button-get-label button))
      (test "type name" "GtkButton" (g-type-name-of button))
      (test "is a widget" #t (g-is-a? button "GtkWidget"))
      (test "is not a label" #f (g-is-a? button "GtkLabel")))))

(define (test-signals)
  (test-group "signals"
    (let* ((switch (gtk-switch-new))
           (seen   '())
           (id     (g-signal-connect switch "notify::active"
                                     (lambda (object what)
                                       (set! seen
                                         (cons (gtk-switch-get-active object)
                                               seen))))))
      (gtk-switch-set-active switch #t)
      (test "handler runs" '(#t) (value seen))
      (g-signal-handler-block switch id)
      (gtk-switch-set-active switch #f)
      (test "blocked" '(#t) (value seen))
      (g-signal-handler-unblock switch id)
      (gtk-switch-set-active switch #t)
      (test "unblocked" '(#t #t) (value seen))
      (g-signal-handler-disconnect switch id)
      (gtk-switch-set-active switch #f)
      (test "disconnected" '(#t #t) (value seen)))))

(define (test-widgets)
  (test-group "widgets"
    (let ((entry (gtk-entry-new)))
      (gtk-editable-set-text entry "Grüße")
      (test "entry, not only ASCII" "Grüße" (gtk-editable-get-text entry)))
    (let ((text (gtk-text-view-new)))
      (gtk-text-view-set-text text "two\nlines")
      (test "text view" "two\nlines" (gtk-text-view-get-text text)))
    (let ((spin (gtk-spin-button-new-with-range 0 10 1)))
      (gtk-spin-button-set-value spin 4)
      (test "spin button" 4 (gtk-spin-button-get-value-as-int spin)))
    (let ((choice (gtk-drop-down-new-from-strings '("red" "green" "blue"))))
      (gtk-drop-down-set-selected choice 2)
      (test "drop-down" "blue" (gtk-drop-down-get-selected-string choice))
      (gtk-drop-down-set-strings choice '("cat" "dog"))
      (gtk-drop-down-set-selected choice 1)
      (test "other strings" "dog" (gtk-drop-down-get-selected-string choice)))))

(define (test-containers)
  (test-group "containers"
    (let ((box (gtk-box-new 'horizontal 4))
          (a   (gtk-label-new "a"))
          (b   (gtk-label-new "b"))
          (c   (gtk-label-new "c")))
      (define (texts)
        (let loop ((child (gtk-widget-get-first-child box)))
          (if child
              (cons (gtk-label-get-text child)
                    (loop (gtk-widget-get-next-sibling child)))
              '())))
      (gtk-box-append* box b c)
      (gtk-box-prepend box a)
      (test "box" '("a" "b" "c") (texts))
      (gtk-box-remove box b)
      (test "remove" '("a" "c") (texts)))
    (let ((stack (gtk-stack-new)))
      (gtk-stack-add-titled stack (gtk-label-new "1") "one" "One")
      (gtk-stack-add-titled stack (gtk-label-new "2") "two" "Two")
      (gtk-stack-set-visible-child-name stack "two")
      (test "stack" "two" (gtk-stack-get-visible-child-name stack)))
    (let ((notebook (gtk-notebook-new)))
      (test "notebook pages" '(0 1)
            (let* ((first  (gtk-notebook-append-page
                            notebook (gtk-label-new "1") (gtk-label-new "One")))
                   (second (gtk-notebook-append-page
                            notebook (gtk-label-new "2") #f)))
              (list first second))))))

(define (test-keys)
  (test-group "keys"
    (define (code name) (gdk-keyval-to-unicode (gdk-keyval-from-name name)))
    (test "name" "Return" (gdk-keyval-name (gdk-keyval-from-name "Return")))
    (test "letter" (char->integer #\a) (code "a"))
    (test "keypad" (char->integer #\7) (code "KP_7"))
    (test "Shift types nothing" 0 (code "Shift_L"))))

(define (test-styles)
  (test-group "style sheets"
    (let ((sheet (gtk-style-sheet-new)))
      (test "good" #f (gtk-style-sheet-load! sheet "label { color: red; }"))
      (let ((problem (gtk-style-sheet-load! sheet "\n\nlabel { color: ; }")))
        (test "line of the mistake" 3 (car problem))
        (test-assert "message" (string? (cdr problem))))
      (test "good again" #f
            (gtk-style-sheet-load! sheet "label { color: blue; }")))))

;;; --- Things that take a moment -----------------------------------------

(define ticks 0)
(define removed-ran? #f)
(define after-error? #f)
(define idle-ran? #f)
(define drawn #f)
(define closes 0)
(define pasted 'nothing)

(define (start-waiting window area)
  (g-idle-add (lambda () (set! idle-ran? #t) #f))
  (g-timeout-add 20 (lambda () (set! ticks (+ ticks 1)) (< ticks 3)))
  (g-source-remove (g-timeout-add 20 (lambda () (set! removed-ran? #t) #f)))
  (g-timeout-add 30 (lambda () (error "this error is part of the tests")))
  (g-timeout-add 60 (lambda () (set! after-error? #t) #f))
  (gtk-drawing-area-set-draw-func
   area
   (lambda (area cr width height)
     (cairo-set-font-size cr 20)
     (set! drawn (list width height (cairo-text-extents cr "Hello")))))
  ;; Put back whatever was on your clipboard.
  (gtk-clipboard-get-text
   window
   (lambda (before)
     (gtk-clipboard-set-text window "from the gtk4 tests")
     (gtk-clipboard-get-text
      window
      (lambda (text)
        (set! pasted text)
        (when before (gtk-clipboard-set-text window before)))))))

(define (test-waiting window)
  (test-group "timers"
    (test "#t repeats, #f stops" 3 (value ticks))
    (test "removed" #f (value removed-ran?))
    (test "idle" #t (value idle-ran?))
    (test "goes on after an error" #t (value after-error?)))
  (test-group "drawing"
    (test "size" '(80 40) (list (car drawn) (cadr drawn)))
    (test-assert "text has a width" (> (f64vector-ref (caddr drawn) 2) 10)))
  (test-group "clipboard"
    (test "from the gtk4 tests" (value pasted)))
  (test-group "closing"
    (g-signal-connect window "close-request"
                      (lambda (window)
                        (set! closes (+ closes 1))
                        (= closes 1)))  ; stay open the first time
    (gtk-window-close window)
    (test "#t keeps it open" #t (gtk-widget-get-visible window))))

(define finished? #f)

(gtk-run "io.github.ab3250.gtk4-egg.tests"
         (lambda (app)
           (test-properties)
           (test-signals)
           (test-widgets)
           (test-containers)
           (test-keys)
           (test-styles)
           (let ((window (gtk-application-window-new app))
                 (area   (gtk-drawing-area-new)))
             (gtk-drawing-area-set-content-width area 80)
             (gtk-drawing-area-set-content-height area 40)
             (gtk-widget-set-halign area 'center)
             (gtk-widget-set-valign area 'center)
             (gtk-window-set-child window area)
             (gtk-window-present window)
             (start-waiting window area)
             (g-timeout-add 1000
                            (lambda ()
                              (test-waiting window)
                              (set! finished? #t)
                              (gtk-window-close window)
                              #f))))
         g-application-non-unique)

(test "every test had its turn" #t (value finished?))
(test "closed the second time" 2 (value closes))
(test-exit)
