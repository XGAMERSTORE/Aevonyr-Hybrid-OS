#!/bin/bash
set -eu
root="$1"
install -d "$root/usr/local/bin" "$root/usr/share/applications"
cat > "$root/usr/local/bin/aevonyr-apk" <<'EOF'
#!/bin/bash
set -e
if ! command -v waydroid >/dev/null; then
  x-terminal-emulator -e aevonyr-compat-install android
  exit
fi
waydroid app install "$1"
EOF
cat > "$root/usr/local/bin/aevonyr-play" <<'EOF'
#!/bin/bash
if ! command -v waydroid >/dev/null; then
 exec x-terminal-emulator -e aevonyr-compat-install android
fi
exec waydroid app launch com.android.vending
EOF
cat > "$root/usr/local/bin/aevonyr-exe" <<'EOF'
#!/bin/bash
set -e
wine=/opt/aevonyr/wine/bin/wine64
[ -x "$wine" ] || wine=/opt/aevonyr/wine/bin/wine
if ! command -v box64 >/dev/null || [ ! -x "$wine" ]; then
 echo "Box64 and x86-64 Wine must be installed."
 exit 1
fi
case "$1" in
 *.msi|*.MSI) exec box64 "$wine" msiexec /i "$1";;
 *) exec box64 "$wine" "$1";;
esac
EOF
chmod 755 "$root/usr/local/bin/aevonyr-apk" "$root/usr/local/bin/aevonyr-play" "$root/usr/local/bin/aevonyr-exe"
cat > "$root/usr/share/applications/aevonyr-apk.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Android APK installer
Exec=aevonyr-apk %f
MimeType=application/vnd.android.package-archive;
Icon=system-software-install
Terminal=true
EOF
cat > "$root/usr/share/applications/aevonyr-exe.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Windows application
Exec=aevonyr-exe %f
MimeType=application/x-ms-dos-executable;application/x-msdownload;application/x-msi;
Icon=application-x-executable
Terminal=true
EOF
cat > "$root/usr/share/applications/aevonyr-Google-Play.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Google Play (Waydroid)
Exec=aevonyr-play
Icon=system-software-install
Terminal=false
EOF

install -d "$root/etc/xdg" "$root/usr/share/mime/packages"
cat > "$root/usr/share/applications/aevonyr-deb.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Aevonyr DEB instalátor
Exec=pkexec /usr/local/bin/aevonyr-deb %f
MimeType=application/vnd.debian.binary-package;application/x-deb;
Icon=system-software-install
Terminal=true
EOF
cat > "$root/usr/local/bin/aevonyr-deb" <<'EOF'
#!/bin/bash
set -eu
file=$(realpath -- "$1")
exec apt-get install -y -- "$file"
EOF
chmod 755 "$root/usr/local/bin/aevonyr-deb"
cat > "$root/etc/xdg/mimeapps.list" <<'EOF'
[Default Applications]
application/x-ms-dos-executable=aevonyr-exe.desktop;
application/x-msdownload=aevonyr-exe.desktop;
application/x-msi=aevonyr-exe.desktop;
application/vnd.microsoft.portable-executable=aevonyr-exe.desktop;
application/vnd.android.package-archive=aevonyr-apk.desktop;
application/vnd.debian.binary-package=aevonyr-deb.desktop;
application/x-deb=aevonyr-deb.desktop;
EOF
sed -i 's@application/x-msi;@application/x-msi;application/vnd.microsoft.portable-executable;@' "$root/usr/share/applications/aevonyr-exe.desktop"
