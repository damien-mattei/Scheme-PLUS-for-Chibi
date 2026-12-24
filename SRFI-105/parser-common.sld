;; Translated from Scheme+ for Gauche (parser-common.sld) for Chibi.
;; parser-common.scm

;; What the two parsers of Scheme+ for Chibi share : curly-infix2prefix4chibi.scm (SRFI 105 , curly infix) and
;; sweet-infix2prefix4chibi.scm (SRFI 110 , sweet-expressions) : the type annotation , the imports of the converted program ,
;; the check of the assignments , the header of the file.

;; Copyright 2026 Damien MATTEI

;; This program is free software: you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.

;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see <https://www.gnu.org/licenses/>.


(define-library (SRFI-105 parser-common)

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
	(only (SRFI-105 annot+) annot-and-loops init-annot-data remove-types-and-annotation-markers insert-top-level-markers-in-module)
	(SRFI-105 chibi-types)
	(only (srfi 69)
	      make-hash-table)
	(only (srfi 1) delete-duplicates
	      any cons* every filter)
	(only (Scheme+ chibi-names)
	      param:reader-fold-case? string-prefix? symbol-append)
	(only (Scheme+ chibi-names) library-names)
	(only (Scheme+ chibi-names)
	      string-index))

  (export
	annotate-or-remove-types
	check-assignments
	skip-header
	count-lines)

  (begin





;; the tables of the type annotation , created by init-annot-data
(define ovrld-ht #f)
(define ovrld-ht-n-arity #f)
(define ovrld-ht-proc #f)
(define annot-ht-lst #f)


;; Chibi : the flonum and fixnum operations written by the type annotation (fl+ , fx* ...) are given to the final pass
;; (SRFI-105/chibi-types.sld) ; the converter imports the names that this pass writes. The environment variable
;; SCHEME_PLUS_CHIBI_NO_FINAL set : the converted code without the final pass , nor the change of the imports and of the
;; bodies (the code of Racket : for the oracles).


;; the type annotation when a pragma ANNOTATION-ON has been read in the file (annot-on-read? : get-annot-on-read of the
;; reader) , otherwise only the removal of the type forms and of the markers of the pragmas.
;; The annotation gets a module (module name chibi form ...) : the forms of a program , or the forms of the body of
;; a library (define-library name (import ...) (export ...) form ... (begin form ...)) ; the library is made again with
;; its declarations , the import of the names used by the final pass , and the forms annotated in a begin.
;; A program gets the import of these names as its first form. A file that is a single (module name lang form ...)
;; (the modules of Racket of the tests of the converter) is given to the annotation as it is , as in Guile.
(define (annotate-or-remove-types forms-read annot-on-read?)
  (define forms (insert-top-level-markers-in-module forms-read))
  (define no-final? (get-environment-variable "SCHEME_PLUS_CHIBI_NO_FINAL"))
  (define (library-form? f) (and (pair? f) (eq? (car f) 'define-library) (pair? (cdr f))))
  (define (declaration? d) (and (pair? d) (memq (car d) '(import export include include-ci include-library-declarations
							       cond-expand))))
  (define (final-pass body) (if no-final? body (chibi-final-pass body)))
  (define (imports) (if no-final? '() (chibi-imports))) ; after the final pass
  (define (annotate body-forms)
    (init-annot-data ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)
    (let ((annotated (annot-and-loops `(module aschemeplusprogram chibi ,@body-forms)
			    ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)))
      (final-pass (cdddr annotated)))) ; remove the envelope : keep the forms
  (define (module-form? f) (and (list? f) (pair? f) (eq? (car f) 'module) (pair? (cdr f)) (pair? (cddr f))))
  (define (converted)
  (cond ((null? forms) '()) ; only pragmas , no code
	((and annot-on-read? (null? (cdr forms)) (module-form? (car forms)))
	 (init-annot-data ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)
	 (let ((annotated (annot-and-loops (car forms) ovrld-ht ovrld-ht-n-arity ovrld-ht-proc annot-ht-lst)))
	   (list `(,(car annotated) ,(cadr annotated) ,(caddr annotated) ,@(final-pass (cdddr annotated))))))
	(annot-on-read?
	 (if (and (null? (cdr forms)) (library-form? (car forms)))
	     (let* ((lib (car forms))
		    (decls (filter declaration? (cddr lib)))
		    ;; the forms of the body : the elements of the begin forms , the other forms (markers of pragmas)
		    (body (apply append (map (lambda (d) (cond ((declaration? d) '())
							       ((and (pair? d) (eq? (car d) 'begin)) (cdr d))
							       (else (list d))))
					     (cddr lib))))
		    (annotated (annotate body))
		    (more (imports)))
	       (list `(define-library ,(cadr lib) ,@decls ,@(if (null? more) '() (list `(import ,@more)))
		       (begin ,@annotated))))
	     (let* ((annotated (annotate forms))
		    (more (imports)))
	       (if (null? more)
		   annotated
		   (cons `(import ,@more) annotated)))))
	(else
	 (remove-types-and-annotation-markers forms))))
  (if no-final? (converted) (light-lets-of-program (map direct-loops (map walk-bodies (imports-without-scheme+-names (converted)))))))


;; Chibi keeps the last binding of a name given by two imports with two values , and (Scheme+) gives its own define , if ,
;; do , when , unless and declare : (import (Scheme+) (scheme base)) would give the if of (scheme base). In each (import ...)
;; of a program or of a library , the names that the libraries of Scheme+ give are excluded from the other import sets :
;; (import (scheme base) (Scheme+)) is written (import (except (scheme base) declare define do if unless when) (Scheme+)).
;; An overload needs nothing here : (overload-operator + ...) takes the imported value (Scheme+/overload-for-syntax.sld).

;; the names of an import set : ((name value . name) ...) , the value of the name in the library (a procedure , a macro ...) :
;; two names with the same value are the same binding ; empty for a library that is not found (a library of the user)
(define (import-set-names s)
  (define (modified? s) (and (list? s) (memq (car s) '(only except prefix rename)) (pair? (cdr s)) (pair? (cadr s))))
  (cond ((not (and (list? s) (pair? s))) '())
	((modified? s)
	 (let ((names (import-set-names (cadr s))) (args (cddr s)))
	   (case (car s)
	     ((only) (filter (lambda (n) (memq (car n) args)) names))
	     ((except) (filter (lambda (n) (not (memq (car n) args))) names))
	     ((prefix) (map (lambda (n) (cons (symbol-append (car args) (car n)) (cdr n))) names))
	     (else (map (lambda (n) (let ((p (assq (car n) args))) (if p (cons (cadr p) (cdr n)) n))) names)))))
	((and (every (lambda (x) (or (symbol? x) (exact-integer? x))) s) (library-names s)))
	(else '())))

(define (import-set-library s)
  (if (and (list? s) (pair? s) (memq (car s) '(only except prefix rename)) (pair? (cdr s)) (pair? (cadr s)))
      (import-set-library (cadr s))
      s))

(define (scheme+-set? s) (let ((l (import-set-library s))) (and (pair? l) (eq? (car l) '|Scheme+|))))

(define (imports-without-scheme+-names forms)
  (define (import? f) (and (list? f) (pair? f) (eq? (car f) 'import)))
  (define (rewritten forms)
    (define scheme+-names
      (apply append (map import-set-names (filter scheme+-set? (apply append (map cdr (filter import? forms)))))))
    (define (rewrite-set s)
      (if (scheme+-set? s)
	  s
	  (let ((excluded (filter (lambda (n) (let ((p (assq (car n) scheme+-names))) (and p (not (eq? (cadr p) (cadr n)))))) (import-set-names s))))
	    (cond ((null? excluded) s)
		  ((eq? (car s) 'except) (append s (map car excluded)))
		  (else `(except ,s ,@(map car excluded)))))))
    (map (lambda (f)
	   (cond ((import? f) `(import ,@(map rewrite-set (cdr f))))
		 ((and (list? f) (pair? f) (eq? (car f) 'define-library) (pair? (cdr f)))
		  `(define-library ,(cadr f) ,@(rewritten (cddr f))))
		 (else f)))
	 forms))
  (rewritten forms))


;; is the target x of an assignment the element of a container ? ($bracket-apply$ v i) , and with the type annotation
;; ($bracket-apply-vector-natural$ v i) ...
(define (element-target? x)
  (and (pair? x) (symbol? (car x)) (string-prefix? "$bracket-apply" (symbol->string (car x)))))

;; ---------- the bodies
;; Chibi wants the definitions of a body before its expressions (Racket , Guile and MIT Scheme mix them) : an expression before
;; a definition is written (define scheme+-dummy-N (begin expression (if #f #f))) , in the bodies (lambda , define , let , when ,
;; cond ...) , as in Chez. The top level of a program or of a library mixes them.
;; Chibi makes a variable of a body (the letrec* of R7RS) a box , when its value is not a lambda : 4 to 5 times slower than a
;; variable of let* , in a loop. The definitions at the start of a body , (define x e) and (<+ x e) , are written as the
;; bindings of a let* , as long as e names neither x nor a name defined after it in the body (a symbol of e , even in a quote :
;; let* would give it the meaning of the outer scope , or none) ; the definitions after them stay definitions , in the body of
;; the let*. The last form of the body stays in the body.

(define dummy-counter 0)

(define (new-dummy)
  (set! dummy-counter (+ dummy-counter 1))
  (string->symbol (string-append "scheme+-dummy-" (number->string dummy-counter))))

(define definition-heads
  '(define define* define-values define-syntax define-record-type define-syntax-rule define+ def defun declare defvar
    <+ ⥆ :+ +> +: ⥅ overload-operator overload-unary-operator overload-procedure overload-square-brackets
    define-overload-existing-operator define-overload-procedure define-overload-existing-procedure import))

(define (definition? f)
  (and (pair? f) (symbol? (car f))
       (or (memq (car f) definition-heads)
	   (let ((s (symbol->string (car f))))
	     (and (> (string-length s) 7) (string=? (substring s 0 7) "define-")))
	   (and (eq? (car f) 'begin) (list? f) (pair? (cdr f)) (every definition? (cdr f))))
       #t))

;; the forms of a body : each expression before the last definition is put in a definition
(define (wrap-body forms)
  (let ((last (let loop ((fs forms) (i 0) (last -1))
		(cond ((null? fs) last)
		      ((definition? (car fs)) (loop (cdr fs) (+ i 1) i))
		      (else (loop (cdr fs) (+ i 1) last))))))
    (let loop ((fs forms) (i 0) (acc '()))
      (cond ((null? fs) (reverse acc))
	    ((and (< i last) (not (definition? (car fs))))
	     (loop (cdr fs) (+ i 1) (cons `(define ,(new-dummy) (begin ,(car fs) (if #f #f))) acc)))
	    (else (loop (cdr fs) (+ i 1) (cons (car fs) acc)))))))

;; the symbols of a datum
(define (symbols-of x acc)
  (cond ((symbol? x) (cons x acc))
	((pair? x) (symbols-of (car x) (symbols-of (cdr x) acc)))
	((vector? x) (symbols-of (vector->list x) acc))
	(else acc)))

;; the names that a form of a body may define : (define (f ...) ...) , (define x e) , (<+ x y e) ; for the other definitions , all
;; their symbols
(define (defined-names f)
  (cond ((not (definition? f)) '())
	((and (memq (car f) '(define define* def defun define+)) (pair? (cdr f)))
	 (let name ((x (cadr f))) (cond ((symbol? x) (list x)) ((pair? x) (name (car x))) (else '()))))
	((and (memq (car f) '(<+ ⥆ :+)) (list? f) (pair? (cdr f)))
	 (symbols-of (reverse (cdr (reverse (cdr f)))) '()))
	(else (symbols-of (cdr f) '()))))

;; (define x e) , (<+ x e) : (x e) , or #f
(define (let*-binding f)
  (and (list? f) (= (length f) 3) (memq (car f) '(define <+ ⥆ :+)) (symbol? (cadr f))
       (list (cadr f) (caddr f))))

;; the definitions at the start of a body written as the bindings of a let* (see above)
(define (body-with-let* forms)
  (define n (length forms))
  ;; (names defined at the position i or after it) for each i
  (define later (let loop ((fs (reverse forms)) (names '()) (acc '()))
		  (if (null? fs)
		      acc
		      (let ((names (append (defined-names (car fs)) names)))
			(loop (cdr fs) names (cons names acc))))))
  (let loop ((fs forms) (later later) (i 0) (bindings '()))
    (let ((b (and (< i (- n 1)) (let*-binding (car fs)))))
      (if (and b (not (any (lambda (s) (memq s (car later))) (symbols-of (cadr b) '()))))
	  (loop (cdr fs) (cdr later) (+ i 1) (cons b bindings))
	  (if (null? bindings)
	      forms
	      (list `(let* ,(reverse bindings) ,@fs)))))))

;; the forms not walked : data , macros (their templates)
(define not-walked '(quote quasiquote syntax quasisyntax syntax-rules syntax-case define-syntax let-syntax letrec-syntax
			   er-macro-transformer ir-macro-transformer))

;; (head x ... body ...) : the body from the index i
(define (with-body x i)
  (if (> (length x) i)
      (append (list-head x i) (body-with-let* (wrap-body (list-tail x i))))
      x))

(define (list-head l k) (if (= k 0) '() (cons (car l) (list-head (cdr l) (- k 1)))))

(define (clauses-bodies clauses . condx?) ; (test body ...) , (test => f) kept
  (map (lambda (c)
	 (cond ((not (and (list? c) (>= (length c) 2) (not (eq? (cadr c) '=>)))) c)
	       ;; (exec s ...) of condx : its definitions are seen by the next clauses , they stay definitions
	       ((and (pair? condx?) (eq? (car c) 'exec)) (cons (car c) (wrap-body (cdr c))))
	       (else (cons (car c) (body-with-let* (wrap-body (cdr c)))))))
       clauses))

(define (walk-bodies x)
  (cond ((not (pair? x)) x)
	((not (list? x)) x)
	((memq (car x) not-walked) x)
	(else
	 (let ((x (map walk-bodies x))
	       (h (car x)))
	   (cond ((not (symbol? h)) x)
		 ((and (memq h '(define define* def defun define+)) (>= (length x) 3) (pair? (cadr x))) (with-body x 2))
		 ((memq h '(lambda λ lambda+ lambda* when unless parameterize with-syntax
				   let* letrec letrec* let-values let*-values letrec-values while for for-each-in))
		  (with-body x 2))
		 ((eq? h 'let) (with-body x (if (and (>= (length x) 3) (symbol? (cadr x))) 3 2)))
		 ((memq h '($+> begin-def)) (with-body x 1))
		 ((eq? h 'case-lambda) (cons h (clauses-bodies (cdr x))))
		 ((eq? h 'cond) (cons h (clauses-bodies (cdr x))))
		 ((eq? h 'condx) (cons h (clauses-bodies (cdr x) #t)))
		 ((and (eq? h 'case) (>= (length x) 2)) (cons* h (cadr x) (clauses-bodies (cddr x))))
		 ((and (eq? h 'do) (>= (length x) 3) (list? (caddr x))) ; (do (bindings) (test result ...) command ...)
		  (cons* h (cadr x) (cons (car (caddr x)) (body-with-let* (wrap-body (cdr (caddr x)))))
			 (body-with-let* (wrap-body (cdddr x)))))
		 ((and (eq? h 'guard) (>= (length x) 2) (pair? (cadr x)) (list? (cadr x)))
		  (with-body (cons* h (cons (car (cadr x)) (clauses-bodies (cdr (cadr x)))) (cddr x)) 2))
		 (else x))))))

;; ---------- the loops of the annotation (SRFI-105/loops.sld)
;; A loop with arguments assigns its variables when it ends : Chibi puts a variable assigned in a box , and Syracuse is 10 %
;; slower than the same loop written in Scheme. After the pass of the bodies ,
;;   (let* ((len 0)) (let $loop$ (($k$ k) ($len$ len)) (if test ($loop$ ...) (begin (set! k $k$) (set! len $len$)))) rest ...)
;; is written , when k is not used after the loop ,
;;   (let* ((len 0)) (let ((len (let $loop$ (($k$ k) ($len$ len)) (if test ($loop$ ...) $len$)))) rest ...))
;; - without-dead-stores : an assignment to a variable that is used nowhere else in its scope is taken away (one is always kept) ;
;; - direct-body : a loop with one assignment gives its value , and rest is in the scope of the new variable ;
;; - direct-turn : (let (($k$ e)) ($loop$ $k$ ...)) is written ($loop$ e ...).
;; A name is counted wherever it is in the scope (in an inner scope and in a quote too) : in doubt the assignment is kept.

(define (count-symbol v x)
  (cond ((symbol? x) (if (eq? x v) 1 0))
	((pair? x) (+ (count-symbol v (car x)) (count-symbol v (cdr x))))
	((vector? x) (count-symbol v (vector->list x)))
	(else 0)))

(define (loop-name? x) (and (symbol? x) (string-prefix? "$loop$" (symbol->string x)))) ; a name in no program (fresh)

(define (store? x) (and (list? x) (= (length x) 3) (eq? (car x) 'set!) (symbol? (cadr x)) (symbol? (caddr x))))

;; the assignments at the end of a loop (let $loop$ bindings (if test turn end)) , or #f
(define (loop-stores x)
  (and (list? x) (= (length x) 4) (eq? (car x) 'let) (loop-name? (cadr x))
       (let ((body (cadddr x)))
	 (and (list? body) (= (length body) 4) (eq? (car body) 'if)
	      (let ((end (cadddr body)))
		(cond ((store? end) (list end))
		      ((and (list? end) (pair? (cdr end)) (eq? (car end) 'begin) (every store? (cdr end))) (cdr end))
		      (else #f)))))))

(define (loop-with-end x end)
  (let ((body (cadddr x)))
    (list 'let (cadr x) (caddr x) (list 'if (cadr body) (caddr body) end))))

;; the names bound by the form x , their scope as a list of forms (body : what follows the i first elements) ; a let* : its
;; bindings after the one of the name are in the scope too
(define (binder x) ; (names . i) , or #f
  (let ((h (car x)) (n (length x)))
    (cond ((and (memq h '(define define* def defun define+)) (>= n 3) (pair? (cadr x))) (cons (formals->names (cdr (cadr x))) 2))
	  ((and (memq h '(lambda λ lambda+ lambda*)) (>= n 3)) (cons (formals->names (cadr x)) 2))
	  ((and (memq h '(let let*)) (>= n 3) (list? (cadr x)) (every (lambda (b) (and (list? b) (= (length b) 2) (symbol? (car b)))) (cadr x)))
	   (cons (map car (cadr x)) 2))
	  ((and (eq? h 'let) (>= n 4) (symbol? (cadr x)) (list? (caddr x)) (every (lambda (b) (and (list? b) (= (length b) 2))) (caddr x)))
	   (cons (map car (caddr x)) 3))
	  (else #f))))
(define (bindings-after v x) ; of a let*
  (if (and (eq? (car x) 'let*) (list? (cadr x))) (let ((l (assq v (cadr x)))) (cdr (member l (cadr x)))) '()))
(define (bound-once? v names) (= 1 (length (filter (lambda (n) (eq? n v)) names))))

;; the body without the assignment of v at the end of a loop that runs once for each v , when v is only in the bindings of this loop
(define (drop-store v body after)
  (define total (count-symbol v (cons after body)))
  (define (search-body l) ; the new list , or #f
    (cond ((null? l) #f)
	  ((search (car l)) => (lambda (y) (cons y (cdr l))))
	  (else (let ((r (search-body (cdr l)))) (and r (cons (car l) r))))))
  (define (search x)
    (and (list? x) (pair? x)
	 (let ((stores (loop-stores x)))
	   (cond (stores
		  (let ((kept (filter (lambda (s) (not (eq? (cadr s) v))) stores)))
		    (and (pair? kept) (= (length kept) (- (length stores) 1))
			 (= total (+ 1 (count-symbol v (caddr x))))
			 (every (lambda (b) (or (eq? (cadr b) v) (= 0 (count-symbol v b)))) (caddr x))
			 (loop-with-end x (if (null? (cdr kept)) (car kept) (cons 'begin kept))))))
		 ((and (memq (car x) '(let let*)) (pair? (cdr x)) (list? (cadr x)))
		  (let ((l (search-body (cddr x)))) (and l (cons* (car x) (cadr x) l))))
		 ((eq? (car x) 'begin) (let ((l (search-body (cdr x)))) (and l (cons 'begin l))))
		 (else #f)))))
  (or (search-body body) body))

(define (without-dead-stores x)
  (cond ((or (not (list? x)) (null? x) (memq (car x) not-walked)) x)
	(else
	 (let* ((b (binder x))
		(x (if b
		       (let drop ((names (car b)) (body (list-tail x (cdr b))))
			 (cond ((null? names) (append (list-head x (cdr b)) body))
			       ((bound-once? (car names) (car b)) (drop (cdr names) (drop-store (car names) body (bindings-after (car names) x))))
			       (else (drop (cdr names) body))))
		       x)))
	   (map without-dead-stores x)))))

;; the body of the scope of names : the first loop with one assignment , of one of the names , that is not used before it
(define (direct-body names body x)
  (let loop ((l body) (before '()))
    (if (or (null? l) (null? (cdr l)))
	body
	(let* ((stores (loop-stores (car l))) (v (and stores (null? (cdr stores)) (cadr (car stores)))) (rest (cdr l)))
	  (if (and v (memq v names) (bound-once? v names)
		   (= 0 (count-symbol v before)) (= 0 (count-symbol v (bindings-after v x)))
		   (= 2 (count-symbol v (car l))) (any (lambda (b) (eq? (cadr b) v)) (caddr (car l))) ; its first value , its assignment
		   (not (any definition? rest)))
	      (let ((new (loop-with-end (car l) (caddr (car stores)))))
		(append (reverse before)
			(list (if (equal? rest (list v))
				  new
				  `(let ((,v ,new)) ,@(direct-body (list v) rest '(let ())))))))
	      (loop rest (cons (car l) before)))))))

;; is the variable v assigned nowhere in the forms of its scope ? : it is only an operand of a known operation , a value of a let
;; or of a loop , a branch of an if ; anywhere else (set! , <- , the call of an unknown procedure or macro ...) : in doubt #f
(define (operation? h)
  (and (symbol? h)
       (or (memq h '(+ - * / < > <= >= = min max if begin))
	   (loop-name? h)
	   (let ((s (symbol->string h)))
	     (or (string-prefix? "flo:" s) (string-prefix? "int:" s) (string-prefix? "$bracket-apply" s))))))
(define (never-assigned? v forms)
  (define (value? x) (or (eq? x v) (ok? x)))
  (define (ok? x)
    (cond ((eq? x v) #f)
	  ((not (pair? x)) #t)
	  ((not (list? x)) (= 0 (count-symbol v x)))
	  ((eq? (car x) 'quote) #t)
	  ((binder x)
	   => (lambda (b)
		(and (or (not (memq (car x) '(let let*)))
			 (every (lambda (l) (value? (cadr l))) (if (= (cdr b) 3) (caddr x) (cadr x))))
		     (every value? (list-tail x (cdr b))))))
	  ((operation? (car x)) (every value? (cdr x)))
	  (else (every ok? x))))
  (every value? forms))

;; the turn of the loop named name , whose arguments are variables (of the loop , or assigned nowhere) : (let (($k$ e)) ($loop$ $k$ a ...)) -> ($loop$ e a ...) ; the
;; other arguments are only made of variables and constants : the order of evaluation does not matter
(define (direct-turn x name variables)
  (define (argument? a) (or (memq a variables) (number? a)
			    (and (list? a) (pair? a) (memq (car a) '(+ - * int:+ int:- int:* flo:+ flo:- flo:*)) (every argument? (cdr a)))))
  (define (turn x) (direct-turn x name variables))
  (cond ((not (and (list? x) (pair? x))) x)
	((and (= (length x) 3) (eq? (car x) 'let) (pair? (cadr x)) (null? (cdr (cadr x)))
	      (list? (caddr x)) (pair? (caddr x)) (eq? (car (caddr x)) name))
	 (let* ((v (car (car (cadr x)))) (e (cadr (car (cadr x)))) (call (caddr x)) (args (cdr call)))
	   (if (and (= 1 (count-symbol v args)) (memq v args) (every argument? args))
	       (cons name (map (lambda (a) (if (eq? a v) e a)) args))
	       x)))
	((and (eq? (car x) 'if) (= (length x) 4)) (list 'if (cadr x) (turn (caddr x)) (turn (cadddr x))))
	((and (memq (car x) '(let let*)) (>= (length x) 3) (list? (cadr x))) ; the last form of the body
	 (let ((r (reverse x))) (reverse (cons (turn (car r)) (cdr r)))))
	(else x)))

(define (direct-loops x)
  (define (direct x constants) ; constants : the variables of the scope assigned nowhere
    (cond ((or (not (list? x)) (null? x) (memq (car x) not-walked)) x)
	  (else
	   (let* ((x (if (and (>= (length x) 4) (eq? (car x) 'let) (loop-name? (cadr x)))
			 (append (list-head x 3) (map (lambda (f) (direct-turn f (cadr x) (append (map car (caddr x)) constants))) (list-tail x 3)))
			 x))
		  (b (binder x))
		  (constants (if b
				 (append (filter (lambda (v) (never-assigned? v (append (map cadr (bindings-after v x)) (list-tail x (cdr b))))) (car b))
					 constants)
				 constants))
		  (x (if b (append (list-head x (cdr b)) (direct-body (car b) (list-tail x (cdr b)) x)) x)))
	     (map (lambda (y) (direct y constants)) x)))))
  (direct (without-dead-stores x) '()))


;; ---------- the variables of a turn of a loop of the annotation
;; Chibi makes a closure for each let whose body uses a variable around it , at each turn of a loop : 3 times slower than the rest of the
;; turn. In a loop of the annotation , (let* ((p e) ...) turn ...) at the end of a turn is written (begin (set! p e) ... turn ...) :
;; - when the turn calls only operations that keep no continuation nor closure (primitive?) , p is a variable around the loop ;
;; - otherwise p is defined at the start of the turn : each turn has its own p , as with the let*.
;; When p is somewhere else in the loop : a new name in the first case , nothing changed in the second one.
;; (let () e) is written e , a let* whose values do not depend on each other a let , and (or test e) , that is a let in Chibi ,
;; (if test #t e) when test is a predicate of R7RS that the program does not define again.

(define primitives
  '(set! := <- if when unless begin and or not + - * / < > <= >= = ≠ min max abs zero? positive? negative? odd? even? eq? eqv? null? pair? number? integer? real?
    sqrt exp log sin cos tan asin acos atan expt square floor ceiling round truncate quotient remainder modulo inexact exact
    exact->inexact car cdr cons vector-ref vector-set! vector-length string-ref string-length void))

(define (primitive? h)
  (and (symbol? h)
       (or (loop-name? h) (not (hash-ref defined-by-program h #f))) ; min defined again by the program could keep a continuation
       (or (memq h primitives) (loop-name? h) (memq h '(let let*))
	   (let ((s (symbol->string h)))
	     (or (string-prefix? "flo:" s) (string-prefix? "int:" s) (string-prefix? "fx" s) (string-prefix? "$bracket-apply-vector" s))))))

(define (only-primitives? x)
  (cond ((not (pair? x)) #t)
	((not (list? x)) #f)
	((eq? (car x) 'quote) #t)
	((not (primitive? (car x))) #f)
	((memq (car x) '(let let*))
	 (let ((r (if (symbol? (cadr x)) (cddr x) (cdr x))))
	   (and (every (lambda (b) (only-primitives? (cadr b))) (car r)) (every only-primitives? (cdr r)))))
	(else (every only-primitives? (cdr x)))))

(define (bindings? l) (and (list? l) (every (lambda (b) (and (list? b) (= (length b) 2) (symbol? (car b)))) l)))

;; a value that can be computed in any order
(define (constant-value? x) (or (not (pair? x)) (eq? (car x) 'quote)))

(define predicates '(null? pair? zero? positive? negative? odd? even? eq? eqv? equal? number? integer? real? symbol? string? char? vector? procedure?
		      boolean? not = < > <= >=))
(define defined-by-program #f) ; the table of the names bound in the program

(define (predicate-call? x)
  (and (list? x) (pair? x) (symbol? (car x))
       (let ((s (symbol->string (car x))))
	 (or (and (memq (car x) predicates) (not (hash-ref defined-by-program (car x) #f)))
	     (member s '("int:=" "int:<" "int:>" "int:<=" "int:>=" "flo:=" "flo:<" "flo:>" "flo:<=" "flo:>="))))
       #t))

;; a form that is not a definition , in the converted code
(define (expression-form? x)
  (and (pair? x) (list? x)
       (or (memq (car x) '(let let* if cond when unless set! and or)) (loop-name? (car x))
	   (and (memq (car x) '(:= <-)) (= (length x) 3))) #t))

;; x with the name v written new : x has only operations (only-primitives?) , no quote of v
(define (substitute v new x)
  (cond ((eq? x v) new)
	((and (pair? x) (eq? (car x) 'quote)) x)
	((pair? x) (cons (substitute v new (car x)) (substitute v new (cdr x))))
	(else x)))

(define variable-counter 0)
(define (new-variable v)
  (set! variable-counter (+ variable-counter 1))
  (string->symbol (string-append "$turn$" (symbol->string v) (number->string variable-counter))))

(define (light-lets-of-program forms)
  (set! defined-by-program (bound-names forms))
  (map light-lets forms))

(define (light-lets x)
  (define (independent? bindings) ; no value uses a name of the let* , one value at most is computed
    (and (= 0 (count-symbols (map car bindings) (map cadr bindings)))
	 (= (length bindings) (length (delete-duplicates (map car bindings))))
	 (let ((computed (filter (lambda (b) (not (constant-value? (cadr b)))) bindings)))
	   (or (null? computed) (and (null? (cdr computed)) (only-primitives? (cadr (car computed))))))))
  (cond ((or (not (list? x)) (null? x) (memq (car x) not-walked)) x)
	(else
	 (let ((x (map light-lets x)))
	   (cond ((and (eq? (car x) 'let) (>= (length x) 3) (null? (cadr x)) (every expression-form? (cddr x)))
		  (if (null? (cdddr x)) (caddr x) (cons 'begin (cddr x))))
		 ((and (eq? (car x) 'or) (= (length x) 3) (predicate-call? (cadr x))) (list 'if (cadr x) #t (caddr x)))
		 ((and (eq? (car x) 'let*) (>= (length x) 3) (bindings? (cadr x)) (independent? (cadr x))) (cons 'let (cdr x)))
		 ((and (>= (length x) 4) (eq? (car x) 'let) (loop-name? (cadr x)) (bindings? (caddr x))) (loop-variables x))
		 (else x))))))

(define (distinct? names) (= (length names) (length (delete-duplicates names))))
(define (count-symbols names x) (apply + (map (lambda (v) (count-symbol v x)) names)))

(define (loop-variables x)
  (define variables '())
  (define (sets bindings) (map (lambda (b) (list 'set! (car b) (cadr b))) bindings))
  ;; the names are only in this let , and not in the values computed before them
  (define (own? turn)
    (let ((names (map car (cadr turn))))
      (and (distinct? names)
	   (not (any (lambda (v) (memq v variables)) names))
	   (every (lambda (v) (= (count-symbol v x) (count-symbol v turn))) names)
	   (if (eq? (car turn) 'let)
	       (= 0 (count-symbols names (map cadr (cadr turn))))
	       (let loop ((l (cadr turn)))
		 (or (null? l) (and (= 0 (count-symbols (map car l) (cadr (car l)))) (loop (cdr l)))))))))
  (define (assigned t)
    (set! variables (append variables (map car (cadr t))))
    (let ((forms (append (sets (cadr t)) (last-turn (cddr t)))))
      (if (null? (cdr forms)) (car forms) (cons 'begin forms))))
  (define (renamed t) ; t with new names for its variables
    (let rename ((l (cadr t)) (done '()) (forms (cddr t)))
      (if (null? l)
	  (cons (car t) (cons (reverse done) forms))
	  (let* ((v (car (car l))) (new (new-variable v)))
	    (rename (if (eq? (car t) 'let*) (map (lambda (b) (list (car b) (substitute v new (cadr b)))) (cdr l)) (cdr l))
		    (cons (list new (cadr (car l))) done) (substitute v new forms))))))
  (define (last-turn l) (if (null? (cdr l)) (list (turn (car l))) (cons (car l) (last-turn (cdr l)))))
  (define (turn t)
    (cond ((not (and (list? t) (pair? t))) t)
	  ((and (eq? (car t) 'if) (= (length t) 4)) (list 'if (cadr t) (turn (caddr t)) (turn (cadddr t))))
	  ((and (eq? (car t) 'begin) (pair? (cdr t))) (cons 'begin (last-turn (cdr t))))
	  ((and (memq (car t) '(when unless)) (>= (length t) 3) (not (any definition? (cddr t)))) (cons* (car t) (cadr t) (last-turn (cddr t))))
	  ((and (memq (car t) '(let let*)) (>= (length t) 3) (bindings? (cadr t)) (not (any definition? (cddr t))))
	   (cond ((own? t) (assigned t))
		 ((and (only-primitives? x) (distinct? (map car (cadr t)))) (assigned (renamed t)))
		 (else t)))
	  (else t)))
  (let* ((body (last-turn (list-tail x 3))) (new (append (list-head x 3) body)))
    (cond ((null? variables) x)
	  ((and (null? (cdr body)) (only-primitives? new)) `(let ,(map (lambda (v) (list v #f)) variables) ,new))
	  (else (append (list-head x 3) (map (lambda (v) `(define ,v #f)) variables) body)))))


;; In Guile <- and := only assign (in Racket they define a name not yet bound) : an assignment to a name that is
;; defined nowhere in the program (nor in Guile , nor in Scheme+) is reported on (current-error-port) , the definition is written
;; with <+ (or define , declare). The test is made on the whole file : a name bound anywhere in it (definition ,
;; parameter , variable of a let or a do ...) is accepted , and a variable of an imported module of the program can not be
;; known : it is a warning , the conversion is made.

(define assignment-operators-first '(<- ← := :=> <v ⇜)) ; (<- target ... expr)
(define assignment-operators-last '(-> → |=:| v> ⇝)) ; (-> expr target ...)

(define (formals->names f) ; the names of formal parameters , with #:optional #:key #:rest and (name default)
  (cond ((symbol? f) (list f))
	((pair? f) (append (formals->names (car f)) (formals->names (cdr f))))
	(else '())))

(define (bound-names forms)
  (define names (make-hash-table))
  (define (add! l) (for-each (lambda (n) (when (symbol? n) (hash-set! names n #t))) l))
  (define (bindings->names bs) ; ((x e) ...) or (((a b) e) ...)
    (if (list? bs)
	(apply append (map (lambda (b) (if (pair? b) (formals->names (car b)) (formals->names b))) bs))
	'()))
  (let walk ((x forms))
    (when (pair? x)
      (let ((head (car x)) (args (cdr x)))
	(when (and (symbol? head) (pair? args))
	  (case head
	    ((define define* define-values define-syntax define-public define-macro def defvar <+ ⥆ :+ declare
	      define-syntax-rule define-record-type define-inline)
	     (add! (formals->names (if (memq head '(declare)) args (car args)))))
	    ((+> |+:| ⥅) (add! (formals->names (cdr args))))
	    ((lambda lambda* λ lambda+ case-lambda)
	     (if (eq? head 'case-lambda)
		 (for-each (lambda (c) (when (pair? c) (add! (formals->names (car c))))) args)
		 (add! (formals->names (car args)))))
	    ((let let* letrec letrec* let-values let*-values letrec-values do)
	     (if (symbol? (car args)) ; named let
		 (begin (add! (list (car args)))
			(when (pair? (cdr args)) (add! (bindings->names (cadr args)))))
		 (add! (bindings->names (car args)))))
	    (else #f))))
      (walk (car x))
      (walk (cdr x))))
  names)

;; the names of the libraries of R7RS , of (srfi 1) and of (Scheme+) , in a table made at the first call
(define known-names #f)

(define known-libraries
  '((scheme base) (scheme case-lambda) (scheme char) (scheme complex) (scheme cxr) (scheme eval) (scheme file)
    (scheme inexact) (scheme lazy) (scheme process-context) (scheme read) (scheme write) (srfi 1) (|Scheme+|)))

(define (known-binding? name)
  (unless known-names
    (set! known-names (make-hash-table))
    (for-each (lambda (lib) (for-each (lambda (n) (hash-set! known-names (car n) #t)) (import-set-names lib)))
	      known-libraries))
  (hash-ref known-names name #f))

(define (check-assignments forms parser)
  (define names (bound-names forms))
  (define reported (make-hash-table))
  (define (check! target form)
    (for-each (lambda (n)
		(when (and (symbol? n)
			   (not (hash-ref names n #f))
			   (not (known-binding? n))
			   (not (hash-ref reported n #f)))
		  (hash-set! reported n #t)
		  (display parser (current-error-port))
		  (display " : warning : " (current-error-port))
		  (write n (current-error-port))
		  (display " is assigned but defined nowhere in the program , in : " (current-error-port))
		  (write form (current-error-port)) (newline (current-error-port))
		  (display "  (in Chibi <- and := only assign : define it with <+ , define or declare)" (current-error-port))
		  (newline (current-error-port))))
	      (cond ((symbol? target) (list target))
		    ((and (list? target) (pair? target) (not (element-target? target))
			  (and-map symbol? target))
		     target) ; (a b ...) of values
		    (else '()))))
  (parameterize ((param:reader-fold-case? #f)) ; the names are written as in the program : M , and not |M|
  (let walk ((x forms))
    (when (pair? x)
      (when (and (symbol? (car x)) (list? x) (>= (length x) 3))
	(cond ((memq (car x) assignment-operators-first)
	       (for-each (lambda (t) (check! t x)) (reverse (cdr (reverse (cdr x))))))
	      ((memq (car x) assignment-operators-last)
	       (for-each (lambda (t) (check! t x)) (cddr x)))))
      (unless (memq (car x) '(quote quasiquote syntax quasisyntax))
	(walk (car x))
	(walk (cdr x)))))))


;; the header of the file : spaces and comments , a shebang (#!...guile... !#) kept in the output , the directives
;; #!curly-infix , #lang reader SRFI-105 (or SRFI-110) , #reader SRFI-105 (or SRFI-110) (a file written for Racket)
;; skipped (as by curly-infix2prefix4racket.rkt of SRFI 105 and of SRFI 110 : at the beginning of the file ,
;; #!curly-infix does not change the reading of the sweet-expressions) , #!r6rs.
;; Returns two values : the text after the header , and #t when the directive #!r6rs has been read.
(define (skip-header text)
  (define header-line
    (make-regexp (string-append "^([[:space:]]+|;[^\n]*\n"
				"|#!curly-infix[[:blank:]]*\n"
				"|#lang reader SRFI-1(05|10)[^\n]*\n"
				"|#reader SRFI-1(05|10)[^\n]*\n)")))
  (define r6rs (make-regexp "^#!r6rs[[:blank:]]*\n"))
  (define racket-shebang (make-regexp "^#![^\n]*racket[^\n]*\n"))
  (define directive (make-regexp "^#!(curly-infix|sweet|no-sweet|fold-case|no-fold-case)[[:blank:]\n;]"))
  (let loop ((t text) (r6rs? #f))
    (cond ((regexp-exec header-line t)
	   => (lambda (m) (loop (substring t (match:end m 0) (string-length t)) r6rs?)))
	  ((regexp-exec racket-shebang t) ; a file written for Racket : the line is kept as a comment
	   => (lambda (m)
		(display ";; " (current-output-port))
		(display (match:substring m 0) (current-output-port))
		(loop (substring t (match:end m 0) (string-length t)) r6rs?)))
	  ((and (string-prefix? "#!" t) ; the first line of a script (#!/...) : MIT Scheme can not read it , it is kept as a comment
		(not (regexp-exec directive t))
		(not (string-prefix? "#!r6rs" t)))
	   (let ((end (or (string-index t #\newline) (- (string-length t) 1))))
	     (display ";; " (current-output-port))
	     (display (substring t 0 (+ end 1)) (current-output-port))
	     (loop (substring t (+ end 1) (string-length t)) r6rs?)))
	  ((regexp-exec r6rs t)
	   => (lambda (m)
		(display "Detected R6RS code: #!r6rs" (current-error-port)) (newline (current-error-port)) (newline (current-error-port))
		(loop (substring t (match:end m 0) (string-length t)) #t)))
	  (else (values t r6rs?)))))


(define (count-lines s)
  (let loop ((i 0) (n 0))
    (cond ((= i (string-length s)) n)
	  ((char=? (string-ref s i) #\newline) (loop (+ i 1) (+ n 1)))
	  (else (loop (+ i 1) n)))))

  ) ; end begin
) ; end library
