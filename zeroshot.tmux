#!/usr/bin/env bash
# tmux-zeroshot — TPM plugin entry point
# https://zeroshot.now

CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

get_tmux_option() {
  local option="$1"
  local default_value="$2"
  local option_value
  option_value="$(tmux show-option -gqv "$option")"
  if [ -z "$option_value" ]; then
    printf '%s' "$default_value"
  else
    printf '%s' "$option_value"
  fi
}

POPUP_KEY="$(get_tmux_option "@zeroshot-key" "Z")"
QUICK_KEY="$(get_tmux_option "@zeroshot-quick-key" "C-z")"
POPUP_WIDTH="$(get_tmux_option "@zeroshot-popup-width" "80%")"
POPUP_HEIGHT="$(get_tmux_option "@zeroshot-popup-height" "70%")"

tmux bind-key "$POPUP_KEY" display-popup -E -w "$POPUP_WIDTH" -h "$POPUP_HEIGHT" -T " Zero Shot " "$CURRENT_DIR/scripts/popup-rewrite.sh"
tmux bind-key "$QUICK_KEY" run-shell -b "$CURRENT_DIR/scripts/quick-rewrite.sh"
