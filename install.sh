#!/bin/sh
# Installs Calculator for the current user, without administrator rights. "./install.sh --remove" takes it away again.
set -eu
cd "$(dirname "$0")"
program="$HOME/.local/opt/calculator/Calculator.AppImage"
entry="${XDG_DATA_HOME:-$HOME/.local/share}/applications/calculator-steps.desktop"

if [ "${1:-}" = --remove ]; then
  rm -f "$program" "$HOME/.local/opt/calculator/calculator.png" "$entry"
  rmdir "$HOME/.local/opt/calculator" 2>/dev/null || true
  echo "Calculator was removed. Its history is still in ${XDG_DATA_HOME:-$HOME/.local/share}/Calculator."
  exit 0
fi

glibc=$(getconf GNU_LIBC_VERSION 2>/dev/null | cut -d' ' -f2)
if [ "$(uname -m)" != x86_64 ] || [ -z "$glibc" ] || [ "$(printf '2.35\n%s\n' "$glibc" | sort -V | head -1)" != 2.35 ]; then
  echo "This system is too old or not supported: Calculator needs 64-bit Linux with glibc 2.35 or newer," >&2
  echo "for example Ubuntu 22.04, Linux Mint 21 or Debian 12. Found: $(uname -m), glibc ${glibc:-unknown}." >&2
  exit 1
fi

mkdir -p "$(dirname "$program")" "$(dirname "$entry")"
cat Calculator.AppImage.part* > "$program.new"
expected=$(cut -d' ' -f1 Calculator.AppImage.sha256)
actual=$(sha256sum "$program.new" | cut -d' ' -f1)
if [ "$expected" != "$actual" ]; then
  rm -f "$program.new"
  echo "The files are damaged or incomplete. Download them again." >&2
  exit 1
fi
mv "$program.new" "$program"
chmod +x "$program"
cp calculator.png "$HOME/.local/opt/calculator/calculator.png"
cat > "$entry" <<D
[Desktop Entry]
Type=Application
Name=Calculator
Comment=Scientific calculator with explained steps
Exec="$program"
Icon=$HOME/.local/opt/calculator/calculator.png
Categories=Education;Math;
Terminal=false
D
echo "Installed. Start Calculator from the menu, or run $program"
