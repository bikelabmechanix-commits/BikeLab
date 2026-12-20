#!/usr/bin/env bash
# Builds BikeLab.iso. Run on Debian 12 / Ubuntu / Kali with internet, as root, ~15 GB free.
set -euo pipefail
[ "$(id -u)" = 0 ] || { echo "Run: sudo ./build.sh"; exit 1; }
HERE=$(cd "$(dirname "$0")" && pwd)
apt-get update
apt-get install -y live-build debootstrap xorriso squashfs-tools debian-archive-keyring
rm -rf "$HERE/build"; mkdir "$HERE/build"; cd "$HERE/build"
lb config \
  --distribution bookworm --architectures amd64 \
  --binary-images iso-hybrid --bootloaders "syslinux,grub-efi" \
  --debian-installer none --firmware-chroot true \
  --archive-areas "main contrib non-free non-free-firmware" \
  --apt-recommends false \
  --iso-application BikeLab --iso-volume BikeLab --image-name BikeLab \
  --bootappend-live "boot=live components quiet splash persistence persistence-encryption=luks username=bike hostname=bikelab locales=en_US.UTF-8"
cp -a "$HERE/config/." config/
lb build 2>&1 | tee "$HERE/build.log"
ISO=$(ls -1 *.iso | head -1)
mv "$ISO" "$HERE/BikeLab.iso"
( cd "$HERE" && sha256sum BikeLab.iso | tee BikeLab.iso.sha256 )
echo "Done: $HERE/BikeLab.iso"
