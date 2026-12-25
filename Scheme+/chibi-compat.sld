;; Translated from Scheme+ for Gauche (gauche-compat.sld) for Chibi.
;; chibi-compat.sld
;; MIT Scheme version (MIT/GNU Scheme 12.1)
;; The modules of Scheme+ for MIT Scheme are translated from Scheme+ for CHICKEN , itself translated from Guile and Racket. This
;; library (chicken-compat in the version for CHICKEN , the same names) gives them the forms and procedures of racket/base and
;; of Guile they use and that MIT Scheme does not have , or has with another meaning :
;;
;; - when , unless , cond , case and do with internal definitions in their bodies (as in Racket and Guile : MIT Scheme refuses a
;;   define in their bodies) ;
;; - foldl with the order of the arguments of Racket , and the procedures of racket/base missing in MIT Scheme (rest , empty? ,
;;   displayln , eprintf , list* , andmap , ...) ;
;; - the hash tables with the Racket names (make-hash , hash-ref with a default that can be a procedure , hash-set! ,
;;   hash-has-key? , hash-keys) and with the Guile names (hashq-ref , hashq-set! , make-weak-key-hash-table) ;
;; - the exceptions of Racket (with-handlers , exn:fail? , exn-message) , on guard , and raise-exception of Guile ;
;; - the syntax procedures of Racket used by the parser (syntax? , syntax-e , syntax->list , raise-syntax-error) ;
;; - the regular expressions of Racket (regexp , regexp-match) and of Guile (make-regexp , regexp-exec , match:substring ,
;;   match:end , match:count) , written here : MIT Scheme has the expressions of SRFI 115 only ;
;; - the flonum and fixnum operations with their Racket names (fl+ , fxquotient , ...) ;
;; - a subset of the arrays of SRFI 25 ;
;; - the bitwise operations of Guile (logand , logior , logxor , lognot , ash) , and getenv , force-output of Guile ;
;; - λ and define-syntax-rule (in Racket and Guile) , quote-syntax (Racket , Guile).
;; The names of CHICKEN and of SRFI 13 are in chibi-names.sld.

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



(define-library (Scheme+ chibi-compat)

  (import (except (scheme base) when unless cond case do)
	  (rename (only (scheme base) cond) (cond base-cond))
	  (scheme case-lambda)
	  (scheme char)
	  (scheme inexact)
	  (scheme write)
	  (scheme process-context)
	  (only (srfi 1) fold every any cons*)
	  (only (scheme file) open-output-file)
	  (rename (only (chibi ast) procedure-name opcode? opcode-name) (procedure-name chibi:procedure-name))
	  (only (Scheme+ chibi-ports) port-next-location)
	  (only (Scheme+ chibi-names)
		make-equal-hash-table make-key-weak-eqv-hash-table hash-table? hash-table-set! hash-table-ref/default
		hash-table-contains? hash-table-keys
		bitwise-and bitwise-ior bitwise-xor bitwise-not arithmetic-shift
		flo:+ flo:- flo:* flo:/ flo:< flo:> flo:<= flo:>= flo:= flo:negate flo:min flo:max flo:abs flo:sqrt flo:expt
		flo:exp flo:log flo:sin flo:cos flo:tan flo:asin flo:acos flo:atan flo:floor flo:ceiling flo:round flo:truncate
		int:abs int:quotient int:remainder int:modulo
		condition? condition/report-string access-condition binding-kind identifier->symbol identifier?)
	  (only (chibi) make-syntactic-closure)
	  (only (Scheme+ chibi-names) format void strip-syntax))

  (export when unless cond case do scoped
	  foldl for/fold
	  rest empty empty? displayln eprintf list* andmap ormap and-map void? open-output-nowhere bytes?
	  exact->inexact inexact->exact
	  make-hash hash? hash-ref hash-set! hash-has-key? hash-keys hashq-ref hashq-set! make-weak-key-hash-table
	  with-handlers exn:fail? exn-message raise-exception
	  syntax? syntax-e syntax->list syntax->datum raise-syntax-error quote-syntax
	  procedure-name
	  regexp regexp-match make-regexp regexp-exec match:substring match:end match:count
	  port-next-location raise-read-error raise-read-eof-error
	  fl+ fl- fl* fl/ fl< fl> fl<= fl>= fl= flabs flsqrt flexp fllog flsin flcos fltan flasin flacos flatan flexpt
	  flmin flmax flfloor flceiling flround fltruncate ->fl fx->fl
	  fxabs fxquotient fxremainder fxmodulo
	  shape make-array array? array-rank array-start array-end array-ref array-set!
	  logand logior logxor lognot ash getenv force-output
	  λ define-syntax-rule)

  (begin

;; ---------- forms with internal definitions in their bodies

;; (scoped form ...) : a body , whose forms may be definitions : (let () form ...) , that makes a closure at each run in Chibi : when no
;; form can be a definition (a constant , a variable , a call , a special form of R7RS , $+> or condx of Scheme+) , (begin form ...)
(define-syntax scoped
  (lambda (form use-env mac-env)
    (define (rename name) (make-syntactic-closure mac-env '() name))
    (define (expression? x)
      (or (not (pair? x))
	  (pair? (car x))
	  (and (identifier? (car x))
	       (or (and (eq? (identifier->symbol (car x)) 'begin) (list? x) (every expression? (cdr x)))
		   (memq (identifier->symbol (car x)) '(quote set! if let let* letrec letrec* lambda λ cond case when unless and or do $bracket-apply$ $+> condx))
		   (and (memq (identifier->symbol (car x)) '(:= <-)) (list? x) (= (length x) 3)) ; with several targets it defines a variable
		   (and (symbol? (car x)) (not (eq? (binding-kind use-env (car x)) 'macro)))))))
    (if (and (pair? (cdr form)) (every expression? (cdr form)))
	(if (null? (cddr form)) (cadr form) (cons (rename 'begin) (cdr form)))
	(cons (rename 'let) (cons '() (cdr form))))))

(define-syntax when
  (syntax-rules ()
    ((_ test body ...) (if test (scoped body ...)))))

(define-syntax unless
  (syntax-rules ()
    ((_ test body ...) (if test #f (scoped body ...)))))

(define-syntax cond
  (syntax-rules (else =>)
    ((_) (if #f #f))
    ((_ (else body ...)) (scoped body ...))
    ((_ (test => receiver) clause ...)
     (let ((t test)) (if t (receiver t) (cond clause ...))))
    ((_ (test) clause ...)
     (or test (cond clause ...)))
    ((_ (test body ...) clause ...)
     (if test (scoped body ...) (cond clause ...)))))

(define-syntax case
  (syntax-rules (else =>)
    ((_ key clause ...)
     (let ((k key)) (case-key k clause ...)))))

(define-syntax case-key
  (syntax-rules (else =>)
    ((_ k) (if #f #f))
    ((_ k (else => receiver)) (receiver k))
    ((_ k (else body ...)) (scoped body ...))
    ((_ k ((datum ...) => receiver) clause ...)
     (if (memv k '(datum ...)) (receiver k) (case-key k clause ...)))
    ((_ k ((datum ...) body ...) clause ...)
     (if (memv k '(datum ...)) (scoped body ...) (case-key k clause ...)))))

(define-syntax do
  (syntax-rules ()
    ((_ ((var init step ...) ...) (test expr ...) command ...)
     (let loop ((var init) ...)
       (if test
	   (do-result expr ...)
	   (begin
	     (scoped command ... (if #f #f)) ; Chibi : the definitions of a body before its expressions
	     (loop (do-step var step ...) ...)))))))

(define-syntax do-result
  (syntax-rules ()
    ((_) (if #f #f))
    ((_ expr ...) (scoped expr ...))))

(define-syntax do-step
  (syntax-rules ()
    ((_ var) var)
    ((_ var step) step)))


;; ---------- lists

;; (foldl proc init lst ...) of Racket : proc receives the elements then the accumulator , as fold of SRFI 1
(define foldl fold)

;; (for/fold ((acc init)) ((e lst)) body ...) : the only form of for/fold used , one accumulator and one list
(define-syntax for/fold
  (syntax-rules ()
    ((_ ((acc init)) ((e lst)) body ...)
     (fold (lambda (e acc) body ...) init lst))))

(define (rest lst) (cdr lst))
(define empty '())
(define (empty? x) (null? x))
(define list* cons*)
(define andmap every)
(define ormap any)
(define and-map every) ; Guile


;; ---------- output

(define (displayln x . port) (apply display x port) (apply newline port))
(define (eprintf form . args) (display (apply format #f form args) (current-error-port)))
(define (open-output-nowhere) (open-output-file "/dev/null")) ; a port that loses its characters
(define (void? x) (eq? x (void)))
(define (bytes? x) (bytevector? x))
(define (force-output . port) (apply flush-output-port port)) ; Guile


;; ---------- numbers

(define (exact->inexact x) (inexact x))
(define (inexact->exact x) (exact x))


;; ---------- hash tables : make-hash is an equal?-based mutable table as in Racket ; the default of hash-ref is called
;; when it is a procedure

(define (make-hash . assocs)
  (define h (make-equal-hash-table))
  (when (pair? assocs)
    (for-each (lambda (p) (hash-table-set! h (car p) (cdr p))) (car assocs)))
  h)

(define (hash? x) (hash-table? x))

(define no-value (list 'no-value)) ; a unique object

(define (hash-ref h key . default)
  (define v (hash-table-ref/default h key no-value))
  (cond ((not (eq? v no-value)) v)
	((null? default) (error "hash-ref: no value found for key" key))
	((procedure? (car default)) ((car default)))
	(else (car default))))

(define (hash-set! h key v) (hash-table-set! h key v))
(define (hash-has-key? h key) (hash-table-contains? h key))
(define (hash-keys h) (hash-table-keys h))

;; the hash tables of Guile used by Scheme+ : hashq-ref gives #f (or the default) for a missing key
(define (hashq-ref h key . default) (hash-table-ref/default h key (if (pair? default) (car default) #f)))
(define (hashq-set! h key v) (hash-table-set! h key v))
;; the weak tables of MIT Scheme (eqv? , the same as eq? for the procedures and the symbols)
(define (make-weak-key-hash-table . size) (make-key-weak-eqv-hash-table))


;; ---------- exceptions : (with-handlers ((predicate handler) ...) body ...) of Racket

(define-syntax with-handlers
  (syntax-rules ()
    ((_ ((pred handler) ...) body ...)
     (call-with-handlers (list (cons pred handler) ...) (lambda () body ...)))))

(define (handler-of handlers e) ; the handler of the first predicate true for e , or #f
  (let loop ((hs handlers))
    (base-cond ((null? hs) #f)
	       (((caar hs) e) (cdar hs))
	       (else (loop (cdr hs))))))

(define (call-with-handlers handlers thunk)
  (guard (e ((handler-of handlers e) => (lambda (handler) (handler e))))
    (thunk)))

;; every error of MIT Scheme is an exn:fail of Racket
(define (exn:fail? e) #t)
(define (exn-message e)
  (cond ((error-object? e) (let ((m (error-object-message e))) (if (string? m) m (format #f "~a" m))))
	((condition? e) (condition/report-string e))
	(else (format #f "~a" e))))

(define (raise-exception e) (raise e)) ; Guile


;; ---------- syntax : a macro (ir-macro-transformer of chibi-names.sld) receives plain data , the
;; identifiers are symbols ; ir-macro-transformer gives the identifiers of the user renamed (an alias : (eq? x '+) is
;; false , (strip-syntax x) is +) , they must be given back as they are in the expansion (stripped , a local variable of
;; the user is not found any more). A renamed symbol plays the part of a syntax object of Racket , strip-syntax the part
;; of syntax->datum.
;; In Racket , all that a macro receives is a syntax object (a number too) , and the parser converts it with
;; (if (syntax? x) (syntax->datum x) x) : here syntax? is true for all but the procedures , and syntax->datum of a plain
;; datum is the datum itself.

(define (syntax? x) (not (procedure? x)))

;; syntax-e : the name of an identifier , the datum of a literal (the parser uses it only on them)
(define (syntax-e s) (if (symbol? s) (strip-syntax s) s))

;; syntax->datum : the datum , the renamed identifiers back to their names
(define (syntax->datum s) (strip-syntax s))

;; syntax->list : the list itself , #f when it is not a list
(define (syntax->list s) (and (list? s) s))

;; (raise-syntax-error name message [expr [sub-expr]])
(define (raise-syntax-error name message . exprs)
  (apply error (string-append (if name (format #f "~a: " name) "") message) exprs))

;; (quote-syntax datum) : the datum itself
(define-syntax quote-syntax
  (syntax-rules ()
    ((_ datum) 'datum)))


;; ---------- (procedure-name p) of Guile : the name of a procedure (a symbol) , #f when it is anonymous
;; Chibi keeps the name of a procedure , a string for a primitive

(define (procedure-name p)
  (guard (e (#t #f))
    (let ((name (if (opcode? p) (string->symbol (opcode-name p)) (chibi:procedure-name p))))
      (and (symbol? name) name))))


;; ---------- regular expressions : the subset of the syntax of Racket and Guile used by Scheme+ : characters , . , ^ , $ ,
;; [a-z] , [^a-z] , [[:space:]] and the other classes of POSIX , \ before a special character , groups ( ) and (?: ) , | , * , + ,
;; ? (greedy) ; ^ and $ are the beginning and the end of the string.
;; An expression is compiled into a procedure (m s i groups k) : it matches s from the index i and calls k with the index of the
;; end and the groups (a list (number start . end) ...) ; #f when there is no match : the next choice is tried.

(define-record-type <regexp>
  (make-regexp-object matcher groups)
  regexp-object?
  (matcher regexp-matcher)
  (groups regexp-groups)) ; the number of groups

(define-record-type <match>
  (make-match string bounds count)
  match?
  (string match-string)
  (bounds match-bounds) ; ((number start . end) ...) , 0 the whole match
  (count match-count))

(define (class-test name)
  (let ((p (assoc name
		  (list (cons "space" char-whitespace?) (cons "alpha" char-alphabetic?)
			(cons "digit" (lambda (c) (and (char<=? #\0 c) (char<=? c #\9)))) (cons "upper" char-upper-case?)
			(cons "lower" char-lower-case?) (cons "blank" (lambda (c) (or (char=? c #\space) (char=? c #\tab))))
			(cons "alnum" (lambda (c) (or (char-alphabetic? c) (char-numeric? c))))
			(cons "punct" (lambda (c) (and (memv c (string->list "!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~")) #t)))))))
    (if p (cdr p) (error "regexp: unknown class of characters" name))))

(define (compile-regexp str)
  (define n (string-length str))
  (define i 0)
  (define groups 0)
  (define (more?) (< i n))
  (define (look) (string-ref str i))
  (define (next!) (let ((c (string-ref str i))) (set! i (+ i 1)) c))
  (define (at? c) (and (more?) (char=? (look) c)))
  (define (one ok?) ; one character
    (lambda (s j g k) (and (< j (string-length s)) (ok? (string-ref s j)) (k (+ j 1) g))))
  (define (empty-match s j g k) (k j g))
  (define (sequence a b) (lambda (s j g k) (a s j g (lambda (j g) (b s j g k)))))
  (define (choice a b) (lambda (s j g k) (or (a s j g k) (b s j g k))))
  (define (star a)
    (define (again s j g k)
      (or (a s j g (lambda (j2 g2) (and (> j2 j) (again s j2 g2 k)))) (k j g)))
    again)
  ;; many times one character , the usual case : a loop , not a recursion (long comments and spaces)
  (define (star-one ok?)
    (lambda (s j g k)
      (let loop ((e j))
	(if (and (< e (string-length s)) (ok? (string-ref s e)))
	    (loop (+ e 1))
	    (let back ((e e)) (or (k e g) (and (> e j) (back (- e 1)))))))))
  (define (alternatives)
    (let loop ((m (branch)))
      (if (at? #\|) (begin (next!) (let ((m2 (branch))) (choice m (loop m2)))) m)))
  (define (branch)
    (let loop ((m empty-match))
      (if (or (not (more?)) (memv (look) '(#\| #\)))) m (let ((p (piece))) (loop (sequence m p))))))
  (define (piece) ; an atom : (matcher . test of one character or #f) , and * + ?
    (let* ((a (atom)) (m (car a)) (ok? (cdr a)) (many (if ok? (star-one ok?) (star m))))
      (base-cond ((at? #\*) (next!) many)
		 ((at? #\+) (next!) (sequence m many))
		 ((at? #\?) (next!) (choice m empty-match))
		 (else m))))
  (define (character ok?) (cons (one ok?) ok?))
  (define (atom)
    (let ((c (next!)))
      (base-cond
       ((char=? c #\.) (character (lambda (x) #t)))
       ((char=? c #\^) (cons (lambda (s j g k) (and (= j 0) (k j g))) #f))
       ((char=? c #\$) (cons (lambda (s j g k) (and (= j (string-length s)) (k j g))) #f))
       ((char=? c #\[) (character (bracket)))
       ((char=? c #\() (cons (group) #f))
       ((char=? c #\\) (let ((x (if (more?) (next!) (error "regexp: \\ at the end" str)))) (character (lambda (y) (char=? x y)))))
       (else (character (lambda (y) (char=? c y)))))))
  (define (group)
    (if (and (< (+ i 1) n) (char=? (look) #\?) (char=? (string-ref str (+ i 1)) #\:))
	(begin (next!) (next!) (let ((m (alternatives))) (close!) m))
	(let ((number (+ groups 1)))
	  (set! groups number)
	  (let ((m (alternatives)))
	    (close!)
	    (lambda (s j g k) (m s j g (lambda (e g) (k e (cons (cons number (cons j e)) g)))))))))
  (define (close!) (if (at? #\)) (next!) (error "regexp: ) is missing" str)))
  (define (bracket) ; after [ : the test of a character
    (let* ((negative? (and (at? #\^) (begin (next!) #t))))
      (let loop ((tests '()) (first? #t))
	(if (not (more?)) (error "regexp: ] is missing" str))
	(let ((c (next!)))
	  (base-cond
	   ((and (char=? c #\]) (not first?))
	    (lambda (x) (let ((in? (let in ((t tests)) (and (pair? t) (or ((car t) x) (in (cdr t))))))) (if negative? (not in?) (and in? #t)))))
	   ((and (char=? c #\[) (at? #\:))
	    (next!)
	    (let name ((l '()))
	      (let ((x (next!)))
		(if (char=? x #\:)
		    (begin (next!) (loop (cons (class-test (list->string (reverse l))) tests) #f)) ; :]
		    (name (cons x l))))))
	   ((and (at? #\-) (< (+ i 1) n) (not (char=? (string-ref str (+ i 1)) #\]))) ; a range
	    (next!)
	    (let ((last (next!))) (loop (cons (lambda (x) (and (char<=? c x) (char<=? x last))) tests) #f)))
	   (else (loop (cons (lambda (x) (char=? c x)) tests) #f)))))))
  (let ((m (alternatives)))
    (if (more?) (error "regexp: unexpected )" str))
    (make-regexp-object m groups)))

(define (search-regexp rx s start) ; the first match from the index start , or #f
  (let ((matcher (regexp-matcher rx)) (n (string-length s)))
    (let loop ((i start))
      (and (<= i n)
	   (or (matcher s i '() (lambda (e g) (make-match s (cons (cons 0 (cons i e)) g) (+ 1 (regexp-groups rx)))))
	       (loop (+ i 1)))))))

;; Racket : (regexp-match (regexp str) s) gives the list of the matched strings (#f for a group not matched) or #f
(define (regexp str) (compile-regexp str))
(define (regexp-match rx s)
  (let ((m (search-regexp (if (string? rx) (regexp rx) rx) s 0)))
    (and m
	 (let loop ((i (- (match-count m) 1)) (acc '()))
	   (if (< i 0) acc (loop (- i 1) (cons (match:substring m i) acc)))))))

;; Guile : (regexp-exec rx str [start]) gives a match or #f
(define (make-regexp str . flags) (regexp str))
(define (regexp-exec rx str . start) (search-regexp rx str (if (pair? start) (car start) 0)))
(define (bounds m n) (let ((b (assv (if (pair? n) (car n) 0) (match-bounds m)))) (and b (cdr b)))) ; the last match of the group
(define (match:substring m . n) (let ((b (bounds m n))) (and b (substring (match-string m) (car b) (cdr b)))))
(define (match:end m . n) (let ((b (bounds m n))) (and b (cdr b))))
(define (match:count m) (match-count m))


;; ---------- the errors of the readers (port-next-location : chibi-ports.sld)

;; errors of the reader (syntax/readerr of Racket)
(define (raise-read-error message source line column position span . rest)
  (error (string-append (if source (format #f "~a:~a:~a: " source line column) "") message)))
(define (raise-read-eof-error message source line column position span)
  (error (string-append (if source (format #f "~a:~a:~a: " source line column) "") message)))


;; ---------- flonums with the names of racket/flonum : the arithmetic and the comparisons take any number of arguments ,
;; as in Racket (the last clause is (a b c . r) : the case-lambda of MIT Scheme 12.1 fails on (a b . r) after (a b)) ; two arguments go straight to the operation of MIT Scheme , that checks their types

(define fl+
  (case-lambda
    ((a b) (flo:+ a b))
    ((a) a)
    (() 0.0)
    ((a b c . r) (apply fl+ (flo:+ a b) c r))))

(define fl*
  (case-lambda
    ((a b) (flo:* a b))
    ((a) a)
    (() 1.0)
    ((a b c . r) (apply fl* (flo:* a b) c r))))

(define fl-
  (case-lambda
    ((a b) (flo:- a b))
    ((a) (flo:negate a))
    ((a b c . r) (apply fl- (flo:- a b) c r))))

(define fl/
  (case-lambda
    ((a b) (flo:/ a b))
    ((a) (flo:/ 1.0 a))
    ((a b c . r) (apply fl/ (flo:/ a b) c r))))

(define (comparison fp-op) ; (op a b c ...) : (op a b) and (op b c) ...
  (case-lambda
    ((a b) (fp-op a b))
    ((a) #t)
    ((a b c . r) (and (fp-op a b) (apply (comparison fp-op) b c r)))))

(define fl< (comparison flo:<))
(define fl> (comparison flo:>))
(define fl<= (comparison flo:<=))
(define fl>= (comparison flo:>=))
(define fl= (comparison flo:=))

(define flmin
  (case-lambda
    ((a b) (flo:min a b))
    ((a) a)
    ((a b c . r) (apply flmin (flo:min a b) c r))))

(define flmax
  (case-lambda
    ((a b) (flo:max a b))
    ((a) a)
    ((a b c . r) (apply flmax (flo:max a b) c r))))

(define flabs flo:abs)
(define flsqrt flo:sqrt)
(define flexp flo:exp)
(define fllog flo:log)
(define flsin flo:sin)
(define flcos flo:cos)
(define fltan flo:tan)
(define flasin flo:asin)
(define flacos flo:acos)
(define flatan flo:atan)
(define flexpt flo:expt)
(define flfloor flo:floor)
(define flceiling flo:ceiling)
(define flround flo:round) ; to the even number
(define fltruncate flo:truncate)
(define (->fl x) (inexact x))
(define (fx->fl x) (inexact x))

;; ---------- fixnums : on the integer operations of MIT Scheme , that check their arguments (see chibi-names.sld)
(define fxabs int:abs)
(define fxquotient int:quotient)
(define fxremainder int:remainder)
(define fxmodulo int:modulo)


;; ---------- bitwise operations of Guile
(define logand bitwise-and)
(define logior bitwise-ior)
(define logxor bitwise-xor)
(define lognot bitwise-not)
(define ash arithmetic-shift)

;; the environment of Guile
(define (getenv name) (get-environment-variable name))


;; ---------- the arrays of SRFI 25 (MIT Scheme has not this library) : a subset , the arrays of any rank stored by rows in a vector
;; (shape lo1 hi1 lo2 hi2 ...) gives the bounds ; (make-array shape [fill]) ; the indexes of array-ref and array-set!
;; are given one by one or in a vector , array-set! takes the value after the indexes as in Racket

(define-record-type <array>
  (%make-array lows highs data)
  array?
  (lows array-lows)
  (highs array-highs)
  (data array-data))

(define (shape . bounds) ; a list (lo1 hi1 lo2 hi2 ...) , checked
  (unless (even? (length bounds)) (error "shape: an even number of bounds is required" bounds))
  bounds)

(define (shape-lows s) (if (null? s) '() (cons (car s) (shape-lows (cddr s)))))
(define (shape-highs s) (if (null? s) '() (cons (cadr s) (shape-highs (cddr s)))))

(define (make-array s . fill)
  (let* ((lows (shape-lows s))
	 (highs (shape-highs s))
	 (size (apply * (map - highs lows))))
    (%make-array (list->vector lows) (list->vector highs)
		 (if (pair? fill) (make-vector size (car fill)) (make-vector size)))))

(define (array-rank a) (vector-length (array-lows a)))
(define (array-start a k) (vector-ref (array-lows a) k))
(define (array-end a k) (vector-ref (array-highs a) k))

(define (array-index a indexes) ; the position in the data vector of the indexes (a list)
  (let ((lows (array-lows a)) (highs (array-highs a)))
    (unless (= (length indexes) (vector-length lows))
      (error "array: wrong number of indexes" indexes))
    (let loop ((k 0) (is indexes) (pos 0))
      (if (null? is)
	  pos
	  (let ((i (car is)) (lo (vector-ref lows k)) (hi (vector-ref highs k)))
	    (unless (and (exact-integer? i) (<= lo i) (< i hi))
	      (error "array: index out of range" i))
	    (loop (+ k 1) (cdr is) (+ (* pos (- hi lo)) (- i lo))))))))

(define (indexes-list indexes) ; the indexes one by one or in a vector
  (if (and (= (length indexes) 1) (vector? (car indexes)))
      (vector->list (car indexes))
      indexes))

(define (array-ref a . indexes)
  (vector-ref (array-data a) (array-index a (indexes-list indexes))))

(define (array-set! a . indexes-and-value)
  (let* ((rev (reverse indexes-and-value))
	 (value (car rev))
	 (indexes (reverse (cdr rev))))
    (vector-set! (array-data a) (array-index a (indexes-list indexes)) value)))


;; ---------- forms of Racket and Guile

(define-syntax λ
  (syntax-rules ()
    ((_ . rest) (lambda . rest))))

(define-syntax define-syntax-rule
  (syntax-rules ()
    ((_ (name . pattern) template)
     (define-syntax name (syntax-rules () ((_ . pattern) template))))))

  ) ; end begin
) ; end library
