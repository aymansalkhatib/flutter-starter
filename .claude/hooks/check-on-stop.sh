#!/usr/bin/env bash
# Stop: before Claude ends its turn, if Dart code changed, run the analyzer
# and the structure check. On problems, exit 2: Claude gets the report and
# keeps working. Runs at most once per stop (stop_hook_active), so it can
# never loop.
set -u

input="$(cat)"
if printf '%s' "$input" | grep -qE '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
if [ -z "$(git status --porcelain -- lib test tool 2>/dev/null)" ]; then
  exit 0
fi

report=""
if ! out="$(dart analyze --fatal-infos lib test tool 2>&1)"; then
  report+=$'Analyzer:\n'"$(printf '%s\n' "$out" | grep -E ' - |error|warning|info' | head -n 40)"$'\n\n'
fi
if ! out="$(dart tool/check_structure.dart 2>&1)"; then
  report+=$'Structure (tool/check_structure.dart):\n'"$(printf '%s\n' "$out" | head -n 40)"$'\n'
fi

if [ -n "$report" ]; then
  {
    echo "Before finishing, fix these (rules: CLAUDE.md and .claude/rules/; run 'make check' to confirm)."
    echo "If a fix needs information only the user has, say so and stop."
    echo
    printf '%s' "$report"
  } >&2
  exit 2
fi
exit 0
