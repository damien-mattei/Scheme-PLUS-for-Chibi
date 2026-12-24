;; Scheme+ for Chibi : the variables of a turn of a loop (SRFI-105/parser-common.sld : loop-variables) , that the parser
;; writes without a let : each turn must see its own values
(import (scheme base) (scheme write) (scheme inexact) (Scheme+) (tests rackunit))
ANNOTATION-ON

;; closures that keep the variable of their turn
(define (closures n)
  (type fixnum? n i p)
  {l <+ '()}
  (for ({i <+ 0} {i < n} {i := i + 1})
    {p <+ i * i}
    {l := (cons (lambda () p) l)})
  (map (lambda (f) (f)) l))
(check-equal? (closures 4) '(9 4 1 0))

;; a continuation kept in a turn , and called again after the loop : it finds the variable of its turn
(define (again)
  {k <+ #f}
  {count <+ 0}
  {seen <+ '()}
  (type fixnum? i p r)
  (for ({i <+ 0} {i < 3} {i := i + 1})
    {p <+ i * 10}
    {r <+ (call/cc (lambda (c) (when {i = 1} {k := c}) 1))}
    {seen := (cons {p + r} seen)})
  {count := count + 1}
  (when {count = 1} (k 5))
  (reverse seen))
(check-equal? (car (again)) 1)
(check-equal? (car (reverse (again))) 15)

;; the same name in the turn , before and after the loop
(define (names n)
  (type fixnum? n p i s)
  {p <+ 100}
  {s <+ 0}
  (for ({i <+ 0} {i < n} {i := i + 1})
    (let* ((p {i + 1}) (q {p * p}))
      {s := s + q}))
  {s + p})
(check-equal? (names 3) 114)

;; two loops , one in the other , with the same names
(define (nested n)
  (type fixnum? n i j a s)
  {s <+ 0}
  (for ({i <+ 0} {i < n} {i := i + 1})
    {a <+ i * 10}
    (for ({j <+ 0} {j < n} {j := j + 1})
      {b <+ a + j}
      {s := s + b})
    {s := s + a})
  s)
(check-equal? (nested 3) 129)

;; a recursive procedure called in a turn
(define (tree n)
  (type fixnum? n i d s)
  {s <+ 1}
  (for ({i <+ 0} {i < n} {i := i + 1})
    {d <+ n - 1 - i}
    {s := s + (tree d)}
    {s := s + 0 * d})
  s)
(check-equal? (tree 5) 32)

;; vectors , when , a value that is a flonum
(define (sums v)
  (type vector? v)
  (type ℕ i)
  (type flonum? x y s)
  {s <+ 0.0}
  (for ({i <+ 0} {i < (vector-length v)} {i := i + 1})
    {x <+ v[i]}
    {y <+ x * x}
    (when {y > 1.0} {v[i] := y - x})
    {s := s + y})
  s)
(define w (vector 1.0 2.0 3.0))
(check-equal? (sums w) 14.0)
(check-equal? w #(1.0 2.0 6.0))

;; or with a predicate , or with a value , a predicate defined again
(define (or1 l) {(null? l) or (car l)})
(check-equal? (list (or1 '()) (or1 '(5)) (or1 '(#f))) '(#t 5 #f))
(define (or2 l x) {(memv x l) or 'no})
(check-equal? (list (or2 '(1 2 3) 2) (or2 '() 1)) '((2 3) no))
(define (even? x) (if {(modulo x 2) = 0} 'yes #f))
(define (or3 x) {(even? x) or 'odd})
(check-equal? (list (or3 2) (or3 3)) '(yes odd))

;; the bodies of if , when , cond : a definition is local , several forms
(define (bodies x)
  (if {x > 0}
      then {y <+ x * 2} {y + 1}
      else (set! x {- x}) x))
(check-equal? (list (bodies 3) (bodies -4)) '(7 4))
(define y 'outer)
(when #t (define y 'inner) (check-equal? y 'inner))
(check-equal? y 'outer)

(tests-report "test-turns")
