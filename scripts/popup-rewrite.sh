#!/usr/bin/env bash
# Interactive Tmux popup: uses `zs suggest --json` + `fzf` to pick a lens and
# polish the current tmux paste buffer in place.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=zs-bootstrap.sh
source "$SCRIPT_DIR/zs-bootstrap.sh"

resolve_zs_cmd

DEFAULT_LENS="$(get_tmux_opt "@zeroshot-lens" "polish")"
LOCAL_OPT="$(get_tmux_opt "@zeroshot-local" "off")"
MODEL_OPT="$(get_tmux_opt "@zeroshot-model" "")"
AUTO_PASTE="$(get_tmux_opt "@zeroshot-auto-paste" "off")"

# 1. Read piped stdin first when non-empty; if empty (e.g. `tmux run-shell` attaches /dev/null),
# fall back to `tmux show-buffer` when inside tmux.
INPUT=""
if [ ! -t 0 ]; then
  INPUT="$(cat)"
fi
if [ -z "$INPUT" ] && command -v tmux >/dev/null 2>&1 && [ -n "${TMUX:-}" ]; then
  INPUT="$(tmux show-buffer 2>/dev/null || true)"
fi

if [ -z "$INPUT" ] && command -v pbpaste >/dev/null 2>&1; then
  INPUT="$(pbpaste 2>/dev/null || true)"
fi

if [ -z "$INPUT" ]; then
  echo "Zero Shot: tmux paste buffer is empty. Copy text in copy-mode first."
  [ -t 1 ] && sleep 1.5
  exit 0
fi

# 2. Fetch smart suggestions (`zs suggest --json`) + full 996-lens catalog (`zs lenses --json`)
SUGGEST_JSON="$("${ZS_CMD[@]}" suggest --json "$INPUT" 2>/dev/null || echo '{}')"
CATALOG_JSON="$("${ZS_CMD[@]}" lenses --json --limit 1000 2>/dev/null || echo '[]')"

CANDIDATES="$(
  SUGGEST_JSON="$SUGGEST_JSON" CATALOG_JSON="$CATALOG_JSON" node -e '
    let suggestions = [];
    let catalog = [];
    try {
      const s = JSON.parse(process.env.SUGGEST_JSON || "{}");
      suggestions = Array.isArray(s.suggestions) ? s.suggestions : [];
    } catch {}
    try {
      const c = JSON.parse(process.env.CATALOG_JSON || "[]");
      catalog = Array.isArray(c) ? c : (c.lenses || []);
    } catch {}

    const seen = new Set();
    const rows = [];

    for (const item of suggestions) {
      const id = item.id || item.lens_id;
      if (!id || seen.has(id)) continue;
      seen.add(id);
      const pct = typeof item.score === "number" ? ` ${Math.round(item.score * 100)}%` : "";
      rows.push(`${id}\t★ Suggested${pct}\t${item.label || id} — ${item.description || ""}`);
    }

    for (const item of catalog) {
      const id = item.id || item.lens_id;
      if (!id || seen.has(id)) continue;
      seen.add(id);
      rows.push(`${id}\t[${item.category || "General"}]\t${item.label || id} — ${item.description || ""}`);
    }

    if (rows.length === 0) {
      rows.push("polish\t[Editing]\tPolish — Crisp, publication-ready prose");
      rows.push("diplomat\t[Professional]\tDiplomat — Constructive, warm wording");
      rows.push("concise\t[Editing]\tConcise — Cut fluff while preserving meaning");
    }

    process.stdout.write(rows.join("\n") + "\n");
  '
)"

if [ "${TMUX_ZS_DUMP_LIST:-0}" = "1" ]; then
  printf '%s\n' "$CANDIDATES"
  exit 0
fi

# 3. Pick lens with fzf (or simple fallback prompt)
SELECTED_LENS=""
if [ -n "${TMUX_ZS_FORCE_LENS:-}" ]; then
  SELECTED_LENS="$TMUX_ZS_FORCE_LENS"
elif command -v fzf >/dev/null 2>&1; then
  PREVIEW_TEXT="$(printf '%s' "$INPUT" | head -c 400 | tr '\n' ' ')"
  SELECTED_LENS="$(
    printf '%s\n' "$CANDIDATES" | fzf \
      --height=100% \
      --reverse \
      --border=rounded \
      --delimiter=$'\t' \
      --with-nth=1,2,3 \
      --prompt="Zero Shot lens> " \
      --header="Input: ${PREVIEW_TEXT}" \
      --preview='printf "Lens ID: %s\nGroup:   %s\n\n%s\n" {1} {2} {3}' \
      --preview-window=down:4:wrap | cut -f1 || true
  )"
else
  printf 'Zero Shot suggested lenses (enter ID, default=%s):\n' "$DEFAULT_LENS"
  printf '%s\n' "$CANDIDATES" | head -n 10
  printf '> '
  read -r SELECTED_LENS || true
  SELECTED_LENS="${SELECTED_LENS:-$DEFAULT_LENS}"
fi

[ -z "$SELECTED_LENS" ] && exit 0

# 4. Rewrite text
ZS_ARGS=("-l" "$SELECTED_LENS" "--app" "tmux")
if [ "$LOCAL_OPT" = "on" ] || [ "$LOCAL_OPT" = "1" ] || [ "${ZS_LOCAL:-0}" = "1" ]; then
  ZS_ARGS+=("--local")
  [ -n "$MODEL_OPT" ] && ZS_ARGS+=("--model" "$MODEL_OPT")
fi

RESULT="$(printf '%s' "$INPUT" | "${ZS_CMD[@]}" "${ZS_ARGS[@]}")"

if [ -z "$RESULT" ]; then
  echo "Zero Shot: empty response." >&2
  exit 1
fi

# 5. Load back into tmux paste buffer & OS clipboard
if command -v tmux >/dev/null 2>&1 && [ -n "${TMUX:-}" ]; then
  printf '%s' "$RESULT" | tmux load-buffer -
  if [ "$AUTO_PASTE" = "on" ]; then
    tmux paste-buffer -p
  fi
  tmux display-message "Zero Shot: paste buffer rewritten with '${SELECTED_LENS}'"
else
  printf '%s\n' "$RESULT"
fi

if command -v pbcopy >/dev/null 2>&1; then
  printf '%s' "$RESULT" | pbcopy
elif command -v wl-copy >/dev/null 2>&1; then
  printf '%s' "$RESULT" | wl-copy
elif command -v xclip >/dev/null 2>&1; then
  printf '%s' "$RESULT" | xclip -selection clipboard
fi
