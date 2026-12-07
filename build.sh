#!/usr/bin/env bash
# Aurora OS - gera a ISO instalável/bootável.
# Uso:  ./build.sh            (compila)
#       ./build.sh --clean    (limpa tudo)
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
ROOT="$PWD"

# shellcheck disable=SC1091
source ./config.env

if [ "$(id -u)" -ne 0 ]; then
    echo ">> Precisa de root, reexecutando com sudo..."
    exec sudo -E "$0" "$@"
fi

if [ "${1:-}" = "--clean" ]; then
    (cd live && lb clean --purge 2>/dev/null || true)
    rm -rf out live/cache live/.build live/chroot live/binary live/*.iso live/build.log
    echo ">> Limpo."
    exit 0
fi

# ---------- dependências no host ----------
if ! command -v apt-get >/dev/null; then
    echo "ERRO: este script precisa de um host Debian/Ubuntu (ou use ./build-docker.sh)." >&2
    exit 1
fi
DEPS=(live-build debootstrap xorriso squashfs-tools mtools dosfstools cpio
      isolinux syslinux-common syslinux-utils grub-pc-bin grub-efi-amd64-bin
      grub-common debian-archive-keyring ca-certificates)
MISSING=()
for p in "${DEPS[@]}"; do dpkg -s "$p" >/dev/null 2>&1 || MISSING+=("$p"); done
if [ "${#MISSING[@]}" -gt 0 ]; then
    echo ">> Instalando dependências: ${MISSING[*]}"
    apt-get update
    DEBIAN_FRONTEND=noninteractive apt-get install -y "${MISSING[@]}"
fi

if [ ! -e "/usr/share/debootstrap/scripts/${DEBIAN_SUITE}" ]; then
    echo "ERRO: seu debootstrap não conhece '${DEBIAN_SUITE}'." >&2
    echo "      Use ./build-docker.sh (recomendado em Ubuntu antigo)." >&2
    exit 1
fi

# ---------- variáveis visíveis dentro da ISO ----------
ENVF="live/config/includes.chroot/usr/lib/aurora/build.env"
mkdir -p "$(dirname "$ENVF")"
{
    printf 'OS_NAME=%q\n'    "$OS_NAME"
    printf 'OS_ID=%q\n'      "$OS_ID"
    printf 'OS_VERSION=%q\n' "$OS_VERSION"
    printf 'EDICAO=%q\n'    "${EDICAO:-completa}"
} > "$ENVF"

# ---------- opcional: VirtualBox Guest Additions ----------
VBL="live/config/package-lists/virtualbox.list.chroot"
if [ "${INCLUDE_VBOX_GUEST:-0}" = "1" ]; then
    cp "${VBL}.optional" "$VBL"
else
    rm -f "$VBL"
fi

# ---------- edição completa x leve ----------
EXL="live/config/package-lists/extras.list.chroot"
case "${EDICAO:-completa}" in
    completa) cp "${EXL}.optional" "$EXL" ;;
    leve)     rm -f "$EXL" ;;
    *) echo "ERRO: EDICAO deve ser 'completa' ou 'leve' (config.env)" >&2; exit 1 ;;
esac
echo ">> Edição: ${EDICAO}"

# ---------- build ----------
export EDICAO OS_NAME OS_ID OS_VERSION DEBIAN_SUITE MIRROR LOCALE KEYBOARD TIMEZONE LIVE_USER
cd live
lb clean --purge >/dev/null 2>&1 || true
lb config
lb build
cd "$ROOT"

# ---------- resultado ----------
mkdir -p out
ISO_SRC="$(ls -t live/*.iso 2>/dev/null | head -1 || true)"
if [ -z "$ISO_SRC" ]; then
    echo "ERRO: a ISO não foi gerada. Veja live/build.log" >&2
    exit 1
fi
ISO_OUT="out/${OS_ID}-${OS_VERSION}-${EDICAO}-amd64-$(date +%Y%m%d).iso"
mv "$ISO_SRC" "$ISO_OUT"
( cd out && sha256sum "$(basename "$ISO_OUT")" > "$(basename "$ISO_OUT").sha256" )

# devolve a posse dos arquivos ao usuário que chamou (sudo/docker)
OWNER="${SUDO_UID:-${HOST_UID:-}}"
if [ -n "$OWNER" ]; then
    chown -R "$OWNER:${SUDO_GID:-${HOST_GID:-$OWNER}}" out
fi

echo
echo "=============================================="
echo " ISO pronta: $ISO_OUT ($(du -h "$ISO_OUT" | cut -f1))"
echo " Teste em VM: ./test-vm.sh $ISO_OUT"
echo "=============================================="
