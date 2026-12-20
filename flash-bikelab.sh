#!/usr/bin/env bash
# Writes BikeLab.iso to a pendrive, then creates an ENCRYPTED persistence partition in the leftover space.
# usage: sudo ./flash-bikelab.sh BikeLab.iso /dev/sdX
set -euo pipefail
ISO=${1:?usage: sudo ./flash-bikelab.sh BikeLab.iso /dev/sdX}
DEV=${2:?usage: sudo ./flash-bikelab.sh BikeLab.iso /dev/sdX}
[ "$(id -u)" = 0 ] || { echo "Run with sudo"; exit 1; }
[ -f "$ISO" ] || { echo "ISO not found"; exit 1; }
[ -b "$DEV" ] || { echo "$DEV is not a disk"; exit 1; }
case "$DEV" in *[0-9]) [[ "$DEV" == *nvme* || "$DEV" == *mmcblk* ]] || { echo "Give the whole disk (e.g. /dev/sdb), not a partition."; exit 1; };; esac
name=$(basename "$DEV")
tran=$(lsblk -dno TRAN "$DEV" 2>/dev/null || true)
rem=$(cat "/sys/block/$name/removable" 2>/dev/null || echo 0)
if [ "$tran" != "usb" ] && [ "$rem" != "1" ]; then echo "Refusing: $DEV is not a USB/removable disk."; exit 1; fi
mps=$(lsblk -no MOUNTPOINTS "$DEV")
if grep -Eq '^(/|/boot|/boot/efi|/home)$' <<<"$mps"; then echo "Refusing: $DEV holds your running system."; exit 1; fi
echo; lsblk -o NAME,SIZE,MODEL,TRAN,MOUNTPOINTS "$DEV"
echo; echo "EVERYTHING on $DEV will be erased."
read -rp "Type ERASE to continue: " a; [ "$a" = ERASE ] || { echo "Cancelled."; exit 1; }
for p in $(lsblk -lnpo NAME "$DEV" | tail -n +2); do umount "$p" 2>/dev/null || true; done
dd if="$ISO" of="$DEV" bs=4M conv=fsync status=progress
sync; partprobe "$DEV"; sleep 2
isosz=$(stat -c %s "$ISO")
start=$(( (isosz/512/2048 + 2) * 2048 ))
echo "$start,+,L" | sfdisk --append "$DEV"
partprobe "$DEV"; sleep 3
PART=$(lsblk -lnpo NAME "$DEV" | tail -1)
echo "Creating encrypted persistence on $PART. Choose a STRONG passphrase and do not forget it."
cryptsetup luksFormat --type luks2 "$PART"
cryptsetup open "$PART" bikelab_persist
mkfs.ext4 -L persistence /dev/mapper/bikelab_persist
mkdir -p /mnt/bikelab_p; mount /dev/mapper/bikelab_persist /mnt/bikelab_p
echo "/ union" > /mnt/bikelab_p/persistence.conf
umount /mnt/bikelab_p; cryptsetup close bikelab_persist
sync
echo "Finished. Boot from this pendrive and enter the passphrase when asked."
