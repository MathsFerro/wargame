# 001 - Janela da loja

- **Status:** Done
- **Criada em:** 2026-12-30
- **Release:** 1.0.0

## Descrição

### Demanda original

`/new-feature Menu de Shop`, a partir do item do backlog:

> **Menu de Shop:** janela da loja no padrão visual do projeto (`docs/refs/ui-guide.md`), com a estrutura de `docs/refs/ui/shop/ShopRef1.png`: no topo, um destaque grande da **Ração** com ícone, título, `x1 → x2` e o botão com o preço em Robux; abaixo, uma linha explicando o efeito; depois a seção `Passes`, em cards, e um botão de fechar, com rolagem quando não couber. Em `Passes` fica só o **Starter Pack**: M4A1, AK47 e os demais itens liberados por nível continuam sendo comprados apenas pela tela de loadout. Abre por um botão no topo, ao lado do de Settings, ou por uma tecla no PC (sugestão: `P`, com a dica `[P] Shop`), com o jogador vivo, morto, antes do primeiro spawn e na tela de loadout. Aberto, bloqueia as mesmas ações do menu de Settings. Os preços são lidos do Roblox, a compra só abre pelo toque no botão, e a janela precisa caber em 667x375. Os dados e botões `ODDS` da referência não entram, porque nada é sorteado. Depende dos itens **Starter Pack** e **Ração**. Ícones, textos e o que o card do Starter Pack mostra depois de comprado: a definir.

### Objetivo

Dar ao jogador um lugar para ver o que a loja oferece, com janela, botão, tecla e layout prontos. A Arma Vector, o Starter Pack e a Ração ainda não existem no código, por isso esta task não vende nada: a compra é ligada nas tasks do Starter Pack e da Ração.

### Escopo

- Janela `SHOP` no padrão do guia de UI, seguindo a estrutura de `docs/refs/ui/Shop/ShopRef1.png`, com botão de fechar e rolagem quando não couber.
- Destaque `RATION`, com `XP x1 → x2` e a linha `Your whole team gets 2x XP for 15 minutes`.
- Seção `Passes`, só com o card `STARTER PACK` / `Vector SMG`.
- `COMING SOON` desativado no lugar dos botões de compra.
- Ícones desenhados por código.
- Botão no topo, tecla `P` e dica `[P] Shop`.

### Fora de escopo

- Preços em Robux, janela de compra, Game Pass, Developer Product e `ProcessReceipt`.
- Arma Vector, efeito da Ração e estado `OWNED` do Starter Pack.
- Venda de itens liberados por nível, `ODDS` e qualquer sorteio.
- Mudanças no server, em Remotes e no `default.project.json`.

### Regras e decisões

Confirmadas com o usuário:

- A loja é entregue antes das dependências, sem vender.
- Um menu por vez entre loja, Settings e Scoreboard: abrir um fecha o outro. Continua valendo que o Scoreboard não abre com o Settings aberto.
- No intervalo da partida a loja fecha e não abre.
- Tecla `P`. O botão fica logo à direita do de Settings, e o do Scoreboard passa para o slot seguinte.
- Os cards ficam visíveis com `COMING SOON`, com os textos acima e ícones por código.

Assumidas no resumo e aprovadas:

- A loja abre com o jogador vivo, morto, antes do primeiro spawn e na tela de loadout. Sobre o loadout ela fica por cima, e a tecla `T` não age enquanto estiver aberta.
- A tela de loading também a bloqueia.
- Aberta, bloqueia as mesmas ações do menu de Settings e libera o cursor. O personagem continua andando, pulando e vulnerável. Ao fechar, o cursor volta ao que a situação pede e a ação interrompida não é retomada.
- No toque, a janela usa a mesma área do menu de Settings, sem cobrir o analógico, o pulo e os botões de ação.
- Morte e respawn não fecham a loja.
- `P` abre e fecha, e não age com o chat em uso.
- A dica `[P] Shop` aparece só com mouse e teclado e some nas mesmas situações das outras, inclusive na tela de loadout, onde a tecla continua funcionando.
- A letra `P` no botão aparece só para quem joga com mouse e teclado.
- O destaque da Ração é verde, como na referência, e o `COMING SOON` usa o cinza de desativado do guia.

## Plano de execução

Não há server, Remotes nem dados salvos. Os caminhos são relativos à raiz do projeto.

1. Criar `src/shared/ShopConfig.luau` com tecla, textos, cores exclusivas da loja, medidas e `DisplayOrder` 16 (acima do Settings, abaixo do resultado da partida e do killfeed). Cores e fontes comuns continuam vindo de `UiConfig` e `SettingsConfig.Menu`, sem cópia.
2. Criar `src/client/Shop/ShopMenuState.luau`, no padrão de `src/client/Settings/SettingsMenuState.luau`.
3. Criar `src/client/Shop/ShopMenu.luau`, com a janela, o cabeçalho (como `SettingsHeader`), o destaque, a linha explicativa, a seção `Passes` e a rolagem, e um módulo próprio para os ícones desenhados por código. `ScreenInsets` é `DeviceSafeInsets`, e a área no toque segue a do `SettingsMenu`. A janela tem ajuste de tamanho próprio, sem o `ScreenScaleModule`, que é do HUD.
4. Criar `src/client/Shop/ShopButton.luau` no slot 1, com `SettingsElements.createTopbarButton`, `ScreenInsets` `TopbarSafeInsets`, a ordem de `ButtonDisplayOrder` dos botões do topo e a letra `P` observada por `KeyboardInput`.
5. Criar `src/client/Shop/ShopServiceClientController.client.luau`, que liga botão, tecla e fechar, aplica `ActionLock.set("Shop", ...)` e `Cursor.setVisible("Shop", ...)`, fecha o Settings ao abrir, fecha a loja quando o Settings abre e impede a abertura no intervalo e no loading, fechando-a quando eles começam.
6. Alterar `src/client/Scoreboard/ScoreboardButton.luau` (slot 2) e `src/client/Scoreboard/ScoreboardServiceClientController.client.luau`: abrir o quadro fecha a loja, e abrir a loja fecha o quadro.
7. Alterar `src/client/Loadout/LoadoutServiceClientController.client.luau` para ignorar a tecla `T` com a loja aberta.
8. Alterar `src/shared/KeyHintsConfig.luau`: `[P] Shop` no topo, com o `[C] Crouch` logo abaixo quando o agachar for reativado. A dica não exige o jogador vivo.
9. Atualizar `docs/game-design.md` com a seção do Menu de Shop, a dica de tecla e a posição do botão do Scoreboard. Depois de o usuário aprovar o visual, registrar o componente de destaque da loja em `docs/refs/ui-guide.md`.

## Plano de testes

Antes do Studio: `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Com mouse e teclado, abrir pelo botão e pela tecla `P`; fechar pelo botão de fechar, por `P` e pelo botão do topo | A loja abre e fecha, com os dois cards e os textos definidos; o cursor fica livre e depois volta ao normal |
| 2 | Telas e toque | Repetir em 667x375 e em tela grande, no toque | Nada é cortado, a rolagem alcança todo o conteúdo e o analógico, o pulo e os botões de ação ficam descobertos |
| 3 | Momentos do jogo | Abrir antes do primeiro spawn, na tela de loadout, vivo e morto; morrer e renascer com ela aberta | Abre em todos, por cima do loadout, e não fecha com morte nem respawn |
| 4 | Um menu por vez | Alternar entre loja, Settings e Scoreboard (`Tab` e botão no toque) | Nunca há dois menus abertos |
| 5 | Bloqueio de ações | Com a loja aberta, tentar atirar, cavar, colocar bloco, trocar de item, recarregar, mirar, correr, usar um prompt e apertar `T`; fechar e repetir | Tudo bloqueado enquanto aberta (o personagem anda e pula) e de volta ao fechar |
| 6 | Intervalo e loading | Deixar a partida acabar com a loja aberta e tentar abri-la no intervalo e no loading | Ela fecha, não abre até o fim do loading e volta a abrir depois |
| 7 | Chat em uso | Digitar `p` no chat | A loja não abre |
| 8 | Sem compra | Tocar em `COMING SOON`, no destaque e no card | Nada acontece e nenhuma janela de compra aparece |
| 9 | Botões e dica | Conferir o topo no toque e no PC, e a lista de dicas com o jogador vivo, morto, no loadout e com um menu aberto | No toque: Settings, Shop, Scoreboard; no PC não há vão; `[P] Shop` aparece e some como as outras dicas |

## Critérios de aceite

- [ ] A loja abre e fecha pelo botão do topo, pela tecla `P` e pelo botão de fechar, e cabe em 667x375 sem corte.
- [ ] Ração e Starter Pack aparecem com `COMING SOON`, tocar neles não faz nada e nenhuma compra é aberta.
- [ ] Nunca há dois menus abertos entre loja, Settings e Scoreboard.
- [ ] Com a loja aberta, as ações ficam bloqueadas; ao fechar, o cursor e os controles voltam.
- [ ] A loja fecha no intervalo e não abre até o fim do loading.
- [ ] No toque, o botão da loja fica entre o do Settings e o do Scoreboard; no PC, não há vão.

## Checklist

### Implementação
- [x] `ShopConfig`
- [x] `ShopMenuState`
- [x] `ShopMenu` e ícones
- [x] `ShopButton`
- [x] `ShopServiceClientController`
- [x] Botão e controller do Scoreboard
- [x] Tecla `T` ignorada com a loja aberta
- [x] Dica `[P] Shop`
- [ ] GDD e, após aprovação visual, guia de UI

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, só análise de código (Studio não autorizado): incompleto. Nenhum bug encontrado; `stylua --check`, `selene src` e `rojo build` passaram. Falta todo o teste em jogo.
- 2026-12-31: encerrada como **substituída** pela [002](002-loja-como-aba-do-loadout.md), com a aprovação do usuário. Não teve teste próprio no Studio; o que vale hoje foi testado na task que a substituiu.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Os preços lidos do Roblox e a compra por toque, previstos no backlog, ficam para as tasks do Starter Pack e da Ração.
- O estado do card do Starter Pack depois de comprado (`OWNED`) será decidido na task do Starter Pack.
- Convém não publicar o jogo por muito tempo com a loja só em `COMING SOON`.
- Substituída pela [002 - Loja como aba do loadout](002-loja-como-aba-do-loadout.md); não terá teste próprio no Studio.
