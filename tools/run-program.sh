#!/bin/bash
# run-program.sh program.scm [argument ...] : runs a converted program with Chibi and the libraries of Scheme+. Chibi has no compiled
# file : it would read and expand all Scheme+ at each start (2.6 s) ; the memory image lib/scheme+.img , made by make , has the
# libraries ready (0.03 s). An image older than a library is not used. IMAGE=name : another image of lib/. CHIBI=/path/chibi-scheme
R=$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd); I=$R/lib/${IMAGE:-scheme+}.img
CHIBI=${CHIBI:-$(cat "$R/.chibi" 2>/dev/null || echo chibi-scheme)}
if [ -e "$I" ] && [ -z "$(find "$R/Scheme+.sld" "$R/Scheme+" "$R/SRFI-105" "$R/SRFI-110" -maxdepth 1 -name '*.sld' -newer "$I" -print -quit)" ]; then
  exec "$CHIBI" -i "$I" -I "$R" "$@"
fi
echo "run-program.sh : $I is missing or older than a library , run make : a slow start" >&2
exec "$CHIBI" -I "$R" "$@"
