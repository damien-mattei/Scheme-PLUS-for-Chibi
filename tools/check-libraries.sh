#!/bin/bash
# check-libraries.sh [library ...] : loads each library of Scheme+ alone (4 at once) and tells the ones that Chibi can not load.
R=$(cd "$(dirname "$0")/.." && pwd); cd "$R" || exit 1; export CHIBI=${CHIBI:-$(cat .chibi 2>/dev/null || echo chibi-scheme)}
one() { o=$(echo "(import (scheme base) (scheme write) (only ($(echo "$1" | sed 's|/| |'))))(display \"loaded\")" > "$D/$(echo "$1" | tr '/' '_').scm"; "$CHIBI" -I . "$D/$(echo "$1" | tr '/' '_').scm" < /dev/null 2>&1)
  [ "$o" = loaded ] || { echo "$1 : $(echo "$o" | grep -v '^  called' | head -3 | cut -c1-220)"; }; }
export -f one; export D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
L=${*:-$(ls Scheme+.sld Scheme+/*.sld SRFI-105/*.sld SRFI-110/*.sld | sed 's/\.sld$//')}
printf '%s\n' $L | xargs -P 4 -I{} bash -c 'one {}' > "$D/problems"; cat "$D/problems"
echo "$(echo $L | wc -w) libraries , $(grep -c ' : ' "$D/problems") with a problem"
