#!/bin/bash
set -euo pipefail
[ "$(uname -m)" = aarch64 ] || { echo "ARM64 required"; exit 1; }
case "${1:-}" in
 windows)
 sudo apt-get update
 sudo apt-get install -y git cmake build-essential wget
 tmp=$(mktemp -d)
 trap 'rm -rf "$tmp"' EXIT
 git clone --depth 1 https://github.com/ptitSeb/box64.git "$tmp/box64"
 cmake -S "$tmp/box64" -B "$tmp/build" -DRPI4ARM64=1 -DCMAKE_BUILD_TYPE=Release
 cmake --build "$tmp/build" -j2
 sudo cmake --install "$tmp/build"
 sudo apt-get install -y python3 ca-certificates
 python3 - "$tmp" <<'PY'
import json, urllib.request, sys
url="https://api.github.com/repos/Kron4ek/Wine-Builds/releases/latest"
with urllib.request.urlopen(url) as r:
 data=json.load(r)
assets=[a for a in data["assets"] if a["name"].endswith("-amd64.tar.xz") and "staging" not in a["name"]]
if not assets:
 raise SystemExit("No compatible Wine archive found")
urllib.request.urlretrieve(assets[0]["browser_download_url"],sys.argv[1]+"/wine.tar.xz")
PY
 sudo mkdir -p /opt/aevonyr/wine
 sudo tar -xJf "$tmp/wine.tar.xz" --strip-components=1 -C /opt/aevonyr/wine
 echo "Wine installed; runtime compatibility still needs testing."
 ;;
 games)
 sudo apt-get update
 sudo apt-get install -y flatpak
 flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
 flatpak install --user -y flathub com.heroicgameslauncher.hgl
 ;;
 android)
 sudo apt-get update
 sudo apt-get install -y curl ca-certificates
 tmp=$(mktemp)
 trap 'rm -f "$tmp"' EXIT
 curl --fail --location https://repo.waydro.id -o "$tmp"
 echo "Review the official Waydroid repository setup script before running it."
 less "$tmp"
 read -r -p "Run repository setup? [y/N] " answer
 [ "$answer" = y ] || exit 1
 sudo bash "$tmp"
 sudo apt-get install -y waydroid
 sudo waydroid init -s GAPPS
 sudo systemctl enable --now waydroid-container
 echo "Use a Wayland session. Binder support and graphics must be verified on your Pi."
 ;;
 *) echo "Usage: $0 windows|android|games"; exit 2;;
esac
