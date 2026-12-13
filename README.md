# Nura Termux
<img width="720" height="1612" alt="14586" src="https://github.com/user-attachments/assets/989688a1-b9a6-4a13-9cc0-741686eefff3" />

## Tentang

Nura Termux adalah installer / build dasar untuk menjalankan Nura (PostmarketOS) dengan interface Phosh di dalam Termux Android tanpa memasang custom recovery/lk2nd.

Proyek ini khusus untuk pengujian di Termux + Termux:X11 pada Android root maupun non-root.

## Aplikasi Wajib

1. **Termux**
   https://f-droid.org/en/packages/com.termux/

2. **Termux:X11**
   https://github.com/termux/termux-x11/releases


 ## Persiapan di Termux
 
1. Update Termux
```bash
pkg update -y && pkg upgrade -y
```

2. Install x11-repo
```bash
pkg install -y x11-repo
pkg update -y
```
3. Install paket wajib lainnya
```bash
pkg install -y git proot-distro wget curl pulseaudio proot tar xz-utils termux-x11-nightly
```
## Instalasi Nura Termux
```bash
git clone https://github.com/ricoyp96/nura-termux.git
cd nura-termux
chmod +x nura-install.sh
./nura-install.sh
```

## Penggunaan
```bash
nura-phosh
```
secara otomatis akan dialihkan ke aplikasi Termux:X11 (pastikan sudah terinstall)

## Catatan penting:
* Nonaktifkan batasan proses turunan di opsi pengembang pada setelan Android.
* Pergi ke pengaturan/preference Termux:X11
   * pilih `native` pada Output > Display resolution mode.
   * aktifkan Fullscreen pada menu Output
   * pada Output > Screen orientation pilih `portrait`
   * pada Pointer > Touchscreen input mode pilih `Direct touch`.
   * nonaktifkan Show additional keyboard pada menu Keyboard.
 
## Uninstall Nura Termux
```bash
chmod +x nura-uninstall.sh
./nura-uninstall.sh
```

## Special Credits
* **[@Ivon852](https://github.com/Ivon852)** for inspiring me to start this project.
* Alpine Linux and Nura/PostmarketOS Team for base system
* Phosh/GNOME Team for Graphical UI and software packages
* Proot-distro developers who made this implementation possible
* Termux Team for CLI/X11 on Android
  





