;;;; clipboard.scm -- copy, paste and the keyboard
;;;; gtk4 egg, version 1.3 -- made by Claude AI
;;;
;;; Press any key to see its name.  Press c to copy that name, and v to
;;; show what is on the clipboard.

(import scheme (chicken base) gtk4)

(define last-key "nothing yet")

(define (open-window app)
  (let ((window (gtk-application-window-new app))
        (label  (gtk-label-new "Press a key")))
    (gtk-widget-set-margins label 40)
    ;; The procedure gets the key's name and which of Shift, Ctrl and so
    ;; on are down.  #t means we have dealt with the key.
    (on-key-press
     window
     (lambda (name modifiers)
       (cond ((equal? name "c")
              (gtk-clipboard-set-text window last-key)
              (gtk-label-set-text label (string-append "Copied: " last-key)))
             ((equal? name "v")
              ;; The text may come from another program, so it arrives
              ;; later.
              (gtk-clipboard-get-text
               window
               (lambda (text)
                 (gtk-label-set-text
                  label (string-append "Clipboard: "
                                       (or text "(no text)"))))))
             (name
              (set! last-key name)
              (gtk-label-set-text label (string-append "Key: " name))))
       #t))
    (gtk-window-set-title window "Keys and clipboard")
    (gtk-window-set-default-size window 320 -1)
    (gtk-window-set-child window label)
    (gtk-window-present window)))

(gtk-run "org.example.Clipboard" open-window)
