# 002 - Loja como aba do loadout

- **Status:** Done
- **Criada em:** 2026-12-30
- **Release:** 1.0.0

## Descrição

### Demanda original

`/new-feature Menu de Shop`, a partir da linha atual do backlog:

> **Menu de Shop:** a loja é uma aba `Shop` da tela de loadout, ao lado de `Loadout` e `Profile`, no padrão visual do projeto (`docs/refs/ui-guide.md`), sem janela própria nem botão de fechar, e com o `Deploy` (ou `Confirm`) no rodapé como nas outras abas. O layout parte da estrutura de `docs/refs/ui/shop/ShopRef1.png` e é refeito para ser animado e chamativo: no topo, um destaque grande da **Ração** com ícone, título, `x1 → x2` e o botão com o preço em Robux; abaixo, uma linha explicando o efeito; depois a seção `Passes`, em cards, com rolagem quando não couber. Como sugestão de animações: entrada dos blocos ao abrir a aba, brilho passando pelo destaque, ícones flutuando, o `x2` e o botão de compra pulsando e os cards reagindo ao toque, usando o `SpringModule` onde couber, sem pesar no celular e sem atrapalhar a leitura. Em `Passes` fica só o **Starter Pack**: M4A1, AK47 e os demais itens liberados por nível continuam sendo comprados apenas pela aba `Loadout`. A loja perde a tecla `P` e a dica `[P] Shop`, e o botão da sacola no topo dá lugar, no celular, a um botão ao lado do de Settings que abre e fecha a tela de loadout, inclusive com o jogador vivo (ela continua abrindo na aba `Loadout`); no PC, a tela continua abrindo pela tecla `T`. Quem ainda não escolheu o time não tem loja. A abertura, o fechamento e os bloqueios seguem as regras da tela de loadout. Os preços são lidos do Roblox, a compra só abre pelo toque no botão, e a aba precisa caber em 667x375. Os dados e botões `ODDS` da referência não entram, porque nada é sorteado. Depende dos itens **Starter Pack** e **Ração**. Ícones, textos, o que o card do Starter Pack mostra depois de comprado, o ícone do novo botão e quais animações continuam no gráfico `Low`: a definir. _(Dificuldade: Média · Custo: M)_

Task anterior: [001 - Janela da loja](001-janela-da-loja.md), que criou a loja como janela separada. Esta task a substitui.

### Objetivo

Deixar a loja dentro da tela de loadout, mais chamativa e animada, e dar a quem joga por toque um botão no topo para abrir e fechar essa tela, inclusive com o jogador vivo.

### Escopo

- Aba `SHOP` na tela de loadout, na ordem `LOADOUT`, `PROFILE`, `SHOP`, com `Deploy` ou `Confirm` no rodapé.
- Destaque `RATION`, a linha que explica o efeito e a seção `PASSES` com o card do Starter Pack, ambos com `COMING SOON`.
- Animações: entrada dos blocos, brilho no destaque, ícones flutuando, `x2` pulsando e reação ao toque nos cards.
- Botão de loadout no topo, só para quem joga por toque, ao lado do de Settings, que abre e fecha a tela.
- Remoção da janela da loja, do botão da sacola, da tecla `P` e da dica `[P] Shop`.

### Fora de escopo

- Compra, preços em Robux, Game Pass, Developer Product e `ProcessReceipt`.
- Arma Vector, efeito da Ração e estado "comprado" do card do Starter Pack.
- `ODDS`, qualquer sorteio e venda de itens liberados por nível pela aba `Shop`.
- Mudanças no server, em Remotes e no `default.project.json`.

### Regras e decisões

Confirmadas com o usuário:

- A aba é entregue sem vender nada, com `COMING SOON`.
- Layout compacto, com tudo visível em 667x375 sem rolar (rolagem só como reserva): o destaque em cima e o Starter Pack em um card largo e baixo. A área disponível para a aba nessa medida é de cerca de 580x219 px.
- No gráfico `Low`, continuam a entrada dos blocos, a reação ao toque e o pulso do `x2`; saem o brilho e os ícones flutuando.
- A tecla `P` é removida.
- Quem não tem time não tem loja.

Premissas (ajustáveis):

- O ícone do botão novo é uma mochila, desenhada por código.
- Botão com o jogador vivo: abre a tela e, tocado de novo, faz o mesmo que `Confirm` (salva a troca para o próximo nascimento, sem matar, e fecha), como a tecla `T`.
- Botão com o jogador morto: vale como `Edit Loadout`. Com a tela aberta, só o `Deploy` a fecha.
- Abrir a tela pelo botão fecha o Settings e o Scoreboard.
- No intervalo e no loading o botão não abre a tela. Quem já está com a tela aberta continua nela; a regra da 001 de fechar a loja no intervalo deixa de existir.
- A tela continua abrindo sempre na aba `Loadout`. O aviso amarelo de troca no respawn continua só nela.
- Morrer com a aba `Shop` aberta mantém a aba, como no `Profile`.
- `COMING SOON` fica cinza e parado; o pulso do botão de compra entra quando houver venda.
- O botão `Edit Loadout` da morte continua.
- Ordem no topo, no toque: Settings, Loadout, Scoreboard. No PC, o botão de loadout não aparece.
- Os textos e os ícones da 001 são mantidos: `RATION`, `XP x1 → x2`, `Your whole team gets 2x XP for 15 minutes`, `PASSES`, `STARTER PACK` e `Vector SMG`.
- Os bloqueios de ações são os que a tela de loadout já aplica.

## Plano de execução

Não há server, Remotes nem dados salvos. Os caminhos são relativos à raiz do projeto.

1. Adicionar a terceira aba e a área dela na tela (`src/client/Loadout/LoadoutTabs.luau`, `LoadoutLayout.luau` e `LoadoutScreen.luau`).
2. Criar `src/client/Shop/ShopPanel.luau`, no padrão de `src/client/Profile/ProfilePanel.luau`, reaproveitando `ShopContent.luau` e `ShopIcons.luau` com o layout compacto, ainda sem animação. Em `src/shared/ShopConfig.luau`, trocar as medidas da janela pelas da aba.
3. Criar `src/client/Loadout/LoadoutTopbarButton.luau` no slot 1, com `SettingsElements.createTopbarButton`, `ScreenInsets` `TopbarSafeInsets`, visível só no toque (`src/client/Input/TouchInput.luau`) e com time. Ligá-lo em `src/client/Loadout/LoadoutServiceClientController.client.luau`, reaproveitando a lógica da tecla `T`.
4. Remover a janela antiga: `src/client/Shop/ShopMenu.luau`, `ShopMenuState.luau`, `ShopButton.luau` e `ShopServiceClientController.client.luau`. Tirar as referências em `LoadoutServiceClientController.client.luau` e em `src/client/Scoreboard/ScoreboardServiceClientController.client.luau` (o botão do Scoreboard continua no slot 2) e tirar de `ShopConfig` a tecla e o `DisplayOrder`.
5. Em `src/shared/KeyHintsConfig.luau`, remover a linha `[P] Shop` e o `require` do `ShopConfig`, e inserir o `Crouch` na posição 1, não na 2, para ele continuar acima do `Lean` quando o agachar estiver ativo.
6. Animar: `src/shared/Modules/SpringModule.luau` para a entrada e o toque, tween para os ciclos. Tudo parado com a aba ou a tela fechada, sem acumular ao reabrir, e com o brilho e os ícones flutuando desligados no `Low` (`src/client/Settings/GraphicsQuality.luau`), inclusive ao trocar o gráfico. Valores em `ShopConfig`.
7. Atualizar `docs/game-design.md` (Menu de Shop, Loadout e Profile, dicas de teclas e o botão do Scoreboard). Depois de o usuário aprovar o visual, registrar em `docs/refs/ui-guide.md` o destaque da loja e o padrão de animação.
8. Rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Abrir a aba `SHOP` antes do primeiro spawn, vivo e morto | Destaque e Starter Pack aparecem; `Deploy` ou `Confirm` funcionam com os itens equipados |
| 2 | Botão no toque, vivo | Abrir e fechar pelo botão do topo, com e sem troca de item | Abre em `Loadout`; a troca é salva sem matar o jogador |
| 3 | Botão no toque, morto | Tocar no botão e depois em `Deploy` | Vale como `Edit Loadout`, sem renascer antes dos 5 s |
| 4 | Momentos bloqueados | Tentar pelo botão sem time, no intervalo e no loading | A tela não abre |
| 5 | Mouse e teclado | Usar `T`, apertar `P` e conferir o topo e as dicas | `T` funciona, `P` não faz nada, sem sacola, sem botão de loadout e sem `[P] Shop` |
| 6 | Tamanhos de tela | Conferir em 667x375, em aparelho com notch e em tela grande | Nada é cortado; em 667x375 tudo aparece sem rolar |
| 7 | Animações | Trocar de aba e fechar a tela várias vezes, no `High` e no `Low` | Não se acumulam nem deslocam elementos; no `Low`, sem brilho e sem ícones flutuando |
| 8 | Sem compra | Tocar em `COMING SOON`, no destaque e no card | Só reação visual; nenhuma janela de compra |
| 9 | Convivência | Morrer com a aba aberta; abrir Settings e Scoreboard por cima | A aba se mantém e os bloqueios de ações continuam |

## Critérios de aceite

- [x] A loja é a aba `SHOP`, sem janela própria nem botão de fechar, e a tela continua abrindo em `Loadout`.
- [x] No toque, o botão do topo abre e fecha o loadout com o jogador vivo; no PC ele não aparece.
- [x] Sem time, não há acesso à loja.
- [x] Não restam a tecla `P`, a dica `[P] Shop`, a sacola nem código da janela antiga.
- [x] A aba cabe em 667x375 (rolando até o Starter Pack, desde a seção do Self-revive) e nenhuma compra é aberta pelo `COMING SOON`.
- [x] As animações só rodam com a aba visível, respeitam o gráfico `Low` e não atrapalham a leitura.

## Checklist

### Implementação
- [x] Aba `SHOP` e área dela na tela de loadout
- [x] `ShopPanel` com o layout compacto
- [x] Botão de loadout no topo
- [x] Janela antiga removida, com as referências no Loadout e no Scoreboard
- [x] Dica `[P] Shop` removida e posição do `Crouch` ajustada
- [x] Animações, incluindo o gráfico `Low`
- [ ] GDD e, após aprovação visual, guia de UI
- [x] `stylua`, `selene` e build do Rojo

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30: code review aprovado, sem problemas obrigatórios; os quatro pontos opcionais foram corrigidos depois (verificados só com `stylua`, `selene` e build, sem nova revisão). QA não acionado; nada testado no Studio.
- 2026-12-31 (código e Studio, 1 client, emulador 667x375): **passou** nos 9 cenários. Aba antes do primeiro spawn, vivo e morto; botão do topo com o jogador vivo (salva sem matar) e morto (só nasce no `Deploy`, nunca antes dos 8 s); sem time, no intervalo e no loading nada abre; `T` abre, `P` não faz nada e não há dica dela; animações param no `Low` (menos o `x2`), fora da aba e com a tela fechada, sem acumular; `COMING SOON` só reage ao toque, sem abrir compra; morrer com a aba aberta e abrir Settings e Scoreboard por cima. Em 667x375 a aba rola até o Starter Pack, como manda o GDD desde que o Self-revive entrou. A tela grande (1920x1080) foi conferida na task do Self-revive. Não testado: aparelho com notch.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- A compra, os preços lidos do Roblox e o pulso do botão de compra ficam para as tasks do Starter Pack e da Ração.
- O estado do card do Starter Pack depois de comprado será decidido na task do Starter Pack.
- As mudanças da 001 ainda não tinham sido commitadas quando esta task foi criada.
- Convém não publicar o jogo por muito tempo com a loja só em `COMING SOON`.
