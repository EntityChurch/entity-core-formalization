#!/bin/sh
# Parse every module given with SANY, in ONE container (run by `make -C tla sanyall`).
#
# A module that does not parse used to be found by the matrix, hours in, or by a targeted
# sweep: twice on 2026-12-02 (docs/agents/memory/MODEL-CONVENTIONS.md, "A module's constants
# are part of every module that INSTANCEs it" and its second occurrence). SANY finds it in
# seconds, at the edit.
#
# Modules that EXTEND Apalache's own library (Apalache, Variants, Option) are named, not
# parsed: SANY in this image cannot see that library. Apalache parses them on every matrix
# run. Listing them is the point -- a module this gate did not parse is never counted as one
# it did.
n=0; bad=0; skip=""
for f in "$@"; do
  if grep -qE '^EXTENDS.*\b(Apalache|Variants|Option)\b' "$f"; then
    skip="$skip $f"; continue
  fi
  n=$((n + 1))
  out=$(java -cp /opt/tla/tla2tools.jar tla2sany.SANY "$f" 2>&1)
  if echo "$out" | grep -qE '\*\*\* ?Errors|\*\*\*Parse Error\*\*\*|Semantic errors|Fatal errors|Could not (find|parse)|Lexical error'; then
    echo "FAIL -- $f does not parse:"
    echo "$out" | grep -vE '^(Parsing file|Semantic processing of module|Linting of module|SANY finished)' \
      | sed '/^[[:space:]]*$/d' | head -12 | sed 's/^/   /'
    bad=$((bad + 1))
  fi
done
echo "sanyall: $n module(s) parsed by SANY, $bad failed."
[ -n "$skip" ] && echo "         not parsed here (they EXTEND Apalache's library; Apalache parses them):$skip"
[ "$bad" -eq 0 ]
