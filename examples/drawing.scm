;;;; drawing.scm -- drawing with cairo, animation and the mouse
;;;; gtk4 egg, version 1.3 -- made by Claude AI
;;;
;;; A clock hand goes round.  Click to put a dot.

(import scheme (chicken base) gtk4)

(define pi (* 4 (atan 1)))
(define turned 0)
(define dots '())                       ; (x . y) pairs

;; GTK calls this whenever the area has to be drawn.  cr is the cairo
;; context to draw on.
(define (draw area cr width height)
  (let* ((x (/ width 2))
         (y (/ height 2))
         (radius (* 0.8 (min x y))))
    (cairo-set-source-rgb cr 1.0 1.0 1.0)
    (cairo-paint cr)
    (cairo-set-source-rgb cr 0.1 0.2 0.3)
    (cairo-set-line-width cr 3)
    (cairo-arc cr x y radius 0 (* 2 pi))
    (cairo-stroke cr)
    (cairo-move-to cr x y)
    (cairo-line-to cr
                   (+ x (* radius (cos turned)))
                   (+ y (* radius (sin turned))))
    (cairo-stroke cr)
    (cairo-set-source-rgb cr 0.8 0.3 0.1)
    (for-each (lambda (dot)
                (cairo-new-path cr)
                (cairo-arc cr (car dot) (cdr dot) 6 0 (* 2 pi))
                (cairo-fill cr))
              dots)))

(define (open-window app)
  (let ((window (gtk-application-window-new app))
        (area   (gtk-drawing-area-new)))
    (gtk-drawing-area-set-content-width area 320)
    (gtk-drawing-area-set-content-height area 320)
    (gtk-drawing-area-set-draw-func area draw)
    (on-click area
              (lambda (presses x y)
                (set! dots (cons (cons x y) dots))
                (gtk-widget-queue-draw area)))
    ;; Thirty times a second.  #t means: call me again.
    (let ((timer (g-timeout-add 33
                                (lambda ()
                                  (set! turned (+ turned 0.03))
                                  (gtk-widget-queue-draw area)
                                  #t))))
      (g-signal-connect window "close-request"
                        (lambda (window)
                          (g-source-remove timer)
                          #f)))
    (gtk-window-set-title window "Drawing")
    (gtk-window-set-child window area)
    (gtk-window-present window)))

(gtk-run "org.example.Drawing" open-window)
