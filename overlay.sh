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

install -d "$root/usr/share/aevonyr" "$root/etc/xdg" "$root/usr/share/applications"
cat > "$root/usr/share/aevonyr/wallpaper.svg" <<'EOF'
<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080"><defs><linearGradient id="bg" x2="1" y2="1"><stop stop-color="#10152f"/><stop offset="1" stop-color="#532a89"/></linearGradient><linearGradient id="w"><stop stop-color="#35b7ff"/><stop offset="1" stop-color="#c250ff"/></linearGradient></defs><rect width="1920" height="1080" fill="url(#bg)"/><path d="M-100 850 Q450 100 960 680 T2020 180" fill="none" stroke="url(#w)" stroke-width="150" opacity=".22"/><path d="M-100 880 Q450 130 960 710 T2020 210" fill="none" stroke="url(#w)" stroke-width="4"/><path d="M960 310 L1060 490 960 445 860 490Z" fill="url(#w)"/><text x="960" y="580" text-anchor="middle" fill="white" font-family="sans-serif" font-size="80" letter-spacing="18">AEVONYR</text><text x="960" y="635" text-anchor="middle" fill="#c5b8ff" font-family="sans-serif" font-size="26" letter-spacing="12">HYBRID OS</text></svg>
EOF
cat > "$root/usr/local/bin/aevonyr-center" <<'EOF'
#!/usr/bin/python3
import tkinter as tk
import subprocess
from tkinter import filedialog
r=tk.Tk()
r.title("Aevonyr Centrum")
r.geometry("680x460")
r.configure(bg="#151b38")
def launch(args):
    try: subprocess.Popen(args)
    except OSError as e: status.config(text=str(e))
def choose(kind):
    p=filedialog.askopenfilename(filetypes=[("Aplikace",kind),("Vše","*")])
    if p: launch(["xdg-open",p])
tk.Label(r,text="Vítej v Aevonyr",font=("Sans",24,"bold"),bg="#151b38",fg="white").pack(pady=(22,4))
tk.Label(r,text="Tři platformy. Jeden systém.",bg="#151b38",fg="#c5b8ff").pack()
tiles=tk.Frame(r,bg="#151b38");tiles.pack(fill="x",padx=16,pady=18)
for name,ext,color in [("Windows","*.exe *.msi","#2257b8"),("Android","*.apk","#187b59"),("Linux","*.deb","#643ab1")]:
    tk.Button(tiles,text=name+"\n"+ext,command=lambda e=ext:choose(e),bg=color,fg="white",relief="flat",height=3).pack(side="left",expand=True,fill="x",padx=4)
grid=tk.Frame(r,bg="#151b38");grid.pack(fill="both",expand=True,padx=16)
for i,(name,args) in enumerate([("Soubory",["dolphin"]),("Steam",["xdg-open","https://store.steampowered.com"]),("Epic / Heroic",["flatpak","run","com.heroicgameslauncher.hgl"]),("Google Play",["waydroid","app","launch","com.android.vending"]),("Prohlížeč",["xdg-open","https://www.google.com"]),("Nastavení",["systemsettings"])]):
    tk.Button(grid,text=name,command=lambda a=args:launch(a),bg="#273154",fg="white",relief="flat",height=2).grid(row=i//2,column=i%2,sticky="ew",padx=4,pady=4)
grid.columnconfigure(0,weight=1);grid.columnconfigure(1,weight=1)
status=tk.Label(r,text="",bg="#151b38",fg="white",wraplength=620);status.pack()
r.mainloop()
EOF
chmod 755 "$root/usr/local/bin/aevonyr-center"
cat > "$root/usr/share/applications/aevonyr-center.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Aevonyr Centrum
Exec=/usr/local/bin/aevonyr-center
Icon=applications-other
Categories=Utility;
EOF
cat > "$root/usr/local/bin/aevonyr-panel" <<'EOF'
#!/bin/bash
command -v qdbus6 >/dev/null && q=qdbus6 || q=qdbus
"$q" org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript 'var p=panels(); for(var i=0;i<p.length;i++){p[i].location="bottom";p[i].height=48;} if(p.length===0){var a=new Panel;a.location="bottom";a.height=48;a.addWidget("org.kde.plasma.kickoff");a.addWidget("org.kde.plasma.icontasks");a.addWidget("org.kde.plasma.systemtray");a.addWidget("org.kde.plasma.digitalclock");}' 
EOF
chmod 755 "$root/usr/local/bin/aevonyr-panel"
sed -i '/touch "\$marker"/i /usr/local/bin/aevonyr-panel || true' "$root/usr/local/bin/aevonyr-first-login"

theme="$root/usr/share/plymouth/themes/aevonyr"
install -d "$theme" "$root/etc/plymouth"
cat > "$theme/aevonyr.plymouth" <<'EOF'
[Plymouth Theme]
Name=Aevonyr Hybrid OS
Description=Aevonyr startup and shutdown
ModuleName=script
[script]
ImageDir=/usr/share/plymouth/themes/aevonyr
ScriptFile=/usr/share/plymouth/themes/aevonyr/aevonyr.script
EOF
cat > "$theme/aevonyr.script" <<'EOF'
Window.SetBackgroundTopColor(0.06,0.08,0.19);
Window.SetBackgroundBottomColor(0.32,0.16,0.54);
logo = Image.Text("AEVONYR",1,1,1);
sprite = Sprite(logo);
sprite.SetPosition(Window.GetWidth()/2-logo.GetWidth()/2,Window.GetHeight()/2-40,1);
subtitle = Image.Text("HYBRID OS",0.78,0.72,1);
sub = Sprite(subtitle);
sub.SetPosition(Window.GetWidth()/2-subtitle.GetWidth()/2,Window.GetHeight()/2,1);
fun message_callback(text) {
  msg = Image.Text(text,1,1,1);
  ms = Sprite(msg);
  ms.SetPosition(Window.GetWidth()/2-msg.GetWidth()/2,Window.GetHeight()*0.8,2);
}
Plymouth.SetMessageFunction(message_callback);
EOF
cat > "$root/etc/plymouth/plymouthd.conf" <<'EOF'
[Daemon]
Theme=aevonyr
ShowDelay=0
EOF

# Preserve the default Plasma layout; an incomplete containment prevents panel creation.
rm -f "$root/etc/skel/.config/plasma-org.kde.plasma.desktop-appletsrc"
install -d "$root/etc/X11/xorg.conf.d" "$root/etc/xdg/labwc"
cat > "$root/etc/X11/xorg.conf.d/90-aevonyr-mouse.conf" <<'EOF'
Section "InputClass"
 Identifier "Aevonyr mouse"
 MatchIsPointer "on"
 Driver "libinput"
 Option "AccelSpeed" "0.65"
EndSection
EOF
cat > "$root/usr/local/bin/aevonyr-input" <<'EOF'
#!/bin/bash
q=$(command -v kwriteconfig6 || command -v kwriteconfig5) || exit 0
for dev in /sys/class/input/event*; do
 [ -r "$dev/device/id/vendor" ] || continue
 name=$(cat "$dev/device/name" 2>/dev/null) || continue
 udevadm info --query=property --name="/dev/input/${dev##*/}" | grep -q '^ID_INPUT_MOUSE=1$' || continue
 vendor=$(cat "$dev/device/id/vendor")
 product=$(cat "$dev/device/id/product")
 "$q" --file kcminputrc --group Libinput --group "$((16#$vendor))" --group "$((16#$product))" --group "$name" --key PointerAcceleration 0.65
done
EOF
chmod 755 "$root/usr/local/bin/aevonyr-input"
sed -i '/touch "\$marker"/i /usr/local/bin/aevonyr-input || true' "$root/usr/local/bin/aevonyr-first-login"
for cmdline in "$root/boot/firmware/cmdline.txt" "$root/boot/cmdline.txt"; do
 [ -f "$cmdline" ] || continue
 grep -qw splash "$cmdline" || sed -i '1s/$/ quiet splash plymouth.ignore-serial-consoles/' "$cmdline"
done

for cmdline in "$root/boot/firmware/cmdline.txt" "$root/boot/cmdline.txt"; do
 [ -f "$cmdline" ] || continue
 sed -i -E '1s/(^| )usbhid\.mousepoll=[^ ]+//g;1s/$/ usbhid.mousepoll=0/' "$cmdline"
done
