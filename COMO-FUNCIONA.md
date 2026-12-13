# Como funciona

Este texto é para quem quer entender, mudar ou refazer. Para só usar, o [Manual](MANUAL.md) basta.

## A ideia

Cada programa faz o que sabe fazer melhor. O Arena guarda e dispara os vídeos. O Synesthesia desenha a moldura e o fundo, reagindo ao som. O que faltava era um avisar o outro, e isso é um efeito do Wire que manda mensagens OSC quando o clipe toca.

```mermaid
sequenceDiagram
  participant V as Você
  participant A as Arena
  participant W as Efeito (Wire)
  participant S as Synesthesia
  V->>A: clica no clipe
  A->>W: o clipe começou
  W->>S: OSC paleta, tempo e cena
  A->>S: vídeo por Spout
  S->>S: a moldura desliza
  S->>A: imagem pronta por Spout
```

## As mensagens

Vão por UDP para `127.0.0.1`, porta `7001`.

| Endereço | Valor |
|---|---|
| `/controls/gradiente/cena/raw` | inteiro, 1 a 8 |
| `/controls/gradiente/tempodacena/raw` | segundos, com decimais |
| `/controls/gradiente/paleta/raw` | inteiro, 0 a 24 |

A regra do Synesthesia é `/controls/{cena}/{controle}`, tudo minúsculo e sem o `_`. Assim `tempo_da_cena` vira `tempodacena`. O `/raw` no final pede o valor de verdade; sem ele, o número é lido como uma posição de 0 a 1 no controle.

Isto é o que chega de verdade ao clicar em Ondas de Luz, com a Troca Suave ligada. A primeira coluna são segundos:

```
  1.064  /controls/gradiente/paleta/raw  [2]
  1.064  /controls/gradiente/cena/raw  [8]
  1.065  /controls/gradiente/tempodacena/raw  [1.2]
  2.280  /controls/gradiente/cena/raw  [2]
```

A cena 8 fecha a moldura. Um Tempo depois (1,2 s), a cena 2 abre no lugar novo.

Repare que o tempo chegou **depois** da cena. Mensagens OSC soltas não têm ordem garantida. Por isso o script da cena espera dois quadros antes de começar a andar.

Veja você mesmo, com o Synesthesia fechado:

```
python ferramentas/osc.py escutar 20
```

## O efeito do Wire

Abra `Cena Synesthesia Efeito` no Wire. São quatro partes:

```mermaid
flowchart LR
  TP["Transport Play<br>o clipe tocou"] --> G{"Troca Suave?"}
  G -- não --> C["manda a Cena"]
  G -- sim --> F["manda a cena 8"]
  F --> D["espera um Tempo"] --> C
  OC["On Change<br>mexeram no controle"] --> C
  TT["Transport Time<br>segundos desde o clique"] --> M{"passou de<br>duração − Tempo?"}
  M -- sim --> F8["manda a cena 8"]
  B["botão Sair"] --> F8
```

- **Entrada.** `Transport Play` avisa uma vez por clique.
- **Edição.** `On Change` avisa quando alguém mexe em um controle.
- **Saída automática.** `Transport Time` conta os segundos e um `Greater` compara com a duração que você escreveu menos o Tempo.
- **Imagem.** `Texture In` ligado direto no `Texture Out`. O vídeo passa intacto.

Os `Gate` deixam o aviso passar ou não. Um deles segura a paleta quando está em **Não Mexer**, que por dentro vale −1.

A pasta traz também `Cena Synesthesia`, a primeira versão: uma source, que dispara a partir de um clipe próprio em vez de ficar em cima do vídeo. Ela tem menos nós e é boa para começar a estudar.

## A cena do Synesthesia

| Arquivo | Papel |
|---|---|
| `scene.json` | Lista os 40 controles e os quatro passes |
| `script.js` | Roda uma vez por quadro. Decide cores e posição da moldura |
| `main.glsl` | Roda uma vez por pixel. Desenha |

**O script** (`script.js`) guarda uma lista de lugares, cada um com centro, largura e altura. Disparar uma cena é andar do lugar atual ao novo em `tempo_da_cena` segundos, com uma curva que começa e termina devagar: `6x⁵ − 15x⁴ + 10x³`. Depois de ler o comando, ele volta o controle para 0, senão a mesma cena não dispararia duas vezes seguidas.

**O shader** (`main.glsl`) desenha em etapas:

1. `fundoBuf`: gradiente e faixas, em 1920 × 1080.
2. `sedaBuf`: a altura das dobras de tecido, em 640 × 360.
3. `haloBuf` e `haloBuf2`: o fundo borrado na horizontal e depois na vertical, em 480 × 270.
4. Passe final: junta tudo, coloca o vídeo e a moldura.

Os passes borrados são pequenos de propósito. Ninguém vê a diferença em uma imagem sem detalhe, e a placa de vídeo trabalha bem menos.

As cores são misturadas em **OKLab**, um espaço de cor feito para parecer uniforme ao olho. Misturar azul com amarelo em RGB passa por um cinza sujo; em OKLab, o caminho fica limpo.

## As sources

Cada uma é um shader ISF dentro de um patch. Os arquivos estão em `Resource/ISF`, são curtos e têm comentários.

**Túnel Neon** usa o logaritmo da distância ao centro como profundidade. Com isso os anéis crescem na mesma proporção, e o olho lê como perspectiva. O loop fecha porque o relógio anda exatamente 24 anéis e o sorteio das falhas se repete a cada 24.

**Ondas de Luz** desenha as linhas de trás para a frente. Cada uma escurece o que está abaixo dela antes de se desenhar, e é isso que dá o relevo. O loop fecha porque o tempo anda em **círculo** dentro do ruído: depois de uma volta, está no mesmo ponto.

## O que aprendemos no caminho

Descobrimos testando, com Arena 7.29 e Wire 7.28. Em outras versões pode ser diferente.

**Wire e Arena**

- `Transport Play` avisa de novo quando você clica no mesmo clipe, mas não quando o loop recomeça.
- `Transport Time` em segundos é tempo real desde o clique. Ignora a velocidade do clipe e não zera no loop.
- O patch não tem como saber a duração do clipe.
- Com opacidade 0, o Arena para de rodar o patch.
- No `Gate`, verdadeiro deixa passar o `input0`, e falso o `input1`. Trocar os dois faz vazar mensagem.
- Salvar o patch no Wire atualiza os efeitos já colocados no Arena, sem perder os ajustes.
- Dentro do Wire, o `TIME` do ISF fica parado em 0. Por isso um oscilador dente de serra faz o papel de relógio.
- O Y de `gl_FragCoord` vem invertido. Para saber o que é em cima, use `isf_FragNormCoord`.

**OSC**

- Uma porta, um ouvinte. Um programa de teste esquecido aberto rouba as mensagens e parece defeito do patch.
- O Arena escuta na 7000 e fala na 7001. O Synesthesia escuta na 7001.

**Desenho**

- Para esconder uma troca, dá para usar a própria animação: o corte acontece enquanto a moldura está fechada, e não precisa de fusão.
- A moldura só se move quando alguém manda. O som mexe na luz e na cor, nunca no lugar do vídeo.

## Exercícios

Do mais fácil ao mais difícil. Faça uma cópia antes de mexer.

1. **Mande um comando na mão.** Com `osc.py enviar`, leve o vídeo para a esquerda em 4 segundos. Quantas mensagens são necessárias?
2. **Mude uma paleta.** Em `script.js`, troque as cinco cores de uma linha de `PALETAS`. Cada cor são três números de 0 a 1.
3. **Mude o ritmo do túnel.** Em `Tunel_Neon.isf`, mude `CICLO` de 24 para 12. O que acontece com a velocidade? O loop continua sem emenda?
4. **Quebre o loop de propósito.** Em `Ondas_de_Luz.isf`, troque `volta` por `vec2(relogio * 4.0, 0.0)`. Ache o momento da emenda e explique por que ela apareceu.
5. **Crie a nona cena.** Canto de cima, à esquerda. Você vai mexer em `LUGARES` e `CENAS` no `script.js`, no controle `cena` do `scene.json` e na lista do efeito no Wire. Cuidado: o lugar 10 é especial (`ESCONDIDA`).
6. **Faça o efeito comandar outro controle**, como `forma` ou `seda`. Use a regra de endereços lá de cima.
7. **Leve para outra cena do Synesthesia.** O que precisa mudar no patch, e o que a outra cena precisa ter?
