;;;; files.scm -- a small text editor with file dialogs
;;;; gtk4 egg, version 1.3 -- made by Claude AI

(import scheme (chicken base) (chicken condition) (chicken io) gtk4)

(define filters '(("Text files" "txt" "md" "scm") ("All files" "*")))

(define (open-window app)
  (let ((window (gtk-application-window-new app))
        (box    (gtk-box-new 'vertical 6))
        (bar    (gtk-box-new 'horizontal 6))
        (scroll (gtk-scrolled-window-new))
        (text   (gtk-text-view-new)))

    ;; Do something with a file.  If it fails, say why.
    (define (attempt action)
      (handle-exceptions e
          (gtk-message window "That didn't work"
                       (get-condition-property e 'exn 'message "Unknown error"))
        (action)))

    ;; The dialogs answer later, with a path or #f.
    (define (open)
      (gtk-file-open
       window
       (lambda (path)
         (when path
           (attempt (lambda ()
                      (let ((new (call-with-input-file path
                                   (lambda (port) (read-string #f port)))))
                        (gtk-text-view-set-text text
                                                (if (eof-object? new) "" new))
                        (gtk-window-set-title window path))))))
       filters: filters))

    (define (save)
      (gtk-file-save
       window
       (lambda (path)
         (when path
           (attempt (lambda ()
                      (call-with-output-file path
                        (lambda (port)
                          (write-string (gtk-text-view-get-text text)
                                        #f port)))
                      (gtk-window-set-title window path)))))
       initial-name: "notes.txt"))

    (gtk-widget-set-margins box 6)
    (gtk-widget-set-vexpand scroll #t)
    (gtk-scrolled-window-set-child scroll text)
    (gtk-text-view-set-monospace text #t)
    (gtk-box-append* bar (gtk-button "Open..." open) (gtk-button "Save as..." save))
    (gtk-box-append* box bar scroll)
    (gtk-window-set-title window "Untitled")
    (gtk-window-set-default-size window 480 320)
    (gtk-window-set-child window box)
    (gtk-window-present window)))

(gtk-run "org.example.Files" open-window)
