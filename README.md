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