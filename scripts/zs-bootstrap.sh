#!/usr/bin/env bash
# Shared Zero Shot CLI resolver for tmux-zeroshot.
set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.zeroshot/bin:$HOME/.local/bin:$PATH"

ZS_DOWNLOAD_URL="https://zeroshot.now/download/zs.mjs"
ZS_CACHE_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/tmux-zeroshot"
ZS_CACHED_SCRIPT="$ZS_CACHE_DIR/zs.mjs"

resolve_zs_cmd() {
  if [ -n "${ZS_BIN:-}" ] && [ -x "$ZS_BIN" ]; then
    ZS_CMD=("$ZS_BIN")
    return 0
  fi
  if command -v zs >/dev/null 2>&1; then
    ZS_CMD=("$(command -v zs)")
    return 0
  fi
  for candidate in "$HOME/.zeroshot/bin/zs" "$HOME/.local/bin/zs"; do
    if [ -x "$candidate" ]; then
      ZS_CMD=("$candidate")
      return 0
    fi
  done

  if ! command -v node >/dev/null 2>&1; then
    echo "Node.js (>=18) is required. Install Node or run: curl -fsSL https://zeroshot.now/install.sh | ZEROSHOT_CLI_ONLY=1 sh" >&2
    return 1
  fi

  if [ ! -f "$ZS_CACHED_SCRIPT" ]; then
    mkdir -p "$ZS_CACHE_DIR"
    curl -fsSL "$ZS_DOWNLOAD_URL" -o "${ZS_CACHED_SCRIPT}.tmp"
    mv "${ZS_CACHED_SCRIPT}.tmp" "$ZS_CACHED_SCRIPT"
  fi
  ZS_CMD=("node" "$ZS_CACHED_SCRIPT")
}

get_tmux_opt() {
  local opt="$1"
  local default_val="$2"
  local val=""
  if command -v tmux >/dev/null 2>&1 && [ -n "${TMUX:-}" ]; then
    val="$(tmux show-option -gqv "$opt" 2>/dev/null || true)"
  fi
  printf '%s' "${val:-$default_val}"
}
