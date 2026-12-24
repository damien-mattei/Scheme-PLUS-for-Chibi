;; Translated from Scheme+ for Gauche (gauche-names.sld) for Chibi , edited by hand.
;; chibi-names.sld
;; Chibi version (Chibi 0.12)
;; The modules of Scheme+ for Chibi are translated from Scheme+ for Gauche , itself translated from Scheme+ for MIT Scheme and for
;; CHICKEN. This library gives them the names of CHICKEN , of SRFI 13 and of MIT Scheme that they use , with the procedures of Chibi.
;; They are imported one by one ; the forms and procedures of Racket and Guile are in chibi-compat.sld.
;;
;; - ir-macro-transformer and strip-syntax : Chibi has er-macro-transformer (and sc- , rsc-) ; ir-macro-transformer keeps the
;;   environment where the macro is used (current-use-env) , for the macros that look at the bindings of the program ;
;; - the operations of MIT Scheme flo:+ , int:+ ... and fx+ , fx< ... : the generic operations of Chibi , imported under these names :
;;   the virtual machine of Chibi computes + , < ... itself , without a call (a variable bound to + is a call , slower) ; they are not
;;   renamed in the export : (only LIBRARY name) of Chibi does not find a name renamed by the export ;
;; - format , fprintf : written here : ~a ~s ~v ~% ~n ~~ (the same output in every Scheme+) ;
;; - string->keyword : the symbol name: , as in MIT Scheme ;
;; - param:reader-fold-case? : a parameter without effect.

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



(define-library (Scheme+ chibi-names)

  (import (except (scheme base) read-string)
	  (rename (only (scheme base) read-string) (read-string base-read-string))
	  (scheme char)
	  (scheme inexact)
	  (scheme write)
	  (scheme process-context)
	  (only (chibi) er-macro-transformer identifier? identifier->symbol fixnum? flonum?
		env-parent is-a? slot-ref slot-set! exception? eval)
	  (only (chibi ast) env-lambda env-cell macro? core? type-of type-name type-slots type-parent type? exception-message exception-irritants)
	  (only (chibi modules) find-module load-module module-exports)
	  (only (meta) module-env)
	  (prefix (srfi 69) h:)
	  (only (srfi 130) string-prefix? string-null?)
	  (only (srfi 151) bitwise-and bitwise-ior bitwise-xor bitwise-not arithmetic-shift)

	  (rename (only (scheme base) + - * < <= = > >= / abs min max expt floor ceiling round truncate quotient remainder modulo inexact)
		  (+ fx+) (- fx-) (* fx*) (< fx<) (<= fx<=) (= fx=) (> fx>) (>= fx>=) (/ flo:/) (abs flo:abs) (min flo:min) (max flo:max) (expt flo:expt) (floor flo:floor) (ceiling flo:ceiling) (round flo:round) (truncate flo:truncate) (quotient int:quotient) (remainder int:remainder) (modulo int:modulo) (inexact int:->flonum))
	  (rename (only (scheme base) + - * < <= = > >= abs)
		  (+ flo:+) (- flo:-) (* flo:*) (< flo:<) (<= flo:<=) (= flo:=) (> flo:>) (>= flo:>=) (abs int:abs))
	  (rename (only (scheme inexact) sqrt exp log sin cos tan asin acos atan)
		  (sqrt flo:sqrt) (exp flo:exp) (log flo:log) (sin flo:sin) (cos flo:cos) (tan flo:tan) (asin flo:asin) (acos flo:acos) (atan flo:atan))
	  (rename (only (scheme base) - + * < <= = > >=)
		  (- flo:negate) (+ int:+) (* int:*) (< int:<) (<= int:<=) (= int:=) (> int:>) (>= int:>=))
	  (rename (only (scheme inexact) atan)
		  (atan flo:atan2))
	  (rename (only (scheme base) -)
		  (- int:negate))
	  (rename (only (scheme base) -)
		  (- int:-)))

  (export add1 sub1 flonum?
	  fx+ fx- fx* fx< fx<= fx= fx>
	  fx>= fxmax fxmin fxnot
	  format fprintf
	  gensym void
	  handle-exceptions print-error-message
	  ir-macro-transformer ir->er strip-syntax current-use-env top-environment binding-kind binding-value library-environment library-exports? library-names
	  read-string with-output-to-string
	  string->keyword string-contains string-contains-ci string-index string-index-right
	  ;; the names of MIT Scheme
	  er-macro-transformer identifier? identifier->symbol generate-uninterned-symbol
	  flo:+ flo:- flo:* flo:/ flo:< flo:<=
	  flo:= flo:> flo:>= flo:abs flo:min flo:max
	  flo:sqrt flo:exp flo:log flo:sin flo:cos
	  flo:tan flo:asin flo:acos flo:atan flo:expt
	  flo:floor flo:ceiling flo:round flo:truncate
	  flo:negate flo:atan2 flo:flonum? int:negate
	  int:+ int:- int:* int:< int:<= int:=
	  int:> int:>= int:abs int:quotient
	  int:remainder int:modulo int:->flonum
	  fixnum? exact-integer?
	  make-equal-hash-table make-key-weak-eqv-hash-table hash-table? hash-table-contains? hash-table-keys
	  hash-table-ref/default hash-table-set!
	  bitwise-and bitwise-ior bitwise-xor bitwise-not arithmetic-shift
	  condition? condition/report-string access-condition
	  record? record-type-descriptor record-type-name record-type-field-names record-accessor record-modifier
	  command-line-arguments exit string-map string-null? string-prefix? symbol-append
	  param:reader-fold-case?)

  (begin
(define (generate-uninterned-symbol . args) (apply gensym args))

;; ---------- the hash tables of SRFI 69 , under the names used here

(define (make-hash-table kind) (h:make-hash-table (if (eq? kind 'equal?) equal? eq?))) ; eqv? : the keys are procedures and symbols
(define hash-table? h:hash-table?)
(define (hash-table-ref/default t k d) (h:hash-table-ref/default t k d))
(define (hash-table-set! t k v) (h:hash-table-set! t k v))
(define (hash-table-contains? t k) (h:hash-table-exists? t k))
(define (hash-table-keys t) (h:hash-table-keys t))


;; ---------- the macros of CHICKEN

(define symbols 0)
;; a symbol that no program writes : ideograph , interned as all the symbols of Chibi
(define (gensym . name)
  (set! symbols (+ symbols 1))
  (string->symbol (string-append "\x2E31;" (number->string symbols))))

;; the environment where the macro being expanded is used (a macro of Chibi is a procedure of the form , of this environment and of
;; the one of the macro) , and the environment of the program or library around it
(define use-environment #f)
(define (current-use-env) use-environment)
(define (top-environment env) (let ((parent (env-parent env))) (if (and parent (local-environment? env)) (top-environment parent) env)))
(define (local-environment? env) (and (env-lambda env) #t))

;; (ir-macro-transformer (lambda (form inject compare) ...)) : the identifiers of the form are given renamed (here by a marker) ; in
;; the result a marker is the identifier of the user , any other symbol a name of the library of the macro , (inject symbol) a name
;; of the user
(define identifiers (make-hash-table 'eq?)) ; marker -> the identifier of the user (a symbol or a syntactic closure)
(define (identifier-of marker) (h:hash-table-ref/default identifiers marker #f))

(define (map-identifiers f x)
  (cond ((pair? x) (cons (map-identifiers f (car x)) (map-identifiers f (cdr x))))
	((vector? x) (vector-map (lambda (e) (map-identifiers f e)) x))
	((identifier? x) (f x))
	(else x)))

;; the datum , the renamed identifiers back to their names
(define (strip-syntax x)
  (map-identifiers (lambda (id) (let ((u (or (identifier-of id) id))) (if (symbol? u) u (identifier->symbol u)))) x))

(define (ir->er transformer)
  (lambda (form rename compare)
    (let ((markers '())) ; identifier -> marker
      (define (mark id)
	(let ((known (assq id markers)))
	  (if known
	      (cdr known)
	      (let ((marker (gensym)))
		(h:hash-table-set! identifiers marker id)
		(set! markers (cons (cons id marker) markers))
		marker))))
      (define (unmark id) (or (identifier-of id) (if (symbol? id) (rename id) id)))
      (map-identifiers unmark
		       (transformer (map-identifiers mark form)
				    (lambda (id) (if (identifier-of id) id (mark id)))
				    (lambda (a b) (and (identifier? a) (identifier? b) (compare (unmark a) (unmark b)))))))))

(define (ir-macro-transformer transformer)
  (let ((macro (er-macro-transformer (ir->er transformer))))
    (lambda (form use-env mac-env)
      (let ((outer use-environment))
	(set! use-environment use-env)
	(let ((result (macro form use-env mac-env)))
	  (set! use-environment outer)
	  result)))))


;; ---------- the bindings of an environment (overload-for-syntax.sld , program-type.sld , parser-common.sld)

;; 'macro (or a syntactic keyword) , 'value or #f
(define (binding-kind env name)
  (let ((cell (env-cell env name)))
    (cond ((not cell) #f)
	  ((or (macro? (cdr cell)) (core? (cdr cell))) 'macro)
	  (else 'value))))
(define (binding-value env name) (cdr (env-cell env name)))

;; the names exported by a library : ((name . name in the library) ...)
(define (library-export-list name)
  (map (lambda (e) (if (pair? e) e (cons e e))) (module-exports (find-module name))))
(define (library-exports? name sym) (and (assq sym (library-export-list name)) #t))

;; the names exported by a library with their values : ((name value . name) ...) , #f when there is no such library
(define (library-names name)
  (let ((env (library-environment name)))
    (and env
	 (let loop ((l (library-export-list name)) (names '()))
	   (if (null? l)
	       (reverse names)
	       (loop (cdr l)
		     (if (binding-kind env (cdar l)) (cons (cons (caar l) (cons (binding-value env (cdar l)) (caar l))) names) names)))))))

;; the environment of the library of this name , #f when there is none
(define (library-environment name)
  (guard (e (#t #f))
    (let ((m (find-module name)))
      (and m (module-env (load-module name))))))


;; ---------- numbers

(define (add1 x) (+ x 1))
(define (sub1 x) (- x 1))

(define (fxmax a b) (if (< a b) b a))
(define (fxmin a b) (if (< a b) a b))
(define (fxnot n) (bitwise-not n))


;; ---------- output

(define (void . ignored) (if #f #f))

(define (write-format port control args)
  (let ((n (string-length control)))
    (let loop ((i 0) (args args))
      (cond ((>= i n) (if (pair? args) (error "format: too many arguments" control args)))
	    ((and (char=? (string-ref control i) #\~) (< (+ i 1) n))
	     (let ((directive (string-ref control (+ i 1))))
	       (case directive
		 ((#\a #\A #\s #\S #\v #\V)
		  (if (null? args) (error "format: too few arguments" control))
		  (if (memv directive '(#\a #\A)) (display (car args) port) (write (car args) port))
		  (loop (+ i 2) (cdr args)))
		 ((#\% #\n #\N) (newline port) (loop (+ i 2) args))
		 ((#\~) (write-char #\~ port) (loop (+ i 2) args))
		 (else (error "format: unknown directive" directive control)))))
	    (else (write-char (string-ref control i) port) (loop (+ i 1) args))))))

;; (format control arg ...) and (format #f control arg ...) give a string , (format port control arg ...) writes on the port ,
;; #t : the current output port
(define (format destination . args)
  (define (to-string control args)
    (let ((port (open-output-string))) (write-format port control args) (get-output-string port)))
  (cond ((string? destination) (to-string destination args))
	((not destination) (to-string (car args) (cdr args)))
	(else (write-format (if (eq? destination #t) (current-output-port) destination) (car args) (cdr args)))))
(define (fprintf port control . args) (write-format port control args))


;; ---------- exceptions

(define-syntax handle-exceptions
  (syntax-rules ()
    ((_ e handler body ...) (guard (e (#t handler)) body ...))))

(define (print-error-message e . port)
  (let ((port (if (pair? port) (car port) (current-output-port))))
    (display "Error: " port)
    (if (condition? e) (display (condition/report-string e) port) (write e port))
    (newline port)))


;; ---------- ports

;; what the procedure thunk writes on the current output port
(define (with-output-to-string thunk)
  (let ((port (open-output-string)))
    (parameterize ((current-output-port port)) (thunk))
    (get-output-string port)))

;; (read-string k [port]) ; CHICKEN : (read-string #f port) reads up to the end of the file
(define (read-string k . port)
  (let ((port (if (pair? port) (car port) (current-input-port))))
    (if k
	(base-read-string k port)
	(let loop ((parts '()))
	  (let ((s (base-read-string 4096 port)))
	    (if (eof-object? s) (apply string-append (reverse parts)) (loop (cons s parts))))))))


;; ---------- strings and symbols

(define (string->keyword s) (string->symbol (string-append s ":")))

(define (char-test criterion) (if (procedure? criterion) criterion (lambda (c) (char=? c criterion))))

;; the index of the first (the last) character equal to a character , or that satisfies a predicate ; #f if none
(define (string-index s criterion)
  (let ((ok? (char-test criterion)) (n (string-length s)))
    (let loop ((i 0)) (cond ((>= i n) #f) ((ok? (string-ref s i)) i) (else (loop (+ i 1)))))))
(define (string-index-right s criterion)
  (let ((ok? (char-test criterion)))
    (let loop ((i (- (string-length s) 1))) (cond ((< i 0) #f) ((ok? (string-ref s i)) i) (else (loop (- i 1)))))))

;; the index of the first occurrence of the string pattern in the string s , #f if none
(define (string-contains s pattern)
  (let* ((n (string-length s)) (m (string-length pattern)) (last (- n m)))
    (let loop ((i 0))
      (cond ((> i last) #f)
	    ((let same ((j 0)) (or (= j m) (and (char=? (string-ref s (+ i j)) (string-ref pattern j)) (same (+ j 1))))) i)
	    (else (loop (+ i 1)))))))
(define (string-contains-ci s pattern) (string-contains (string-foldcase s) (string-foldcase pattern)))

;; ---------- the names of MIT Scheme

(define (flo:flonum? x) (flonum? x))

(define (make-equal-hash-table . size) (make-hash-table 'equal?))
(define (make-key-weak-eqv-hash-table . size) (make-hash-table 'eqv?)) ; not weak : the keys are few

(define (condition? x) (exception? x))
;; the message and the irritants , as in MIT Scheme
(define (condition/report-string e)
  (let ((port (open-output-string)) (irritants (exception-irritants e)))
    (display (exception-message e) port)
    (for-each (lambda (x) (write-char #\space port) (write x port)) (if (list? irritants) irritants (list irritants)))
    (get-output-string port)))
(define (access-condition e field)
  (case field
    ((message) (exception-message e))
    ((irritants) (exception-irritants e))
    (else (error "access-condition: unknown field" field))))

(define (symbol-append . l) (string->symbol (apply string-append (map symbol->string l))))

;; the records : the types of Chibi (type-of) , with the names of their fields
(define (record-type-descriptor x) (type-of x))
(define (record? x) (let ((t (type-of x))) (and (type? t) (list? (type-slots t)) (pair? (type-slots t)) (not (pair? x)) (not (procedure? x)))))
(define (record-type-name t) (type-name t))
(define (record-type-field-names t) (let ((parent (type-parent t))) (if (type? parent) (append (record-type-field-names parent) (type-slots t)) (type-slots t))))
(define (field-index t field)
  (let loop ((l (record-type-field-names t)) (i 0))
    (cond ((null? l) (error "record: unknown field" field)) ((eq? (car l) field) i) (else (loop (cdr l) (+ i 1))))))
(define (record-accessor t field) (let ((i (field-index t field))) (lambda (x) (slot-ref t x i))))
(define (record-modifier t field) (let ((i (field-index t field))) (lambda (x v) (slot-set! t x i v))))

(define (command-line-arguments) (cdr (command-line)))

(define param:reader-fold-case? (make-parameter #f))

  ) ; end begin
) ; end library
