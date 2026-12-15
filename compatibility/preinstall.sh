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

# Steam Linux bootstrap; client updates on first launch.
apt-get install -y libgl1-mesa-dri mesa-vulkan-drivers libgl1 libegl1 libx11-6 libxrandr2 libxi6 libxcursor1 libpulse0 libasound2t64 xz-utils
install -d /opt/aevonyr/steam
curl --fail --location --retry 3 https://repo.steampowered.com/steam/archive/stable/steam_latest.deb -o /tmp/aevonyr-steam.deb
dpkg-deb -x /tmp/aevonyr-steam.deb /opt/aevonyr/steam
rm -f /tmp/aevonyr-steam.deb
cat > /usr/local/bin/aevonyr-steam <<'EOF'
#!/bin/bash
set -eu
export BOX64_LOG=1
export STEAM_RUNTIME=1
export PATH="/usr/local/bin:$PATH"
exec /opt/aevonyr/steam/usr/bin/steam "$@"
EOF
chmod 755 /usr/local/bin/aevonyr-steam
cat > /usr/share/applications/aevonyr-Steam.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Steam
Exec=aevonyr-steam
Icon=steam
Categories=Game;
Terminal=true
EOF
sed -i 's@\["xdg-open","https://store.steampowered.com"\]@["aevonyr-steam"]@' /usr/local/bin/aevonyr-center
