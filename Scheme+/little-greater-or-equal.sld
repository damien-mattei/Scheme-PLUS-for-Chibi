;; Translated from Scheme+ for Gauche (little-greater-or-equal.sld) for Chibi.



(define-library (Scheme+ little-greater-or-equal)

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
	≤
	≥)

  (begin




  

  ;; {3 ≤ 4}
  ;; #t

  ;; {3 ≤ 4 ≤ 5}
  ;; #t
  (define ≤ <=)

  (define ≥ >=)

  ) ; end begin
) ; end library
