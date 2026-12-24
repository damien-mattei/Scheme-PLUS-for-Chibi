;; Written for Scheme+ for Chibi.
;; chibi-ports.sld : the texts read by the readers of SRFI 105 and SRFI 110. The converters open the file with open-input-text :
;; (open-input-text string) gives a text port , that knows the line and the column of its next character and can go back
;; (unread-string) ; the string ports of Chibi can not. read-char , peek-char and read-line read a text port or a port of Chibi.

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


(define-library (Scheme+ chibi-ports)

  (import
	(rename (scheme base) (read-char base:read-char) (peek-char base:peek-char) (read-line base:read-line))
	(rename (scheme read) (read base:read)))

  (export open-input-text read read-char peek-char read-line unread-string port-next-location)

  (begin

;; the characters are in a vector (string-ref of Chibi goes through the string) ; line : from 1 , column : from 0
(define-record-type text-port
  (make-text-port characters index line column)
  text-port?
  (characters characters)
  (index index set-index!)
  (line line set-line!)
  (column column set-column!))

(define (open-input-text text) (make-text-port (string->vector text) 0 1 0))

(define (peek-text port)
  (let ((v (characters port)) (i (index port)))
    (if (< i (vector-length v)) (vector-ref v i) (eof-object))))

(define (read-text port)
  (let ((c (peek-text port)))
    (if (not (eof-object? c))
	(begin
	  (set-index! port (+ (index port) 1))
	  (if (char=? c #\newline)
	      (begin (set-line! port (+ (line port) 1)) (set-column! port 0))
	      (set-column! port (+ (column port) 1)))))
    c))

(define (read-char . port)
  (cond ((null? port) (base:read-char))
	((text-port? (car port)) (read-text (car port)))
	(else (base:read-char (car port)))))

(define (peek-char . port)
  (cond ((null? port) (base:peek-char))
	((text-port? (car port)) (peek-text (car port)))
	(else (base:peek-char (car port)))))

(define (read-line . port)
  (cond ((null? port) (base:read-line))
	((text-port? (car port))
	 (if (eof-object? (peek-text (car port)))
	     (eof-object)
	     (let loop ((l '()))
	       (let ((c (read-text (car port))))
		 (if (or (eof-object? c) (char=? c #\newline)) (list->string (reverse l)) (loop (cons c l)))))))
	(else (base:read-line (car port)))))

;; the text between the next character and the index end , read
(define (take-text port end)
  (let loop ((l '()))
    (if (< (index port) end) (loop (cons (read-text port) l)) (list->string (reverse l)))))

;; the index after the string that begins at the index i (its first ") ; the end of the text when it is not closed
(define (end-of-string v i)
  (let ((n (vector-length v)))
    (let loop ((i (+ i 1)))
      (cond ((>= i n) n)
	    ((char=? (vector-ref v i) #\") (+ i 1))
	    ((char=? (vector-ref v i) #\\) (loop (+ i 2)))
	    (else (loop (+ i 1)))))))

;; the readers of Scheme+ read a string with the read of the host ; on a text port , it reads the text of the string only
(define (read . port)
  (cond ((null? port) (base:read))
	((not (text-port? (car port))) (base:read (car port)))
	((eqv? (peek-text (car port)) #\")
	 (let ((p (car port))) (base:read (open-input-string (take-text p (end-of-string (characters p) (index p)))))))
	(else ; any other datum : the characters that are left after it tell where it ends
	 (let* ((p (car port)) (v (characters p)) (n (vector-length v)) (in (open-input-string (vector->string v (index p) n))) (datum (base:read in)))
	   (let count ((left 0))
	     (if (eof-object? (base:read-char in))
		 (begin (take-text p (- n left)) datum)
		 (count (+ left 1))))))))

;; the string s , just read on the text port , will be read again
(define (unread-string s port)
  (let ((v (characters port)))
    (let loop ((n (string-length s)))
      (if (> n 0)
	  (let ((i (- (index port) 1)))
	    (set-index! port i)
	    (if (char=? (vector-ref v i) #\newline)
		(begin
		  (set-line! port (- (line port) 1))
		  (set-column! port (let back ((j i)) (if (or (= j 0) (char=? (vector-ref v (- j 1)) #\newline)) (- i j) (back (- j 1))))))
		(set-column! port (- (column port) 1)))
	    (loop (- n 1)))))))

;; the line , the column and the position (from 1) of the next character , #f #f #f for a port of Chibi
(define (port-next-location port)
  (if (text-port? port)
      (values (line port) (column port) (+ (index port) 1))
      (values #f #f #f)))

  ) ; end begin
) ; end library
