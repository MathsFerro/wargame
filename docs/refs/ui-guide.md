# Guia de UI

Padrão visual das UIs do jogo. Use como base ao criar ou redesenhar uma tela, sem reler as imagens de `docs/refs/ui/` a cada vez. A implementação de referência é a tela de loadout (`src/client/Loadout/`), aprovada em 2026-12-29. O menu de Settings e o Scoreboard também o seguem.

## Princípios

- **Celular primeiro:** tudo cabe em 667x375, com alvos de toque de pelo menos 44 px.
- **Claro e legível:** fundos em azul-acinzentado, não em preto. Texto branco sobre fundo escuro ou médio.
- **Para crianças:** textos curtos em inglês e em caixa alta, estados reconhecíveis pela cor e pelo símbolo, não só pelo texto.
- **Uma ação em destaque por painel:** só o que o jogador deve tocar chama atenção; o resto fica calmo.
- **Formas retas:** blocos com canto quase reto (2 px) e borda escura de 2 px.
- **Sem imagens para o que dá para desenhar:** cadeado, barras, faixas e marcas são feitos por código.

## Escala em telas grandes

As medidas do HUD são em pixels, no fator 1 do `ScreenScaleModule` (ver [architecture.md](../architecture.md#ui)): acima de 1280x720 o HUD e os botões de toque crescem, e no celular por toque encolhem, sem nenhum alvo de toque abaixo de 44 px (`createRoot` recebe o lado do menor botão da tela). Não crie escala própria em um elemento novo do HUD. Janelas e telas continuam com o ajuste próprio delas.

## Tipografia

Todos os textos do jogo usam uma só fonte, a Press Start 2P, em `UiConfig.Font` (`Font` e `TitleFont` de `SettingsConfig.Menu` são ela). Ela não tem negrito e é larga: cada letra ocupa até 0,6 do `TextSize`, então confira se o texto cabe em 667x375. Tamanhos em pixels, na medida de referência da tela.

| Uso | Fonte | Tamanho |
| --- | --- | --- |
| Botão principal da tela | `TitleFont` | 28 |
| Ação em destaque do painel | `TitleFont` | 22 |
| Título da janela, nome do item no painel | `TitleFont` | 22 |
| Faixa de bloqueio | `TitleFont` | 13 |
| Nome no card | `Font` | 14 (até 10 em nomes longos) |
| Nome do item em uma lista | `Font` | 13 (até 11 em nomes longos) |
| Título de seção do conteúdo | `Font` | 16 |
| Descrição | `Font` | 15 |
| Atributos | `Font` | 11 |
| Rótulo secundário e selo | `Font` | 11 a 13 |

Nada menor que 11, menos um nome longo no card (10). Texto sobre fundo claro ou sobre miniatura leva `TextStrokeTransparency` de 0,4 a 0,5.

## Cores

As cores comuns às janelas ficam em `src/shared/UiConfig.luau`. A fonte também está lá. O texto branco e o amarelo de destaque vêm de `SettingsConfig.Menu`, que o HUD também usa. As cores de uso de uma só tela ficam na config dela (as da tabela abaixo que não estão no `UiConfig` estão em `LoadoutConfig.Screen`, e `CloseColor` em `SettingsConfig.Menu`).

| Papel | Chave | RGB | Transparência |
| --- | --- | --- | --- |
| Fundo de tela cheia | `BackdropColor` | 38, 44, 60 | 0,35 |
| Corpo da janela | `BodyColor` | 46, 52, 68 | 0 |
| Cabeçalho | `HeaderColor` | 72, 80, 102 | 0 |
| Card e botão neutro | `CardColor` | 84, 93, 118 | 0 |
| Card selecionado | `SelectedCardColor` | 112, 123, 153 | 0 |
| Fundo de miniatura | `PreviewColor` | 128, 139, 168 | 0 |
| Borda | `BorderColor` | 24, 28, 40 | 0 |
| Trilho de barra | `TrackColor` | 28, 32, 44 | 0 |
| Painel do item (loadout) | `DetailPanelColor` | 58, 66, 87 | 0 |
| Texto principal | `Menu.TextColor` | 240, 240, 240 | 0 |
| Texto secundário | `MutedTextColor` | 218, 223, 236 | 0 |
| Destaque de seleção | `Menu.AccentColor` | 255, 198, 36 | 0 |
| Ação em destaque | `HighlightButtonColor` | 255, 204, 0 | 0 |
| Texto sobre amarelo | `DarkTextColor` | 20, 14, 8 | 0 |
| Confirmar e comprar | `DeployColor` | 46, 184, 76 | 0 |
| Marca de ativo | `EquippedMarkColor` | 46, 170, 74 | 0 |
| Bloqueado | `LockedColor` | 216, 58, 48 | 0 |
| Desativado | `DisabledButtonColor` | 98, 103, 116 | 0 |
| Fechar janela | `CloseColor` | 255, 118, 26 | 0 |
| Selo que chama atenção | `BadgeColor` | 224, 48, 56 | 0 |

**Reuso:** uma cor que passe a ser usada por uma segunda tela vai para o `UiConfig`. Não copie valores.

## Espaçamentos e medidas

| Medida | Valor |
| --- | --- |
| Padding entre colunas e até a borda da janela | 10 |
| Vão acima e abaixo das colunas | 6 |
| Vão entre cards | 8 |
| Vão entre itens de lista vertical | 6 |
| Altura do cabeçalho | 32 |
| Altura do botão principal e da ação em destaque | 44 |

## Estrutura de uma janela

De trás para a frente:

1. Fundo de tela cheia.
2. Janela centralizada, com 90% da largura da tela e borda escura.
3. Cabeçalho com o título à esquerda. No loadout, o canto direito tem a barra de nível: um trilho `TrackColor` de 108 px, da altura das abas, que enche com a XP dentro do nível no amarelo escurecido do bloco de nível do HUD, com `LEVEL N` em `TitleFont` 12 por cima (`LoadoutLevelBadge.luau`). Sem os dados carregados, não aparece.
4. Colunas. No loadout: à esquerda (42% da largura), as seções em uma linha e, abaixo delas, a lista de itens; à direita, o painel do item.
5. Botão principal (verde, largo) abaixo da janela, solto dela.

A tela é montada em uma medida mínima de 600x354 e referência de 900x494, ajustada por `UIScale` (ver `LoadoutLayout.luau`). `ScreenInsets` segue o [architecture.md](../architecture.md#ui).

## Componentes

### Botão de ação em destaque

A ação que o jogador deve tocar no painel (ex.: `EQUIP`).

| Estado | Fundo | Texto | Contorno | Animação |
| --- | --- | --- | --- | --- |
| Disponível | amarelo | escuro | branco, 3 px | pulsa até 1,04 em 0,6 s, ida e volta |
| Já ativo | `CardColor` | branco, com `✔` | verde, 2 px | nenhuma |
| Bloqueado | cinza | branco, diz o que falta | vermelho, 2 px | nenhuma |
| Em andamento | cinza | branco | escuro, 2 px | nenhuma |

O botão que pulsa é ancorado no centro, para crescer sem sair do lugar, e o tween é cancelado fora do estado disponível e no `Destroy`.

### Aba da janela

No cabeçalho, à esquerda: 82 px de largura, 26 de altura desenhada, 44 de área de toque e vão de 6 px, com até 7 letras em `TitleFont` 18 (`TabWidth` e as demais medidas em `LoadoutConfig.Screen`). A marcada fica amarela com texto escuro; as outras, em `SelectedCardColor` com texto branco.

**Selo de aba:** `NEW` em branco, tamanho 11, sobre `BadgeColor`, com 28x16 px e borda escura, 4 px à direita da aba, parado e sem capturar toques. Só cabe na última aba, porque ocupa o lugar da seguinte.

**Blocos empilhados com rolagem** (loja e `Updates`): usam o `src/client/Loadout/LoadoutScrollArea.luau`, cuja barra só ocupa lugar quando o conteúdo não cabe.

### Card de oferta

Usado na loja: ícone e, à direita, título e uma linha de explicação; embaixo, o botão de compra na largura toda. Os cards formam uma grade 2x2 que enche a área; as ofertas principais levam o botão amarelo e as demais, o verde. Um card com desconto leva, dentro dele, à direita dos textos e acima do botão, um selo `BadgeColor` de 60x54 px em duas linhas: `SAVE` em branco, tamanho 14, e a porcentagem em amarelo, tamanho 26. Ele pulsa e é atravessado por um brilho (parado no `Low`); nunca passa da borda do card. O card de um consumível com saldo mostra, abaixo da explicação, `You have: N` em amarelo, tamanho 11. As ofertas em destaque ocupam a linha inteira e são mais altas: no topo o VIP (degradê dourado, contorno de 4 px em ouro que pulsa, brilho atravessando, título grande em ouro, coroa de `src/client/Vip/CrownIcon.luau` no lugar do ícone e uma vantagem com estrela por linha, com as palavras principais coloridas) e, abaixo, o Starter Pack. No `Low`, sem brilho nem pulso.

### Linha de item

Cartão em linha da lista do loadout (`LoadoutCard.luau`), com 56 px de altura e 4 px entre as linhas.

- Miniatura larga (70x48) sobre `PreviewColor` à esquerda e o nome no meio da altura, à direita dela.
- **Visto:** fundo `SelectedCardColor`, contorno amarelo de 3 px e barra amarela de 5 px na borda esquerda.
- **Ativo:** `✔` verde (`EquippedMarkColor`) à direita.
- **Bloqueado:** miniatura escurecida (`LockedShadeColor`, transparência 0,65) e, à direita, uma etiqueta vermelha de 58x22 com cadeado e o requisito curto (`LV 8`; de um pacote, `PACK`).

A lista que corta o conteúdo (`ScrollingFrame`) precisa de `UIPadding` da espessura do maior contorno. Ao trocar de seção, ela rola até o item visto, deixando uma linha acima dele.

### Seções da lista

Uma linha de botões acima da lista, no padrão de **Escolha entre opções**: desenho de 32 px de altura em uma área de toque de 44, que passa por cima do começo da lista, com o nome em `TitleFont` 11. Com quatro na largura da lista, cabem até 7 letras.

### Painel do item

À direita da lista (`LoadoutDetails.luau`): um painel `DetailPanelColor` com borda, montado de baixo para cima, para o palco ficar com a altura que sobra.

- **Palco:** em cima, a miniatura grande direto sobre o painel, sem fundo próprio, em uma área de proporção 2,4 (as armas de lado, pelo `WideWeaponFraming` do `InventoryConfig`).
- **Nome:** abaixo do palco, em `TitleFont` 18, com a classe do item ao lado, em `MutedTextColor` 11 (`ASSAULT RIFLE`, `GADGET`, `THROWABLE`).
- **Atributos (ou a descrição):** na largura toda do painel.
- **Botões:** uma linha de 44 px no pé. O botão de ação ocupa a linha inteira (texto até 15); quando há compra, fica com 60% dela (`REACH LEVEL 8`), com o botão verde de compra nos outros 40% (`BUY R$ 149`), os dois com texto até 12.
- **Bloqueado:** a miniatura escurece pela própria cor (`LockedIconColor`), sobe e encolhe um pouco, e uma faixa vermelha de 26 px cruza o pé do palco de borda a borda, com cadeado e `LOCKED · LEVEL 8` (de um pacote, `LOCKED · STARTER PACK`).

### Barra de atributo

Rótulo à esquerda, barra de 6 px no meio e valor à direita. Mais cheia é sempre melhor. No painel do item do loadout, os rótulos são curtos (`DMG`, `RATE`, `LOAD`, `MAG`) e a barra é amarela (`AccentColor`).

### Janela sem tela cheia

Como o menu de Settings e o Scoreboard: borda e canto na própria janela, cabeçalho com o título à esquerda e, se houver, botões à direita. No Scoreboard, o título de cada coluna é uma faixa na cor do time, com o nome em branco.

### Linha de tabela

`CardColor` opaco, com 1 px entre as linhas. A linha do próprio jogador usa `SelectedCardColor` e uma barra amarela de 3 px à esquerda. Texto mínimo de 13.

### Ranking

Aba `Top 100` (`src/client/Leaderboard/`, medidas em `LeaderboardConfig.Panel`).

- **Categorias:** à esquerda, botões de 86x54 em grade de 2 colunas, com vão de 6 px e texto 13, no padrão de **Escolha entre opções**. Embaixo, os avisos em `MutedTextColor`, tamanho 11.
- **Linhas:** as de **Linha de tabela**, com 22 px de altura: posição (`#1`) à esquerda, nome no meio (cortado com reticências) e valor à direita. Um detalhe do valor vai ao lado dele, em `MutedTextColor`, tamanho 11.
- **3 primeiros:** linhas de 32 px, com a foto do avatar (28x28, sobre `PreviewColor`) antes do nome.
- **Linha própria:** fixa abaixo da lista, com 28 px, no destaque do próprio jogador.
- **Títulos das colunas:** em `MutedTextColor`, tamanho 11. Carregando, vazio e indisponível são um texto de 16 no centro da lista.

### Escolha entre opções

A marcada fica amarela com texto escuro; as outras, em `SelectedCardColor` com texto branco.

### Fundo com foto

Na votação de mapa e no loading (`src/client/Map/MapImage.luau`): a foto preenche o card ou a tela com `ScaleType` Crop, sob um véu `BorderColor` com transparência 0,45, e o texto leva contorno. Sem foto, fica o fundo liso do componente.

### Tela de loading

Tela cheia, com o texto e o nome do item no centro e, abaixo, uma barra em cápsula amarela (`Hud/ProgressBar.luau`, 320x18).

### Botão de toque

Redondo, com fundo preto a 0,65 de transparência e ícone branco desenhado por código (`src/client/Input/TouchIcons.luau`), ocupando 60% do botão. Ligado, o fundo fica branco e o ícone preto. O tamanho segue a importância da ação (80, 60 ou 50 px) e nunca fica abaixo de 44. Valores em `src/shared/TouchButtonConfig.luau`; botão novo usa `createRoundButton`.

## Botões de menu no toque

Settings, loadout e Scoreboard: coluna no meio da borda esquerda, desenho de 36 px no fator 1 em uma área de toque de pelo menos 44, fundo preto a 0,65 de transparência, sem borda. Com uma janela aberta, vão para a barra do topo, no visual de janela (44 px, opaco, com borda). Botão novo entra por `SettingsElements.createTopbarButton` e `src/client/Hud/MenuButtons.luau`; valores em `src/shared/UiConfig.luau`.

## Blocos do HUD no topo

Placar e widget de XP (`src/client/Hud/HudBox.luau`, medidas em `UiConfig.HudBox`): blocos retos, sem contorno, com 30 px de altura, 3 px entre eles e transparência 0,2, número em `TitleFont` 22 e legenda de 13 embaixo, que pode passar da largura dos blocos. O bloco neutro é `BorderColor`; o de um número leva a cor dele (time ou nível) escurecida em 30%. O menu do martelo (`src/client/Construction/ConstructionMenu.luau`) usa os mesmos blocos, com as setas no amarelo do nível, logo acima da barra de itens.

## HUD embaixo

Vida, escudo e terra ficam sempre no canto inferior esquerdo, em qualquer tela e entrada: falta de espaço se resolve diminuindo, nunca subindo. Em tela de celular, a barra de itens é desenhada menor que a área de toque dos slots (pelo menos 44 px).

Um efeito com tempo (`src/client/XpBoost/XpBoostHud.luau`) fica empilhado sobre a terra, no fator dela: selo amarelo de texto escuro, o tempo em branco ao lado e, à direita, um painel `BodyColor` a 0,2 de transparência com a explicação. Nada captura toques.

## Referências por elemento

Para os elementos fora da janela, o formato vem das imagens; as cores e fontes acima valem para o que for criado ou redesenhado. Regras de jogo e medidas já decididas estão no [GDD](../game-design.md), que prevalece.

| Elemento | Imagem | Formato |
| --- | --- | --- |
| Janela e loadout | `ui/Loadout/LoadoutRef1.png` | Janela, abas, amarelo na seleção e cadeado no bloqueado. A disposição do loadout é a de lista e palco, acima, e não a de três colunas da imagem. |
| Barra de itens | `ui/Inventario/InventoryRef1.png` e `InventoryRef2.png` | Slots quadrados com miniatura, número no canto, equipado com contorno branco e nome junto. |
| Recarga de item | `ui/Inventario/InventoryRef3_ItemCooldown.png` | Anel sobre o item escurecido, com os segundos no centro. |
| Killfeed | `ui/KillFeed/KillFeedUIRef1.png` | Faixa escura: nome, ícone da arma, nome, nas cores dos times. |
| XP e nível | `ui/Level/LevelUIRef1.png` | Blocos do HUD do topo: barra amarela com o texto de XP dentro e nível ao lado. |
| Placar | `ui/Placar/PlacarRef1.png` | Kills de cada time nas pontas, barras indo ao centro e cronômetro no meio. |
| Barra de progresso | `ui/Progressbar/ProgressbarRef1.png` | Barra arredondada, contorno escuro grosso e brilho claro no topo do preenchimento. |

As barras de vida e escudo não seguem a `Progressbar`: são retas, nos blocos do HUD (`src/client/Hud/BlockBar.luau`), com trilho em `CardColor` e preenchimento liso. A cápsula arredondada fica na tela de loading.

## Entrada das telas

Na loja e nas abas `Loadout` e `Top 100`, os blocos surgem um depois do outro, crescendo, pelo `src/shared/Modules/EntranceModule.luau` (valores em `UiConfig.Entrance`).
