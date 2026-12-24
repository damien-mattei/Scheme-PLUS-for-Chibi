#!/bin/bash
# run-tests.sh : the tests of Scheme+ for Chibi
# each tests/NAME+.scm (Scheme+) is converted by curly-infix2prefix4chibi (sweet-infix2prefix4chibi for the files NAME-sweet+.scm ,
# written in sweet-expressions) , then run by Chibi (tools/run-program.sh) ; the failed checks are printed (tests/rackunit.sld) , then the counts of each
# test. The tests run at the same time (JOBS , by default 4).
# make must have been run before
# Usage : tests/run-tests.sh [NAME ...]   (default : all the tests)
export R=$(cd "$(dirname "$0")/.." && pwd)
export T=$(mktemp -d); trap 'rm -rf "${T:?}"' EXIT
# the library (tests rackunit) , found by -I $T
mkdir -p "$T/tests"; cp "$R/tests/rackunit.sld" "$T/tests/"
one() {
  n=$1; cd "$T" || exit 1
  case $n in *-sweet) parser=sweet-infix2prefix4chibi ;; *) parser=curly-infix2prefix4chibi ;; esac
  "$R/$parser" "$R/tests/$n+.scm" > "$n.scm" 2> "$n.err" || { echo "$n : the conversion failed"; tail -5 "$n.err"; return 1; }
  timeout 300 "$R/tools/run-program.sh" -I "$T" "$n.scm" < /dev/null > "$n.out" 2>&1
  e=$?; cat "$n.out"; grep -q ' checks passed , 0 failed$' "$n.out" && [ $e = 0 ]
}
export -f one
names="$*"; [ -z "$names" ] && names=$(cd "$R/tests" && ls *+.scm | sed 's/+\.scm$//')
# the output of a test is printed when it is finished
printf '%s\n' $names | xargs -P "${JOBS:-4}" -I{} bash -c 'o=$(one "$1"); s=$?; printf "%s\n" "$o"; exit $s' _ {}
[ $? = 0 ]
