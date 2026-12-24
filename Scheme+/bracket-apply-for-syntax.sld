;; Translated from Scheme+ for Gauche (bracket-apply-for-syntax.sld) for Chibi.
;; The procedures used by the macros of (Scheme+ bracket-apply) at expansion time.

(define-library (Scheme+ bracket-apply-for-syntax)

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
	(Scheme+ chibi-compat)
	(Scheme+ parse-square-brackets)
	(Scheme+ for-next-step)
	(Scheme+ array)
	(Scheme+ slice)
	(Scheme+ overload)
	(Scheme+ block)
	(Scheme+ syntax-case)
	(only (Scheme+ chibi-names)
	      fx* fx+ fx-))

  (export
	typed-indexes)

  (begin



  ;; the indexes between [ ] , parsed as by $bracket-apply-vector$ (an infix expression in [ ] : {v[i + 1]})
  (define (typed-indexes arg-brackets)
    (parse-square-brackets-arguments-lister-syntax arg-brackets
                                                   (list (cons '* (syntax fx*))
                                                         (cons '- (syntax fx-))
                                                         (cons '+ (syntax fx+))
                                                         (cons '/ (syntax fxquotient)))))

  ) ; end begin
) ; end library
