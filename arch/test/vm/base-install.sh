#!/bin/bash
# Runs inside the Arch ISO (as cloud-init user data) and installs a minimal Arch system:
# LUKS + Btrfs subvolumes + systemd-boot, like a fresh archinstall. Test VM only: the disk
# unlocks itself with a key stored in the initramfs, and sudo needs no password.
exec >/dev/ttyS0 2>&1
set -euxo pipefail
trap 'echo XTM_BASE_FAILED; sync; poweroff -f' ERR

DISK=/dev/vda
SSH_KEY="@SSH_KEY@"

until systemctl is-active --quiet pacman-init.service; do sleep 1; done
echo 'Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch' >/etc/pacman.d/mirrorlist

sgdisk --zap-all --new=1:0:+1G --typecode=1:ef00 --new=2:0:0 --typecode=2:8309 "$DISK"
udevadm settle
mkfs.fat -F32 "${DISK}1"

install -d -m 700 /run/xtm
head -c 64 /dev/urandom >/run/xtm/root.key
cryptsetup luksFormat --batch-mode --pbkdf-memory 65536 --key-file /run/xtm/root.key "${DISK}2"
printf 'test' | cryptsetup luksAddKey --batch-mode --pbkdf-memory 65536 --key-file /run/xtm/root.key "${DISK}2" -
cryptsetup open --key-file /run/xtm/root.key "${DISK}2" root

mkfs.btrfs /dev/mapper/root
mount /dev/mapper/root /mnt
for sub in @ @home @log @pkg; do btrfs subvolume create "/mnt/${sub}"; done
umount /mnt
mount -o subvol=@,compress=zstd /dev/mapper/root /mnt
mount --mkdir -o subvol=@home,compress=zstd /dev/mapper/root /mnt/home
mount --mkdir -o subvol=@log,compress=zstd /dev/mapper/root /mnt/var/log
mount --mkdir -o subvol=@pkg,compress=zstd /dev/mapper/root /mnt/var/cache/pacman/pkg
mount --mkdir "${DISK}1" /mnt/boot

pacstrap -K /mnt base linux btrfs-progs cryptsetup sudo openssh networkmanager
genfstab -U /mnt >>/mnt/etc/fstab

install -D -m 600 /run/xtm/root.key /mnt/etc/cryptsetup-keys.d/root.key
cat >/mnt/etc/mkinitcpio.conf <<'EOF'
MODULES=()
BINARIES=()
FILES=(/etc/cryptsetup-keys.d/root.key)
HOOKS=(base systemd autodetect modconf kms keyboard sd-vconsole block sd-encrypt filesystems fsck)
EOF

echo xtm-test >/mnt/etc/hostname
echo 'en_US.UTF-8 UTF-8' >/mnt/etc/locale.gen
echo 'LANG=en_US.UTF-8' >/mnt/etc/locale.conf
echo 'KEYMAP=us' >/mnt/etc/vconsole.conf
echo '%wheel ALL=(ALL:ALL) NOPASSWD: ALL' >/mnt/etc/sudoers.d/10-test
chmod 440 /mnt/etc/sudoers.d/10-test

luks_uuid="$(blkid -s UUID -o value "${DISK}2")"
arch-chroot /mnt /bin/bash -euxo pipefail <<EOF
locale-gen
useradd -m -G wheel tester
echo 'tester:test' | chpasswd
install -d -m 700 -o tester -g tester /home/tester/.ssh
echo '${SSH_KEY}' >/home/tester/.ssh/authorized_keys
chown tester:tester /home/tester/.ssh/authorized_keys
chmod 600 /home/tester/.ssh/authorized_keys
systemctl enable NetworkManager.service sshd.service
mkinitcpio -P
bootctl install --no-variables
EOF

cat >/mnt/boot/loader/loader.conf <<'EOF'
default arch.conf
timeout 0
EOF
cat >/mnt/boot/loader/entries/arch.conf <<EOF
title   Arch Linux
linux   /vmlinuz-linux
initrd  /initramfs-linux.img
options rd.luks.name=${luks_uuid}=root root=/dev/mapper/root rootflags=subvol=@ rw console=tty0 console=ttyS0,115200
EOF

umount -R /mnt
cryptsetup close root
echo XTM_BASE_OK
sync
poweroff -f
