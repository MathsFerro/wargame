# Guia de UI

Padrão visual das UIs do jogo. Use como base ao criar ou redesenhar uma tela, sem reler as imagens de `docs/refs/ui/` a cada vez. As telas seguem o modelo 14 (`docs/refs/ui/Modelo14/`): blocos soltos em mosaico, no lugar de uma janela com lista. A implementação de referência é a tela de loadout (`src/client/Loadout/`), com as peças comuns em `src/client/Ui/TileElements.luau`. A loja, o Profile, o Top 100, o `Updates`, o menu de Settings, o Scoreboard e a escolha de time também o seguem.

## Princípios

- **Celular primeiro:** tudo cabe em 667x375, com alvos de toque de pelo menos 44 px.
- **Claro e legível:** fundos em azul-acinzentado, não em preto. Texto branco sobre fundo escuro ou médio.
- **Para crianças:** textos curtos em inglês e em caixa alta, estados reconhecíveis pela cor e pelo símbolo, não só pelo texto.
- **Uma ação em destaque por painel:** só o que o jogador deve tocar chama atenção; o resto fica calmo.
- **Formas retas:** blocos com canto quase reto (2 px) e borda escura de 2 px.
- **Mosaico:** blocos soltos sobre o fundo, sem janela em volta. Rolagem só onde a lista é longa por natureza (ranking, novidades e trilha de níveis).
- **Sem imagens para o que dá para desenhar:** cadeado, barras, faixas e marcas são feitos por código.

## Escala em telas grandes

As medidas do HUD são em pixels, no fator 1 do `ScreenScaleModule` (ver [architecture.md](../architecture.md#ui)): acima de 1280x720 o HUD e os botões de toque crescem, e no celular por toque encolhem, sem nenhum alvo de toque abaixo de 44 px (`createRoot` recebe o lado do menor botão da tela). Não crie escala própria em um elemento novo do HUD. Janelas e telas têm o ajuste próprio: uma medida fixa de desenho, ampliada ou reduzida por inteiro por um `UIScale` (ver Estrutura de uma tela).

## Tipografia

Todos os textos do jogo usam uma só família, a Montserrat, em dois pesos do `UiConfig`: `TitleFont` (Black) para títulos, botões, placar e números de destaque, e `Font` (Bold) para o resto. `Font` e `TitleFont` de `SettingsConfig.Menu` são eles. Não use outro peso. Uma letra maiúscula ocupa em média 0,6 do `TextSize` (`FontCharacterWidth`), então confira se o texto cabe em 667x375. Tamanhos em pixels, na medida de referência da tela.

| Uso | Fonte | Tamanho |
| --- | --- | --- |
| Botão principal da tela (`DEPLOY`) | `TitleFont` | 28 |
| Título de menu ou janela, nome do item no painel e no bloco grande | `TitleFont` | 20 a 22 |
| Aba | `TitleFont` | 18 |
| Botão de um bloco ou do painel (`CHANGE`, `EQUIP`) | `TitleFont` | 16 (até 14 quando dois dividem a linha) |
| Nome do item em bloco menor | `Font` | 13 a 16 |
| Nome no cartão da trilha | `Font` | 12 (até 11 em nomes longos) |
| Descrição | `Font` | 13 |
| Rótulo de bloco, classe do item, atributos e nó da trilha | `Font` | 12 |
| Etiqueta de bloqueio, selo pequeno e título de coluna | `Font` | 11 |

No HUD, nada menor que 13; as exceções, onde o espaço é curto, usam 11 ou 12: o nome no cartão do `LEVEL UP!` e o `STEAL` sobre a bandeira. Nas telas do modelo 14, o mínimo é 11 (etiquetas, selos e nomes que encolhem para caber), e o texto de leitura fica em 12 ou mais. Texto sobre fundo claro ou sobre miniatura leva `TextStrokeTransparency` de 0,4 a 0,5.

## Cores

As cores comuns às janelas ficam em `src/shared/UiConfig.luau`. A fonte também está lá. O texto branco e o amarelo de destaque vêm de `SettingsConfig.Menu`, que o HUD também usa. As cores de uso de uma só tela ficam na config dela (as da tabela abaixo que não estão no `UiConfig` estão em `LoadoutConfig.Screen`, e `CloseColor` em `SettingsConfig.Menu`).

| Papel | Chave | RGB | Transparência |
| --- | --- | --- | --- |
| Fundo de tela cheia | `BackdropColor` | 38, 44, 60 | 0,35 |
| Corpo da janela e bloco | `BodyColor` | 46, 52, 68 | 0 |
| Cabeçalho | `HeaderColor` | 72, 80, 102 | 0 |
| Card e botão neutro | `CardColor` | 84, 93, 118 | 0 |
| Card selecionado | `SelectedCardColor` | 112, 123, 153 | 0 |
| Fundo de miniatura | `PreviewColor` | 128, 139, 168 | 0 |
| Borda | `BorderColor` | 24, 28, 40 | 0 |
| Trilho de barra | `TrackColor` | 28, 32, 44 | 0 |
| Cartão bloqueado da trilha | `LockedCardColor` | 63, 70, 88 | 0 |
| Texto principal | `Menu.TextColor` | 240, 240, 240 | 0 |
| Texto secundário | `MutedTextColor` | 218, 223, 236 | 0 |
| Destaque de seleção | `Menu.AccentColor` | 255, 198, 36 | 0 |
| Ação em destaque | `HighlightButtonColor` | 255, 204, 0 | 0 |
| Texto sobre amarelo | `DarkTextColor` | 20, 14, 8 | 0 |
| Confirmar e comprar | `DeployColor` | 46, 184, 76 | 0 |
| Marca de ativo | `EquippedMarkColor` | 46, 170, 74 | 0 |
| Bloqueado, fechar (`X`) e atributo pior | `LockedColor` | 216, 58, 48 | 0 |
| Desativado | `DisabledButtonColor` | 98, 103, 116 | 0 |
| Fechar de janela anterior ao modelo 14 (menu de compra do Self-revive) | `CloseColor` | 255, 118, 26 | 0 |
| Selo que chama atenção | `BadgeColor` | 224, 48, 56 | 0 |
| Ouro: borda, título e barra do bloco dourado | `GoldColor` | 255, 210, 74 | 0 |
| Fundo do bloco dourado | `GoldTileColor` | 74, 63, 30 | 0 |

As cores dos times nos menus ficam em `TeamConfig.Teams` (`MenuColor` e, mais escura, `MenuDarkColor`): azul 42, 95, 168 e 27, 58, 104; vermelho 176, 58, 50 e 110, 34, 30.

**Reuso:** uma cor que passe a ser usada por uma segunda tela vai para o `UiConfig`. Não copie valores.

## Espaçamentos e medidas

Em pixels de desenho da tela (ver Estrutura de uma tela).

| Medida | Valor |
| --- | --- |
| Faixa livre no topo da tela | 52 |
| Padding das abas até as bordas do cabeçalho | 10 |
| Vão entre blocos e entre o cabeçalho e o conteúdo | 6 |
| Vão entre o conteúdo e o botão principal | 8 |
| Altura do cabeçalho | 32 |
| Altura do botão principal, do `CHANGE`, do botão de preço e do `X` | 44 |
| Contorno de destaque (cartão visto, `EQUIP`, moldura amarela) | 3 |

## Estrutura de uma tela

De trás para a frente, na tela de loadout (`LoadoutLayout.luau`):

1. Fundo de tela cheia: um `TextButton` modal, que segura os toques.
2. Conjunto centralizado na largura, da barra do Roblox (`GuiService.TopbarInset`, com 2 px de folga, `TopbarGap`) até o pé da tela, com 1% da tela livre de cada lado e embaixo (`EdgeMargin`). Um `UIScale` uniforme amplia a medida de desenho, de 655 px de largura fixa e altura de pelo menos 311 (`DesignSize` em `LoadoutConfig.Screen`); a altura que sobra na tela vai para o conteúdo das abas, que por isso se posiciona e se mede por `UDim2` com `Scale` na vertical. As medidas das telas são em pixels de desenho.
3. Faixa da barra do topo livre, para os botões do Roblox, o aviso da tela (em uma `ScreenGui` própria, com `TopbarSafeInsets`) e o `X` do canto.
4. Cabeçalho com as abas à esquerda e, no canto direito, a barra de nível: um trilho `TrackColor` de 108 px, da altura das abas, que enche com a XP dentro do nível no amarelo escurecido do bloco de nível do HUD, com `LEVEL N` em `TitleFont` 14 por cima (`LoadoutLevelBadge.luau`). Sem os dados carregados, não aparece.
5. Conteúdo da aba: blocos soltos sobre o fundo, sem janela em volta. Todas as abas usam a mesma área.
6. Botão principal (verde, 360x44) no pé, solto, com a mensagem de recusa à direita (14) e, sem ela, um aviso pequeno da aba (11, `MutedTextColor`).

**Menu por cima da tela** (menu do `CHANGE`, `LoadoutChangeMenu.luau`): enche a largura da tela, com 4 px de margem, no mesmo topo e no mesmo pé do conjunto. O host é filho do fundo, com `UIScale` próprio no mesmo fator; a medida de desenho dele acompanha a proporção da tela, e a trilha é refeita quando ela muda. O aviso da tela continua à vista na barra do topo.

**Janela por cima de botões:** `Active` em um `Frame` não segura o clique nos botões que ficam atrás dele. Uma janela ou menu que cobre botões esconde o que está atrás (o menu do `CHANGE` põe `Visible = false` no conjunto) ou usa um `GuiButton` como fundo (o fundo do loadout e o véu do Settings).

`ScreenInsets` segue o [architecture.md](../architecture.md#ui).

## Componentes

### Bloco

A unidade do mosaico (`TileElements.createTile`): fundo `BodyColor`, canto de 2 px e borda escura de 2 px, solto sobre o fundo da tela. Cada bloco mostra uma coisa só: no alto, um rótulo curto, tamanho 12 (`PRIMARY`, `GADGET`); abaixo, maior, o nome ou o número; e, no máximo, um botão. Quando o bloco inteiro é o botão (escolha de time), leva contorno branco de 3 px.

### Mosaico

A disposição dos blocos de uma aba, em medidas fixas de desenho, com 6 px entre eles e sem rolagem. O bloco mais importante é o maior e leva o único botão amarelo; os demais botões são neutros.

- **Loadout** (`LoadoutMosaic.luau`, `LoadoutConfig.Screen.Mosaic`): três colunas. Em cima, a primária, com dois terços da largura (rótulo, nome em 22, miniatura de lado com 240 px, quatro barras de atributo e o `CHANGE` amarelo), e a secundária (rótulo, nome em 16, miniatura e `CHANGE` neutro). Embaixo, uma fileira de 62 px: gadget e arremessável (miniatura de 56 px, rótulo, nome em 14 e `CHANGE` quadrado) e o bloco dourado.
- **Loja:** ver Blocos da loja.
- **Profile** (`ProfilePanel.luau`): cartão do jogador à esquerda (188 px, contorno amarelo de 3 px, com o bloco dourado no pé) e, à direita, seis blocos de número em grade 3x2 (o número em até 22 sobre o rótulo em 11) e duas listas lado a lado, com título em 12.
- **`Updates`** (`UpdatesPanel.luau`): bloco dourado à esquerda (188 px) e, à direita, os blocos de texto em duas colunas, de altura livre, com rolagem.

### Bloco dourado

`TileElements.createGoldTile`: fundo `GoldTileColor` e borda `GoldColor`, para o que é prêmio ou novidade e não é botão: `NEXT UNLOCK` (loadout e Profile, `LoadoutNextUnlockTile.luau`) e `WHAT'S NEW` (`Updates`). O título vai em `GoldColor`, e a barra de progresso, em `GoldColor` sobre `TrackColor`. Some quando não há o que mostrar.

### Fechar (`X`)

`TileElements.createCloseButton`: quadrado de 44 px em `LockedColor`, com `X` branco em `TitleFont` 22 (`UiConfig.Tile`). Fica no header do Settings, no canto do menu do `CHANGE` e, no toque, no canto da tela (ver Botões de menu no toque). Só um `X` por vez: o menu que tem o próprio esconde o do canto.

### Gomos

`TileElements.createPips` e `setPips`: uma fileira de gomos iguais, com 3 px entre eles, para uma contagem pequena e com teto, como as vagas de um time na escolha de time. Os cheios levam a cor do dado; os vazios, uma cor escura que combine com o fundo (a do time ou `TrackColor`).

### Botão de preço

`TileElements.createPriceButton`: verde (`DeployColor`), com 44 px de altura e o preço lido do Roblox (`R$ 149`). Nas ofertas principais da loja ele é amarelo, com texto escuro. Sem compra, dá lugar a `COMING SOON`, cinza; comprado, a `✔ OWNED`, em `CardColor` com contorno verde.

### Botão de ação em destaque

A ação que o jogador deve tocar no painel (ex.: `EQUIP`).

| Estado | Fundo | Texto | Contorno | Animação |
| --- | --- | --- | --- | --- |
| Disponível | amarelo | escuro | branco, 3 px | pulsa até 1,04 em 0,6 s, ida e volta |
| Já ativo | `CardColor` | branco, com `✔` | verde, 2 px | nenhuma |
| Bloqueado | cinza | branco, diz o que falta | vermelho, 2 px | nenhuma |
| Em andamento | cinza | branco | escuro, 2 px | nenhuma |

O botão que pulsa é ancorado no centro, para crescer sem sair do lugar, e o tween é cancelado fora do estado disponível e no `Destroy`.

O `CHANGE` (`LoadoutChangeButton.luau`) não pulsa: amarelo com texto escuro no bloco principal e `CardColor` nos demais, com 44 px de altura e o ícone de troca desenhado por código (`LoadoutElements.createSwapIcon`) antes do texto. Em bloco baixo, é um quadrado de 44 px só com o ícone.

### Aba da janela

No cabeçalho, à esquerda: 82 px de largura, 26 de altura desenhada, 44 de área de toque e vão de 6 px, com até 7 letras em `TitleFont` 18 (`TabWidth` e as demais medidas em `LoadoutConfig.Screen`). A marcada fica amarela com texto escuro; as outras, em `SelectedCardColor` com texto branco.

**Selo de aba:** `NEW` em branco, tamanho 13, sobre `BadgeColor`, com 34x18 px e borda escura, 4 px à direita da aba, parado e sem capturar toques. Só cabe na última aba, porque ocupa o lugar da seguinte.

**Rolagem:** só nas listas longas (Top 100, `Updates` e a trilha de níveis). A barra segue `UiConfig.ScrollBar` (6 px, com 4 px de folga), e o conteúdo deixa o lugar dela livre.

### Blocos da loja

Aba `Shop` (`src/client/Shop/`, medidas em `ShopConfig.Mosaic`): um mosaico fixo, sem rolagem.

- **VIP:** à esquerda, na altura toda, com 252 px: degradê dourado, contorno de 3 px em ouro que pulsa, brilho atravessando, coroa de `src/client/Vip/CrownIcon.luau`, título em ouro (30) e uma vantagem com estrela por linha, com as palavras principais coloridas.
- **Starter Pack:** faixa azul de pelo menos 52 px, com o título, uma linha de conteúdo e o botão à direita.
- **2x XP:** dois blocos de pelo menos 58 px lado a lado, cada um com o ícone sobre um quadrado colorido (roxo no pessoal, verde no do time), o título, duas linhas curtas e o botão à direita.
- **Pequenos:** quatro blocos, de pelo menos 101 px, com o ícone, o título (12) e uma linha de estado (11) em cima do botão, que ocupa a largura do bloco.

As três fileiras da direita dividem por igual a altura que sobrar na tela, com o conteúdo no meio de cada bloco.

O botão de compra tem 44 px de altura: amarelo nas ofertas principais (VIP, Starter Pack e 2x XP) e verde nos pequenos. O consumível com saldo mostra `HAVE N` em amarelo na linha de estado. Os selos são `BadgeColor`, no canto de cima à direita; o de economia de um bloco pequeno tem duas linhas (`SAVE` e a porcentagem), pulsa e é atravessado por um brilho. No `Low`, sem brilho, pulso nem ícones flutuando. Textos curtos, em caixa alta, com mínimo de 11 (`MinTextSize`).

O menu de compra da tela de morte (`ShopContent.createReviveCards`) continua com o card anterior: ícone, título, uma linha de explicação, `You have: N` e o botão com o preço na largura toda.

### Cartão de item

Cartão da trilha de níveis (`LoadoutTrackCard.luau`, medidas em `LoadoutConfig.Screen.Track`): a miniatura sobre `PreviewColor`, com 4 px até as bordas, e o nome embaixo, em 12 (encolhe até 11; sozinho na coluna, pode ter duas linhas).

- **Visto:** fundo `SelectedCardColor` e contorno amarelo de 3 px.
- **Ativo:** `✔` verde (`EquippedMarkColor`) em um quadrado de 16 px, no canto de cima à direita da miniatura.
- **Bloqueado:** fundo `LockedCardColor`, miniatura escurecida pela própria cor (`LockedIconColor`) e, no canto de cima à esquerda, uma etiqueta vermelha de 48x16 com cadeado e o requisito curto (`LV 8`; de um pacote, `PACK`).

A área que corta o conteúdo (`ScrollingFrame`) precisa de `UIPadding` da espessura do maior contorno.

### Trilha de níveis

No menu do `CHANGE` (`LoadoutTrack.luau`, `LoadoutTrackColumns.luau` e `LoadoutTrackScroller.luau`): mostra o que cada nível libera em um slot.

- **Barra:** 8 px de altura, em `TrackColor`, com o preenchimento amarelo até o último nó aberto em sequência.
- **Nós:** um de 52x26 por nível com item (`LV 8`) e, no fim, o do pacote (`PACK`). Aberto, fica amarelo com texto escuro; fechado, `LockedCardColor`.
- **Colunas:** sob cada nó, até 2 cartões empilhados, com 8 px entre eles; o que passar abre outra coluna, sem nó.
- **Largura:** se todas as colunas cabem com pelo menos 70 px, enchem a área e a trilha não rola; senão, ficam com 108 px e a trilha rola para os lados.
- **Rolagem:** no toque, arrastando, com a dica `SWIPE ▶` em amarelo ao lado do `X`; com mouse e teclado, setas de 30 px nas pontas (`◀` e `▶`, apagadas no fim do curso) e a roda do mouse, 2 colunas por passo. Ao abrir, a trilha rola até o item equipado.

### Painel do item

No pé do menu do `CHANGE` (`LoadoutItemDetail.luau` e `LoadoutItemActions.luau`, medidas em `LoadoutConfig.Screen.Detail`): um painel `HeaderColor` de 102 px de altura.

- **Miniatura:** à esquerda, com 150 px de largura, sobre `PreviewColor`, as armas de lado.
- **Nome:** em `TitleFont` 20, com a classe do item embaixo, em `MutedTextColor` 12 (`ASSAULT RIFLE`, `GADGET`, `THROWABLE`).
- **Atributos (ou a descrição):** abaixo da classe, em linhas de 14 px, comparados com o item equipado (ver Barra de comparação). Gadget e arremessável mostram a descrição, em `MutedTextColor` 13.
- **Botões:** à direita, em uma área de 206x48. O botão de ação ocupa a área inteira (texto 16); quando há compra, divide a linha meio a meio com o botão verde (`REACH LV 8` e `BUY R$ 149`), os dois com texto até 14.
- **Bloqueado:** a miniatura escurece pela própria cor (`LockedIconColor`), e uma faixa vermelha de 18 px no pé dela traz o cadeado e `LEVEL 8` (de um pacote, o nome dele, como `STARTER PACK`).

### Barra de atributo

Rótulo à esquerda (42 px), barra no meio e valor à direita (44 px), em texto 12 (`LoadoutStatBars.luau`, `LoadoutConfig.Screen.StatBars`). Mais cheia é sempre melhor. Os rótulos são curtos (`DMG`, `RATE`, `LOAD`, `MAG`). No bloco da arma equipada, a barra tem 6 px e é amarela (`AccentColor`).

### Barra de comparação

`TileElements.createCompareBar` e `setCompareBar`: a barra de atributo do painel do item, com 8 px, comparada com o valor do item equipado. Verde (`DeployColor`) se o valor é melhor, vermelha (`LockedColor`) se é pior e amarela (`AccentColor`) se é igual ou sem referência. Um risco branco de 2 px, que passa 2 px acima e abaixo da barra, marca o valor do equipado.

### Janela sem tela cheia

O menu de Settings, o Scoreboard e a escolha de time: borda e canto no próprio conjunto, em medida de desenho ampliada ou reduzida por inteiro.

- **Settings** (`src/client/Settings/`, `SettingsConfig.Menu`): janela de 527x335 de desenho, sobre um véu (`GuiButton`) que escurece o que está atrás. Header de 52 px com o título, o `Reset` e o `X`. À esquerda, as categorias em blocos de 110 px de largura, com o ícone sobre o nome; a escolhida fica amarela. À direita, um bloco por ajuste: os deslizantes com `−` e `+` de 44 px, e as escolhas lado a lado, em partes iguais, cada uma em um bloco com as opções em botões (`On` verde, `Off` vermelho, as demais escolhidas em amarelo). No toque, em jogo, fica compacta no alto e à esquerda, sem véu e sem o `X` do header, e a lista rola.
- **Scoreboard** (`src/client/Scoreboard/`, `ScoreboardConfig`): quadro de 655 px de largura com moldura amarela de 3 px, no centro da área abaixo da faixa de 52 px, que acompanha a tela até 1,5 vez. Faixa de cima de 32 px, com o título (20) e o nome do mapa (12) à esquerda e a legenda do modo, em amarelo (12), à direita; o placar e o cronômetro ficam só no HUD. Uma coluna por time, em `TrackColor`: faixa de 20 px na cor do time, com o nome em branco e os títulos das colunas (11), e uma linha por vaga. A coluna do próprio time tem contorno branco. Sem `X` próprio.
- **Escolha de time** (`src/client/Team/TeamSelectScreen.luau`, `TeamConfig.SelectScreen`): só o título `CHOOSE YOUR TEAM`, em uma caixa de 340x44 com contorno amarelo, e os dois blocos dos times, de 238x270, com 16 px entre eles, direto sobre o jogo. Cada bloco é o botão inteiro, na cor do time (`MenuColor`): bandeira desenhada por código, nome (43), `PLAYERS N/10` com os gomos das vagas, `FLAGS n/5` e, no pé, uma faixa amarela de 52 px com `JOIN BLUE`. O time que não aceita a escolha fica cinza, com o selo `FULL` sobre a bandeira e `TEAM IS FULL` na faixa. A recusa do server aparece abaixo dos blocos, em amarelo (14), só quando acontece. O conjunto fica abaixo do placar do topo, sem cobri-lo, e deixa 52 px livres de cada lado, para a coluna dos botões de menu.

### Linha de tabela

`CardColor` opaco, com 2 ou 3 px entre as linhas. A linha do próprio jogador usa `SelectedCardColor` e uma barra amarela de 3 ou 4 px à esquerda. Texto de 13 a 15.

### Ranking

Aba `Top 100` (`src/client/Leaderboard/`, medidas em `LeaderboardConfig.Panel`).

- **Categorias:** à esquerda, seis botões de 100x44 em uma coluna, com vão de 2 px e texto 14; a marcada fica amarela. A coluna desce ao lado do botão principal.
- **Pódio:** no alto da lista, rolando com ela, com 104 px de altura: três blocos lado a lado, em ouro, prata e bronze (`PodiumColors`), o primeiro no meio e os outros dois 10 px mais baixos. Cada um tem a posição, a foto do avatar (36 px), o nome (12), o valor (15) e o detalhe (11). O do próprio jogador leva contorno amarelo; posição vazia não aparece.
- **Linhas:** a partir do quarto, as de **Linha de tabela**, com 28 px de altura e 3 px entre elas: posição (`#4`) à esquerda, nome no meio (cortado com reticências) e valor à direita (15), com o detalhe ao lado, em `MutedTextColor` 13. São criadas aos poucos, 25 por frame.
- **Linha própria:** fixa abaixo da lista, com 36 px e contorno de 3 px.
- **Avisos:** ao lado do botão principal, no lugar do aviso pequeno. Carregando, vazio e indisponível são um texto de 16 no centro da lista.

### Escolha entre opções

A marcada fica amarela com texto escuro; as outras, em `SelectedCardColor` com texto branco.

### Fundo com foto

Na votação de mapa e no loading (`src/client/Map/MapImage.luau`): a foto preenche o card ou a tela com `ScaleType` Crop, sob um véu `BorderColor` com transparência 0,45, e o texto leva contorno. Sem foto, fica o fundo liso do componente.

### Tela de loading

Tela cheia, com o texto e o nome do item no centro e, abaixo, uma barra em cápsula amarela (`Hud/ProgressBar.luau`, 320x18).

### Botão de toque

Redondo, com fundo preto a 0,65 de transparência e ícone branco desenhado por código (`src/client/Input/TouchIcons.luau`), ocupando 60% do botão. Ligado, o fundo fica branco e o ícone preto. O tamanho segue a importância da ação (80, 60 ou 50 px) e nunca fica abaixo de 44. Valores em `src/shared/TouchButtonConfig.luau`; botão novo usa `createRoundButton`.

## Botões de menu no toque

Settings, loadout e Scoreboard: coluna no meio da borda esquerda, desenho de 36 px no fator 1 em uma área de toque de pelo menos 44, fundo preto a 0,65 de transparência, sem borda. Com o Settings, o Scoreboard ou a tela de loadout abertos, os três somem, e um `X` vermelho (ver Fechar) fica no canto superior direito, a 8 px das bordas, e fecha o menu de cima; ele some quando o menu aberto tem o próprio `X` (menu do `CHANGE`) ou só fecha por outro botão. Fora do toque, os botões vão para a barra do topo, no visual de janela (44 px, opaco, com borda). Botão novo entra por `SettingsElements.createTopbarButton` e `src/client/Hud/MenuButtons.luau`; valores em `src/shared/UiConfig.luau`.

## Blocos do HUD no topo

Placar e widget de XP (`src/client/Hud/HudBox.luau`, medidas em `UiConfig.HudBox`): blocos retos, sem contorno, com 30 px de altura, 3 px entre eles e transparência 0,2, número em `TitleFont` 22 e legenda de 15 embaixo, que pode passar da largura dos blocos. O bloco neutro é `BorderColor`; o de um número leva a cor dele (time ou nível) escurecida em 30%. O menu do martelo (`src/client/Construction/ConstructionMenu.luau`) usa os mesmos blocos, com as setas no amarelo do nível, logo acima da barra de itens.

## HUD embaixo

Vida, escudo e terra ficam sempre no canto inferior esquerdo, em qualquer tela e entrada: falta de espaço se resolve diminuindo, nunca subindo. Em tela de celular, a barra de itens é desenhada menor que a área de toque dos slots (pelo menos 44 px).

Um efeito com tempo (`src/client/XpBoost/XpBoostHud.luau`) fica empilhado sobre a terra, no fator dela: selo amarelo de texto escuro, o tempo em branco ao lado e, à direita, um painel `BodyColor` a 0,2 de transparência com a explicação. Nada captura toques.

## Referências por elemento

Para os elementos fora da janela, o formato vem das imagens; as cores e fontes acima valem para o que for criado ou redesenhado. Regras de jogo e medidas já decididas estão no [GDD](../game-design.md), que prevalece.

| Elemento | Imagem | Formato |
| --- | --- | --- |
| Telas e menus | `ui/Modelo14/` (`M14A` a `M14C` e `T14...`) | Mosaico de blocos, trilha de níveis, bloco dourado, `X` vermelho e uma imagem por tela (loja, Profile, Top 100, `Updates`, Settings, Scoreboard e escolha de time). Onde a imagem e este guia divergem, vale o guia: o Scoreboard não tem placar nem cronômetro, e a escolha de time tem só o título e os blocos. |
| Barra de itens | `ui/Inventario/InventoryRef1.png` e `InventoryRef2.png` | Slots quadrados com miniatura, número no canto, equipado com contorno branco e nome junto. |
| Recarga de item | `ui/Inventario/InventoryRef3_ItemCooldown.png` | Anel sobre o item escurecido, com os segundos no centro. |
| Killfeed | `ui/KillFeed/KillFeedUIRef1.png` | Faixa escura: nome, ícone da arma, nome, nas cores dos times. |
| XP e nível | `ui/Level/LevelUIRef1.png` | Blocos do HUD do topo: barra amarela com o texto de XP dentro e nível ao lado. |
| Placar | `ui/Placar/PlacarRef1.png` | Kills de cada time nas pontas, barras indo ao centro e cronômetro no meio. |
| Barra de progresso | `ui/Progressbar/ProgressbarRef1.png` | Barra arredondada, contorno escuro grosso e brilho claro no topo do preenchimento. |

As barras de vida e escudo não seguem a `Progressbar`: são retas, nos blocos do HUD (`src/client/Hud/BlockBar.luau`), com trilho em `CardColor` e preenchimento liso. A cápsula arredondada fica na tela de loading.

## Entrada das telas

Na loja e nas abas `Loadout` e `Top 100`, os blocos surgem um depois do outro, crescendo, pelo `src/shared/Modules/EntranceModule.luau` (valores em `UiConfig.Entrance`). A entrada toca ao abrir a tela ou voltar à aba; abrir e fechar um menu por cima dela não a repete.
