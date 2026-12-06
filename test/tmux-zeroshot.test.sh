#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

# 1. Bash syntax check on every script
bash -n "$ROOT_DIR/zeroshot.tmux"
bash -n "$ROOT_DIR/scripts/zs-bootstrap.sh"
bash -n "$ROOT_DIR/scripts/popup-rewrite.sh"
bash -n "$ROOT_DIR/scripts/quick-rewrite.sh"

# 2. Functional test with mock zs binary
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

MOCK_ZS="$TMP_DIR/mock-zs"
cat <<'MOCK' > "$MOCK_ZS"
#!/usr/bin/env bash
case "$1" in
  suggest)
    echo '{"ok":true,"suggestions":[{"id":"bug-report","label":"Bug Report","score":0.82,"description":"Structured bug report"}]}'
    ;;
  lenses)
    echo '[{"id":"polish","label":"Polish","category":"Editing","description":"Crisp prose"},{"id":"diplomat","label":"Diplomat","category":"Professional","description":"Warm wording"}]'
    ;;
  *)
    printf 'POLISHED_TMUX(%s): %s' "$*" "$(cat)"
    ;;
esac
MOCK
chmod +x "$MOCK_ZS"

# Verify candidate ranking puts `zs suggest --json` results first
LIST="$(printf 'login crashes on timeout' | TMUX="" ZS_BIN="$MOCK_ZS" TMUX_ZS_DUMP_LIST=1 "$ROOT_DIR/scripts/popup-rewrite.sh")"
echo "$LIST" | head -n 1 | grep -q "^bug-report	★ Suggested 82%"
echo "$LIST" | grep -q "^diplomat	\[Professional\]"

# Verify rewrite pipeline with forced lens
OUT="$(printf 'login crashes on timeout' | TMUX="" ZS_BIN="$MOCK_ZS" TMUX_ZS_FORCE_LENS=bug-report "$ROOT_DIR/scripts/popup-rewrite.sh")"
echo "$OUT" | grep -q "POLISHED_TMUX(-l bug-report --app tmux): login crashes on timeout"

echo "PASS: all tmux-zeroshot tests passed"
