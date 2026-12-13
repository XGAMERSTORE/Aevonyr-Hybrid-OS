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
 echo "Box64 installed. Install a compatible x86-64 Wine distribution separately before launching EXE."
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
 *) echo "Usage: $0 windows|android"; exit 2;;
esac
