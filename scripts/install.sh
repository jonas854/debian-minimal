#!/usr/bin/env bash
# bootstrap: curl -fsSL https://raw.githubusercontent.com/jonas854/debian-minimal/main/scripts/install.sh | bash
# ou executar localmente: bash install.sh [--local]

set -Eeuo pipefail

# --- Funcoes auxiliares ---
aviso() {
    echo -e "\033[1;33m[Aviso]\033[0m $1"
}

sucesso() {
    echo -e "\033[1;32m[OK]\033[0m $1"
}

erro() {
    echo -e "\033[1;31m[Erro]\033[0m $1" >&2
}

# --- Detect how we were invoked ---
# Quando rodado via pipe (curl | bash), $0 costuma ser "-" e BASH_SOURCE pode estar vazio.
# Quando rodado localmente ("bash install.sh"), $0 e BASH_SOURCE[0] têm o caminho.

if [[ -z "${BASH_SOURCE:-}" || "${BASH_SOURCE[0]:-}" == "-" ]]; then
    # Invocado via pipe (curl | bash)
    PIPE_MODE=1
else
    # Invocado localmente
    PIPE_MODE=0
    # Garantir que BASH_SOURCE[0] esteja definido para os testes abaixo
    BASH_SOURCE="${BASH_SOURCE[0]:-$0}"
fi

# --- Definir caminhos baseado no modo ---
if [[ "$PIPE_MODE" -eq 1 ]]; then
    # --- Modo pipe (curl | bash) ---
    echo "=== debian-minimal Bootstrap (modo pipe) ==="
    echo "Baixando repositório via curl..."

    TMPDIR="$(mktemp -d)"
    trap 'rm -rf "$TMPDIR"' EXIT

    # Baixar tarball em vez de usar git (mais compatível quando git não ou stdin)
    TARBALL_URL="https://github.com/jonas854/debian-minimal/archive/refs/heads/main.tar.gz"
    if ! curl -fsSL "$TARBALL_URL" | tar -xz -C "$TMPDIR" --strip-components=1 2>/dev/null; then
        erro "Falha ao baixar o repositório. Verifique sua conexão e tente novamente."
        exit 1
    fi

    REPO_DIR="$TMPDIR"
else
    # --- Modo local ---
    # O script (install.sh) fica em scripts/; o repo root é o pai.
    SCRIPT_DIR="$(cd "$(dirname "$BASH_SOURCE")" && pwd)"
    REPO_ROOT="$(dirname "$SCRIPT_DIR")"

    MAIN_SCRIPT_REL="scripts/instalar-debian13-xfce-final.sh"
    MAIN_SCRIPT="$REPO_ROOT/$MAIN_SCRIPT_REL"

    if [[ ! -f "$MAIN_SCRIPT" ]]; then
        erro "Script principal nao encontrado: $MAIN_SCRIPT"
        echo "Estrutura esperada: $REPO_ROOT/$MAIN_SCRIPT_REL"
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

# --- Baixar/obter o script principal no modo pipe ---
if [[ "$PIPE_MODE" -eq 1 ]]; then
    # No modo pipe, o repo ja foi extraido em $REPO_DIR (via tarball)
    # Procurar o script principal
    MAIN_SCRIPT_REL="scripts/instalar-debian13-xfce-final.sh"

    MAIN_SCRIPT=""
    if [[ -f "$REPO_DIR/$MAIN_SCRIPT_REL" ]]; then
        MAIN_SCRIPT="$REPO_DIR/$MAIN_SCRIPT_REL"
    elif [[ -d "$REPO_DIR/scripts" && -f "$REPO_DIR/scripts/instalar-debian13-xfce-final.sh" ]]; then
        MAIN_SCRIPT="$REPO_DIR/scripts/instalar-debian13-xfce-final.sh"
    else
        # Busca simples
        MAIN_SCRIPT=$(find "$REPO_DIR" -name "instalar-debian13-xfce-final.sh" -type f 2>/dev/null | head -n 1)
    fi

    if [[ -z "$MAIN_SCRIPT" || ! -f "$MAIN_SCRIPT" ]]; then
        erro "Nao foi possivel localizar o script principal no repositorio baixado."
        echo "Tentativa de estrutura: $REPO_DIR/$MAIN_SCRIPT_REL"
        exit 1
    fi

    chmod +x "$MAIN_SCRIPT"
else
    # No modo local, MAIN_SCRIPT ja foi definido acima
    :
fi

# --- Executar o script principal ---
echo "Executando script de instalacao principal..."

bash "$MAIN_SCRIPT"

echo "=== Fim do bootstrap ==="
echo "Se a instalacao concluiu, reinicie a sessao para usar o Zsh e verificar todas as configuracoes."
aviso "Saia da sessao e entre novamente para usar o Zsh e aplicar o grupo vboxusers."
aviso "O MangoHud foi instalado como runtime Flatpak; sua ativacao depende do runtime usado pelo aplicativo/jogo."
aviso "O Motrix foi baixado como AppImage em ~/AppImages; dependendo da imagem, pode ser necessario suporte FUSE para executa-lo."
aviso "O modo --user do LucidGlyph e experimental segundo o projeto; reinicie a sessao para aplicar completamente as alteracoes."
aviso "O Brave usa o mecanismo Fontations do Chromium e pode nao receber todos os efeitos de stem-darkening do LucidGlyph."
aviso "O UFW bloqueia conexoes recebidas por padrao. Confira regras caso utilize SSH ou outros servicos de rede."
echo
aviso "Reinicie o computador para concluir as alteracoes."
