#!/usr/bin/env bash
# PostToolUse (Edit|Write): format the Dart file that was just written, so
# formatting never needs a separate step or review comment.
set -u

input="$(cat)"
file="$(printf '%s' "$input" \
  | grep -oE '"file_path"[[:space:]]*:[[:space:]]*"[^"]+"' \
  | head -n 1 \
  | sed -E 's/.*"([^"]+)"$/\1/')"

case "$file" in
  *.g.dart | *.freezed.dart | */lib/core/l10n/gen/*) exit 0 ;;
  *.dart) [ -f "$file" ] && dart format "$file" >/dev/null 2>&1 ;;
esac
exit 0
