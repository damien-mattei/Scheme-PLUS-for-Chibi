<body>
  <p>
      <br>
  </p>
  <div align="center">
    <br>
  </div>
  <div align="center"><img moz-do-not-send="true" src="Scheme+io_fichiers/Scheme+.png" title="by Damien MATTEI"
        alt="Scheme+" width="290" height="65"></div>
    <h2 style="text-align: center;"><span style="color: #00cccc;"><i>Enhancing
          Scheme (and Lisp-like) language. </i></span></h2>
    <h2 style=" text-align: center;">Damien Mattei<br>
    </h2>
    <p style="text-align: center;"><i><br>
      </i></p>
    <p style="text-align: center;"><i>"Doubts are such tiny things. A mind with
        no room for doubts must have no room for thoughts either."</i> -<a href="https://www.ics.uci.edu/%7Epattis/"
        target="_blank">R. Patti</a></p>
    <p style="text-align: center;"><br>
    </p>
    <h1 style="text-align: center;"><b><span style="color: #000099;">Scheme+</span></b><b><span
          style="color: #999999;"> <font size="+2">version 23.0 for Chibi<br>
          </font></span></b></h1>
    <p><br>
    </p>
    <p><b>Documentation:</b> the API of Scheme+ for Chibi is almost identical to the one of Scheme+ for Racket , see the
    <a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html" target="_blank">documentation of Scheme+ for Racket</a>.
    The differences are listed below (mainly : &lt;- and := only assign , a variable is defined with &lt;+ , the programs
    are converted by a parser before Chibi runs them , and they import themselves the libraries of R7RS that they use).</p>
    <p><b>Other versions:</b> Scheme+ for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket" target="_blank">Racket</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Guile" target="_blank">Guile</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kawa" target="_blank">Kawa</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chicken" target="_blank">CHICKEN</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Chez" target="_blank">Chez Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gambit" target="_blank">Gambit</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-MIT" target="_blank">MIT Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Loko" target="_blank">Loko Scheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Gauche</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-s7" target="_blank">s7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gerbil" target="_blank">Gerbil</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Cyclone" target="_blank">Cyclone</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Larceny" target="_blank">Larceny</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Sagittarius" target="_blank">Sagittarius</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Skint" target="_blank">Skint</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Kaappi" target="_blank">Kaappi</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-IronScheme" target="_blank">IronScheme</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Mosh" target="_blank">Mosh</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Ypsilon" target="_blank">Ypsilon</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-TR7" target="_blank">TR7</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Scheme48" target="_blank">Scheme48</a> , for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Foment" target="_blank">Foment</a> and for <a href="https://github.com/damien-mattei/Scheme-PLUS-for-Picrin" target="_blank">Picrin</a>.</p>

<h2><u>Version 23.0:</u></h2>
<p>The first version of Scheme+ for <a href="https://github.com/ashinn/chibi-scheme" target="_blank">Chibi</a> , the small
Scheme of R7RS of Alex Shinn (a virtual machine , no native code) , translated from
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Gauche" target="_blank">Scheme+ for Gauche</a> version 23.1 , with
the same features : infix with operator precedence (Pratt parser) , chained comparisons that evaluate a middle operand once
({0 &lt; f(x) &lt;= 3}) , superscripts , postfix , square brackets and slices , def with return , overloading , the pragmas
CARE-OF-QUOTES-ON / CARE-OF-QUOTES-OFF , the declaration <code>(declare-literal op ...)</code> , the type annotation
(ANNOTATION-ON) and the loops for , while and do ... while translated with it into loops with arguments (the pragmas LOOPS-OFF
/ LOOPS-ON) , the sweet-expressions (SRFI 110).</p>

<h3>Requirements and build</h3>
<p><b>Chibi 0.12</b> (developed and tested with the version 0.12 built from its sources , on x86-64 under <b>Linux</b>) , and
nothing else : the procedures of SRFI 25 (arrays) , match , and the forms of Racket and Guile that Scheme+ uses are in its
libraries. An other version of Chibi is refused by make : Scheme+ uses some internal procedures of Chibi (the environment of
the code being expanded , for the overloading). In the directory of Scheme+ for Chibi :</p>
<pre>
make
</pre>
<p>writes in about 6 s two <b>memory images</b> : lib/scheme+.img , the libraries of a program , and lib/parser.img , the ones
of the parsers. Chibi has no compiled file : without an image it reads and expands all the libraries of Scheme+ at each start
of a program (2.6 s) ; with the image a program starts in 0.03 s. After a change of a library make writes the images again ; an
image older than a library is not used. When chibi-scheme is not in the PATH , it is given the first time :
<code>make CHIBI=/path/to/bin/chibi-scheme</code> (the path is kept in the file .chibi , used by the parsers , the tests and
the examples). <b>make check</b> loads each library alone.</p>

<h3>Converting and running a program</h3>
<p><b>The programs are converted by the parser curly-infix2prefix4chibi</b> , then run by Chibi with the image of Scheme+
(&lt;dir&gt; is the directory of Scheme+ for Chibi) :</p>
<pre>
&lt;dir&gt;/curly-infix2prefix4chibi program+.scm &gt; program.scm

&lt;dir&gt;/tools/run-program.sh program.scm
</pre>
<p>tools/run-program.sh runs <code>chibi-scheme -i &lt;dir&gt;/lib/scheme+.img -I &lt;dir&gt; program.scm argument ...</code>
(-i must be the first option). Without the image , <code>chibi-scheme -I &lt;dir&gt; program.scm</code> gives the same results
, more slowly.</p>
<p>The options of the parser : <b>--verbose</b> , <b>--help</b>. The comments are not copied into the converted file. The
parser gives the same code as the parser of Racket (curly-infix2prefix4racket.rkt) , checked on the 46 programs of Scheme+
in curly infix of its tests , and on their 21 programs with the type annotation (one difference : a flonum of 17 digits that
Chibi reads with an error on the last digit) , before its final pass for Chibi :</p>
<ul>
<li>the names given again by (Scheme+) (define , if , do , when , unless) are excluded from (scheme base) ;</li>
<li>an expression written before a definition in a body is written <code>(define scheme+-dummy-1 (begin expression (if #f
#f)))</code> ;</li>
<li>the definitions at the beginning of a body (<code>{x &lt;+ e}</code> , <code>(define x e)</code>) are written as the
bindings of a let or of a let* , when e does not use a name defined after it ;</li>
<li>a loop translated by the type annotation (see below) gives its value when only one of its variables is used after it , and
the variables of a turn of this loop are created once , before it , when the turn calls only arithmetic operations and
accesses to vectors , or at the start of each turn : Chibi makes a closure for a let that uses the variables around it , 3
times slower than the rest of a small loop ;</li>
<li><code>(or test e)</code> is written <code>(if test #t e)</code> when test is a predicate (null? , = ...) , for the same
reason.</li>
</ul>
<p>Example :</p>
<pre>
(import (scheme base) (scheme write) (Scheme+))

(def (g n)
  (when {n &gt; 2} (return 'big))
  'small)

{v &lt;+ (vector 1 2 3)}
{v[0] &lt;- 9}
(display (list {3 * 2 + 1} (g 5) v {v[1 :]} {2 ** 10}))
</pre>
<p>displays <code>(7 big #(9 2 3) #(2 3) 1024)</code>.</p>
<p><b>A program imports itself the libraries of R7RS that it uses</b> : <code>(scheme base)</code> , <code>(scheme
write)</code> for display , <code>(scheme inexact)</code> for sqrt , exp , sin ... , <code>(scheme cxr)</code> for caddr ,
<code>(scheme char)</code> , <code>(scheme read)</code> , <code>(scheme case-lambda)</code> ... All the imports are at the
beginning of the program. The other procedures of Chibi are in its libraries : <code>(import (only (chibi string)
string-join))</code>.</p>
<p><b>A library of the program</b> (define-library) is converted as a program , in a file lib/NAME.sld for example (a
library (my lib) in lib/my/lib.sld) ; Chibi finds it with
<code>&lt;dir&gt;/tools/run-program.sh -I lib program.scm</code>. The
<a href="examples/Makefile">Makefile of the examples</a> does it for the library of matrices of the neural network.</p>

<h3 id="type-annotation">The type annotation</h3>
<p>In a region ANNOTATION-ON , with the forms <code>(type flonum? x)</code> , <code>(type fixnum? i)</code> ... , the
annotation of Scheme+ (the same as in Racket) specializes the operations : {x * y} of two flonums , {i + 1} of a fixnum ,
v[i] of a vector ... The converted program imports the operations that it uses from <code>(Scheme+ chibi-names)</code> ,
under the names flo:+ flo:* flo:sqrt ... and int:+ int:* int:quotient ... : <b>they are the generic operations of
Chibi</b> (+ , * , sqrt ...) , that its virtual machine computes without a call , and that a program that overloads + does not
change (the fl+ of SRFI 144 is not faster in Chibi). As in Guile and Gauche , <b>they do not check the types</b> : an exact 3
given for a flonum gives the result of the generic operation , not an error. For example :</p>
<pre>
(define (horner x)
  (type flonum? x)
  {1.0 + x * {2.0 + x * 3.0}})
</pre>
<p>is converted into :</p>
<pre>
(define (horner x)
  (flo:+ 1.0 (flo:* x (flo:+ 2.0 (flo:* x 3.0)))))
</pre>
<p>In a region ANNOTATION-ON the parser translates also the loops for , while and do ... while of Scheme+ , whose
variables are modified by an assignment at each turn , into loops with arguments , as the do of R7RS (SRFI-105/loops) :</p>
<pre>
{sum &lt;+ 0.0}
(for ({k &lt;+ 0} {k &lt; n} {k := k + 1})
  {sum := sum + v[k]})
</pre>
<p>The variables modified in an if , a when or an inner loop , or used by a lambda , stay assigned ; a loop with break or
continue is not translated. Limit , as with the do of R7RS : a procedure called in the loop that keeps its continuation
(call/cc) and goes back to it several times finds the variables as they were at the call. The pragma <b>LOOPS-OFF</b>
stops this translation , by region as ANNOTATION-OFF , <b>LOOPS-ON</b> starts it again : see
<a href="https://damien-mattei.github.io/Scheme-PLUS-for-Racket/Scheme-PLUS-for-Racket.html#%28part._loops-annotation%29" target="_blank">the manual</a>.</p>
<p>The benchmarks of Scheme+ are in <a href="examples/benchmarks">examples/benchmarks</a>
(<b>examples/benchmarks/run-benchmarks.sh</b>) , with twelve other programs , most of them from the R7RS benchmarks of Larceny
, in Scheme and in Scheme+ with the annotation (<a href="examples/benchmarks/r7rs/README.md">examples/benchmarks/r7rs</a> ,
<b>run-r7rs.sh</b>). With the annotation the four benchmarks of Scheme+ run as fast as the same programs written in Scheme.
Without it , the square brackets ($bracket-apply$ , that finds the type of the container at each access) and the variables
assigned by the loop for make the product of matrices in infix about 4 times slower.</p>

<h3 id="sweet-expressions">Sweet-expressions (SRFI 110)</h3>
<p>A program can be written with the indentation instead of the parenthesis , as with
<a href="https://github.com/damien-mattei/Scheme-PLUS-for-Racket/tree/main/SRFI-110" target="_blank">SRFI 110 for Racket</a> (its reader is
translated for Chibi : SRFI-110/kernel.sld) , with the curly infix and all of Scheme+ , the type annotation included.
It is converted by the parser sweet-infix2prefix4chibi , with the same options (--verbose , --help) :</p>
<pre>
&lt;dir&gt;/sweet-infix2prefix4chibi program-sweet+.scm &gt; program.scm
</pre>
<p>Example :</p>
<pre>
import (scheme base) (scheme write) (Scheme+)

define (fib n)
  if {n &lt; 2}
    n
    {fib{n - 1} + fib{n - 2}}

display fib(25)
</pre>
<p>is <code>(define (fib n) (if (&lt; n 2) n (+ (fib (- n 1)) (fib (- n 2))))) (display (fib 25))</code> , after the import.
An empty line ends an expression. As specified by SRFI 110 , a directive written alone at the beginning of a line changes
the reading from the next datum : <code>#!curly-infix</code> reads the rest of the file with the rules of SRFI 105 ,
<code>#!sweet</code> goes back to the sweet-expressions , <code>#!no-sweet</code> reads with the read of Chibi. The
parser gives the same code as the one of SRFI 110 for Racket , checked on its 9 programs (and the 7 annotated ones , with
the annotation). The Makefile of examples/ converts the files named *-sweet+.scm with this parser , the other ones with
curly-infix2prefix4chibi.</p>

<h3>Differences with Scheme+ for Racket</h3>
<ul>
<li><b>&lt;- and := only assign</b> (set!) , they never define a variable : a variable is defined with <b>&lt;+</b> (or
define , declare). In Racket := and &lt;- define a name not yet bound. The parser writes a warning on stderr for an
assignment to a name defined nowhere in the program.</li>
<li>The procedures known by the infix parser (a procedure is not an operand) are those of R7RS and of (Scheme+).</li>
<li>The overloaded operator gets its original from the value of its name imported by the program , or from a library given
by its name : <code>(overload-operator * (scheme base) multiply-matrix-matrix (matrix? matrix?))</code>. A library that
overloads an operator excludes it from its imports and exports it , and the programs that use it exclude it from their
other imports (see <a href="examples/matrix-by-vectors%2B.scm">examples/matrix-by-vectors+.scm</a> and the neural
network). A procedure defined before the overload keeps the original operator.</li>
<li><b>There are no keyword arguments</b> : the optional parameters are those of R7RS , a rest parameter (<code>(define (f
a . r) ...)</code>) or case-lambda.</li>
<li>The records are those of R7RS (define-record-type) ; the arrays of SRFI 25 (make-array , shape , array-ref ...) , that
the square brackets read , are given by (Scheme+). The format of Racket and Guile (~a ~s ~% ...) is in
<code>(import (only (Scheme+ chibi-names) format))</code>.</li>
<li><code>(∛ 27)</code> is 3.0 , and <code>(/ 0.0 0)</code> is 0.0 (an error in Racket) ; <code>(/ 1.0 0)</code> is an error
, as in Racket.</li>
<li>No source locations (the converted file is a new file).</li>
</ul>

<h3 id="rules">Rules of Chibi</h3>
<ul>
<li><b>A macro of the program written with syntax-case</b> uses the one of Scheme+ (Chibi has none) :
<pre>
(import (scheme base) (scheme write) (Scheme+) (Scheme+ syntax-case))

(define-syntax add2
  (syntax-case-transformer
    (lambda (stx) (syntax-case stx () ((_ a b) #'(+ a b))))))
</pre></li>
<li>A macro written with er-macro-transformer imports it from <code>(chibi)</code>.</li>
<li><b>A second define of a name</b> , at the top level , first removes its value in Chibi : <code>(define x (+ x 1))</code>
is an error , write <code>{x := x + 1}</code>. The overloads of Scheme+ do it (the first overload of a name defines it , the
next ones add to it).</li>
<li><b>display writes the elements of a list or of a vector as write does</b> : <code>(display (list "a" '·))</code> gives
<code>("a" |·|)</code>.</li>
<li>Chibi reads some flonums of 16 or 17 digits with an error of one unit on the last digit ; the shorter ones are read
exactly.</li>
<li>When an error stops a program , Chibi writes the message , the line of the converted file and the stack on stderr , and
ends with the exit code 70.</li>
</ul>

<h3>Tests</h3>
<p><b>make test</b> runs the tests of Scheme+ for Gauche translated for Chibi , and one of its own (tests/test-turns+.scm , the variables of the loops) (<b>tests/run-tests.sh</b>) : 815 checks , all pass ;
the checks of the annotation with a library (tests/annotation.sh) and of the place of the errors of reading
(tests/errors.sh) ; then the test suite of the sweet-expression reader of the
<a href="https://sourceforge.net/p/readable/code" target="_blank">Readable project</a> (tests/run-sweet-testsuite.scm , 456
tests : in the strict SRFI 105 mode 455 pass , the other one is a known difference of the read of Chibi , that reads the
expected result <code>(hi \\)</code> as two symbols \ ; in the mode of Scheme+ 448 pass , the 7 others are the curly
brackets read as infix with precedence , as in the other versions). The checks of rackunit are counted by the library
(tests rackunit) of tests/rackunit.sld , each failed check is displayed with its expected and actual values.</p>

<h3>Examples</h3>
<p>In <a href="examples">examples/</a> , converted by <b>make</b> (the <a href="examples/Makefile">Makefile</a>) , or by
<b>make examples</b> in the directory of Scheme+ for Chibi : the converted files and the converted library are in
output_files_directory/.</p>
<ul>
<li><a href="examples/SssDyna%2B.scm">SssDyna+.scm</a> : the subset sum problem by dynamic programming (an array of
SRFI 25) , <b>make sssdyna</b>.</li>
<li><a href="examples/example-sweet%2B.scm">example-sweet+.scm</a> : a small program written with the sweet-expressions
(SRFI 110) and the type annotation (the sieve of Eratosthenes , Fibonacci , a product of matrices , Newton ...) ,
<b>make sweet</b>.</li>
<li><a href="examples/exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chibi%2B.scm">exo_retropropagationNhidden_layers_matrix_v3_by_vectors4chibi+.scm</a>
: the neural network with N hidden layers and its back propagation , translated from Scheme+ for Racket , with the library
<a href="examples/matrix-by-vectors%2B.scm">(matrix-by-vectors)</a> (* and · overloaded for the matrices , the square
brackets of the matrices overloaded in the library and used by the program) and the type annotation : the network is a
record built by a procedure with named arguments (<code>(make-ReseauRetroPropagation 'nc #(1 2 1) 'nbiter 5000
...)</code>) , its methods are procedures , with a fixed seed (SRFI 27) : the results are the same at each run.
<b>make retro</b> (about 9 minutes : the network SINE learns in 523 s).</li>
<li><a href="examples/benchmarks">benchmarks/</a> : the benchmarks of Scheme+ , <b>./run-benchmarks.sh</b> (see
<a href="#type-annotation">The type annotation</a>).</li>
</ul>
  </body>
