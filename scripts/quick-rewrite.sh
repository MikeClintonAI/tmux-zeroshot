#!/usr/bin/env bash
# Non-interactive one-shot rewrite of the tmux paste buffer using @zeroshot-lens.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=zs-bootstrap.sh
source "$SCRIPT_DIR/zs-bootstrap.sh"

LENS="$(get_tmux_opt "@zeroshot-lens" "polish")"
TMUX_ZS_FORCE_LENS="$LENS" exec "$SCRIPT_DIR/popup-rewrite.sh"
