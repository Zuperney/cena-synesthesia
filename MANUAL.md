# Manual

1. [Instalar](#1-instalar)
2. [Ligar o Arena ao Synesthesia](#2-ligar-o-arena-ao-synesthesia)
3. [Testar](#3-testar)
4. [Usar nos seus vídeos](#4-usar-nos-seus-vídeos)
5. [Controles do efeito](#5-controles-do-efeito)
6. [Receitas](#6-receitas)
7. [As duas sources](#7-as-duas-sources)
8. [A cena Gradiente](#8-a-cena-gradiente)
9. [Quando algo não funciona](#9-quando-algo-não-funciona)
10. [Limites](#10-limites)

## 1. Instalar

No GitHub, clique em **Code > Download ZIP** e descompacte. Feche o Arena e o Synesthesia e copie:

| Copie | Para |
|---|---|
| a pasta `synesthesia/gradiente.synScene` inteira | a sua pasta de cenas do Synesthesia (a que está escolhida nas configurações dele) |
| as quatro pastas de dentro de `resolume/patches-do-wire` | `Documentos\Resolume Wire\Patches` |
| `resolume/composicao/Cena Synesthesia - Exemplo.avc` | `Documentos\Resolume Arena\Compositions` |

Copie as pastas inteiras. As sources guardam o shader em uma subpasta `Resource` e não funcionam sem ela.

## 2. Ligar o Arena ao Synesthesia

São três ligações: o vídeo que vai, o comando que vai e a imagem que volta.

```mermaid
flowchart LR
  A["Arena<br>camada Vídeos"] -- "vídeo por Spout<br>out-resolume" --> S["Synesthesia<br>cena Gradiente"]
  A -- "comando por OSC<br>porta 7001" --> S
  S -- "imagem pronta por Spout<br>Synesthesia" --> B["Arena<br>camada Retorno"]
  B --> P["Painel de LED"]
```

### 2.1 No Arena: o comando (OSC)

Em **Arena > Preferences > OSC**:

- ligue o **OSC Output**
- endereço: `127.0.0.1`
- porta: `7001`

### 2.2 No Arena: o vídeo que vai

Abra a composição **Cena Synesthesia - Exemplo**. A saída avançada não fica guardada na composição, por isso você monta uma vez, em **Output > Advanced**:

| Tela (Screen) | Saída | O que entra na slice (Input Source) |
|---|---|---|
| `out-resolume` | Spout, 1920 × 1080 | a camada **Vídeos** (Layer 1) |
| a do seu painel | a sua placa ou tela virtual | a camada **Retorno** (Layer 2) |

> [!IMPORTANT]
> A tela `out-resolume` precisa receber **só a camada Vídeos**, nunca a composição inteira. Se a composição inteira for para lá, a imagem que volta do Synesthesia entra de novo no Synesthesia e vira um túnel infinito.

### 2.3 No Synesthesia

Nas configurações:

- **OSC Input** ligado, porta `7001`
- entrada e saída **Spout** ligadas, com o nome de saída `Synesthesia`

Depois abra a cena **Gradiente** e escolha **Arena - out-resolume** como mídia. O controle **Video Na Moldura** liga sozinho quando a primeira cena é disparada.

### 2.4 No Arena: a imagem que volta

Na composição de exemplo a camada **Retorno** já tem a source Spout **Synesthesia**. Se ela aparecer vazia, abra primeiro o Synesthesia e arraste de novo a source **Synesthesia**, da aba **Sources**, para os clipes da camada. Essa camada fica em Blend Mode **Alpha**, com opacidade em 100%.

![As camadas da composição de exemplo](imagens/camadas.png)

## 3. Testar

Na camada **Vídeos**:

1. Clique em **Túnel Neon**. O vídeo vai para a direita, com a paleta Palco.
2. Clique em **Ondas de Luz**. A moldura fecha, o vídeo troca enquanto está escondido, e ela abre quase cheia com a paleta Aurora.

Se os dois funcionaram, está tudo ligado.

## 4. Usar nos seus vídeos

1. Coloque o vídeo na camada **Vídeos**.
2. Na aba **Effects**, procure **Cena Synesthesia Efeito** e arraste para cima **do clipe**.
3. Escolha a **Cena** e a **Paleta**.
4. Clique no clipe.

Cada clipe guarda a cena dele. O efeito não muda a imagem do vídeo, ele só manda o comando.

Mudar um controle com o clipe tocando também dispara na hora. É o jeito mais rápido de escolher.

### As oito cenas

| | | | |
|---|---|---|---|
| ![](imagens/cena-1.jpg) | ![](imagens/cena-2.jpg) | ![](imagens/cena-3.jpg) | ![](imagens/cena-4.jpg) |
| 1 · Vídeo Cheio | 2 · Entra a Moldura | 3 · Moldura no Centro | 4 · Vídeo à Direita |
| ![](imagens/cena-5.jpg) | ![](imagens/cena-6.jpg) | ![](imagens/cena-7.jpg) | ![](imagens/cena-8.jpg) |
| 5 · Vídeo à Esquerda | 6 · Vertical no Centro | 7 · Canto de Baixo | 8 · Vídeo Sai |

## 5. Controles do efeito

![Os controles do efeito no Arena](imagens/efeito.png)

| Controle | O que faz | Começa em |
|---|---|---|
| **Cena** | Para onde o vídeo vai. Em **Nenhuma**, o clipe não mexe na moldura | Nenhuma |
| **Tempo** | Segundos que a moldura leva para chegar, de 0,1 a 6 | 1,2 s |
| **Paleta** | As cores do fundo. **Não Mexer** deixa como está | Não Mexer |
| **Sair** | Botão: fecha a moldura agora | |
| **Troca Suave** | Ao clicar, primeiro fecha a moldura e depois abre na cena nova | desligado |
| **Sair no Final** | Escreva aqui a duração do clipe em segundos. A moldura fecha sozinha e termina junto com ele. Em 0, fica desligado | 0 |

Blend Mode e Opacity são do próprio Arena. Deixe como estão.

### Como acertar a Troca Suave

O vídeo precisa trocar no exato momento em que a moldura está fechada. Para isso, no **Transition** do clipe que vai entrar:

- tipo de mistura: **Cut**
- duração: **o dobro do Tempo**. Com Tempo em 1,2 s, use 2,4 s

O Cut troca a imagem na metade da transição, e é ali que a moldura acabou de fechar. Se você mudar o Tempo, mude a duração junto.

## 6. Receitas

**Vídeo entra e fica.** Cena: qualquer uma. Troca Suave desligada.

**Vídeo entra, toca uma vez e some.** Escreva a duração do clipe em **Sair no Final** e coloque o clipe para tocar uma vez só.

**Trocar de vídeo sem mostrar o corte.** Ligue **Troca Suave** e ajuste o Transition como acima.

**Trocar só a cor.** Cena em **Nenhuma**, Paleta na cor que você quer.

**Trocar só o lugar.** Paleta em **Não Mexer**.

**Limpar o palco.** Aperte **Sair**. Dá para mapear esse botão em MIDI ou no teclado pelo menu **Shortcuts** do Arena.

## 7. As duas sources

Ficam na aba **Sources** do Arena e servem de vídeo de teste ou de fundo. As duas fazem loop sem emenda.

### Túnel Neon

| Controle | O que faz |
|---|---|
| Velocidade | Rapidez. Negativo anda para trás |
| Quantidade | Quantos anéis aparecem |
| Arredondar | De quadrado (0) a círculo (100) |
| Torção | Torce o túnel para um lado ou para o outro |
| Falhas | Quantas paredes ficam apagadas |
| Brilho, Cor 1, Cor 2, Fundo | Luz e cores |

### Ondas de Luz

| Controle | O que faz |
|---|---|
| Velocidade | Rapidez. Negativo anda para trás |
| Linhas | Quantas linhas formam o relevo |
| Altura | Tamanho dos morros |
| Brilho, Cor da Frente, Cor do Fundo, Fundo | Luz e cores |

## 8. A cena Gradiente

Ela também funciona sozinha, sem o Arena. Comece por **Visual Pronto**, que monta tudo de uma vez, e depois mude o que quiser. No Synesthesia, cada controle tem uma explicação curta.

| Grupo | Para quê |
|---|---|
| Visual | Visuais prontos, disparo de cena e tempo |
| Cor | 25 paletas, cinco cores editáveis, tom, brilho e saturação |
| Forma | Manchas, Quatro Cantos, Linear, Radial, Cônico, Espiral e Girassol, com o movimento |
| Acabamento | Dobras de seda, luz suave, grão de filme e vinheta |
| Som | Quanto o grave, a batida e o espectro mexem na imagem |
| Moldura | Estilo, lugar e tamanho do vídeo |
| Faixas | Veneziana e vidro canelado |

**As paletas:** Palco, Pôr do Sol, Aurora, Oceano, Violeta Neon, Fogo, Tropical, Arco-íris, Ciano e Coral, Ouro, Gelo, Preto e Branco.
**Escuras:** Meia-Noite, Vinho, Brasa, Floresta, Abissal, Grafite, Dourado.
**Claras:** Nuvem, Lavanda, Menta, Pêssego, Sorvete, Amanhecer.

## 9. Quando algo não funciona

| O que acontece | O que olhar |
|---|---|
| Clico e a moldura não mexe | A cena **Gradiente** está aberta? O OSC Output do Arena e o OSC Input do Synesthesia estão ligados, os dois em `7001`? |
| Continua sem mexer | A opacidade do clipe ou da camada está em 0? Com 0 o Arena nem roda o efeito |
| Funcionava e parou | Outro programa pode estar usando a porta 7001. O `osc.py escutar` faz isso enquanto está aberto |
| A moldura abre vazia ou preta | A mídia escolhida no Synesthesia é **Arena - out-resolume**? Confira também a tela Spout em Output > Advanced |
| A imagem se repete dentro dela mesma | A tela `out-resolume` está recebendo a composição inteira. Coloque só a camada Vídeos |
| A camada Retorno fica vazia | O Synesthesia precisa estar aberto com a saída Spout ligada. Arraste a source de novo |
| Não acho o efeito ou as sources | Confira se as pastas estão em `Documentos\Resolume Wire\Patches` e reabra o Arena |
| Na Troca Suave dá para ver o vídeo trocando | O Transition precisa ser **Cut**, com o dobro do Tempo |
| Aparece marca d'água | Veja a nota sobre licença do Wire no [README](README.md#o-que-você-precisa) |

Para saber de que lado está o problema, mande o comando sem passar pelo Arena (precisa do Python 3):

```
py ferramentas/osc.py enviar /controls/gradiente/cena/raw 4
```

Rode na pasta do projeto. Se o Windows disser que o `py` não existe, instale o Python pelo [python.org](https://www.python.org/downloads/). Se aparecer "Python não foi encontrado", você digitou `python`: troque por `py`.

Se a moldura mexer, o Synesthesia está certo e o problema está no Arena. Se não mexer, é o contrário.

## 10. Limites

- **Sair no Final não descobre a duração sozinho.** O Arena não conta ao patch quanto o clipe dura, então você escreve. Se pausar, pular ou mudar a velocidade do clipe, a saída não acompanha.
- Um clipe em loop com **Sair no Final** sai uma vez e continua tocando escondido até você clicar de novo.
- Se a moldura já estiver fechada, a **Troca Suave** espera o Tempo do mesmo jeito.
- O efeito foi feito para ficar **no clipe**. Não testamos na camada.
- Não medimos o atraso da volta completa, do Arena ao Synesthesia e de novo ao Arena. Se o vídeo tiver som que precise de sincronia exata, confira antes.
- Não testamos salvar presets dentro do Synesthesia com esta cena.
- Testado em um computador só, com Windows 11 e saída 1920 × 1080.
