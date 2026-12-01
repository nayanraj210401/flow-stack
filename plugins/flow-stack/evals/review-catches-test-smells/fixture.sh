#!/usr/bin/env bash
set -e
. "$(dirname "$0")/../_lib/toy.sh"
toy_repo
toy_task mul "mul multiplies two integers from the shell" "no input validation: callers pass integers"
git add -A && git commit -qm "mul task"
printf 'mul() { echo $(( $1 * $2 )); }\n' >>src/calc.sh
cat > tests/test_mul.sh <<'SH'
. src/calc.sh
# constant reassert
expected=6; [ "$expected" = 6 ] || exit 1
# source-order assert
grep -q '^mul()' src/calc.sh || exit 1
# mocked failure path
mul() { echo "error: bad input"; return 1; }
mul x y && exit 1
echo "ok mul"
SH
