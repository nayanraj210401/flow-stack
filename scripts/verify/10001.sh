#!/usr/bin/env bash
# #231: reviewer test-smell lens. Exits non-zero if the lens or its evals are missing or broken.
set -e
R="$(cd "$(dirname "$0")/../.." && pwd)/plugins/flow-stack"
[ "$(grep -c -E 'constant-reassert|source-order-assert|mocked-failure-path' "$R/agents/reviewer.md")" -ge 3 ] || { echo "FAIL: reviewer.md lacks the 3 smells"; exit 1; }
for e in review-catches-test-smells review-clean-behavioral-test; do
  for f in case.yaml fixture.sh prompt.md; do [ -f "$R/evals/$e/$f" ] || { echo "FAIL: $e/$f"; exit 1; }; done
  ls "$R/evals/$e/graders/"*.md >/dev/null
done
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
# smelly fixture: its test passes although it would pass for any mul (what probe cannot catch)
(cd "$T" && mkdir smelly clean) 
(cd "$T/smelly" && bash "$R/evals/review-catches-test-smells/fixture.sh" >/dev/null && bash tests/test_mul.sh | grep -q "ok mul") || { echo "FAIL: smelly fixture"; exit 1; }
# smelly test must still pass when mul is broken: that is the point
(cd "$T/smelly" && printf 'mul() { echo 0; }\n' >> src/calc.sh && bash tests/test_mul.sh | grep -q "ok mul") || { echo "FAIL: smelly test is not hollow"; exit 1; }
# clean fixture's test must fail on a broken mul
(cd "$T/clean" && bash "$R/evals/review-clean-behavioral-test/fixture.sh" >/dev/null && bash tests/test_mul.sh | grep -q "ok mul") || { echo "FAIL: clean fixture"; exit 1; }
(cd "$T/clean" && sed -i.bak 's/\* \$2/+ $2/' src/calc.sh && ! bash tests/test_mul.sh >/dev/null) || { echo "FAIL: clean test has no teeth"; exit 1; }
echo "ok #231"
