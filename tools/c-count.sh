#!/bin/sh
# The C left in the port, by class (PORTS.md, section 6): the lines of
# code (not blank, not only a comment) of engine/*.h, each under the
# last "class of C:" before it (the first one covers the file from its
# start), and the lines of C inside engine/engine.atm (between
# backquotes), as embedding.

ROOT=$(cd "$(dirname "$0")/.." && pwd)
{
	for f in "$ROOT"/engine/*.h; do
		awk '
			/^\/\/ class of C: / { sub(/^\/\/ class of C: /, ""); sub(/ \(.*/, ""); if (cls == "") first = $0; cls = $0; next }
			/^[ \t]*$/ || /^[ \t]*\/\// { next }
			{ if (cls == "") pend++; else n[cls]++ }
			END { if (pend) n[first] += pend; for (c in n) print n[c] "\t" c }
		' "$f"
	done
	awk '/`/ { n++ } END { print n "\tembedding" }' "$ROOT/engine/engine.atm"
} | awk -F'\t' '{ n[$2] += $1; t += $1 } END { for (c in n) printf "%5d  %s\n", n[c], c; printf "%5d  total\n", t }' | sort -rn
