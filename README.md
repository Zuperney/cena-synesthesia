# Cena Synesthesia

Clique em um vídeo no **Resolume Arena** e o **Synesthesia** monta a cena em volta dele: a moldura desliza para o lugar, o fundo muda de cor e o vídeo aparece dentro.

![Troca entre dois clipes: a moldura fecha, o vídeo troca escondido e ela abre em outro lugar](imagens/troca-suave.gif)

Tudo acontece ao vivo: o vídeo vai do Arena para o Synesthesia por Spout, o comando vai por OSC, e a imagem pronta volta para o Arena, também por Spout. O GIF foi montado com cerca de 4 quadros por segundo; no palco o movimento é liso.

Este repositório é um **objeto de estudo**: funciona para usar em show e explica como cada parte foi feita.

## Por onde começar

| Quero... | Leia |
|---|---|
| instalar e usar | [Manual](MANUAL.md) |
| entender como funciona por dentro | [Como funciona](COMO-FUNCIONA.md) |
| praticar | [Exercícios](COMO-FUNCIONA.md#exercícios) |

## O que tem aqui

| Pasta | Conteúdo |
|---|---|
| `synesthesia/gradiente.synScene` | A cena Gradiente: 25 paletas, 7 formas, moldura para vídeo, reação ao som e 11 visuais prontos |
| `resolume/patches-do-wire` | O efeito que dispara as cenas e duas sources animadas, Túnel Neon e Ondas de Luz |
| `resolume/composicao` | Uma composição de exemplo, já montada |
| `ferramentas/osc.py` | Um programa pequeno para mandar e espiar mensagens OSC |

![A composição de exemplo aberta no Arena](imagens/arena.png)

## O que você precisa

- **Windows.** A ligação de vídeo usa Spout. No Mac o equivalente é o Syphon, mas não testamos.
- **Resolume Arena.** Feito e testado no 7.29.
- **Synesthesia Pro.** Feito e testado no 1.25.4. O OSC só existe na versão Pro.
- **Resolume Wire**, se quiser abrir e estudar os patches. Feito no 7.28.

> [!NOTE]
> Os patches estão em formato aberto (`.wire`), para dar para estudar. Só testamos em um computador com tudo instalado. Sem licença do Wire, a imagem pode sair com marca d'água, então teste antes de levar para um evento. A Resolume diz que patches [compilados](https://resolume.com/support/en/wire-patch-compiling) não mostram essa marca para quem recebe, mas compilar exige licença do Wire.

## Créditos e licença

Código, shaders e patches sob licença [MIT](LICENSE): use, mude e compartilhe, mantendo o aviso da licença.

A ideia visual do gradiente veio do [CSS Gradient](https://cssgradient.io/). Os patches e os shaders foram escritos com ajuda do Claude, da Anthropic.

Resolume e Synesthesia são produtos de seus donos. Este projeto não é oficial de nenhum dos dois.
