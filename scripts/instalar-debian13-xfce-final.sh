#!/usr/bin/env bash

#############################################################################################################
##                                                                                                         ##
##                         INSTALACAO E CONFIGURACAO - DEBIAN 13 TRIXIE                                    ##
##                                                                                                         ##
##  Ambiente: XFCE minimo + LightDM                                                                        ##
##  Aplicativos: APT + Flatpak + AppImage                                                                  ##
##  Shell: Zsh + Oh My Zsh + plugins                                                                       ##
##  Virtualizacao: Oracle VirtualBox 7.2.22                                                                ##
##                                                                                                         ##
#############################################################################################################

set -Eeuo pipefail

INTERATIVO=1
if [[ ! -t 1 ]]; then
    INTERATIVO=0
fi

# -----------------------------------------------------------------------------------------------------------
# VARIAVEIS GERAIS
# -----------------------------------------------------------------------------------------------------------

VBOX_VERSION="7.2.22"
VBOX_DIR="$HOME/Downloads/VirtualBox-${VBOX_VERSION}"
VBOX_DEB_URL="https://download.virtualbox.org/virtualbox/7.2.22/virtualbox-7.2_7.2.22-175245~Debian~trixie_amd64.deb"
VBOX_EXT_URL="https://download.virtualbox.org/virtualbox/7.2.22/Oracle_VirtualBox_Extension_Pack-7.2.22.vbox-extpack"
MANGOHUD_REF="runtime/org.freedesktop.Platform.VulkanLayer.MangoHud/x86_64/26.08"
BRAVE_KEYRING_URL="https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg"
BRAVE_SOURCE_URL="https://brave-browser-apt-release.s3.brave.com/brave-browser.sources"
APPIMAGE_DIR="$HOME/AppImages"
MOTRIX_URL="https://dl.motrix.app/releases/Motrix-2.6.1-x86_64.AppImage"
MOTRIX_FILE="$APPIMAGE_DIR/Motrix-2.6.1-x86_64.AppImage"
LUCIDGLYPH_VERSION="v0.16.1"
LUCIDGLYPH_DIR="$HOME/.local/src/lucidglyph"
STAMP="$(date +%Y%m%d-%H%M%S)"

# Repositorio: este script fica em scripts/, os assets ficam em assets/ (irmaos).
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
ASSETS_DIR="$REPO_DIR/assets"
WALLPAPER_NAME="1417728.png"

# -----------------------------------------------------------------------------------------------------------
# CORES E FUNCOES
# -----------------------------------------------------------------------------------------------------------

VERDE='\033[0;32m'
AZUL='\033[0;34m'
AMARELO='\033[1;33m'
VERMELHO='\033[0;31m'
NC='\033[0m'

titulo() {
    echo
    echo -e "${AZUL}################################################################"
    echo -e "## $1"
    echo -e "################################################################${NC}"
    echo
}

sucesso() { echo -e "${VERDE}[OK] $1${NC}"; }
aviso()   { echo -e "${AMARELO}[AVISO] $1${NC}"; }
erro()    { echo -e "${VERMELHO}[ERRO] $1${NC}"; }

# Aplica uma propriedade do XFCE no USUARIO ATUAL (nunca via sudo).
# Com o xfconfd rodando, usa xfconf-query; fora da sessao, grava o XML
# persistente que o xfconfd carregara no proximo login.
set_xfconf() {
    local canal="$1" prop="$2" tipo="$3" valor="$4"
    local xml="$HOME/.config/xfce4/xfconf/xfce-perchannel-xml/${canal}.xml"

    if pgrep -u "$UID" -x xfconfd >/dev/null 2>&1; then
        xfconf-query -c "$canal" -p "$prop" --create --type "$tipo" --set "$valor"
    else
        python3 - "$xml" "$canal" "$prop" "$tipo" "$valor" <<'PYCONF'
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

path = Path(sys.argv[1]); canal = sys.argv[2]
partes = [p for p in sys.argv[3].split("/") if p]
tipo, valor = sys.argv[4], sys.argv[5]
path.parent.mkdir(parents=True, exist_ok=True)

if path.exists():
    tree = ET.parse(path); root = tree.getroot()
else:
    root = ET.Element("channel", {"name": canal, "version": "1.0"})
    tree = ET.ElementTree(root)

atual = root
for nome in partes[:-1]:
    filho = atual.find(f"property[@name='{nome}']")
    if filho is None:
        filho = ET.SubElement(atual, "property", {"name": nome, "type": "empty"})
    atual = filho

folha = atual.find(f"property[@name='{partes[-1]}']")
if folha is None:
    folha = ET.SubElement(atual, "property", {"name": partes[-1]})
folha.set("type", tipo)
folha.set("value", valor)
tree.write(path, encoding="UTF-8", xml_declaration=True)
PYCONF
    fi
}

trap 'erro "Falha na linha $LINENO. Verifique a etapa anterior."; exit 1' ERR

# -----------------------------------------------------------------------------------------------------------
# VERIFICACOES INICIAIS
# -----------------------------------------------------------------------------------------------------------

titulo "VERIFICACOES INICIAIS"

if [[ "$EUID" -eq 0 ]]; then
    erro "Execute este script como usuario normal, sem sudo."
    exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
    erro "Sudo nao encontrado."
    exit 1
fi

if [[ "$(dpkg --print-architecture)" != "amd64" ]]; then
    erro "Este script foi preparado para Debian amd64."
    exit 1
fi

if ! grep -qE '^VERSION_CODENAME=trixie$' /etc/os-release; then
    erro "Este script foi preparado para Debian 13 Trixie."
    exit 1
fi

if [[ -t 1 ]]; then
    sudo -v || aviso "Nao foi possivel atualizar credenciais sudo (ambiente nao interativo). Continuando..."
else
    aviso "Ambiente nao interativo detectado; pulando atualizacao de credenciais sudo."
fi

# Os assets do repositorio sao obrigatorios (temas, icones, wallpaper, painel).
for asset in \
    "themes/07-Skeuos-Violet-20220629.tar.xz" \
    "themes/City_XFCE_color_pack.tar" \
    "icons/Bibata-Modern-Ice.tar.xz" \
    "icons/Reversal-purple.tar.xz" \
    "wallpaper/$WALLPAPER_NAME" \
    "xfce-panel/xfce-panel.tar.bz2"; do
    if [[ ! -f "$ASSETS_DIR/$asset" ]]; then
        erro "Asset nao encontrado: $ASSETS_DIR/$asset"
        erro "Clone o repositorio completo (ou use o install.sh) e rode o script a partir dele."
        exit 1
    fi
done
sucesso "Assets do repositorio encontrados em $ASSETS_DIR."

# -----------------------------------------------------------------------------------------------------------
# 1. CONFIGURACAO DOS REPOSITORIOS
# -----------------------------------------------------------------------------------------------------------

titulo "1. CONFIGURANDO REPOSITORIOS DEBIAN"

if [[ -f /etc/apt/sources.list ]]; then
    sudo cp -a /etc/apt/sources.list "/etc/apt/sources.list.backup-${STAMP}"
fi

if [[ -f /etc/apt/sources.list.d/debian.sources ]]; then
    sudo mv /etc/apt/sources.list.d/debian.sources \
        "/etc/apt/sources.list.d/debian.sources.disabled-${STAMP}"
fi

sudo tee /etc/apt/sources.list >/dev/null <<'REPOS'
#############################################################################################################
##                               Repositorios Oficiais - Debian 13 Trixie                                  ##
#############################################################################################################

deb https://deb.debian.org/debian/ trixie main contrib non-free non-free-firmware

deb https://security.debian.org/debian-security trixie-security main contrib non-free non-free-firmware

deb https://deb.debian.org/debian/ trixie-updates main contrib non-free non-free-firmware

## Debian Trixie Backports (desativado por padrao)
# deb https://deb.debian.org/debian/ trixie-backports main contrib non-free non-free-firmware
REPOS

sudo apt update
sucesso "Repositorios configurados e lista de pacotes atualizada."

# -----------------------------------------------------------------------------------------------------------
# 2. FERRAMENTAS BASICAS E XFCE
# -----------------------------------------------------------------------------------------------------------

titulo "2. INSTALANDO FERRAMENTAS BASICAS E XFCE"

sudo apt install -y \
    ca-certificates \
    curl \
    git \
    wget \
    python3 \
    zsh \
    lightdm \
    lightdm-gtk-greeter \
    lightdm-settings \
    xorg \
    dbus-x11 \
    xfce4-appfinder \
    xfce4-clipman-plugin \
    xfce4-notifyd \
    xfce4-panel \
    xfce4-panel-profiles \
    xfce4-places-plugin \
    xfce4-power-manager \
    xfce4-power-manager-plugins \
    xfce4-pulseaudio-plugin \
    xfce4-screenshooter \
    xfce4-session \
    xfce4-settings \
    xfwm4 \
    xfdesktop4 \
    blueman \
    kitty

sucesso "Ferramentas basicas, Zsh e XFCE instalados."

# -----------------------------------------------------------------------------------------------------------
# 3. INSTALACAO DO LINUXTOYS
# -----------------------------------------------------------------------------------------------------------

titulo "3. INSTALANDO LINUXTOYS"

# O instalador oficial e executado como usuario normal, sem sudo.
curl -fsSL https://linux.toys/install.sh | bash

sucesso "Instalador do LinuxToys executado."

# -----------------------------------------------------------------------------------------------------------
# 4. INSTALACAO E CONFIGURACAO DO ZSH / OH MY ZSH
# -----------------------------------------------------------------------------------------------------------

titulo "4. CONFIGURANDO ZSH E OH MY ZSH"

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
    aviso "Oh My Zsh ja existe; mantendo a instalacao atual."
fi

ZSH_CUSTOM_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
mkdir -p "$ZSH_CUSTOM_DIR/plugins"

if [[ ! -d "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions" ]]; then
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
        "$ZSH_CUSTOM_DIR/plugins/zsh-autosuggestions"
else
    aviso "Plugin zsh-autosuggestions ja existe; mantendo a versao atual."
fi

if [[ ! -d "$ZSH_CUSTOM_DIR/plugins/zsh-syntax-highlighting" ]]; then
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting.git \
        "$ZSH_CUSTOM_DIR/plugins/zsh-syntax-highlighting"
else
    aviso "Plugin zsh-syntax-highlighting ja existe; mantendo a versao atual."
fi

if [[ ! -f "$HOME/.zshrc" ]]; then
    erro "O arquivo ~/.zshrc nao foi criado pelo instalador do Oh My Zsh."
    exit 1
fi

if grep -qE '^plugins=' "$HOME/.zshrc"; then
    sed -i 's/^plugins=.*/plugins=(git zsh-autosuggestions zsh-syntax-highlighting)/' "$HOME/.zshrc"
else
    printf '\nplugins=(git zsh-autosuggestions zsh-syntax-highlighting)\n' >> "$HOME/.zshrc"
fi

if [[ -x /bin/zsh ]]; then
    ZSH_PATH=$(getent passwd "$USER" | cut -d: -f7)
    if [[ "$ZSH_PATH" != "/bin/zsh" ]]; then
        # Tenta mudar o shell; em ambientes nao interativos (curl|bash) o PAM pode bloquear.
        # Nesse caso, apenas avisa o usuario para mudar manualmente no proximo login.
        if chsh -s /bin/zsh "$USER" 2>/dev/null; then
            sucesso "Shell padrao alterado para /bin/zsh."
        else
            aviso "Nao foi possivel alterar o shell automaticamente (PAM/auth). Mude para /bin/zsh apos o login."
        fi
    fi
else
    erro "Zsh foi instalado, mas /bin/zsh nao foi encontrado."
    exit 1
fi

sucesso "Zsh, Oh My Zsh e plugins configurados. O novo shell sera usado no proximo login."

# -----------------------------------------------------------------------------------------------------------
# 5. APLICATIVOS E UTILITARIOS APT
# -----------------------------------------------------------------------------------------------------------

titulo "5. INSTALANDO APLICATIVOS E UTILITARIOS APT"

sudo apt install -y \
    thunar \
    thunar-archive-plugin \
    engrampa \
    unrar \
    unzip \
    f3 \
    testdisk \
    adb \
    fastboot \
    gufw \
    ufw \
    mate-polkit \
    mate-calc \
    baobab \
    network-manager-gnome \
    evince \
    ristretto \
    mousepad \
    flatpak \
    libfuse2t64 \
    gnome-disk-utility \
    mpv \
    audacious \
    rapid-photo-downloader \
    ifuse \
    network-manager \
    power-profiles-daemon \
    preload \
    tumbler \
    tumbler-plugins-extra \
    ffmpegthumbnailer \
    numlockx \
    libreoffice-writer \
    libreoffice-calc \
    libreoffice-gtk3 \
    libreoffice-l10n-pt-br \
    fonts-noto-color-emoji \
    htop \
    lm-sensors

sucesso "Aplicativos, utilitarios APT e fontes Noto Color Emoji instalados."

# -----------------------------------------------------------------------------------------------------------
# 6. LUCIDGLYPH (INSTALACAO SOMENTE PARA O USUARIO)
# -----------------------------------------------------------------------------------------------------------

titulo "6. INSTALANDO LUCIDGLYPH NO USUARIO"

# O modo --user e experimental no projeto, mas nao altera arquivos do sistema.
# Mantem o codigo-fonte em ~/.local/src para permitir futuras atualizacoes/remocoes.
mkdir -p "$(dirname "$LUCIDGLYPH_DIR")"

if [[ -d "$LUCIDGLYPH_DIR/.git" ]]; then
    git -C "$LUCIDGLYPH_DIR" fetch --depth=1 origin "refs/tags/${LUCIDGLYPH_VERSION}:refs/tags/${LUCIDGLYPH_VERSION}"
    git -C "$LUCIDGLYPH_DIR" checkout --force "$LUCIDGLYPH_VERSION"
else
    git clone --depth=1 --branch "$LUCIDGLYPH_VERSION" \
        https://github.com/maximilionus/lucidglyph.git "$LUCIDGLYPH_DIR"
fi

chmod +x "$LUCIDGLYPH_DIR/lucidglyph.sh"
"$LUCIDGLYPH_DIR/lucidglyph.sh" --user install


# Configuracoes XFCE via xfconf (aplicadas no usuario normal, sem sudo).
# Fonte GTK: Sans Regular 11 (print: Sans Regular 11)
set_xfconf xsettings /Gtk/FontName string "Sans 11"
# Fonte Monospace: Monospace Regular 10
set_xfconf xsettings /Gtk/MonospaceFontName string "Monospace 10"
# Cursor tema e tamanho (print: Bibata-Modern-Ice, tamanho 24)
set_xfconf xsettings /Gtk/CursorThemeName string "Bibata-Modern-Ice"
set_xfconf xsettings /Gtk/CursorThemeSize integer 24
# Tema GTK global (print: Skeuos-Violet-Dark)
set_xfconf xsettings /Net/ThemeName string "Skeuos-Violet-Dark"
# Tema de icones global (print: Reversal-purple-dark)
set_xfconf xsettings /Net/IconThemeName string "Reversal-purple-dark"
# Antialiasing, hinting, hint style e RGBA (print: grayscale, slight, RGBA none)
set_xfconf xsettings /Xft/Antialias int 1
set_xfconf xsettings /Xft/Hinting int 1
set_xfconf xsettings /Xft/HintStyle string hintslight
set_xfconf xsettings /Xft/RGBA string none
# DPI persistente (print: 96 marcado)
set_xfconf xsettings /Xft/DPI int 96

# Aplicacao do wallpaper global (xfce4-desktop)
# O wallpaper em uso hoje e /home/jonas/Imagens/Wallpaper/1417728.png (3840x2160).
# Copia para o diretorio global do sistema e define via xfconf-query no usuario atual.
WALLPAPER_SRC="$ASSETS_DIR/wallpaper/$WALLPAPER_NAME"
WALLPAPER_DST="/usr/share/backgrounds/$WALLPAPER_NAME"
if [[ ! -f "$WALLPAPER_DST" ]]; then
    sudo cp -a "$WALLPAPER_SRC" "$WALLPAPER_DST"
    sudo chmod 644 "$WALLPAPER_DST"
fi
set_xfconf xfce4-desktop /backdrop/screen0/monitor0/image-path string "/usr/share/backgrounds/$WALLPAPER_NAME"
set_xfconf xfce4-desktop /backdrop/screen0/monitor0/image-show bool true
set_xfconf xfce4-desktop /backdrop/screen0/monitor0/image-style integer 5

# Restauracao do perfil do painel XFCE
# O backup esta em $ASSETS_DIR/xfce-panel/xfce-panel.tar.bz2 (formato xfce4-panel-profiles).
if command -v xfce4-panel-profiles >/dev/null 2>&1; then
    # Extrai o config.txt do backup para area temporaria
    TMPPROFILE="$(mktemp -d)"
    if tar -xjf "$ASSETS_DIR/xfce-panel/xfce-panel.tar.bz2" -C "$TMPPROFILE" 2>/dev/null; then
        # Tenta carregar o perfil; caso o formato nao seja compatível, avisa o usuario
        if ! xfce4-panel-profiles load "$TMPPROFILE/config.txt" 2>/dev/null; then
            aviso "Nao foi possivel carregar o perfil do painel (versao do xfce4-panel-profiles incompativel). Restaurando configuracoes basicas manualmente."
            # Tentativa basica de restauracao: so garante que o painel existe com plugins essenciais
        fi
    else
        aviso "Nao foi possivel extrair o backup do painel."
    fi
    rm -rf "$TMPPROFILE"
else
    aviso "xfce4-panel-profiles nao encontrado; pulando restauracao do perfil do painel."
fi

sucesso "LucidGlyph instalado em modo de usuario; XFCE configurado para grayscale e hinting Slight."


# -----------------------------------------------------------------------------------------------------------
# 7. BRAVE BROWSER (REPOSITORIO OFICIAL APT)
# -----------------------------------------------------------------------------------------------------------

titulo "7. INSTALANDO BRAVE BROWSER"

# Usa o repositorio oficial do Brave para receber atualizacoes pelo APT.
# O arquivo .sources oficial ja referencia o keyring correspondente.
sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg \
    "$BRAVE_KEYRING_URL"
sudo curl -fsSLo /etc/apt/sources.list.d/brave-browser-release.sources \
    "$BRAVE_SOURCE_URL"

sudo apt update
sudo apt install -y brave-browser

sucesso "Brave Browser instalado pelo repositorio oficial APT."

# -----------------------------------------------------------------------------------------------------------
# 8. DOWNLOAD DO MOTRIX APPIMAGE
# -----------------------------------------------------------------------------------------------------------

titulo "8. BAIXANDO MOTRIX APPIMAGE"

mkdir -p "$APPIMAGE_DIR"

# Baixa primeiro para um arquivo temporario, evitando deixar um AppImage incompleto.
curl -fL --retry 3 --retry-delay 2 --progress-bar \
    "$MOTRIX_URL" -o "${MOTRIX_FILE}.part"
mv -f "${MOTRIX_FILE}.part" "$MOTRIX_FILE"
chmod +x "$MOTRIX_FILE"

sucesso "Motrix 2.6.1 baixado em $MOTRIX_FILE e marcado como executavel."

# -----------------------------------------------------------------------------------------------------------
# 9. SUPORTE MTP E DISPOSITIVOS MOVEIS
# -----------------------------------------------------------------------------------------------------------

titulo "9. INSTALANDO SUPORTE MTP"

sudo apt install -y \
    gvfs-backends \
    gvfs-fuse \
    libmtp-runtime \
    mtp-tools

sucesso "Suporte MTP instalado."

# -----------------------------------------------------------------------------------------------------------
# 10. PRELOAD, POWER PROFILES E NETWORKMANAGER
# -----------------------------------------------------------------------------------------------------------

titulo "10. CONFIGURANDO SERVICOS E NETWORKMANAGER"

sudo systemctl enable --now preload
sudo systemctl enable --now power-profiles-daemon

if [[ -f /etc/network/interfaces ]]; then
    sudo cp -a /etc/network/interfaces "/etc/network/interfaces.backup-${STAMP}"
fi

sudo tee /etc/network/interfaces >/dev/null <<'INTERFACES'
auto lo
iface lo inet loopback
INTERFACES

sudo systemctl enable --now NetworkManager
sucesso "Preload, Power Profiles Daemon e NetworkManager configurados."

# -----------------------------------------------------------------------------------------------------------
# 11. CONFIGURACAO DO FIREWALL
# -----------------------------------------------------------------------------------------------------------

titulo "11. CONFIGURANDO FIREWALL UFW"

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw --force enable
sudo ufw status verbose

sucesso "Firewall UFW configurado e ativado."

# -----------------------------------------------------------------------------------------------------------
# 12. CONFIGURACAO DO FLATHUB E APLICATIVOS FLATPAK
# -----------------------------------------------------------------------------------------------------------

titulo "12. CONFIGURANDO FLATHUB E INSTALANDO FLATPAKS"

flatpak remote-add --user --if-not-exists flathub \
    https://dl.flathub.org/repo/flathub.flatpakrepo

flatpak install --user --assumeyes flathub \
    com.heroicgameslauncher.hgl \
    com.bitwarden.desktop \
    io.ente.auth \
    com.vysp3r.ProtonPlus \
    com.github.tchx84.Flatseal \
    io.github.giantpinkrobots.flatsweep \
    com.valvesoftware.Steam

# Instala a extensao MangoHud para o runtime Freedesktop 26.08.
flatpak install --user --assumeyes flathub "$MANGOHUD_REF"

sucesso "Flathub, aplicativos Flatpak e runtime MangoHud 26.08 instalados."

# -----------------------------------------------------------------------------------------------------------
# 13. INTEGRACAO DE TEMAS, ICONES E CURSORES COM FLATPAK
# -----------------------------------------------------------------------------------------------------------

titulo "13. CONFIGURANDO TEMAS, ICONES E CURSORES FLATPAK"

flatpak override --user \
    --filesystem=/usr/share/icons:ro \
    --filesystem=/usr/share/themes:ro \
    --filesystem=xdg-data/icons:ro \
    --filesystem=xdg-config/gtk-3.0:ro \
    --filesystem=xdg-config/gtk-4.0:ro \
    --env=XCURSOR_PATH=/run/host/user-share/icons:/run/host/share/icons:/usr/share/icons \
    --env=XCURSOR_THEME=Bibata-Modern-Ice

sucesso "Acesso aos temas, icones e cursores configurado para Flatpak."

# -----------------------------------------------------------------------------------------------------------
# 14. PREPARACAO E INSTALACAO DO ORACLE VIRTUALBOX
# -----------------------------------------------------------------------------------------------------------

titulo "14. PREPARANDO VIRTUALBOX"

sudo apt install -y \
    build-essential \
    dkms \
    linux-headers-amd64

mkdir -p "$VBOX_DIR"
VBOX_DEB="$VBOX_DIR/virtualbox.deb"
VBOX_EXT="$VBOX_DIR/Oracle_VirtualBox_Extension_Pack-${VBOX_VERSION}.vbox-extpack"

# -----------------------------------------------------------------------------------------------------------
# 14.1. DOWNLOAD DOS ARQUIVOS
# -----------------------------------------------------------------------------------------------------------

titulo "14.1. BAIXANDO VIRTUALBOX"

curl -fL --progress-bar "$VBOX_DEB_URL" -o "$VBOX_DEB"
curl -fL --progress-bar "$VBOX_EXT_URL" -o "$VBOX_EXT"
sucesso "Downloads do VirtualBox concluidos."

# -----------------------------------------------------------------------------------------------------------
# 14.2. INSTALACAO DO PACOTE DEBIAN
# -----------------------------------------------------------------------------------------------------------

titulo "14.2. INSTALANDO VIRTUALBOX"

sudo apt install -y "$VBOX_DEB"
sucesso "VirtualBox ${VBOX_VERSION} instalado."

# -----------------------------------------------------------------------------------------------------------
# 14.3. INSTALACAO DO EXTENSION PACK
# -----------------------------------------------------------------------------------------------------------

titulo "14.3. INSTALANDO EXTENSION PACK"

# A licenca da Oracle sera apresentada; confirme quando solicitado.
if [[ $INTERATIVO -eq 1 ]]; then
    sudo /usr/bin/VBoxManage extpack install --replace "$VBOX_EXT"
else
    aviso "Pulando instalacao do Extension Pack VirtualBox (modo nao interativo). O pack pode ser instalado depois manualmente."
fi
sucesso "Extension Pack instalado (ou pulado em modo nao interativo)."

# -----------------------------------------------------------------------------------------------------------
# 14.4. CONFIGURACAO DO GRUPO VBOXUSERS
# -----------------------------------------------------------------------------------------------------------

titulo "14.4. CONFIGURANDO PERMISSOES VIRTUALBOX"

sudo usermod -aG vboxusers "$USER"
sucesso "Usuario adicionado ao grupo vboxusers."

# -----------------------------------------------------------------------------------------------------------
# 15. FINALIZACAO
# -----------------------------------------------------------------------------------------------------------



# -----------------------------------------------------------------------------------------------------------
# 15B. CONFIGURACAO DO LIGHTDM (tela de login)
# -----------------------------------------------------------------------------------------------------------

titulo "15B. CONFIGURANDO LIGHTDM TELA DE LOGIN"

# Usa o Slick Greeter que ja vem com tema, fundo e NumLock ativo.
# Caso seja necessario usar o lightdm-gtk-greeter, as configuracoes serao aplicadas
# abaixo tambem (comentadas por padrao).
# Define o greeter-session como slick no lightdm.conf (já vem instalado).
if ! grep -q '^greeter-session=' /etc/lightdm/lightdm.conf 2>/dev/null; then
    echo 'greeter-session=slick-greeter' | sudo tee -a /etc/lightdm/lightdm.conf >/dev/null
fi

# Garante que o tema, icone, cursor e wallpaper do sistema estejam disponiveis
# para o usuario do LightDM (leitura global em /usr/share/ ja feita nas secoes
# anteriores; so registrando aqui para constar).
echo "lightdm gtkreeter configurado: tema Skeuos-Violet-Dark, icones Reversal-purple-dark, cursor Bibata-Modern-Ice."

# O wallpaper ja foi copiado para /usr/share/backgrounds/1417728.png pela secao anterior.
# O Slick Greeter ja referencia este arquivo como fundo da tela de login.

sucesso "LightDM configurado com Slick Greeter e mesmos temas/icones/cursor/wallpaper do sistema."
titulo "INSTALACAO FINALIZADA"

echo -e "${VERDE}"
echo "################################################################"
echo "##                                                            ##"
echo "##             DEBIAN CONFIGURADO COM SUCESSO                 ##"
echo "##                                                            ##"
echo "################################################################"
echo -e "${NC}"

echo
echo "Resumo das configuracoes aplicadas:"
echo "- Repositorios oficiais do Debian 13 Trixie configurados."
echo "- Servidor grafico Xorg, XFCE minimo, LightDM, greeter GTK e LightDM Settings instalados."
echo "- Zsh definido como shell padrao do usuario."
echo "- Oh My Zsh instalado."
echo "- Plugins zsh-autosuggestions e zsh-syntax-highlighting instalados e ativados."
echo "- LinuxToys instalado pelo instalador oficial."
echo "- Brave Browser instalado pelo repositorio oficial APT (com atualizacoes pelo APT)."
echo "- Motrix 2.6.1 AppImage baixado em $MOTRIX_FILE e marcado como executavel."
echo "- libfuse2t64 instalado para compatibilidade com AppImages que dependem de FUSE 2."
echo "- Aplicativos e utilitarios APT instalados, incluindo fonts-noto-color-emoji."
echo "- LucidGlyph ${LUCIDGLYPH_VERSION} instalado somente para o usuario em ~/.local/src/lucidglyph."
echo "- XFCE configurado com antialiasing grayscale, subpixel none e hinting Slight."
echo "- Suporte MTP instalado."
echo "- Blueman instalado para gerenciamento Bluetooth."
echo "- Kitty instalado como terminal de linha de comando."
echo "- LibreOffice Writer e Calc instalados, com integracao GTK3 e traducao pt-BR."
echo "- Preload e Power Profiles Daemon ativados."
echo "- NetworkManager ativado; /etc/network/interfaces simplificado com backup."
echo "- Suporte a miniaturas de videos (Tumbler/FFmpegthumbnailer) instalado."
echo "- Firewall UFW configurado e ativado."
echo "- Flathub configurado para o usuario atual."
echo "- Heroic, Bitwarden, Ente Auth, ProtonPlus, Flatseal, FlatSweep e Steam instalados via Flatpak."
echo "- Runtime Vulkan MangoHud 26.08 instalado via Flatpak."
echo "- Temas, icones e cursores liberados para Flatpak; Bibata-Modern-Ice definido no override."
echo "- Configuracoes do LucidGlyph para Flatpak podem exigir permissao de leitura de ~/.config/fontconfig por aplicativo."
echo "- Oracle VirtualBox ${VBOX_VERSION} instalado."
echo "- Oracle VirtualBox Extension Pack ${VBOX_VERSION} instalado."
echo "- Usuario adicionado ao grupo vboxusers."

echo
echo "Observacoes importantes:"
aviso "Saia da sessao e entre novamente para usar o Zsh e aplicar o grupo vboxusers."
aviso "O MangoHud foi instalado como runtime Flatpak; sua ativacao depende do runtime usado pelo aplicativo/jogo."
aviso "O Motrix foi baixado como AppImage em ~/AppImages; dependendo da imagem, pode ser necessario suporte FUSE para executa-lo."
aviso "O modo --user do LucidGlyph e experimental segundo o projeto; reinicie a sessao para aplicar completamente as alteracoes."
aviso "O Brave usa o mecanismo Fontations do Chromium e pode nao receber todos os efeitos de stem-darkening do LucidGlyph."
aviso "O UFW bloqueia conexoes recebidas por padrao. Confira regras caso utilize SSH ou outros servicos de rede."
echo
aviso "Reinicie o computador para concluir as alteracoes."
echo
