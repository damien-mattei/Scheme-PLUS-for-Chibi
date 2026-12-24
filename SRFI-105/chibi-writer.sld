;; Written for Scheme+ for Chibi (the pretty printer is the one of Scheme+ for Cyclone , expander/writer.scm).
;; chibi-writer.sld : (write-form expr port) writes a form of the converted code on several lines. A symbol is written between | |
;; only when it can not be read otherwise (the write of Chibi puts them around √ or ≤) , a flonum with a digit before and after the
;; point.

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


(define-library (SRFI-105 chibi-writer)

  (import
	(scheme base)
	(scheme write)
	(only (srfi 1) any))

  (export write-form)

  (begin

(define (call-with-text f) (let ((port (open-output-string))) (f port) (get-output-string port)))

(define (odd-character? c) (or (char<=? c #\space) (memv c '(#\( #\) #\[ #\] #\{ #\} #\" #\; #\' #\` #\, #\| #\\ #\delete))))
(define (symbol->text s)
  (let* ((t (symbol->string s)) (l (string->list t)))
    (if (or (null? l) (any odd-character? l) (char=? (car l) #\#) (string=? t ".") (string->number t))
	(let ((p (open-output-string)))
	  (write-char #\| p)
	  (for-each (lambda (c)
		      (case c
			((#\| #\\) (write-char #\\ p) (write-char c p))
			((#\newline) (display "\\n" p))
			((#\tab) (display "\\t" p))
			((#\return) (display "\\r" p))
			(else (write-char c p))))
		    l)
	  (write-char #\| p)
	  (get-output-string p))
	t)))

(define abbreviations '((quote . "'") (quasiquote . "`") (unquote . ",") (unquote-splicing . ",@")))
(define (abbreviation x) (and (pair? x) (pair? (cdr x)) (null? (cddr x)) (symbol? (car x)) (let ((a (assq (car x) abbreviations))) (and a (cdr a)))))

(define character-names
  '((#\space . "space") (#\newline . "newline") (#\tab . "tab") (#\return . "return") (#\null . "null") (#\alarm . "alarm")
    (#\backspace . "backspace") (#\delete . "delete") (#\escape . "escape")))
(define (put-string s port)
  (write-char #\" port)
  (string-for-each
   (lambda (c)
     (case c
       ((#\" #\\) (write-char #\\ port) (write-char c port))
       ((#\newline) (display "\\n" port))
       ((#\tab) (display "\\t" port))
       ((#\return) (display "\\r" port))
       (else (write-char c port))))
   s)
  (write-char #\" port))

;; mode : write , display , or code (a form of the converted program : ' is not abbreviated in a datum)
(define (put-datum x port mode)
  (cond ((symbol? x) (display (if (eq? mode 'display) (symbol->string x) (symbol->text x)) port))
	((pair? x)
	 (let ((a (and (or (not (eq? mode 'code)) (eq? (car x) 'quote)) (abbreviation x))))
	   (if a
	       (begin (display a port) (put-datum (cadr x) port (if (eq? mode 'code) 'data mode)))
	       (begin
		 (write-char #\( port)
		 (put-datum (car x) port mode)
		 (let turn ((l (cdr x)))
		   (cond ((pair? l) (write-char #\space port) (put-datum (car l) port mode) (turn (cdr l)))
			 ((not (null? l)) (display " . " port) (put-datum l port mode))))
		 (write-char #\) port)))))
	((null? x) (display "()" port))
	((string? x) (if (eq? mode 'display) (display x port) (put-string x port)))
	((char? x)
	 (if (eq? mode 'display)
	     (write-char x port)
	     (begin (display "#\\" port) (let ((name (assv x character-names))) (if name (display (cdr name) port) (write-char x port))))))
	((exact-integer? x) (display x port))
	((number? x) (display (number->string x) port))
	((vector? x) (display "#" port) (put-datum (vector->list x) port mode))
	(else (write x port))))

;; ---------- the code on several lines

(define (flat x mode) (call-with-text (lambda (p) (put-datum x p mode))))

;; the number of characters of x on one line , or a number greater than limit when it is greater
(define (width x limit mode)
  (let walk ((x x) (n 0))
    (cond ((> n limit) n)
	  ((pair? x)
	   (let turn ((l x) (n (+ n 2)))
	     (cond ((> n limit) n)
		   ((pair? l) (turn (cdr l) (+ (walk (car l) n) 1)))
		   ((null? l) n)
		   (else (walk l (+ n 2))))))
	  (else (+ n (string-length (flat x mode)))))))

(define line-width 120)
(define body-forms ; the number of elements on the first line , the body is indented by 2
  '((define . 1) (lambda . 1) (let . 1) (let* . 1) (letrec . 1) (letrec* . 1) (when . 1) (unless . 1) (do . 2) (case . 1) (define-library . 1)
    (define-syntax . 1) (syntax-rules . 1) (def . 1) (let-values . 1) (let*-values . 1) (parameterize . 1) (begin . 0)))

(define (pretty-print x . port+mode)
  (define out (if (pair? port+mode) (car port+mode) (current-output-port)))
  (define mode (if (and (pair? port+mode) (pair? (cdr port+mode))) (cadr port+mode) 'write))
  (define (new-line column) (write-char #\newline out) (let turn ((i 0)) (if (< i column) (begin (write-char #\space out) (turn (+ i 1))))))
  (define (fits? x column) (<= (width x (- line-width column) mode) (- line-width column)))
  (define (put x column) ; column : where x begins
    (cond ((or (not (pair? x)) (fits? x column)) (put-datum x out mode))
	  ((and (or (not (eq? mode 'code)) (eq? (car x) 'quote)) (abbreviation x)) =>
	   (lambda (a) (display a out) (put-datum (cadr x) out (if (eq? mode 'code) 'data mode))))
	  ((and (symbol? (car x)) (pair? (cdr x)))
	   (let* ((head (symbol->text (car x))) (n (string-length head)) (body (assq (car x) body-forms)))
	     (write-char #\( out)
	     (display head out)
	     (cond (body
		    (let turn ((l (cdr x)) (k (if (and (eq? (car x) 'let) (symbol? (cadr x))) 2 (cdr body))) (c (+ column n 2)))
		      (if (and (> k 0) (pair? l))
			  (begin (write-char #\space out)
				 (put (car l) c)
				 (turn (cdr l) (- k 1) (if (pair? (car l)) c (+ c (string-length (flat (car l) mode)) 1))))
			  (others l (+ column 2)))))
		   ((< n 24)
		    (write-char #\space out)
		    (put (cadr x) (+ column n 2))
		    (others (cddr x) (+ column n 2)))
		   (else (others (cdr x) (+ column 2))))))
	  (else (write-char #\( out) (put (car x) (+ column 1)) (others (cdr x) (+ column 1)))))
  (define (others l column)
    (cond ((pair? l) (new-line column) (put (car l) column) (others (cdr l) column))
	  (else (if (not (null? l)) (begin (new-line column) (display ". " out) (put l (+ column 2)))) (write-char #\) out))))
  (put x 0)
  (write-char #\newline out))

(define (write-form expr port) (pretty-print expr port))

  ) ; end begin
) ; end library
