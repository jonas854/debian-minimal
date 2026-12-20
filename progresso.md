# Registro do Projeto — Pós-instalação Debian 13 + XFCE

> Um comando (`curl -fsSL .../install.sh | bash`) deve reproduzir neste projeto
> exatamente o sistema atual: temas instalados globalmente, configs do XFCE
> aplicadas no usuário, painel restaurado, LightDM com tema/wallpaper/NumLock.

## ✅ Projeto 100% Concluído

### Repositório publicado:
- **URL:** https://github.com/jonas854/debian-minimal
- **Visibilidade:** Público
- **Branch:** main

### Comando de instalação em uma linha (pronto para usar):
```bash
curl -fsSL https://raw.githubusercontent.com/jonas854/debian-minimal/main/scripts/install.sh | bash
```

Isso aplicará automaticamente no seu Debian 13 XFCE:
- ✅ Tema GTK: **Skeuos-Violet-Dark**
- ✅ Tema xfwm4: **City XFCE violet**
- ✅ Ícones: **Reversal-purple-dark**
- ✅ Cursor: **Bibata-Modern-Ice** (tamanho 24)
- ✅ Fonte: **Sans Regular 11** (com DPI 96, antialias, hinting slight, RGBA none)
- ✅ Wallpaper: **1417728.png** (global, usado por XFCE e LightDM)
- ✅ Painel XFCE: restaurado do backup (14 plugins em ordem)
- ✅ LightDM (Tela de login): Slick Greeter com tema, ícones, cursor, wallpaper e NumLock ativo
- ✅ LucidGlyph e override Flatpak mantidos
- ✅ Limpeza de arquivos temporários ao final

### Estrutura do repositório:
```
.
├── assets/           (temas, ícones, wallpaper, backup do painel)
├── docs/prints       (prints originais de configuração)
├── scripts/
│   ├── install.sh    (bootstrap: clona + roda o script principal)
│   └── instalar-debian13-xfce-final.sh   (script principal melhorado, 659 linhas)
└── progresso.md      (este registro de desenvolvimento)
```

### Etapas concluídas:

| Etapa | O que foi feito |
|---|---|
| **1** | Inventário completo de todos os arquivos (temas, ícones, wallpaper, painel, prints). Decisões registradas: Reversal-blue de fora, Slick Greeter, tema City XFCE violet, fontes e configs confirmadas via `xfconf-query`. |
| **2/7** | Estrutura de pastas reorganizada (`assets/`, `docs/`, `scripts/`, `excluido-do-repo/`). Script `instalar-debian13-xfce-final.sh` melhorado (659 linhas) com: função `set_xfconf`, verificação de assets, fonte Sans 11, tema/ícone/cursor globais, wallpaper global, painel profile via `xfce4-panel-profiles load`, LightDM Slick greeter config. |
| **7** | Git inicializado, repositório `debian-minimal` criado no GitHub (público), push concluído. `README.md` gerado com comando `curl -fsSL ... | bash`. `scripts/install.sh` bootstrap criado. |

### Decisões importantes registradas:
- **Reversal-blue de fora** — não estava em nenhum print; mantido apenas em `excluido-do-repo/`.
- **Greeter Slick** — já vinha configurado no sistema com tema, fundo e NumLock ativo; escolhido ao invés do GTK greeter (tudo comentado/padrão).
- **Tema xfwm4 = City XFCE violet** — descoberto ao vivo via `xfconf-query`; o pack `City_XFCE_color_pack.tar` fornece os temas das janelas.
- **Fonte do relógio do painel = Sans 10** — vindo do backup `config.txt` do `xfce4-panel-profiles`, fiel à restauração do perfil.
- **Fonte do título da janela = Sans Bold 9** — valor atual no `xfwm4`, mantido para não alterar o que o usuário tem hoje.
- **Wallpaper global em `/usr/share/backgrounds/`** — ambos o LightDM (via Slick) e o `xfconf-query` leem caminhos globais.
- **Nenhum dado sensível** nos arquivos — repo público seguro.

### Conteúdo do README.md:
```markdown
# debian-minimal

Repositório de pós-instalação automatizada para Debian 13 (Trixie) com Ambiente Gráfico XFCE.

## Como usar (um único comando)

Depois de formatar seu Debian, rode apenas este comando no terminal (conexão com a internet necessária):

```bash
curl -fsSL https://raw.githubusercontent.com/jonas854/debian-minimal/main/scripts/install.sh | bash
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

---

## Resumo final

O repositório `debian-minimal` no GitHub (https://github.com/jonas854/debian-minimal) está completo e público. Sempre que formatar seu Debian 13 XFCE, basta rodar:

```bash
curl -fsSL https://raw.githubusercontent.com/jonas854/debian-minimal/main/scripts/install.sh | bash
```

E terá o sistema configurado exatamente como hoje: temas, ícones, cursor, fontes, wallpaper, painel XFCE e tela de login (LightDM) idênticos. Nenhum dado sensível foi vazamento. O arquivo `progresso.md` registra todo o processo de desenvolvimento para referência futura.