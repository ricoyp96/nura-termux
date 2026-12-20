#!/data/data/com.termux/files/usr/bin/bash

proot-distro login nura --shared-tmp -- /bin/sh -c '

USER_HOME=$(getent passwd user | cut -d: -f6)
echo "User HOME: $USER_HOME"

echo "[1/3] Membuat shutdown.sh..."
sleep 1
cat > $USER_HOME/shutdown.sh << "SHUTDOWN_EOF"
#!/bin/sh
pkill -9 phosh
pkill -9 phoc
pkill -9 dbus-daemon
SHUTDOWN_EOF
chmod +x $USER_HOME/shutdown.sh

echo "[2/3] Membuat tombol pintasan Shutdown..."
sleep 1
mkdir -p $USER_HOME/.local/share/applications
cat > $USER_HOME/.local/share/applications/shutdown.desktop << DESKTOP_EOF
[Desktop Entry]
Name=Shutdown
Exec=$USER_HOME/shutdown.sh
Icon=system-shutdown
Type=Application
Categories=System;
Terminal=false
DESKTOP_EOF

echo "[3/3] Memberikan ijin..."
sleep 1
chown user:user $USER_HOME/shutdown.sh
chown user:user $USER_HOME/.local/share/applications/shutdown.desktop
'

echo  "=====================================================	"
echo -e "\e[92m  Selesai! ketik perintah nura-phosh di Termux	"
echo -e "  Bisa juga dijalankan diluar folder			"
echo -e "  Nanti di Overview phosh ada app Shutdown\e[0m	"
echo  "=====================================================	"
