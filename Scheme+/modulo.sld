;; Translated from Scheme+ for Gauche (modulo.sld) for Chibi.



(define-library (Scheme+ modulo)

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
	%
	orig-%)

  (begin




  


  (define % modulo)
  (define orig-% modulo)
  




 ;  end library

  ) ; end begin
) ; end library
