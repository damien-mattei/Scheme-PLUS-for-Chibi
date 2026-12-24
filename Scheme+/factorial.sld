;; Translated from Scheme+ for Gauche (factorial.sld) for Chibi.

(define-library (Scheme+ factorial)

  (import
	(except (scheme base) case cond do unless when)
	(scheme case-lambda)
	(scheme char)
	(scheme complex)
	(scheme cxr)
	(scheme eval)
	(scheme file)
	(scheme inexact)
	(scheme lazy)
	(scheme process-context)
	(scheme read)
	(scheme write)
	(Scheme+ chibi-compat))

  (export
	!)

  (begin



  


(define (! n)
  (if (= n 0)
      1
      (* n (! (- n 1)))))

  ) ; end begin
) ; end library
