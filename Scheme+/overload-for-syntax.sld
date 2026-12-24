;; Translated from Scheme+ for Gauche (overload-for-syntax.sld) for Chibi.
;; The procedures used by the macros of (Scheme+ overload) at expansion time.

(define-library (Scheme+ overload-for-syntax)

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
	(Scheme+ syntax-case)
	(only (srfi 1)
	      every)
	(only (Scheme+ chibi-names) current-use-env top-environment binding-kind binding-value library-environment library-exports?)
	(only (Scheme+ chibi-names)
	      exact-integer? make-key-weak-eqv-hash-table hash-table-set! hash-table-ref/default))

  (export
	already-overloaded? current-expression definition-expansion exported-binding
	imported-binding imported-value module-name? note-overloaded! operator-overload-kind overload-expansion)

  (begin



  ;; Chibi : a macro receives the environment where it is used (current-use-env) ; the one of the program or library around it is
  ;; top-environment. The procedure to overload is the value of the name there , taken at expansion time , before the program defines the
  ;; name , and quoted (current-expression).
  (define (current-senv) (top-environment (current-use-env)))

  ;; the names already overloaded in each module , at expansion time : the next overloads of a name refer to the
  ;; overloaded procedure already defined
  (define overloaded-in-modules (make-key-weak-eqv-hash-table)) ; module -> list of names

  (define (note-overloaded! id)
    (let ((senv (current-senv)))
      (hash-table-set! overloaded-in-modules senv
		       (cons (syntax->datum id) (hash-table-ref/default overloaded-in-modules senv '())))))

  (define (already-overloaded? id)
    (and (memq (syntax->datum id) (hash-table-ref/default overloaded-in-modules (current-senv) '())) #t))

  ;; a value , not a macro
  (define (value-binding? env sym) (eq? (binding-kind env sym) 'value))

  ;; in (overload-operator proc x funct (pred ...)) , is x a library name rather than the list of return values ?
  ;; a library name is a list of symbols naming an existing library , as (scheme base) or (srfi 1)
  (define (module-name? stx)
    (let ((d (syntax->datum stx)))
      (and (pair? d)
	   (list? d)
	   (every (lambda (x) (or (symbol? x) (exact-integer? x))) d)
	   (library-environment d)
	   #t)))

  ;; is the value sym exported by the library named d ?
  (define (exported-binding d sym)
    (let ((env (library-environment d)))
      (and env (library-exports? d sym) (value-binding? env sym))))

  ;; is the value sym imported in the code being expanded ? its value
  (define (imported-binding sym)
    (value-binding? (current-senv) sym))
  (define (imported-value sym)
    (binding-value (current-senv) sym))

  ;; the expression of the current procedure of the name proc-stx : the name itself when it is already overloaded in
  ;; this module (the next overloads add to it , even with a library given) ; the binding of the given library , or
  ;; the imported value , quoted (the name would be the variable of the program , not yet given a value) ; #f for a new name
  (define (current-expression proc-stx module-stx)
    (define sym (syntax->datum proc-stx))
    (cond ((already-overloaded? proc-stx) proc-stx) ; the next overloads add to the overloaded procedure of the module
	  (module-stx (with-syntax ((proc proc-stx) (module module-stx)) (syntax (@ module proc))))
	  ((imported-binding sym) (list 'quote (imported-value sym)))
	  (else (syntax #f))))

  ;; (define proc (overload-add! <current> 'proc kind overload-kind funct (list pred ...))) ; Chibi : a define gives first the variable
  ;; no value , even when the name is already defined : the next overloads of a name are written with set! (the same in R7RS)
  (define (overload-expansion stx proc-stx module-stx kind overload-kind funct-stx preds-stx)
    (syntax-case preds-stx ()
      ((pred ...) #t)
      (_ (syntax-violation 'overload "expected a list of predicates" stx preds-stx)))
    (let ((current (current-expression proc-stx module-stx)) (define-or-set (definer proc-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (define define-or-set) (kind (datum->syntax proc-stx kind))
		    (overload-kind (datum->syntax proc-stx overload-kind))
		    (funct funct-stx) ((pred ...) preds-stx))
	(syntax (define proc (overload-add! current 'proc 'kind 'overload-kind funct (list pred ...)))))))

  (define (definer proc-stx) (if (already-overloaded? proc-stx) (syntax set!) (syntax define)))

  ;; the kind of an overload of an operator from its predicates : 1 predicate n-ary , 2 predicates binary
  (define (operator-overload-kind stx preds-stx)
    (syntax-case preds-stx ()
      ((pred) 'n-ary)
      ((pred1 pred2) 'exact)
      (_ (syntax-violation 'overload-operator
			   "expected 1 predicate (n-ary overload : all arguments of that type) or 2 predicates (binary overload)"
			   stx preds-stx))))

  ;; (define proc <the overloaded procedure , without overload yet>) : the first step of the old macros
  (define (definition-expansion proc-stx module-stx kind)
    (let ((current (current-expression proc-stx module-stx)) (define-or-set (definer proc-stx)))
      (note-overloaded! proc-stx)
      (with-syntax ((proc proc-stx) (current current) (define define-or-set) (kind (datum->syntax proc-stx kind)))
	(syntax (define proc (overloaded-procedure-of current 'proc 'kind))))))

  ) ; end begin
) ; end library
