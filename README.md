# Nura Termux

<img width="720" height="1612" alt="14933" src="https://github.com/user-attachments/assets/32536c89-e495-43fe-84a5-7aa3d222afb8" />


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
pkg install -y git proot-distro pulseaudio termux-x11-nightly virglrenderer-android
```
## Instalasi Nura Termux
```bash
git clone https://github.com/ricoyp96/nura-termux.git
cd nura-termux
chmod +x nura-install.sh
./nura-install.sh
```

## Penggunaan
Pada Termux, jalankan perintah:
```bash
nura-phosh
```
secara otomatis akan dialihkan ke aplikasi Termux:X11 (pastikan sudah terinstall).
Untuk menggunakan gpu acceleration cukup gunakan perintah berikut pada Console:
```bash
gpu <package name>
```
contoh:
```bash
gpu glxgears -info | head -n 2
```
## Catatan penting:
* Nonaktifkan batasan proses turunan di opsi pengembang pada setelan Android.
* Nonaktifkan battery saver/battery restriction pada aplikasi Termux dan Termux:X11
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
  





