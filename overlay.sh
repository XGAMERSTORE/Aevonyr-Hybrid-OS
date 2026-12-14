#!/bin/bash
set -eu
root="$1"
install -d "$root/usr/share/aevonyr" "$root/usr/local/bin" "$root/etc/xdg/autostart" "$root/usr/share/applications"
cat > "$root/usr/share/aevonyr/wallpaper.svg" <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080"><defs><linearGradient id="g" x2="1" y2="1"><stop stop-color="#101b3c"/><stop offset="1" stop-color="#532a89"/></linearGradient></defs><rect width="1920" height="1080" fill="url(#g)"/><path d="M-100 1000 Q600 -400 1300 500 T2000 200" fill="none" stroke="#7186e9" stroke-width="150" opacity=".5"/><text x="960" y="540" text-anchor="middle" fill="white" font-family="sans-serif" font-size="80" letter-spacing="18">AEVONYR</text></svg>
EOF
for item in 'Steam|https://store.steampowered.com/|applications-games' 'Epic Games|https://store.epicgames.com/|applications-games' 'Google Play|https://play.google.com/store|system-software-install'; do
 IFS='|' read -r name url icon <<< "$item"
 slug=$(echo "$name" | tr ' ' '-')
 cat > "$root/usr/share/applications/aevonyr-$slug.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=$name (web)
Exec=xdg-open $url
Icon=$icon
Categories=Game;
Terminal=false
EOF
done
cat > "$root/usr/local/bin/aevonyr-mouse-check" <<'EOF'
#!/bin/bash
lsusb
sudo libinput list-devices
EOF
chmod 755 "$root/usr/local/bin/aevonyr-mouse-check"
cat > "$root/usr/local/bin/aevonyr-first-login" <<'EOF'
#!/bin/bash
set -eu
marker="$HOME/.config/aevonyr-initialized"
[ ! -e "$marker" ] || exit 0
mkdir -p "$HOME/.config"
desktop=$(xdg-user-dir DESKTOP)
mkdir -p "$desktop"
cp /usr/share/applications/aevonyr-*.desktop "$desktop/"
chmod +x "$desktop"/aevonyr-*.desktop
if command -v plasma-apply-wallpaperimage >/dev/null; then
 plasma-apply-wallpaperimage /usr/share/aevonyr/wallpaper.svg || true
fi
if command -v plasma-apply-colorscheme >/dev/null; then
 plasma-apply-colorscheme BreezeDark || true
fi
if command -v kwriteconfig6 >/dev/null; then
 kwriteconfig6 --file kdeglobals --group General --key AccentColor "120,105,240"
elif command -v kwriteconfig5 >/dev/null; then
 kwriteconfig5 --file kdeglobals --group General --key AccentColor "120,105,240"
fi
touch "$marker"
EOF
chmod 755 "$root/usr/local/bin/aevonyr-first-login"
cat > "$root/etc/xdg/autostart/aevonyr.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Aevonyr setup
Exec=/usr/local/bin/aevonyr-first-login
EOF

install -d "$root/etc/sddm.conf.d" "$root/etc/skel/.config" "$root/usr/share/plasma/look-and-feel/org.aevonyr.desktop/contents/layouts"
cat > "$root/etc/sddm.conf.d/90-aevonyr.conf" <<'EOF'
[Theme]
Current=breeze
[Autologin]
Session=plasma.desktop
EOF
cat > "$root/etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc" <<'EOF'
[Containments][1]
plugin=org.kde.plasma.folder
wallpaperplugin=org.kde.image
[Containments][1][Wallpaper][org.kde.image][General]
Image=file:///usr/share/aevonyr/wallpaper.svg
EOF
cat > "$root/usr/local/bin/aevonyr-spi-display" <<'EOF'
#!/bin/bash
set -eu
cfg=/boot/firmware/config.txt
[ -f "$cfg" ] || cfg=/boot/config.txt
case "${1:-}" in
 enable)
  test -f "$(dirname "$cfg")/overlays/waveshare35b-v2.dtbo" || { echo "Overlay unavailable"; exit 1; }
  cp -n "$cfg" "$cfg.aevonyr-backup"
  if ! grep -q '^# AEVONYR SPI BEGIN' "$cfg"; then
   printf '\n[all]\n# AEVONYR SPI BEGIN\ndtparam=spi=on\ndtoverlay=waveshare35b-v2\n# AEVONYR SPI END\n' >> "$cfg"
  fi
  ;;
 disable) sed -i '/^# AEVONYR SPI BEGIN$/,/^# AEVONYR SPI END$/d' "$cfg";;
 *) echo "Use only for compatible Waveshare 3.5 B V2 GPIO displays: sudo aevonyr-spi-display enable|disable"; exit 2;;
esac
echo "Reboot required."
EOF
chmod 755 "$root/usr/local/bin/aevonyr-spi-display"
