#!/usr/bin/env bash
set -Eeuo pipefail

# Bootstrap script para instalação única via: curl -fsSL <URL>/install.sh | bash
# Ou pode ser rodado diretamente após o clone do repositório.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# Se existir flag --local, pula o clone e vai direto para o script principal
if [[ "$1" == "--local" ]]; then
    exec bash "$SCRIPT_DIR/instalar-debian13-xfce-final.sh"
fi

# Modo bootstrap: baixa/clona o repositório e executa o script principal
set -Eeuo pipefail

echo "=== debian-minimal Bootstrap ==="
echo "Baixando/Clonando o repositório..."

# Define pasta temporária
TMPDIR="$(mktemp -d)"
BOOTSTRAP_OK=1

# Tenta fazer clone do repositório GitHub
if command -v git >/dev/null 2>&1; then
    echo "Git disponível. Clonando repositório..."
    if git -C "$TMPDIR" clone https://github.com/jonas854/debian-minimal.git 2>/dev/null; then
        echo "Clone bem-sucedido."
        BOOTSTRAP_OK=0
    else
        echo "Aviso: falha no clone git. Tentando método alternativo..."
        # Fallback: assume que os arquivos já estão disponíveis localmente
        TMPDIR="$PWD"
        BOOTSTRAP_OK=1
    fi
else
    echo "Aviso: git não encontrado. Usando arquivos atuais."
    TMPDIR="$PWD"
    BOOTSTRAP_OK=1
fi

# Se bootstrap OK (clonou) ou arquivos já locais, executa o script principal
if [[ "$BOOTSTRAP_OK" -eq 0 ]]; then
    echo "Executando script de instalação principal..."
    bash "$TMPDIR/scripts/instalar-debian13-xfce-final.sh"
else
    echo "Executando script de instalação a partir de diretório atual..."
    bash "$SCRIPT_DIR/instalar-debian13-xfce-final.sh"
fi

# Limpeza
if [[ -d "$TMPDIR" && "$TMPDIR" != "$PWD" ]]; then
    rm -rf "$TMPDIR"
fi

echo "=== Fim do bootstrap ==="
echo "Se a instalação concluiu, reinicie a sessão para usar o Zsh e verificar todas as configurações."
echo "Observações importantes:"
aviso "Saia da sessao e entre novamente para usar o Zsh e aplicar o grupo vboxusers."
aviso "O MangoHud foi instalado como runtime Flatpak; sua ativacao depende do runtime usado pelo aplicativo/jogo."
aviso "O Motrix foi baixado como AppImage em ~/AppImages; dependendo da imagem, pode ser necessario suporte FUSE para executa-lo."
aviso "O modo --user do LucidGlyph e experimental segundo o projeto; reinicie a sessao para aplicar completamente as alteracoes."
aviso "O Brave usa o mecanismo Fontations do Chromium e pode nao receber todos os efeitos de stem-darkening do LucidGlyph."
aviso "O UFW bloqueia conexoes recebidas por padrao. Confira regras caso utilize SSH ou outros servicos de rede."
echo
aviso "Reinicie o computador para concluir as alteracoes."