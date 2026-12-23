;;;; styles.scm -- changing colors while the program runs
;;;; gtk4 egg, version 1.3 -- made by Claude AI
;;;
;;; Edit the CSS and watch the window follow.  A mistake is shown with
;;; its line number, and the rules without mistakes still count.

(import scheme (chicken base) gtk4)

(define start "window { background: #26221f; }

label { color: #d9a441; font-size: 20px; }

textview text { background: #b9bfa6; color: #1d2118; }")

(define (open-window app)
  (let ((window (gtk-application-window-new app))
        (box    (gtk-box-new 'vertical 12))
        (label  (gtk-label-new ""))
        (text   (gtk-text-view-new))
        (sheet  (gtk-style-sheet-new)))
    (define (use-style)
      (let ((problem (gtk-style-sheet-load! sheet (gtk-text-view-get-text text))))
        (gtk-label-set-text
         label
         (if problem
             (string-append "Line " (number->string (car problem)) ": "
                            (cdr problem))
             "Looks good"))))
    (gtk-widget-set-margins box 16)
    (gtk-widget-set-vexpand text #t)
    (gtk-text-view-set-monospace text #t)
    (gtk-text-view-set-text text start)
    (g-signal-connect (gtk-text-view-get-buffer text) "changed"
                      (lambda (buffer) (use-style)))
    (use-style)
    (gtk-box-append* box label text)
    (gtk-window-set-title window "Styles")
    (gtk-window-set-default-size window 520 300)
    (gtk-window-set-child window box)
    (gtk-window-present window)))

(gtk-run "org.example.Styles" open-window)
