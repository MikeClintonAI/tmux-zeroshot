<!-- zeroshot-brand-header:start -->
<div align="center">
  <a href="https://zeroshot.now">
    <img src="https://zeroshot.now/logo-512.png" alt="Zero Shot" width="88" height="88" />
  </a>
  <h1>tmux-zeroshot</h1>
  <p>
    <a href="https://zeroshot.now"><img src="https://api.zeroshot.now/badge/lenses.svg" alt="Zero Shot 996 Lenses" /></a>
    <a href="https://zeroshot.now/demo"><img src="https://img.shields.io/badge/Try_Live_Demo-zeroshot.now-00e5ff?style=flat&labelColor=0b0f17" alt="Try Live Demo" /></a>
    <a href="https://api.zeroshot.now/mcp"><img src="https://img.shields.io/badge/MCP-Streamable_HTTP-ff2bd6?style=flat&labelColor=0b0f17" alt="Zero Shot MCP" /></a>
  </p>
  <p>
    <a href="https://zeroshot.now"><strong>zeroshot.now</strong></a> ·
    <a href="https://zeroshot.now/demo">Live Demo</a> ·
    <a href="https://zeroshot.now/lenses">996 Lenses</a> ·
    <a href="https://zeroshot.now/setup">Setup</a> ·
    <a href="https://zeroshot.now/agents">MCP &amp; Agents</a>
  </p>
  <p>
    <a href="https://zeroshot.now">
      <img src="https://zeroshot.now/og-zeroshot.png" alt="Zero Shot — Transform text anywhere with one hotkey (Alt+Shift+Z)" width="760" />
    </a>
  </p>
</div>
<!-- zeroshot-brand-header:end -->

TPM-installable **Tmux plugin** for **[Zero Shot](https://zeroshot.now)** — press **`<prefix> Z`** to open a floating `tmux display-popup` powered by `zs suggest --json` + `fzf`, pick from **996 specialized lenses** (with AI-ranked suggestions at the top), and polish your Tmux paste buffer in place.

## Features

- **Floating `tmux display-popup`** (`<prefix> Z`) with `fzf` fuzzy search and live lens preview
- **Smart AI ranking first:** calls `zs suggest --json` on your paste buffer so the best-fitting lenses appear at the top with confidence percentages (`★ Suggested 82%`)
- **One-shot quick rewrite** (`<prefix> C-z`) using your default `@zeroshot-lens`
- **Syncs both Tmux paste buffer and OS clipboard** (`pbcopy` / `wl-copy` / `xclip`), with optional auto-paste
- **Auto-bootstraps `zs.mjs`** from `https://zeroshot.now/download/zs.mjs` (Node.js 18+) and supports **$0 offline Ollama mode**

## Install with TPM

Add to `~/.tmux.conf`:

```tmux
set -g @plugin 'MikeClintonAI/tmux-zeroshot'
```

Press `<prefix> I` to install via [TPM](https://github.com/tmux-plugins/tpm).

### Manual Install

```bash
git clone https://github.com/MikeClintonAI/tmux-zeroshot.git ~/.tmux/plugins/tmux-zeroshot
```

Add to `~/.tmux.conf`:

```tmux
run-shell ~/.tmux/plugins/tmux-zeroshot/zeroshot.tmux
```

## Usage

1. Copy any text in Tmux copy-mode (`<prefix> [`, select, copy).
2. Press **`<prefix> Z`** to open the floating Zero Shot popup, pick a suggested or searched lens, and press **Enter**.
3. Paste (`<prefix> ]`) — your Tmux paste buffer (and system clipboard) now holds the polished rewrite!

## Configuration (`~/.tmux.conf`)

```tmux
set -g @zeroshot-key 'Z'              # Interactive popup key (default: Z)
set -g @zeroshot-quick-key 'C-z'      # One-shot rewrite key (default: C-z)
set -g @zeroshot-lens 'polish'        # Default lens for quick rewrite
set -g @zeroshot-local 'off'          # Set 'on' for $0 local Ollama mode
set -g @zeroshot-model 'qwen2.5:7b'   # Optional Ollama model
set -g @zeroshot-popup-width '80%'    # Floating popup width
set -g @zeroshot-popup-height '70%'   # Floating popup height
set -g @zeroshot-auto-paste 'off'     # Set 'on' to paste directly into active pane
```

## Requirements

- Tmux >= 3.2 (for `display-popup`)
- Node.js >= 18 (or `zs` CLI installed via `brew install MikeClintonAI/tap/zs`)
- `fzf` (optional, falls back to numbered picker if absent)

## License

MIT — see [LICENSE](./LICENSE).
