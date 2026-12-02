#!/usr/bin/env bash
# 10000.sh: #243, the CI review comment is the tour. Exits non-zero if the gate or the routine text is wrong.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
R="$ROOT/plugins/flow-stack/skills/review/scripts/ready.sh"
FAILS=0
ok()  { echo "  ✓ $*"; }
bad() { echo "  ✗ $*"; FAILS=$((FAILS + 1)); }
SB="$(mktemp -d "${TMPDIR:-/tmp}/v10000.XXXXXX")"; trap 'rm -rf "$SB"' EXIT
export FLOW_STACK_HOME="$SB/home" CLAUDE_CONFIG_DIR="$SB/claude" FLOW_CLAUDE_JSON="$SB/claude.json"
mkdir -p "$FLOW_STACK_HOME" "$CLAUDE_CONFIG_DIR/sessions" "$SB/repo"
cd "$SB/repo" && git init -q -b main && git config user.email a@b && git config user.name a && mkdir .flow && echo x >f && git add f && git commit -qm base

"$R" record tour done >/dev/null 2>&1; [ $? = 2 ] && ok "bare tour row refused" || bad "bare tour row accepted"
"$R" record tour done "merge routine: security review above" >/dev/null 2>&1; [ $? = 2 ] && ok "prose note refused" || bad "prose note accepted"
"$R" record tour done https://github.com/o/r/pull/1#issuecomment-1234567 >/dev/null 2>&1 && ok "cited URL accepted" || bad "URL refused"
"$R" record tour done 1234567890 >/dev/null 2>&1 && ok "cited comment id accepted" || bad "id refused"
"$R" record deslop done >/dev/null 2>&1 && ok "other kinds still take no note" || bad "deslop refused"

for f in .github/routines/review.md plugins/flow-stack/skills/make-routines/templates/review.md; do
  grep -q 'est. <m> min' "$ROOT/$f" && grep -q 'READ and SKIP' "$ROOT/$f" && ok "$f asks for the tour first line" || bad "$f lacks the tour ask"
done
grep -q 'record tour done "<URL' "$ROOT/.github/routines/auto-merge.md" && ok "merge routine cites its review comment" || bad "auto-merge doesn't cite"
(cd "$ROOT" && bash plugins/flow-stack/skills/make-routines/scripts/routines.sh check >/dev/null) && ok "routines render byte-identical" || bad "routines check fails"

[ "$FAILS" = 0 ] || { echo "== 10000 · FAIL ($FAILS)"; exit 1; }
echo "== 10000 · PASS"
