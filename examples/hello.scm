;;;; hello.scm -- a window, a label and buttons
;;;; gtk4 egg, version 1.3 -- made by Claude AI

(import scheme (chicken base) gtk4)

(define count 0)

(define (open-window app)
  (let ((window (gtk-application-window-new app))
        (box    (gtk-box-new 'vertical 12))
        (label  (gtk-label-new "Press the button")))
    (gtk-widget-set-margins box 24)
    (gtk-box-append* box
                     label
                     (gtk-button "Count"
                                 (lambda ()
                                   (set! count (+ count 1))
                                   (gtk-label-set-text
                                    label (string-append
                                           "Pressed: "
                                           (number->string count)))))
                     (gtk-button "Quit"
                                 (lambda () (gtk-window-destroy window))))
    (gtk-window-set-title window "Hello")
    (gtk-window-set-default-size window 260 -1)
    (gtk-window-set-child window box)
    (gtk-window-present window)))

(gtk-run "org.example.Hello" open-window)
