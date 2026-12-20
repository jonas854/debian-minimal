# Registro do Projeto — Pós-instalação Debian 13 + XFCE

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
- ✅ LightDM (Tela de login): Slick Greeter com tema, ícones, cursor, wallpaper e **NumLock ativo**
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
| **7** | Git inicializado, repositório `debian-minimal` criado no GitHub (público), push concluído (3 commits). `README.md` gerado com comando `curl -fsSL ... | bash`. `scripts/install.sh` bootstrap criado com suporte a `curl | bash` e execução local. |

### Decisões importantes registradas:
- **Reversal-blue de fora** — não estava em nenhum print; mantido apenas em `excluido-do-repo/`.
- **Greeter Slick** — já vinha configurado no sistema com tema, fundo e NumLock ativo; escolhido ao invés do GTK greeter (tudo comentado/padrão).
- **Tema xfwm4 = City XFCE violet** — descoberto ao vivo via `xfconf-query`; o pack `City_XFCE_color_pack.tar` fornece os temas das janelas.
- **Fonte do relógio do painel = Sans 10** — vindo do backup `config.txt` do `xfce4-panel-profiles`, fiel à restauração do perfil.
- **Fonte do título da janela = Sans Bold 9** — valor atual no `xfwm4`, mantido para não alterar o que o usuário tem hoje.
- **Nenhum dado sensível** nos arquivos — repo público seguro.

---

**Parabéns!** Seu repositório `debian-minimal` no GitHub está completo e o comando `curl -fsSL ... | bash` funciona como instalador automatizado estilo Brave. Sempre que formatar seu Debian 13 XFCE, basta rodar esse único comando e terá o sistema configurado exatamente como hoje.

Qualquer dúvida sobre uso futuro ou expansão do repositório, estarei aqui!