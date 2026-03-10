#!/bin/bash
set -e

echo "==> Removing clipboard image paste setup"

code --uninstall-extension dkodr.claudeboard 2>/dev/null && echo "[✓] Claudeboard extension removed" || echo "[✓] Extension not installed"
brew uninstall pngpaste 2>/dev/null && echo "[✓] pngpaste removed" || echo "[✓] pngpaste not installed"

echo "==> Done. Reload VS Code."
