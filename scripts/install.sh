#!/usr/bin/env bash
# bootstrap: curl -fsSL https://raw.githubusercontent.com/jonas854/debian-minimal/main/scripts/install.sh | bash
# ou executar localmente: bash install.sh [--local]

set -Eeuo pipefail

# --- Detect how we were invoked ---
# When run via pipe from curl, $0 is often "-" or empty; BASH_SOURCE may be empty.
# When run as `bash install.sh`, $0 is the script path.

if [[ -z "${BASH_SOURCE:-}" || "${BASH_SOURCE[0]:-}" == "-" ]]; then
    # Invocado via pipe (curl | bash)
    PIPE_MODE=1
    SCRIPT_URL="${BASH_SOURCE[1]:-$0}"
else
    # Invocado localmente
    PIPE_MODE=0
    SCRIPT_PATH="${BASH_SOURCE[0]}"
fi

# --- Definir o repositório e caminhos ---
REPO_URL="https://github.com/jonas854/debian-minimal.git"
MAIN_SCRIPT_REL="scripts/instalar-debian13-xfce-final.sh"

# Função de aviso (compatível com set -euo pipefail)
aviso() {
    echo -e "\033[1;33m[Aviso]\033[0m $1"
}

sucesso() {
    echo -e "\033[1;32m[OK]\033[0m $1"
}

erro() {
    echo -e "\033[1;31m[Erro]\033[0m $1" >&2
}

# --- Modo pipe (curl | bash) ---
if [[ "$PIPE_MODE" -eq 1 ]]; then
    echo "=== debian-minimal Bootstrap (modo pipe) ==="
    echo "Baixando repositório via curl..."

    TMPDIR="$(mktemp -d)"
    trap 'rm -rf "$TMPDIR"' EXIT

    # Baixar tarball em vez de usar git (mais compatível com pipe sem git instalado)
    TARBALL_URL="https://github.com/jonas854/debian-minimal/archive/refs/heads/main.tar.gz"
    if ! curl -fsSL "$TARBALL_URL" | tar -xz -C "$TMPDIR" --strip-components=1 2>/dev/null; then
        erro "Falha ao baixar o repositório. Verifique sua conexão e tente novamente."
        exit 1
    fi

    REPO_DIR="$TMPDIR"
else
    # Modo local: garantir que o script principal existe
    SCRIPT_DIR="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
    MAIN_SCRIPT="$SCRIPT_DIR/$MAIN_SCRIPT_REL"

    if [[ ! -f "$MAIN_SCRIPT" ]]; then
        erro "Script principal não encontrado: $MAIN_SCRIPT"
        echo "Execute: bash install.sh --local (ou curl | bash)"
        exit 1
    fi

    sucesso "Script principal encontrado em $MAIN_SCRIPT"
    # Se chamado com --local, executa direto e sai
    if [[ "${1:-}" == "--local" ]]; then
        bash "$MAIN_SCRIPT"
        exit 0
    fi
fi

# --- Executar o script principal ---
echo "Executando script de instalação principal..."

if command -v git >/dev/null 2>&1; then
    echo "Git disponível. Clonando repositório..."
    git -C "$TMPDIR" clone --depth 1 "$REPO_URL" "$TMPDIR/repo" 2>/dev/null || true
    # Se o clone falhar ou git não estiver, usamos o dir já baixado via tar
    if [[ ! -f "$TMPDIR/$MAIN_SCRIPT_REL" ]]; then
        # Já temos o diretorio extraido do tar acima
        :
    fi
fi

# Localizar o script principal dentro do diretorio baixado
MAIN_SCRIPT=""
if [[ -f "$TMPDIR/$MAIN_SCRIPT_REL" ]]; then
    MAIN_SCRIPT="$TMPDIR/$MAIN_SCRIPT_REL"
elif [[ -d "$TMPDIR/scripts" && -f "$TMPDIR/scripts/instalar-debian13-xfce-final.sh" ]]; then
    MAIN_SCRIPT="$TMPDIR/scripts/instalar-debian13-xfce-final.sh"
else
    # Busca recursiva simples
    MAIN_SCRIPT=$(find "$TMPDIR" -name "instalar-debian13-xfce-final.sh" -type f 2>/dev/null | head -n 1)
fi

if [[ -z "$MAIN_SCRIPT" || ! -f "$MAIN_SCRIPT" ]]; then
    erro "Não foi possível localizar o script principal instalar-debian13-xfce-final.sh no repositório baixado."
    echo "Estrutura esperada: $TMPDIR/scripts/instalar-debian13-xfce-final.sh"
    exit 1
fi

chmod +x "$MAIN_SCRIPT"

echo "Executando script de instalação principal..."
bash "$MAIN_SCRIPT"

echo "=== Fim do bootstrap ==="
echo "Se a instalação concluiu, reinicie a sessão para usar o Zsh e verificar todas as configurações."
aviso "Saia da sessao e entre novamente para usar o Zsh e aplicar o grupo vboxusers."
aviso "O MangoHud foi instalado como runtime Flatpak; sua ativacao depende do runtime usado pelo aplicativo/jogo."
aviso "O Motrix foi baixado como AppImage em ~/AppImages; dependendo da imagem, pode ser necessario suporte FUSE para executa-lo."
aviso "O modo --user do LucidGlyph e experimental segundo o projeto; reinicie a sessao para aplicar completamente as alteracoes."
aviso "O Brave usa o mecanismo Fontations do Chromium e pode nao receber todos os efeitos de stem-darkening do LucidGlyph."
aviso "O UFW bloqueia conexoes recebidas por padrao. Confira regras caso utilize SSH ou outros servicos de rede."
echo
aviso "Reinicie o computador para concluir as alteracoes."
