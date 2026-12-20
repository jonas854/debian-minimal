#!/usr/bin/env bash
set -Eeuo pipefail

# Bootstrap script para instalação única via:
#   curl -fsSL https://raw.githubusercontent.com/jonas854/debian-minimal/main/scripts/install.sh | bash

REPO_URL="https://github.com/jonas854/debian-minimal.git"
TARBALL_URL="https://github.com/jonas854/debian-minimal/archive/refs/heads/main.tar.gz"

# Se executado localmente com --local, roda o script principal direto do repo local
if [[ "${1:-}" == "--local" ]]; then
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    exec bash "$SCRIPT_DIR/instalar-debian13-xfce-final.sh"
fi

TMPDIR="$(mktemp -d)"
trap 'rm -rf "$TMPDIR"' EXIT

REPO_DIR="$TMPDIR/repo"
mkdir -p "$REPO_DIR"

echo "=== debian-minimal Bootstrap ==="
echo "Baixando repositório..."

if command -v git >/dev/null 2>&1; then
    git clone --depth 1 "$REPO_URL" "$REPO_DIR"
else
    echo "git não encontrado; baixando tarball via curl..."
    curl -fsSL "$TARBALL_URL" | tar -xz -C "$REPO_DIR" --strip-components=1
fi

MAIN_SCRIPT="$REPO_DIR/scripts/instalar-debian13-xfce-final.sh"
if [[ ! -f "$MAIN_SCRIPT" ]]; then
    echo "[ERRO] Script principal não encontrado em $MAIN_SCRIPT" >&2
    exit 1
fi

chmod +x "$MAIN_SCRIPT"

echo "Executando script de instalação principal..."
# Quando executado via "curl ... | bash", stdin vem do pipe; garante TTY para sudo/prompts
if [[ ! -t 0 && -r /dev/tty ]]; then
    bash "$MAIN_SCRIPT" < /dev/tty
else
    bash "$MAIN_SCRIPT"
fi
