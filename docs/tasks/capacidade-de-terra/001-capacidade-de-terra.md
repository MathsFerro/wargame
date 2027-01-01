# 001 - Mais capacidade de terra (compra com Robux)

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-31

## Descrição

### Demanda original
Item "Mais capacidade de terra (compra com Robux)" de `docs/backlog.md` (Release 1.0.0):

> **Mais capacidade de terra (compra com Robux):** o máximo de terra carregada cai de 60 para 50, e o jogador pode comprar mais capacidade até 3 vezes, cada compra somando +50: 100, 150 e 200. São três Game Passes permanentes, oferecidos em ordem, com preços iniciais de 49, 89 e 149 Robux, definidos no Creator Hub e mostrados como o Roblox os informa; quem comprar fora de ordem pela página do Roblox ganha +50 por passe que tiver. Todos continuam nascendo com 50, inclusive quem comprou: a capacidade extra só é enchida cavando (terra do mapa ou Caixa de Terra), e o Self-revive continua devolvendo a terra que o jogador tinha. É vendido na aba `Shop` do **Menu de Shop**, no layout atual (grade de cards com ícone, título, linha de explicação e botão na largura do card), com um card próprio bem explicativo, em inglês, que deixa claro sem precisar de outra tela: quanto o jogador carrega hoje e quanto passa a carregar (como `50 → 100`), qual das 3 compras é a próxima (como `1/3`), que a compra é permanente e que a terra extra se enche cavando. Depois de cada compra, o mesmo card passa a oferecer a seguinte, e na terceira mostra `✔ OWNED`; sem ID, fora de venda ou sem preço, mostra `COMING SOON`, como os demais. O contador de terra mostra o novo máximo, inclusive em compra feita com o jogador vivo. A posse é consultada no Roblox e conferida no server, sem ser salva no DataStore, e o máximo é decidido nele. Muda as regras do GDD do máximo de 60 e de nascer com o estoque cheio para quem comprou.

### Objetivo
Dar a quem constrói muito a opção de carregar mais terra e passar menos tempo voltando para cavar, com uma oferta permanente que o jogador entende só lendo o card.

### Escopo
- Máximo base e estoque do nascimento passam de 60 para 50, para todos.
- Três Game Passes permanentes, cada um somando +50 ao máximo (100, 150 e 200).
- Card próprio na aba `Shop`, em linha inteira no topo.
- Contador de terra com o novo máximo, inclusive em compra feita com o jogador vivo.
- Atualização do GDD.

### Fora de escopo
- Custo das construções, teto de 600.
- Coleta por golpe de pá e estoque da Caixa de Terra.
- Passe VIP.
- Venda fora da aba `Shop` (tela de morte, HUD ou aba `Loadout`).

### Regras e decisões

**Capacidade**
- Todos nascem com 50, inclusive quem comprou. Com passe, o jogador nasce com o estoque abaixo do máximo (ex.: `50/100`).
- Máximo = 50 + 50 para cada passe de terra que o jogador tem, até 200. Vale também fora de ordem (só o segundo passe já dá 100).
- A capacidade extra só se enche cavando a terra do mapa ou a Caixa de Terra.
- O Self-revive devolve a terra que o jogador tinha, mesmo acima de 50.
- Obra expirada e devolução de 50% respeitam o máximo do jogador; o que passar se perde, como hoje.
- A Caixa de Terra continua com 200 de estoque (decisão do usuário).

**Posse**
- Consultada no Roblox e conferida só no server, sem salvar no DataStore. Vale a mesma regra dos demais passes: teste grátis não conta, falha de consulta não libera e é repetida, e a posse comprada vale sem os dados carregados.
- Comprar com o jogador vivo aumenta o máximo na hora, sem encher a terra e sem exigir renascer.
- Preços iniciais de 49, 89 e 149 Robux, definidos no Creator Hub e lidos do Roblox.

**Card (decisões do usuário)**
- Linha inteira, **no topo** da aba `Shop`, acima do 2x XP, no visual atual, com ícone de cubos de terra desenhado por código.
- A compra oferecida é o primeiro passe da ordem que o jogador não tem. O `n` do título é a quantidade de passes que ele tem mais 1.
- Primeira compra: título `MORE DIRT 1/3`, linha `Carry 50 → 100. Forever! Fill it by digging`, botão com o preço (`49 ROBUX`).
- Compras seguintes: mesmo padrão, com `2/3` e `100 → 150`, `3/3` e `150 → 200`.
- Com os três: título `MORE DIRT 3/3`, linha `You carry 200. Fill it by digging` e `✔ OWNED`.
- Passe a oferecer sem ID, fora de venda ou sem preço: `COMING SOON`.
- Se a fonte Press Start 2P não tiver o caractere `→`, usar `>`.
- A janela de compra só abre pelo toque no botão; tocar no card só o faz reagir.

### Análise de impacto

| Arquivo | Situação hoje | Mudança |
| --- | --- | --- |
| `src/shared/BlockPlacementConfig.luau` | `CARRY_LIMIT = 60` vale como estoque do nascimento (`StartingCount`) e como máximo (`CarryLimit`) | Separar: nascimento 50, máximo base 50, passo de +50 e a lista ordenada dos passes de terra |
| `src/server/BlockPlacement/BlockInventoryService.luau` | `getLimit(player)` já é por jogador, mas devolve o valor fixo | Calcular pela posse e reenviar o limite quando ela chegar |
| `src/server/Player/PlayerPremiumItemsService.luau` | Genérico sobre `UnlockConfig.PassIds` | Reaproveitado (consulta, repetições e aviso de posse), sem mudar o comportamento |
| `src/shared/UnlockConfig.luau` | IDs dos passes de itens do loadout | Três chaves novas, com ID 0 até o cadastro |
| `src/client/Loadout/LoadoutServiceClientController.client.luau` | Após uma compra, chama `screen:equip(itemId)` | Não equipar os passes de terra |
| `src/client/Shop/ShopContent.luau`, `ShopPanel.luau`, `ShopIcons.luau`, `ShopAnimations.luau`, `src/shared/ShopConfig.luau` | Três linhas fixas (`ROW_COUNT = 3`) | Card novo no topo, ícone, textos e os três estados |
| `src/shared/HudRowConfig.luau` | `TextWidth = 72`, dimensionado para `60/60` | Alargar para `200/200` |

`DirtBoxService`, `ShovelService`, `ConstructionSiteService`, `ConstructionService` e `ReviveService` não mudam de regra: todos passam por `BlockInventoryService`, que já corta o excesso. Entram nos testes. Bots não usam estoque de terra.

### Riscos
- **Erro na compra:** `LoadoutScreen.equip` lê `LoadoutCatalog.Items[itemId].Slot`. Um passe de terra em `PassIds` chega a `observeOwnership` e quebraria ali se não for filtrado.
- **Contador desatualizado:** `setCount` não avisa o client quando a quantidade não muda. Sem reenvio, comprar em vida, ou a posse chegar depois do nascimento, deixaria o HUD com o máximo antigo.
- **Rolagem:** a aba já rola em 667x375. O card no topo aumenta a rolagem e empurra o 2x XP e o Self-revive para baixo.
- **Passe VIP:** o item do backlog sugere o mesmo topo da loja; a posição terá de ser revista quando ele for feito.
- **Alterações não commitadas** na loja, no contador e na colocação de blocos, que esta task também toca: preservá-las.
- **Publicação sem IDs:** o máximo já seria 50 e o card mostraria `COMING SOON`. Não publicar antes de cadastrar os passes.

## Plano de execução

Sem Remote novo nem dado salvo novo; o `BlockCountChanged` já envia a quantidade e o máximo.

1. **Config** (`src/shared/BlockPlacementConfig.luau`, `src/shared/UnlockConfig.luau`): separar o estoque do nascimento (50) do máximo base (50), definir o passo (+50) e os três passes em ordem; incluir as três chaves em `PASS_IDS` com 0.
2. **Máximo no server** (`src/server/BlockPlacement/BlockInventoryService.luau`): `getLimit` conta os passes confirmados (`PlayerPremiumItemsService.isConfirmed`, sem pausar a thread). Observar a posse (`observeOwnership`) e reenviar quantidade e máximo ao client, mesmo sem mudança na quantidade, sem animar como ganho ou gasto.
3. **Loadout** (`src/client/Loadout/LoadoutServiceClientController.client.luau`): na posse de um passe de terra, só atualizar a tela, sem `equip`.
4. **Card da loja** (módulo novo em `src/client/Shop/`, pois `ShopContent.luau` já passa de 400 linhas; `ShopContent.luau`, `ShopPanel.luau`, `ShopIcons.luau`, `ShopAnimations.luau`, `src/shared/ShopConfig.luau`): linha inteira no topo, primeira na animação de entrada, ícone por código, textos em config, estados de preço, `✔ OWNED` e `COMING SOON`. Preço e compra pelo `LoadoutPassServiceClient`; o card se atualiza quando chegam a posse e o preço.
5. **HUD** (`src/shared/HudRowConfig.luau`): alargar o texto para `200/200`; conferir o `+N` ao lado e acima do número e o ícone de 2x XP.
6. **GDD** (`docs/game-design.md`): Terra, contador de terra, Loja e Monetização; remover a "Ideia futura" do aumento do limite de blocos.
7. **Ação do usuário no Creator Hub:** criar os três Game Passes (49, 89 e 149 Robux, teste grátis desligado) e informar os IDs para `src/shared/UnlockConfig.luau`.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Sem passe | Nascer, gastar terra e encher com a pá e com a Caixa de Terra | Nasce com `50/50`; nada passa de 50 |
| 2 | Cada passe | Ter 1, 2 e 3 passes e nascer | `50/100`, `50/150` e `50/200`; cavando, enche até o máximo |
| 3 | Fora de ordem | Ter só o segundo passe e abrir a loja | Máximo 100; o card oferece o primeiro passe, `MORE DIRT 2/3` e `100 → 150` |
| 4 | Compra vivo, morto e na tela de loadout | Comprar pelo card em cada situação | Contador com o novo máximo, card na compra seguinte, sem erro no console e sem mudar o item equipado |
| 5 | Compra cancelada | Abrir a janela e cancelar | Nada muda |
| 6 | Self-revive | Morrer com mais de 50 de terra e reviver | Volta com a mesma quantidade |
| 7 | Devoluções | Deixar uma obra expirar e destruir a própria peça perto do máximo | A terra volta até o máximo do jogador; o resto se perde |
| 8 | Pedido inválido do client | Disparar o aviso de fim de compra sem ter comprado | O máximo não muda |
| 9 | Estados do card | Passe com ID 0, fora de venda, à venda e os três comprados | `COMING SOON`, `COMING SOON`, preço e `✔ OWNED` |
| 10 | Layout | Abrir a aba `Shop` e o HUD em 667x375 e em tela grande, em `Low` e `High` | Card no topo sem texto cortado, aba rola até o fim, `200/200` sem corte e sem cobrir o `+N` e o ícone de 2x XP |

Os cenários de compra dependem dos IDs cadastrados; confirmar no Studio como a posse de Game Pass se comporta em compra de teste.

## Critérios de aceite

- [ ] Todos nascem com 50 e, sem passe, não passam de 50.
- [ ] Cada passe soma 50 ao máximo, decidido no server, até 200.
- [ ] O contador mostra o novo máximo logo após a compra, sem renascer.
- [ ] O card fica em linha inteira no topo da aba `Shop` e mostra o máximo atual e o próximo, `n/3`, que é permanente e que se enche cavando.
- [ ] Após a terceira compra, o card mostra `✔ OWNED`; sem ID, preço ou venda, `COMING SOON`.
- [ ] A janela de compra só abre pelo botão.
- [ ] O Self-revive devolve a terra que o jogador tinha.
- [ ] A Caixa de Terra continua com 200 de estoque.

## Checklist

### Implementação
- [x] Config do máximo, do passo e dos três passes
- [x] Máximo por posse no server, com reenvio ao client
- [x] Passes de terra fora do `equip` do loadout
- [x] Card `MORE DIRT` no topo da loja
- [x] Contador de terra cabendo `200/200`
- [x] GDD atualizado
- [ ] Game Passes criados no Creator Hub e IDs no `UnlockConfig` (usuário)

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- **2027-01-01, código e Studio:** **passou, sem bugs**, com a posse simulada. Conferidos: nasce com 50 e enche até 100, 150 e 200; compra fora de ordem; contador novo sem renascer; card de `1/3` a `✔ OWNED`; o Self-revive devolveu 137 de terra; a Caixa de Terra continua com 200. Falta a compra real, que depende dos IDs dos passes. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Falta o usuário criar os três Game Passes. Sem os IDs, os cenários de compra não podem ser testados e o jogo não deve ser publicado com esta mudança.
- Ordem no topo da loja (decisão do usuário): quando o Passe VIP (`vip/001`) existir, o card dele fica primeiro, com `MORE DIRT` logo abaixo, acima do 2x XP. Se o card do VIP já estiver no código, seguir essa ordem agora.
