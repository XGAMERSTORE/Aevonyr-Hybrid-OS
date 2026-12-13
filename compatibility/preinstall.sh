#!/bin/bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
aevonyr-compat-install windows
apt-get update
apt-get install -y curl ca-certificates flatpak
tmp=$(mktemp)
curl --fail --location https://repo.waydro.id -o "$tmp"
bash "$tmp"
rm -f "$tmp"
apt-get install -y waydroid
systemctl enable waydroid-container
flatpak remote-add --system --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --system -y flathub com.heroicgameslauncher.hgl
install -d /etc/systemd/system
cat > /etc/systemd/system/aevonyr-android-init.service <<'EOF'
[Unit]
Description=Initialize Android with Google Apps
Wants=network-online.target
After=network-online.target
ConditionPathExists=!/var/lib/waydroid/waydroid.cfg
[Service]
Type=oneshot
ExecStart=/usr/bin/waydroid init -s GAPPS
ExecStartPost=/usr/bin/systemctl restart waydroid-container
[Install]
WantedBy=multi-user.target
EOF
systemctl enable aevonyr-android-init.service
