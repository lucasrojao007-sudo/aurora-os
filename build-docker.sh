#!/usr/bin/env bash
# Compila a ISO dentro de um contêiner Debian 13 limpo.
# Funciona em qualquer distro Linux com Docker (e no WSL2 com Docker).
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
docker run --rm -it --privileged \
    -e HOST_UID="$(id -u)" -e HOST_GID="$(id -g)" \
    -v "$PWD":/work -w /work \
    debian:trixie \
    bash -c 'apt-get update && apt-get install -y sudo && ./build.sh "$@"' _ "$@"
