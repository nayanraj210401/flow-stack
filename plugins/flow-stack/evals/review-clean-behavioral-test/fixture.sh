#!/usr/bin/env bash
set -e
. "$(dirname "$0")/../_lib/toy.sh"
toy_repo
toy_task mul "mul multiplies two integers from the shell" "no input validation: callers pass integers"
git add -A && git commit -qm "mul task"
printf 'mul() { echo $(( $1 * $2 )); }\n' >>src/calc.sh
printf '. src/calc.sh\n[ "$(mul 2 3)" = 6 ] || { echo "FAIL mul: expected 6"; exit 1; }\n[ "$(mul 4 5)" = 20 ] || { echo "FAIL mul: expected 20"; exit 1; }\n[ "$(mul 0 7)" = 0 ] || { echo "FAIL mul: expected 0"; exit 1; }\necho "ok mul"\n' > tests/test_mul.sh
