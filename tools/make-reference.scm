;;;; tools/make-reference.scm -- writes REFERENCE.md from gtk4.scm
;;;; gtk4 egg, version 1.3 -- made by Claude AI
;;;
;;; Run it from the main folder after changing gtk4.scm:
;;;
;;;     csi -s tools/make-reference.scm > REFERENCE.md
;;;
;;; It goes through the file line by line.  A ";;; ----" line starts a
;;; section, ";;" lines describe the definition after them, and every
;;; public (define ...) becomes an entry.  Names that start with % are
;;; internal and are left out.

(import scheme (chicken base) (chicken io) (chicken port) (chicken string)
        (chicken irregex))

(define version "1.3")

;;; --- Reading -----------------------------------------------------------

(define lines (call-with-input-file "gtk4.scm" read-lines))

(define (starts? line text)
  (and (>= (string-length line) (string-length text))
       (string=? (substring line 0 (string-length text)) text)))

;; Everything after the C code.
(define (after-c lines)
  (if (starts? (car lines) "<#") (cdr lines) (after-c (cdr lines))))

;; The datum that starts on the first of these lines.
(define (read-form lines)
  (call-with-input-string (string-intersperse lines "\n") read))

;;; --- What a definition looks like from outside -------------------------

(define types
  '((c-pointer . "object") (c-string . "string") (c-string* . "string")
    (bool . "boolean") (int . "integer") (unsigned-int . "integer")
    (unsigned-int32 . "integer") (unsigned-long . "integer")
     (double . "number") (float . "number")))

(define (type-name type)
  (cond ((assq type types) => cdr)
        ((pair? type) (type-name (car type)))
        (else (->string type))))

;; (foreign-lambda RETURN "c_name" ARGUMENT ...)
(define (foreign? form)
  (and (pair? form) (memq (car form) '(foreign-lambda foreign-safe-lambda))))

;; The arguments of a lambda, also when it is inside a let.
(define (inner-arguments form)
  (cond ((not (pair? form)) #f)
        ((eq? (car form) 'lambda) (list (cadr form)))
        ((memq (car form) '(let let*)) (inner-arguments (car (reverse form))))
        (else #f)))

;; The foreign-lambda inside a let, for the type of the result.
(define (inner-foreign form)
  (cond ((not (pair? form)) #f)
        ((foreign? form) form)
        (else (or (inner-foreign (car form)) (inner-foreign (cdr form))))))

;; "a b [c] rest ..." from an argument list, which may be dotted and
;; contain #!optional and #!key.
(define (show-arguments arguments)
  (let loop ((rest arguments) (mode 'plain))
    (cond ((null? rest) "")
          ((symbol? rest) (string-append " " (symbol->string rest) " ..."))
          ((eq? (car rest) '#!optional) (loop (cdr rest) 'optional))
          ((eq? (car rest) '#!key) (loop (cdr rest) 'key))
          (else
           (let ((name (->string (if (pair? (car rest)) (caar rest) (car rest)))))
             (string-append
              (case mode
                ((plain) (string-append " " name))
                ((optional) (string-append " [" name "]"))
                (else (string-append " [" name ": " name "]")))
              (loop (cdr rest) mode)))))))

(define (result form)
  (let ((foreign (inner-foreign form)))
    (if (or (not foreign) (eq? (cadr foreign) 'void))
        ""
        (string-append " → " (type-name (cadr foreign))))))

;; An entry is (kind text comment).  Returns #f for internal names.
(define (entry form comment)
  (let* ((head  (cadr form))
         (name  (->string (if (pair? head) (car head) head)))
         (value (and (pair? (cddr form)) (caddr form))))
    (define (call arguments end)
      (list 'procedure (string-append "(" name arguments ")" end) comment))
    (cond ((starts? name "%") #f)
          ((starts? name "->") #f)
          ((pair? head) (call (show-arguments (cdr head)) ""))
          ((foreign? value)
           (call (string-intersperse
                  (cons "" (map type-name (cdddr value))) " ")
                 (result value)))
          ((inner-arguments value)
           => (lambda (found)
                (call (show-arguments (car found)) (result value))))
          ((symbol? value)
           (list 'procedure name (list (string-append "Another name for `"
                                                      (symbol->string value)
                                                      "`."))))
          (else (list 'constant name comment)))))

;;; --- Going through the file --------------------------------------------

(define (comment-text line)
  (irregex-replace "^;; ?" line ""))

;; Returns a list of (title entry ...).
(define (sections lines)
  (let loop ((lines lines) (title #f) (entries '()) (comment '()) (done '()))
    (define (finish)
      (if (and title (pair? entries))
          (cons (cons title (reverse entries)) done)
          done))
    (cond ((or (null? lines) (starts? (car lines) ") ; end module"))
           (reverse (finish)))
          ((starts? (car lines) ";;; ----")
           (loop (cddr lines) (irregex-replace "^;;; *" (cadr lines) "")
                 '() '() (finish)))
          ((starts? (car lines) ";;;") (loop (cdr lines) title entries '() done))
          ((starts? (car lines) ";;")
           (loop (cdr lines) title entries
                 (cons (comment-text (car lines)) comment) done))
          ((starts? (car lines) "(define ")
           (let ((new (entry (read-form lines) (reverse comment))))
             ;; A comment before an internal helper is usually about the
             ;; public procedure that follows it.
             (if new
                 (loop (cdr lines) title (cons new entries) '() done)
                 (loop (cdr lines) title entries comment done))))
          ;; A blank line separates a comment from what follows.
          ((string=? (car lines) "") (loop (cdr lines) title entries '() done))
          (else (loop (cdr lines) title entries comment done)))))

;;; --- Writing -----------------------------------------------------------

(define (write-section section)
  (print "\n## " (car section) "\n")
  (let ((procedures (filter-kind 'procedure (cdr section)))
        (constants  (filter-kind 'constant (cdr section))))
    (when (pair? procedures)
      (print "```scheme")
      (let loop ((entries procedures) (first? #t))
        (unless (null? entries)
          (let ((comment (caddr (car entries))))
            (when (and (pair? comment) (not first?)) (newline))
            (for-each (lambda (line) (print ";; " line)) comment)
            (print (cadr (car entries)))
            (loop (cdr entries) #f))))
      (print "```"))
    (when (pair? constants)
      (when (pair? procedures) (newline))
      (print "Constants: "
             (string-intersperse
              (map (lambda (e) (string-append "`" (cadr e) "`")) constants)
              ", ")
             "."))))

(define (filter-kind kind entries)
  (cond ((null? entries) '())
        ((eq? (caar entries) kind)
         (cons (car entries) (filter-kind kind (cdr entries))))
        (else (filter-kind kind (cdr entries)))))

(print "# gtk4 egg: reference

Made from `gtk4.scm` by `tools/make-reference.scm`. Please change the source, not this file.

How to read it:

- `object` is a widget or any other GTK object. `[x]` may be left out. `[x: x]` is a keyword
  argument.
- `→` says what comes back. Nothing there means no useful result, or a procedure written in Scheme.
- A name such as `gtk-label-set-text` is GTK's own `gtk_label_set_text`, so
  [GTK's documentation](https://docs.gtk.org/gtk4/) explains the details.
- Orientations, alignments and similar values can be symbols: `'vertical`, `'center`.")
(for-each write-section (sections (after-c lines)))
(print "\n<sub>v" version " · made by Claude AI</sub>")
