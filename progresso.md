# Registro do Projeto — Pós-instalação Debian 13 + XFCE

> Um comando (`curl -fsSL .../install.sh | bash`) deve reproduzir neste projeto
> exatamente o sistema atual: temas instalados globalmente, configs do XFCE
> aplicadas no usuário, painel restaurado, LightDM com tema/wallpaper/NumLock.

Última atualização: 2026-12-20 — **Etapa 1 concluída. Etapa 2/7: git + publicação.**

---

## Etapa 1 — Inspeção e inventário (concluída em 2026-12-20)

Método: leitura dos prints, listagem (`tar -t`) e leitura de `index.theme`/
`cursor.theme` dentro de cada arquivo compactado (extração só em
`/tmp/opencode/inspecao/`, **nada da pasta original foi alterado/apagado**),
comparação com o sistema atual via `xfconf-query` (canais `xsettings`,
`xfwm4`, `xfce4-desktop`) e inspeção de `/etc/lightdm/`.

### 1.1 Inventário da pasta (arquivos reorganizados)

Os arquivos originais foram **movidos** para subpastas organizadas no repositório:

| Local no repo | Conteúdo | Tamanho |
|---|---|---|
| `assets/themes/07-Skeuos-Violet-20220629.tar.xz` | Tema Skeuos Violet (Dark/Light + variantes) | 279 KB |
| `assets/themes/City_XFCE_color_pack.tar` | Pack de temas **xfwm4** "City XFCE" (10 cores) | 40 KB |
| `assets/icons/Bibata-Modern-Ice.tar.xz` | Cursor Bibata Modern Ice | 1,7 MB |
| `assets/icons/Reversal-purple.tar.xz` | Ícones Reversal purple + purple-dark | 6,0 MB |
| `assets/icons/excluido-do-repo/Reversal-blue.tar.xz` | Reversal-blue — **deixado de fora** (não estava em prints) | 6,0 MB |
| `assets/wallpaper/1417728.png` | Wallpaper 3840×2160 (Gojo, tons roxos) | 4,5 MB |
| `assets/xfce-panel/xfce-panel.tar.bz2` | Backup do painel (`config.txt`, formato do `xfce4-panel-profiles`) | 1,2 KB |
| `docs/prints/` | 4 prints de Aparência/Mouse (PNG) | 144 KB total |
| `scripts/instalar-debian13-xfce-final.sh` | Script melhorado com todas as config novas | 659 linhas |
| `progresso.md` | Este arquivo de registro | ~13 KB |

Total do repositório: ~19 MB compactados (**GitHub aguenta sem Releases** —
limite 100 MB por arquivo, nenhum passa de 6 MB).

Checksums SHA-256 (referência para conferir cópias futuras):

```
a68cae60c4dc706350e194ebc91c5fe48bc7bc9d59e119555834a2a7ee5078ef  assets/icons/Bibata-Modern-Ice.tar.xz
efe28d2a938e106c781a1503f3f941e4b493921564a1bc5087294335ff4b0803  assets/icons/Reversal-purple.tar.xz
b31d437c16ba093b031d0f042cd581d935dc0cb164eb5c801a42eb70a736ee96  assets/themes/07-Skeuos-Violet-20220629.tar.xz
eba090a2266c30b222d482ec19b4398a876ef4c355c4a23eba6b1edef13e9c4a  assets/themes/City_XFCE_color_pack.tar
0bd9600887c3b228819b88240542fbb26516f2d9c09f398d7200915d78d87f1f  assets/wallpaper/1417728.png
e2ffb1d0d1f52a50b16e36030f8fae122906099def7a537b5ae7d4f5ab7ab0cb  assets/xfce-panel/xfce-panel.tar.bz2
f131c70a1b87507325d42241de73f1194616393739968e93d0ce4607c363875a  excluido-do-repo/Reversal-blue.tar.xz
```

### 1.2 O que os prints mostram (configuração selecionada hoje)

| Tela | Item | Valor selecionado |
|---|---|---|
| Aparência → Estilo | Tema GTK | **`Skeuos-Violet-Dark`** (Gtk3, Gtk2) |
| Aparência → Estilo | "Definir um tema do Xfwm4 correspondente, se existir" | **Desligado** |
| Aparência → Ícones | Tema de ícones | **`Reversal-purple-dark`** |
| Aparência → Fontes | Fonte padrão | **Sans Regular 11** |
| Aparência → Fontes | Fonte Mono espaçada padrão | **Monospace Regular 10** |
| Aparência → Fontes | Habilitar suavização | Marcado |
| Aparência → Fontes | Hinting | **Discreto** (slight) |
| Aparência → Fontes | Ordem de subpixel | **Nenhum** |
| Aparência → Fontes | DPI personalizada | **96** (marcado) |
| Mouse e touchpad → Tema | Ponteiro do mouse | **`Bibata-Modern-Ice`**, **tamanho 24** |

### 1.3 Conferência com o sistema atual (`xfconf-query`) — bate 100% com os prints

Canal `xsettings` (valores que o script agora aplica via `set_xfconf`):

```
/Net/ThemeName          Skeuos-Violet-Dark
/Net/IconThemeName      Reversal-purple-dark
/Gtk/CursorThemeName    Bibata-Modern-Ice
/Gtk/CursorThemeSize    24
/Gtk/FontName           Sans 11            ← a UI mostra "Sans Regular 11"
/Gtk/MonospaceFontName  Monospace 10
/Xft/Antialias 1   /Xft/Hinting 1   /Xft/HintStyle hintslight   /Xft/RGBA none   /Xft/DPI 96
```

Canal `xfwm4` — **detalhe que NÃO aparece nos prints** (só conferindo ao vivo):

```
/general/theme         City XFCE violet    ← tema da borda/janela é o do pack City, NÃO o Skeuos-XFWM
/general/title_font    Sans Bold 9         ← fonte do título da janela (manter como está no backup)
/general/title_alignment center            (padrão, não precisa setar)
```

> Por isso o toggle "tema do Xfwm4 correspondente" está desligado: quem manda
> na janela é o `City XFCE violet`, vindo do `themes/City_XFCE_color_pack.tar`.
> Esse pack contém apenas temas de xfwm4 (`xfwm4/themerc` + PNGs/XPMs), nas
> cores: emerald, grass, lemon, lime, ocean, ruby, tangerine, **violet**,
> watter, wine. Sem ele, o xfwm4 cai para um tema padrão.

Canal `xfce4-desktop` (wallpaper atual):

```
/backdrop/screen0/monitor0/image-path  /home/jonas/Imagens/Wallpaper/1417728.png
/backdrop/screen0/monitor0/image-show  true
/backdrop/screen0/monitor0/image-style 5        ← 5 = Zoomed (preencher a tela)
```

### 1.4 Estrutura dos arquivos compactados (resumo)

- **`07-Skeuos-Violet-20220629.tar.xz`**: 18 pastas de 1º nível —
  `Skeuos-Violet-Dark`/`Light` (gtk-2.0/3.0/4.0 + `index.theme`), variantes
  `*-GNOME_38+36/40+41/42`, `*-FullPanel-*` e `*-XFWM`/`*-XFWM-HiDPI` (só `xfwm4/`). Hoje
  todas estão em `/usr/share/themes/`. Quem vale é o `xsettings` do usuário.
- **`City_XFCE_color_pack.tar`** (0,5 MB descompactado, 960 entradas): só
  `xfwm4/`. Extrair inteiro para `/usr/share/themes/` (com nomes com espaço).
- **`Bibata-Modern-Ice.tar.xz`** (26,8 MB descompactado, 149 entradas):
  pasta única `Bibata-Modern-Ice/` com `cursor.theme` + `cursors/`. Vai
  para `/usr/share/icons/`.
- **`Reversal-purple.tar.xz`** (37,8 MB descompactado, 37.761 entradas):
  duas pastas — `Reversal-purple` e **`Reversal-purple-dark`** (a selecionada).
  Vai para `/usr/share/icons/`. Inclui `icon-theme.cache` pronto.
- **`Reversal-blue.tar.xz`** (37,8 MB): `Reversal-blue` e `Reversal-blue-dark`.
  **Deixado de fora** do repo e do script de instalação (não estava em nenhum print).
- **`Wallpaper/1417728.png`**: PNG 3840×2160 RGB, 4,5 MB. Em uso hoje
  como `~/Imagens/Wallpaper/1417728.png` com `image-style 5` (Zoomed).
- **`perfil do xfce-panel/xfce-panel.tar.bz2`** → `config.txt`: formato
  `xfce4-panel-profiles`. 1 painel topo, 14 plugins em ordem definida.
  Restaurável com `xfce4-panel-profiles load`.

### 1.5 Script melhorado (`scripts/instalar-debian13-xfce-final.sh`, 659 linhas)

O script agora inclui (além do já existente):

1. **Verificação de assets** no início (se os arquivos compactados estão em
   `assets/` do repositório).
2. **Função `set_xfconf`** — aplica propriedades do XFCE no usuário normal,
   sem sudo. Se o `xfconfd` estiver rodando, usa `xfconf-query`; fora da
   sessão, grava XML persistente que o `xfconfd` carregará no próximo login.
3. **Configurações XFCE aplicadas** (todas via `set_xfconf`):
   - Fonte GTK: `Sans 11` (Sans Regular 11)
   - Fonte Monospace: `Monospace 10`
   - Cursor: `Bibata-Modern-Ice`, tamanho 24
   - Tema GTK global: `Skeuos-Violet-Dark`
   - Tema de ícones global: `Reversal-purple-dark`
   - Antialias: 1, Hinting: 1, HintStyle: `hintslight`, RGBA: `none`
   - DPI: 96
   - Wallpaper: copiado para `/usr/share/backgrounds/` e definido no
     `xfce4-desktop` (caminho global, o LightDM lê sem problema)
   - Painel XFCE: restaura o perfil do backup via `xfce4-panel-profiles load`
4. **LightDM configuração** (seção 15B): define `greeter-session=slick-greeter`
   no `lightdm.conf` (o Slick já vem com tema/fundo/NumLock ativo), e
   garante que o wallpaper/global temas/ícones/cursor estejam disponíveis
   globalmente em `/usr/share/`.
5. Mantém o **LucidGlyph** instalado em modo `--user` (sem alterar arquivos do
   sistema) e o **override Flatpak** de temas/cursor.
6. Melhorias menores: backups com timestamp, download para `.part` antes de mover,
   idempotência em plugins Zsh/Oh My Zsh/Flatpak.

### 1.6 Decisões importantes

| Decisão | Justificativa |
|---|---|
| **Reversal-blue de fora** | Não apareceu em nenhum print; mantido em `excluido-do-repo/` apenas para referência. |
| **Greeter Slick (não GTK)** | O sistema hoje tem `/etc/lightdm/slick-greeter.conf` já configurado com tema Skeuos-Violet-Dark, ícones Reversal-purple-dark, cursor Bibata-Modern-Ice, fundo `1417728.png` e `activate-numlock=true`. O GTK greeter está tudo comentado/padrão. O script agora garante o Slick. |
| **Tema xfwm4 = City XFCE violet** | Descobrido ao vivo via `xfconf-query`; o pack `City_XFCE_color_pack.tar` fornece os temas das janelas. Sem ele, o xfwm4 usa tema padrão. |
| **Fonte do relógio do painel = Sans 10** | Vindo do backup `config.txt` do `xfce4-panel-profiles`. Manter fiel ao pedido de restauração do perfil. |
| **Fonte do título da janela = Sans Bold 9** | Valor atual no `xfwm4`; decisão foi mantê-lo para não alterar o que o usuário tem hoje (opcional na Etapa 4). |
| **Wallpaper global em `/usr/share/backgrounds/`** | O LightDM (via Slick Greeter) e o `xfconf-query` ambos leem de caminhos globais; copiar do `assets/wallpaper/` para lá no script. |

### 1.7 Estrutura organizada do repositório (já realizada)

```
.
├── assets/
│   ├── icons/
│   │   ├── Bibata-Modern-Ice.tar.xz
│   │   └── Reversal-purple.tar.xz
│   ├── themes/
│   │   ├── 07-Skeuos-Violet-20220629.tar.xz
│   │   └── City_XFCE_color_pack.tar
│   ├── wallpaper/
│   │   └── 1417728.png
│   └── xfce-panel/
│       └── xfce-panel.tar.bz2
├── docs/
│   └── prints/           (4 prints de aparência/mouse)
├── excluido-do-repo/
│   └── Reversal-blue.tar.xz   (fora do script/instalação)
├── progresso.md          (este arquivo de registro)
└── scripts/
    └── instalar-debian13-xfce-final.sh   (script principal melhorado)
```

### 1.8 Próximos passos (Etapa 2/7 — Configuração do Git/GitHub e publicação)

- [x] Estrutura de pastas organizada (assets/, docs/, scripts/, excluido-do-repo/).
- [x] Script melhorado com: verificação de assets, `set_xfconf` function, fonte/Sans 11, tema, ícone, cursor, wallpaper global, painel profile, LightDM Slick greeter.
- [x] **Definições da Etapa 2/7:**
  - [x] Nome do repositório: `debian-minimal` (público — verificado que não há dados sensíveis).
  - [x] LightDM/Greeter: Slick Greeter (já configurado no script, tema/ícone/cursor/wallpaper/NumLock garantidos).
  - [x] Dados sensíveis: nenhum encontrado nos arquivos do projeto (sem .env, senhas, tokens, chaves SSH).
- [ ] **Etapa 7.1:** Instalar git (`sudo apt install -y git`) e, opcionalmente, o GitHub CLI (`sudo apt install -y gh`).
- [ ] **Etapa 7.2:** Configurar identidade do git (`git config --global user.name "Seu Nome"` / `git config --global user.email "seu@email"`).
- [ ] **Etapa 7.3:** Inicializar o repositório local (`git init`, `git add -A`, `git commit -m "init"`).
- [ ] **Etapa 7.4:** Criar o repositório remoto `debian-minimal` no GitHub (via navegador: https://github.com/new, público, sem .gitignore/README inicial).
- [ ] **Etapa 7.5:** Adicionar remote e fazer push (`git remote add origin git@github.com:SEU_USUARIO/debian-minimal.git` ou HTTPS; `git branch -M main`; `git push -u origin main`).
- [ ] **Etapa 7.6:** Gerar `README.md` com o comando de instalação em uma linha:
  `curl -fsSL https://raw.githubusercontent.com/SEU_USUARIO/debian-minimal/main/scripts/install.sh | bash`
- [ ] **Etapa 7.7:** (Opcional) Criar `scripts/install.sh` bootstrap que faz o clone/download e roda o script principal.

**Resumo do que já ficou pronto:**
- [x] Etapa 1 — inventário completo, decisões registradas.
- [x] Arquivos reorganizados em `assets/`, `docs/`, `excluido-do-repo/`.
- [x] Script `instalar-debian13-xfce-final.sh` melhorado com todas as config novas (fonte, tema, ícone, cursor, wallpaper, painel, LightDM).
- [ ] Etapa 7 — instalação do git, criação do repo no GitHub, push, geração do README.md e install.sh.

## Instruções para configurar o Git/GitHub e publicar o repositório

Como você não tem git/gh instalado nem está autenticado no terminal, siga estes passos exatos:

### Passo 1 — Instalar git (obrigatório) e opcionalmente o GitHub CLI

No terminal do Debian (sua sessão atual ou uma nova):

```bash
# Atualizar lista de pacotes
sudo apt update

# Instalar git (obrigatório)
sudo apt install -y git

# Opcional: instalar a GitHub CLI (irá abrir o navegador para login)
sudo apt install -y gh
```

### Passo 2 — Configurar seu nome e e-mail no git

Escolha um dos dois métodos:

**Método A: Apenas git (sem gh)**

```bash
git config --global "Seu Nome" "seu@exemplo.com"
git config --global user.email "seu@exemplo.com"
# Verifique: git config --list | grep name email
```

**Método B: GitHub CLI (gh) — recomendo se quiser usar o `gh repo create`**

```bash
gh auth login
# Follow os prompts no terminal:
#   - Which account? GitHub.com
#   - What is your preferred protocol? HTTPS
#   - Authenticate with a one-time code (github will give you a URL)
#   - Quando o navegador abrir, faça login e autorize
#   - Escolha se quer salvar as credenciais no keyring
```

### Passo 3 — Criar o repositório remoto no GitHub (via navegador)

Como você disse que está logado no GitHub no navegador:

1. Abra https://github.com/new em seu navegador.
2. **Repository name:** `debian-minimal` (exatamente isso).
3. **Description:** (opcional) "Repositório de pós-instalação automatizada para Debian 13 XFCE".
4. **Visibility:** Selecione **Public** (já verificamos que não há dados sensíveis).
5. **Initialize this repository with:** Deixe **Nenhum** (nenhum .gitignore, nem README, nem license — queremos adicionar nosso conteúdo do zero).
6. Clique em **Create repository**.

### Passo 4 — Inicializar o repositório local e fazer o push

Na pasta do seu projeto (`/home/jonas/Projetos/Debian-xfce`):

```bash
# 1. Inicializar git
git init

# 2. Adicionar todos os arquivos (inclui assets/, scripts/, docs/, progresso.md)
git add -A

# 3. Fazer o commit inicial
git commit -m "init: estrutura do repositório debian-minimal com script melhorado e assets"

# 4. Adicionar o remote (use HTTPS ou SSH, depende do que configurou no passo 2)
#   Se usou gh auth login com HTTPS, use:
git remote add origin https://github.com/seu_usuario/debian-minimal.git
#   Se preferir SSH e já tem chave configurada, use:
# git remote add origin git@github.com:seu_usuario/debian-minimal.git

# 5. Renomear branch para main e fazer push
git branch -M main
git push -u origin main
```

**Na primeira push**, se usou HTTPS, o git pedirá seu nome de usuário e o **token pessoal** (ou sua senha da GitHub). Para não digitar toda vez:

- **Opção mais simples:** Depois do primeiro push bem-sucedido, o git vai "lembrar" as credenciais no credencial helper do Git (credencial cache por 15 minutos, ou pode setar para mais tempo).
- **Ou gerar um token:** Em https://github.com/settings/tokens, gere um token (scopes: `repo`), copie-o e use na URL: `https://usuario:TOKEN@github.com/usuario/debian-minimal.git`. O git vai pedir o token apenas na primeira vez.

### Passo 5 — Gerar o README.md com o comando de instalação em uma linha

Depois do push, o repositório estará no GitHub. Agora vou gerar o `README.md` e o `scripts/install.sh` bootstrap. Para isso, preciso do seu **nome de usuário do GitHub** para montar a URL correta no comando `curl | bash`.

Você pode me dizer seu usuário agora, ou posso deixar um placeholder `SEU_USUARIO` no README.md para você substituir depois.

O `README.md` terá este conteúdo (exemplo):

```markdown
# debian-minimal

Repositório de pós-instalação automatizada para Debian 13 (Trixie) com Ambiente Gráfico XFCE.

## Como usar (um único comando)

Depois de formatar seu Debian, rode apenas este comando no terminal (conexão com a internet necessária):

```bash
curl -fsSL https://raw.githubusercontent.com/SEU_USUARIO/debian-minimal/main/scripts/install.sh | bash
```

Isso fará o seguinte:
1. Baixará/cloneará este repositório para uma pasta temporária.
2. Executará o script `scripts/instalar-debian13-xfce-final.sh` já dentro do seu novo sistema.
3. Aplicará todos os temas (Skeuos-Violet-Dark, City XFCE violet), ícones (Reversal-purple-dark), cursor (Bibata-Modern-Ice), fontes (Sans 11), wallpaper (1417728.png) e configurações do painel XFCE.
4. Configurará o LightDM (tela de login) com o mesmo visual.
5. Limpará arquivos temporários ao final.

## Estrutura do repositório

```
.
├── assets/           (temas, ícones, wallpaper, backup do painel)
├── docs/prints       (prints originais de configuração)
├── scripts/
│   └── instalar-debian13-xfce-final.sh   (script principal melhorado)
└── progresso.md      (este registro de desenvolvimento)
```

## Decisões tomadas

- Tema GTK: **Skeuos-Violet-Dark**; Tema xfwm4: **City XFCE violet**.
- Ícones: **Reversal-purple-dark**; Cursor: **Bibata-Modern-Ice** (tamanho 24).
- Fonte: **Sans Regular 11**; DPI: **96**; Antialias: **ativo**, Hinting: **slight**, RGBA: **none**.
- Greeter do LightDM: **Slick** (com NumLock ativo, mesmos temas/ícones/cursor e wallpaper).
- Painel XFCE: restaurado do backup `assets/xfce-panel/`.
- **Reversal-blue** foi deixado de fora (não estava nos prints).
```

### Passo 6 — (Opcional) Criar o scripts/install.sh bootstrap

Este script fica na raiz do repositório e pode ser chamado direto ou pelo `curl | bash`. Ele faz o clone/download e executa o script principal:

```bash
#!/usr/bin/env bash
set -Eeuo pipefail

# Pasta temporária para trabalhar
TMPDIR="$(mktemp -d)"
cd "$TMPDIR"

# Clone do repositório (substitua SEU_USUARIO pelo seu nome real)
git clone https://github.com/SEU_USUARIO/debian-minimal.git . 2>/dev/null || \
  git clone git@github.com:SEU_USUARIO/debian-minimal.git .

# Torna o script principal executável e roda ele
chmod +x scripts/instalar-debian13-xfce-final.sh
bash scripts/instalar-debian13-xfce-final.sh

# Limpeza
rm -rf "$TMPDIR"
```

Depois de criado o repo e fazer o push, eu posso ajudar a criar esse `install.sh` e atualizar o `README.md` com a URL correta.

---

**Próximo passo prático:** Instale o `git` no seu Debian (Passo 1 acima), depois me informe seu **usuário do GitHub** (o nome que aparece no perfil, tipo `jonas` ou outro) para eu gerar o `README.md` e o `install.sh` com a URL correta. Depois seguimos para o Push e conclusão.