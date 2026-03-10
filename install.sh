#!/bin/bash
set -e

echo "==> Installing clipboard image paste for Claude Code in Coder (VS Code Remote SSH)"
echo ""

# 1. Install pngpaste (macOS clipboard image reader)
if command -v pngpaste &>/dev/null; then
  echo "[✓] pngpaste already installed"
else
  echo "[*] Installing pngpaste..."
  brew install pngpaste
  echo "[✓] pngpaste installed"
fi

# 2. Install Claudeboard VS Code extension
if code --list-extensions 2>/dev/null | grep -q "dkodr.claudeboard"; then
  echo "[✓] Claudeboard extension already installed"
else
  echo "[*] Installing Claudeboard extension..."
  code --install-extension dkodr.claudeboard
  echo "[✓] Claudeboard extension installed"
fi

# 3. Patch the extension: fix activation event and keybinding for Coder
EXT_DIR=$(find ~/.vscode/extensions -maxdepth 1 -name "dkodr.claudeboard-*" -type d | head -1)

if [ -z "$EXT_DIR" ]; then
  echo "[!] Could not find Claudeboard extension directory. Try restarting VS Code and re-running."
  exit 1
fi

PKG="$EXT_DIR/package.json"

if grep -q '"onFileSystem:vscode-remote"' "$PKG"; then
  echo "[*] Patching activation event (Coder compatibility)..."
  sed -i '' 's/"onFileSystem:vscode-remote"/"*"/' "$PKG"
  echo "[✓] Activation event patched"
else
  echo "[✓] Activation event already patched"
fi

if grep -q '"key": "ctrl+alt+v"' "$PKG"; then
  echo "[*] Patching keybinding to Cmd+Shift+V..."
  python3 -c "
import json, sys

with open('$PKG', 'r') as f:
    pkg = json.load(f)

for kb in pkg.get('contributes', {}).get('keybindings', []):
    kb['key'] = 'cmd+shift+v'
    kb['mac'] = 'cmd+shift+v'

with open('$PKG', 'w') as f:
    json.dump(pkg, f, indent='\t')
"
  echo "[✓] Keybinding set to Cmd+Shift+V"
else
  echo "[✓] Keybinding already patched"
fi

echo ""
echo "==> Done! Reload your VS Code window (Cmd+Shift+P → 'Developer: Reload Window')."
echo ""
echo "Usage: Cmd+Shift+4 to screenshot → Cmd+Shift+V in Coder terminal to paste."
