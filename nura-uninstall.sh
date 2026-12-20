#!/data/data/com.termux/files/usr/bin/bash

echo "=================================================="
echo "  Nura OS / postmarketOS (Phosh) Uninstaller"
echo "=================================================="
echo ""
echo "PERINGATAN: Ini akan menghapus SEMUA data di dalam"
echo "kontainer Nura, termasuk file di /home/user"
echo ""
read -p "Yakin mau lanjut? Ketik y untuk hapus [y/N]: " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
  echo "Dibatalkan. Tidak ada yang dihapus."
  exit 0
fi

echo "[1/3] Menghentikan proses Phosh, Termux-X11, dan Audio..."
pkill -f "phoc" 2>/dev/null
pkill -f "phosh" 2>/dev/null
pkill -f "phosh-osk-stevia" 2>/dev/null
pkill -f "termux-x11" 2>/dev/null
pkill -f "pulseaudio" 2>/dev/null
pkill -f "virgl_test_server_android" 2>/dev/null
sleep 1

echo "[2/3] Menghapus kontainer Nura dari proot-distro..."
proot-distro remove nura

echo "[3/3] Menghapus perintah nura-phosh & membersihkan cache..."
rm -f $PREFIX/bin/nura-phosh
pkg clean -y 2>/dev/null || apt clean

echo "=================================================="
echo "  Selesai! kontainer Nura dan nura-phosh telah"
echo "  berhasil dihapus sepenuhnya dari Termux."
echo "=================================================="
