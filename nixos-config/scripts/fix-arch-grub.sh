#!/bin/sh
# Переделывает меню GRUB у Arch (его прошивка грузит первым, Boot0000):
#   NixOS  ->  родной grub.cfg NixOS на ESP (все поколения)
#   Arch   ->  chainload UKI /EFI/Linux/arch-linux.efi
#   Debian ->  os-prober
set -eu

P1=/mnt/p1
ESP_UUID=D6CC-BD62
NIXOS_ROOT_UUID=33804389-c8c8-442d-a98d-e7740d20c919

# 1) Arch смонтирован read-only — перемонтируем
mount -o remount,rw "$P1"

# 2) /etc/default/grub
cp -a "$P1/etc/default/grub" "$P1/etc/default/grub.bak.$(date +%Y%m%d-%H%M%S)"

# os-prober больше не делает хрупкую запись NixOS (она ссылалась на копии
# в /boot/kernels, которые NixOS удаляет при следующей смене ядра).
if ! grep -q '^GRUB_OS_PROBER_SKIP_LIST=' "$P1/etc/default/grub"; then
  cat >> "$P1/etc/default/grub" <<EOF

# NixOS грузится через свой GRUB (09_nixos), os-prober-запись ломается при
# обновлении ядра NixOS.
GRUB_OS_PROBER_SKIP_LIST="$NIXOS_ROOT_UUID"
EOF
fi

# Убираем пункты "… (EFI BootNext)" от 31_efi_bootnext (они вели в старый
# systemd-boot с поколениями 12–14). Вернуть: GRUB_DISABLE_BOOTNEXT=false
if ! grep -q '^GRUB_DISABLE_BOOTNEXT=' "$P1/etc/default/grub"; then
  echo 'GRUB_DISABLE_BOOTNEXT=true' >> "$P1/etc/default/grub"
fi

# 3) NixOS первым пунктом и по умолчанию (GRUB_DEFAULT=0)
cat > "$P1/etc/grub.d/09_nixos" <<'EOF'
#!/bin/sh
set -e
cat <<'MENU'
menuentry 'NixOS' --class nixos {
    insmod part_gpt
    insmod fat
    search --no-floppy --fs-uuid --set=root D6CC-BD62
    configfile /grub/grub.cfg
}
MENU
EOF
chmod +x "$P1/etc/grub.d/09_nixos"

# 4) Arch (UKI) вторым пунктом — переносим из 40_custom до 30_os-prober
cat > "$P1/etc/grub.d/12_arch_uki" <<'EOF'
#!/bin/sh
set -e
cat <<'MENU'
menuentry 'Arch Linux' --class arch {
    insmod part_gpt
    insmod fat
    insmod chain
    search --no-floppy --file --set=root /EFI/Linux/arch-linux.efi
    chainloader /EFI/Linux/arch-linux.efi
}
MENU
EOF
chmod +x "$P1/etc/grub.d/12_arch_uki"

# 5) Чистим 40_custom от сломанной записи (опечатка "menetury")
cat > "$P1/etc/grub.d/40_custom" <<'EOF'
#!/bin/sh
exec tail -n +3 $0
# Свои пункты лежат в 09_nixos (NixOS) и 12_arch_uki (Arch).
EOF
chmod +x "$P1/etc/grub.d/40_custom"

# 6) Перегенерировать grub.cfg в chroot Arch
for d in dev proc sys run; do
  mount --bind "/$d" "$P1/$d" 2>/dev/null || true
done
trap 'for d in run sys proc dev; do umount "$P1/$d" 2>/dev/null || true; done' EXIT

chroot "$P1" grub-mkconfig -o /boot/grub/grub.cfg
sync

echo "==== итоговое меню ===="
grep -nE "^menuentry|^submenu|configfile|chainloader" "$P1/boot/grub/grub.cfg" || true
