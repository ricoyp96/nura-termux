#!/data/data/com.termux/files/usr/bin/bash

echo "=================================================="
echo "  Nura OS / postmarketOS (Phosh) Installer"
echo "=================================================="

ANDROID_TZ=$(getprop persist.sys.timezone)
ANDROID_TZ=${ANDROID_TZ:-Asia/Jakarta}

echo "[1/4] Menginstal pondasi Alpine Linux melalui proot-distro..."
proot-distro install alpine

echo "[2/4] Mengkonversi ke postmarketOS dan memasang Phosh + OpenGL..."
proot-distro rename alpine nura
proot-distro login nura --shared-tmp --env "TARGET_TZ=$ANDROID_TZ" -- /bin/sh -c '
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

# 1. Simpan PATH bersih & alias gpu untuk login shell (root & user)
cat << PROFILE_EOF > /etc/profile
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export CHARSET=UTF-8
export LANG=C.UTF-8
export TZ=$TARGET_TZ
alias gpu="LIBGL_ALWAYS_SOFTWARE= GALLIUM_DRIVER=virpipe MESA_GL_VERSION_OVERRIDE=4.0COMPAT"
PROFILE_EOF

M_NURA="mirror.nura.eco/postmarketos"
M_ALP="dl-cdn.alpinelinux.org/alpine/edge"

printf "https://%s/main\nhttps://%s/main\nhttps://%s/community\n" \
  "$M_NURA" "$M_ALP" "$M_ALP" > /etc/apk/repositories

apk add -u --allow-untrusted postmarketos-keys
apk update && apk upgrade
apk add --no-cache --no-scripts postmarketos-base

apk add --no-cache \
  phosh phoc wlr-randr \
  stevia phosh-mobile-settings \
  gnome-control-center \
  librsvg font-noto \
  postmarketos-base-mesa mesa-demos \
  dbus dconf glib-dev kgx \
  gnome-backgrounds xdg-desktop-portal-phosh \
  bash curl tzdata

cp "/usr/share/zoneinfo/$TARGET_TZ" /etc/localtime
echo "$TARGET_TZ" > /etc/timezone

if [ -f /usr/bin/bwrap ] && [ ! -f /usr/bin/bwrap.real ]; then
  mv /usr/bin/bwrap /usr/bin/bwrap.real
fi

cat << "INNER_EOF" > /usr/bin/bwrap
#!/bin/sh
while [ $# -gt 0 ]; do
  case "$1" in
    /usr/libexec/*|/usr/bin/*|/bin/*)
      exec "$@"
      ;;
    *)
      shift 1
      ;;
  esac
done
INNER_EOF

chmod +x /usr/bin/bwrap

# Kunci versi postmarketos-base & bubblewrap agar aman saat apk upgrade
PM_VER=$(apk info -e -v postmarketos-base | sed "s/postmarketos-base-//")
BW_VER=$(apk info -e -v bubblewrap | sed "s/bubblewrap-//")
[ -n "$PM_VER" ] && apk add "postmarketos-base=$PM_VER"
[ -n "$BW_VER" ] && apk add "bubblewrap=$BW_VER" 
gdk-pixbuf-query-loaders --update-cache 2>/dev/null || true
glib-compile-schemas /usr/share/glib-2.0/schemas 2>/dev/null || true
update-desktop-database 2>/dev/null || true

if ! id "user" >/dev/null 2>&1; then
    adduser -D user
    addgroup user wheel
    addgroup user video
    addgroup user audio
    echo "user ALL=(ALL) NOPASSWD: ALL" >> /etc/sudoers
fi

# 2. Simpan PATH bersih & alias gpu khusus user agar Console (kgx) membacanya
cp /etc/profile /home/user/.profile
cp /etc/profile /home/user/.bashrc
chown user:user /home/user/.profile /home/user/.bashrc

mkdir -p /home/user/.local/share/applications
for app in org.gnome.Settings gnome-control-center org.gnome.MalcontentControl; do
  if [ -f "/usr/share/applications/${app}.desktop" ]; then
    cp "/usr/share/applications/${app}.desktop" /home/user/.local/share/applications/
    sed -i "/\[Desktop Entry\]/a NoDisplay=true" "/home/user/.local/share/applications/${app}.desktop"
  fi
done
chown -R user:user /home/user/.local

# 3. Jalankan Phosh dengan rendering hybrid (UI stabil via pixman/cairo, aplikasi 3D via gpu alias)
cat << "INNER_EOF" > /usr/local/bin/start-phosh
#!/bin/sh
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/libexec
export DISPLAY=:0
export XDG_RUNTIME_DIR=/tmp/runtime-user

mkdir -p /run/dbus /var/run/dbus
chmod 777 /run/dbus /var/run/dbus
rm -f /run/dbus/pid /run/dbus/system_bus_socket
dbus-daemon --system --nopidfile --fork

rm -rf $XDG_RUNTIME_DIR
mkdir -p $XDG_RUNTIME_DIR
chmod 700 $XDG_RUNTIME_DIR
chown user:user $XDG_RUNTIME_DIR

PHOSH_BIN=$(command -v phosh || echo "/usr/libexec/phosh")

sudo -u user env -i \
  HOME=/home/user \
  USER=user \
  LOGNAME=user \
  SHELL=/bin/sh \
  ENV=/home/user/.profile \
  TZ=$(cat /etc/timezone 2>/dev/null || echo Asia/Jakarta) \
  PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/libexec \
  DISPLAY=:0 \
  XDG_RUNTIME_DIR=/tmp/runtime-user \
  DBUS_SYSTEM_BUS_ADDRESS=unix:path=/run/dbus/system_bus_socket \
  WLR_BACKENDS=x11 \
  WLR_X11_OUTPUTS=1 \
  WLR_RENDERER=pixman \
  LIBGL_ALWAYS_SOFTWARE=1 \
  GSK_RENDERER=cairo \
  PULSE_SERVER=127.0.0.1 \
  XDG_CURRENT_DESKTOP=Phosh:GNOME \
  dbus-run-session sh -c "
    gsettings set org.gnome.desktop.background picture-options 'zoom'
    gsettings set org.gnome.desktop.screensaver picture-options 'zoom'
    gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true
    (
      sleep 3
      export WAYLAND_DISPLAY=wayland-0
      wlr-randr --output X11-1 --custom-mode 720x1520 --scale 1.5
      phosh-osk-stevia &
    ) &
    exec phoc -E $PHOSH_BIN
  "
INNER_EOF

chmod +x /usr/local/bin/start-phosh
'
while true; do
  clear
  echo "[3/4] Set Passcode / Kunci Layar Phosh"
  echo -n "Buat passcode baru: "
  stty -echo
  read PASS1 < /dev/tty
  stty echo
  echo ""
  echo -n "Ulangi passcode: "
  stty -echo
  read PASS2 < /dev/tty
  stty echo
  echo ""

  if [ -z "$PASS1" ]; then
    echo "Passcode tidak boleh kosong!"
    sleep 2
    continue
  fi

  if [ "$PASS1" = "$PASS2" ]; then
    echo "user:$PASS1" | proot-distro login nura -- chpasswd
    clear
    echo "Passcode berhasil dibuat!"
    break
  else
    echo "Passcode tidak cocok, mohon ulangi!"
    sleep 2
  fi
done

echo "[4/4] Membuat perintah peluncur nura-phosh di Termux..."
cat << 'INNER_EOF' > $PREFIX/bin/nura-phosh
#!/data/data/com.termux/files/usr/bin/bash
echo "Membersihkan sesi lama..."
pkill -f "termux-x11" 2>/dev/null
pkill -f "virgl_test_server_android" 2>/dev/null

echo "Memulai server Audio, VirGL OpenGL & Termux-X11..."
pulseaudio --start --load="module-native-protocol-tcp auth-ip-acl=127.0.0.1 auth-anonymous=1" --exit-idle-time=-1 >/dev/null 2>&1
virgl_test_server_android >/dev/null 2>&1 &
termux-x11 :0 >/dev/null 2>&1 &
sleep 1

echo "Membuka aplikasi Termux-X11..."
am start --user 0 -n com.termux.x11/com.termux.x11.MainActivity >/dev/null 2>&1
sleep 1

echo "Masuk ke Nura / postmarketOS (Phosh)..."
proot-distro login nura --shared-tmp -- /usr/local/bin/start-phosh

echo "Mematikan server..."
pkill -f "virgl_test_server_android" 2>/dev/null
pulseaudio --kill 2>/dev/null
pkill -f "termux-x11" 2>/dev/null
INNER_EOF

chmod +x $PREFIX/bin/nura-phosh


echo ""
echo "=================================================="
echo "  Instalasi Nura OS / postmarketOS selesai!"
echo "=================================================="
echo ""

# Cek dulu, file nura-shutdown.sh-nya ada nggak
if [ ! -f "./nura-shutdown.sh" ]; then
  echo -e "\e[31m  File nura-shutdown.sh tidak ditemukan!"
  echo -e "  Tombol Shutdown tidak dapat dipasang.\e[0m"
  echo ""
  echo "  Jalankan command:"
  echo "    git pull"
  echo "  Atau download ulang repo-nya, lalu jalankan:"
  echo "    ./nura-shutdown.sh"
  echo ""
else
  read -p "  Mau pasang tombol Shutdown sekarang? [y/n]: " PASANG
  if [ "$PASANG" = "y" ] || [ "$PASANG" = "Y" ]; then
    chmod +x ./nura-shutdown.sh
    ./nura-shutdown.sh
  fi
fi
