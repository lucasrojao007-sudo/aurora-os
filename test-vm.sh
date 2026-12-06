#!/usr/bin/env bash
# Testa a ISO no QEMU (com KVM se disponível).
# Uso: ./test-vm.sh [arquivo.iso] [--uefi] [--fresh]
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

ISO=""; UEFI=0; FRESH=0
for a in "$@"; do
    case "$a" in
        --uefi)  UEFI=1 ;;
        --fresh) FRESH=1 ;;
        *)       ISO="$a" ;;
    esac
done
[ -n "$ISO" ] || ISO="$(ls -t out/*.iso 2>/dev/null | head -1 || true)"
[ -f "$ISO" ] || { echo "Passe a ISO: ./test-vm.sh caminho.iso"; exit 1; }
command -v qemu-system-x86_64 >/dev/null || { echo "Instale o QEMU (qemu-system-x86)."; exit 1; }

mkdir -p out
DISK=out/test-disk.qcow2
[ "$FRESH" = 1 ] && rm -f "$DISK" out/OVMF_VARS.fd
[ -f "$DISK" ] || qemu-img create -f qcow2 "$DISK" 30G

ARGS=(-m 4096 -smp 2
      -drive "file=$DISK,if=virtio,format=qcow2"
      -cdrom "$ISO" -boot order=dc
      -device virtio-vga
      -device qemu-xhci -device usb-tablet
      -device virtio-net-pci,netdev=n0 -netdev user,id=n0
      -display gtk)

if [ -r /dev/kvm ] && [ -w /dev/kvm ]; then
    ARGS+=(-enable-kvm -cpu host)
else
    echo "(!) Sem KVM: a VM vai ficar lenta."
    ARGS+=(-cpu max)
fi

if [ "$UEFI" = 1 ]; then
    CODE=""; VARS=""
    for c in /usr/share/OVMF/OVMF_CODE_4M.fd /usr/share/OVMF/OVMF_CODE.fd \
             /usr/share/edk2/ovmf/OVMF_CODE.fd /usr/share/edk2-ovmf/x64/OVMF_CODE.fd; do
        [ -f "$c" ] && { CODE="$c"; break; }
    done
    for v in /usr/share/OVMF/OVMF_VARS_4M.fd /usr/share/OVMF/OVMF_VARS.fd \
             /usr/share/edk2/ovmf/OVMF_VARS.fd /usr/share/edk2-ovmf/x64/OVMF_VARS.fd; do
        [ -f "$v" ] && { VARS="$v"; break; }
    done
    [ -n "$CODE" ] && [ -n "$VARS" ] || { echo "Instale o pacote 'ovmf'."; exit 1; }
    [ -f out/OVMF_VARS.fd ] || cp "$VARS" out/OVMF_VARS.fd
    ARGS+=(-drive "if=pflash,format=raw,readonly=on,file=$CODE"
           -drive "if=pflash,format=raw,file=out/OVMF_VARS.fd")
fi

exec qemu-system-x86_64 "${ARGS[@]}"
