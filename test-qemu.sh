#!/usr/bin/env bash
# Boots the ISO in a virtual machine to check it starts, BEFORE you trust it. usage: ./test-qemu.sh BikeLab.iso
ISO=${1:?usage: ./test-qemu.sh BikeLab.iso}
command -v qemu-system-x86_64 >/dev/null || { echo "sudo apt install qemu-system-x86 ovmf"; exit 1; }
echo "Test 1/2: legacy BIOS boot"
qemu-system-x86_64 -m 4096 -enable-kvm -cdrom "$ISO" -boot d
echo "Test 2/2: UEFI boot"
qemu-system-x86_64 -m 4096 -enable-kvm -cdrom "$ISO" -boot d -bios /usr/share/ovmf/OVMF.fd
