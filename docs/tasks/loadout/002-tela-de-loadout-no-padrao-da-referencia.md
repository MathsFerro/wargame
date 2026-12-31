# 002 - Tela de loadout no padrão da referência

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

Item do backlog (Release 1.0.0):

> **Loja de armas:** parte da tela de loadout (layout a definir), para ver as armas com seus atributos (dano, cadência, munição), comprar com moeda ganha jogando ou com Robux e equipar, com preço e posse validados no server. Moedas, armas liberadas e compras são salvas no registro do jogador no `DataService`; compras consumíveis por Robux guardam o `PurchaseId` para não entregar duas vezes nem perder a compra, e a posse de Game Pass é consultada no Roblox, sem ser copiada no DataStore. Como se ganha moeda e quais armas começam bloqueadas: a definir. _(Dificuldade: Alta · Custo: G)_

Pedido complementar do usuário:

> Utilize a referência que está dentro da pasta do refs/ui/Loadout; Não deve seguir a risca, mas deve seguir esse padrão

O item é grande demais para uma task. Esta é a primeira parte: só a tela. Ela refaz a tela provisória criada em [loadout/001](001-tela-de-loadout-e-deploy.md), seguindo o padrão de [LoadoutRef1.png](../../refs/ui/Loadout/LoadoutRef1.png) sem cópia literal, e a deixa pronta para receber moedas, compra e Robux.

### Objetivo

O jogador vê o equipamento, compara os atributos das armas e escolhe antes de entrar na partida, em uma tela clara no celular e que depois vira a loja.

### Escopo

- Topo com o título `Loadout` e o saldo de moedas, fixo em `0`.
- Coluna esquerda com as seções `Primary`, `Secondary`, `Gadgets` (bloqueada), `Throwables` (bloqueada) e `Blocks` (só exibida).
- Centro com os cards das armas do slot escolhido.
- Direita com preview, nome, atributos com barras e botão `Equip` / `Equipped`.
- Botão `Deploy` verde e bem destacado.
- Card preparado para o estado bloqueado com preço, sem ligar o bloqueio.

### Fora de escopo

- Ganhar, salvar e gastar moedas; compra e posse; Robux.
- Armas novas, nível e XP, categorias de arma, `Customize` e `More info`.
- Abas (`Quests`, `Outfits`, `Vehicles`, `Store`, `Profile`) e botão `X`.
- Granada, gadgets e streaks.
- Tela de Profile (vai para um item separado do backlog).
- Salvar a arma equipada entre sessões.
- Preview girando ou interativo.

### Regras e decisões

**Confirmadas com o usuário**

- O layout segue o padrão da referência, sem copiá-la à risca.
- O fundo cobre a tela inteira e a janela ocupa 80% da largura e da altura, sem ficar sob a barra do Roblox (pedido de 2026-12-26).
- O topo tem o título `Loadout` e o saldo de moedas, que mostra `0` por enquanto. Sem abas e sem `X`.
- O `Deploy` é verde, largo e bem destacado, centralizado abaixo da janela, solto dela e sem barra de fundo.
- A AK47 segue livre. Ela só passa a ser bloqueada junto com a compra.

**Layout (plano aprovado)**

- Esquerda: os slots, cada um com o rótulo, a miniatura e o nome do item equipado. O slot escolhido é destacado.
- São cinco seções, nesta ordem: `Primary`, `Secondary`, `Gadgets`, `Throwables` e `Blocks`. A pá não aparece na tela.
- `Blocks` mostra o item, sem trocar o conteúdo do centro. `Gadgets` e `Throwables` aparecem apagados, com `Coming soon`, e não reagem.
- Centro: um card por arma do slot, com miniatura e nome; a equipada é marcada.
- Direita: miniatura 3D parada, nome, atributos com barras e o botão.
- Atributos: `Damage` (dano no corpo), `Fire Rate`, `Reload` e `Magazine` (pedido de 2026-12-26).
- Os valores vêm do `WeaponConfig`, sem cópia em outro lugar. Precisão e recuo não aparecem, pois o desvio está desligado.
- O estilo (cores, fontes, cantos quase retos, amarelo de destaque) é o mesmo do menu de Settings.
- Pensada primeiro para celular (referência: 667x375), sem brigar com o botão de Settings nem com o killfeed.
- Textos em inglês.

**Comportamento**

- A tela abre com o slot `Primary` escolhido e a arma equipada dele no painel.
- Tocar em um card só mostra a arma no painel. `Equip` a equipa no slot; a arma já equipada mostra `Equipped`, sem ação.
- O `Deploy` usa as armas equipadas, não a que está apenas sendo vista.
- Barra mais cheia significa atributo melhor: na recarga, menos tempo enche mais. Os limites das barras ficam em config.
- O estado bloqueado do card mostra cadeado e preço. Nenhuma arma o usa nesta task, e não há preço definido.

**Mantidas de loadout/001**

- O `Deploy` é a única saída na entrada, e a tela reabre pelo `Edit Loadout`.
- A última escolha usada fica marcada, só durante a sessão.
- O `Deploy` mostra a contagem enquanto não libera, o estado `Deploying...` e a mensagem de recusa do server.
- O client envia só os ids das armas, e o server valida. Não há Remote novo nem mudança de regra no server.
- Enquanto o `Deploy` está em andamento (`Deploying...`), o `Equip` não reage (decidido em 2026-12-26).
- Com a tela aberta, o cursor fica livre e nenhuma ação de jogo é disparada. O menu de Settings abre por cima dela.

## Revisão visual (2026-12-29)

Pedido do usuário: tela mais clara e legível, com mais espaço entre os itens, `Equip` mais chamativo e uma faixa nos itens bloqueados por nível. Aprovada pelo usuário e adotada como padrão das próximas UIs ([ui-guide.md](../../refs/ui-guide.md)).

Substitui estas decisões acima:

- A janela ocupa 90% da largura da tela, não 80%.
- As cores são próprias, mais claras, e não as do menu de Settings; fontes e formas continuam as mesmas.
- O bloqueio é uma faixa vermelha com `LEVEL N` sobre o card escurecido, não cadeado e preço.

As regras atuais da tela estão no [GDD](../../game-design.md). Conferido no Studio em tela grande e em 667x375; falta o code review desta revisão e ver o `Equip` ao lado do `BUY`.

## Plano de execução

1. Pôr em config a ordem das armas, os atributos exibidos com seus rótulos, os limites das barras e as medidas e cores próprias da tela (`src/shared/LoadoutConfig.luau`, `src/shared/WeaponConfig.luau`). O nome exibido continua sendo o `DisplayName`.
2. Refazer a estrutura da tela: fundo, topo com título e saldo `0`, três colunas e `Deploy` verde, mantendo a API usada pelo controller (`src/client/Loadout/LoadoutScreen.luau`, `LoadoutServiceClientController.client.luau`).
3. Criar a coluna de seções, com as miniaturas, `Blocks` exibida e `Gadgets` e `Throwables` bloqueadas (módulo novo em `src/client/Loadout/`, reusando `src/client/Inventory/ItemIcon.luau`).
4. Refazer o card de arma, com miniatura, nome, marca de equipada, destaque do card visto e o estado bloqueado com preço, desligado (`src/client/Loadout/LoadoutCard.luau`).
5. Criar o painel de detalhes, com preview, nome, atributos com barras e `Equip` / `Equipped` (módulo novo em `src/client/Loadout/`).
6. Ajustar o layout para 667x375 e PC, respeitando a área segura, o botão de Settings (que usa o estilo de `src/shared/SettingsConfig.luau`) e o killfeed.
7. Atualizar a seção Loadout do `docs/game-design.md`, que hoje diz "provisória e simples".

**Sem guia de UI:** `docs/refs/ui-guide.md` não existe. Avisar o usuário antes de criar a UI; ela é feita direto pela imagem de referência, e o guia só é criado se ele pedir.

**Ação no Studio (usuário):** nenhuma. Não há upload de assets.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Entrar, escolher a AK47, tocar em `Equip` e em `Deploy` | Nasce com a AK47 e a pistola |
| 2 | Ver sem equipar | Tocar no card da AK47 sem `Equip` e dar `Deploy` | Nasce com a arma que estava equipada |
| 3 | Seções | Tocar em `Primary`, `Secondary`, `Gadgets`, `Throwables` e `Blocks` | `Primary` e `Secondary` mostram as armas no centro; as outras três não mudam nada |
| 4 | Atributos | Comparar o painel das 3 armas com o `WeaponConfig` | Valores iguais e barras coerentes |
| 5 | Edit Loadout | Morrer, tocar em `Edit Loadout`, trocar a arma e dar `Deploy` | Contagem respeitada, última escolha marcada e nascimento com a nova arma |
| 6 | Settings e killfeed | Abrir o Settings sobre a tela e gerar eliminações com outro jogador | Nada fica coberto de forma que impeça o toque |
| 7 | Celular e PC | Emulador em 667x375 e em tela grande; PC com mouse | Tudo cabe, sem texto cortado, tocável, e o cursor fica livre |
| 8 | Pedido inválido vindo do client | Na Command Bar do client, chamar `Deploy` com id falso e slot trocado | `{ Success = false }`, como antes |

## Critérios de aceite

- [ ] A tela segue o padrão da referência, com título, saldo `0`, slots, cards, preview e `Deploy` verde.
- [ ] Não há abas nem botão `X`.
- [ ] Os atributos exibidos batem com o `WeaponConfig`.
- [ ] Rifle, AK47 e pistola seguem escolhíveis, e o jogador nasce com a escolha.
- [ ] Nenhuma arma aparece bloqueada.
- [ ] Nenhuma regra de entrada, respawn ou validação do server muda.
- [ ] Tudo cabe e é tocável em um celular pequeno.

## Checklist

### Implementação

- [x] Config da tela e das barras
- [x] Estrutura da tela, topo e `Deploy`
- [x] Coluna de slots
- [x] Card de arma, com o estado bloqueado desligado
- [x] Painel de detalhes
- [x] Layout para celular e PC
- [x] `docs/game-design.md` atualizado

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-26, só análise de código (Studio não autorizado): resultado **erro**, com 1 bug visual de gravidade baixa. Fluxo de entrada, `Equip`, `Deploy` e validação sem bugs na leitura. Nada foi testado em jogo.
- 2026-12-30, análise de código: **sucesso**, pelas regras atuais do GDD (abas `Loadout` e `Profile`, desbloqueio por nível). Nenhum bug novo; `stylua`, `selene` e build passaram.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **erro**. Passou: seções, atributos, `Equip`, `Deploy`, `Confirm`, `Edit Loadout`, pedidos inválidos, e tudo tocável em 667x375. Falta: nada além do bug aberto.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. No PC (1366x768), o chat some com a tela aberta e as abas, `Primary` e os cards recebem o clique (BUG-2 retestado); as bordas dos cartões aparecem (BUG-1 retestado). Em 667x375, nada fica coberto, e o chat volta ao fechar, no `Deploy` e no `Confirm`. Não testado em aparelho real.

## Bugs encontrados

- [x] BUG-1 (baixa): os cartões `PRIMARY` e `SECONDARY` ficam sem a borda escura que as outras três seções têm. Ver ao abrir a tela. `src/client/Loadout/LoadoutSlots.luau` e `LoadoutElements.luau`. Corrigido no código em 2026-12-26 e retestado no Studio em 2026-12-30.
- [x] BUG-2 (média): no PC, a janela de chat do Roblox fica por cima da tela e bloqueia o clique nas abas `LOADOUT` e `PROFILE`, na seção `Primary` e em parte do primeiro card. Ver com o chat aberto. Corrigido em 2026-12-30, com aprovação do usuário: o chat fica escondido com a tela aberta (`src/client/Loadout/LoadoutChat.luau`). Falta retestar no Studio.

## Pendências e observações

- **Próximas partes (ainda sem task):** moedas e compra, depois que [menu-de-settings/001](../menu-de-settings/001-menu-salvamento-e-volumes.md) for validada no Studio, pois gravam no mesmo registro; em seguida, Robux.
- **A definir nas próximas partes:** como se ganha moeda, o preço da AK47, o que o Robux vende e se a arma equipada passa a ser salva.
- **Arquivos compartilhados:** há trabalho não commitado do menu de Settings, cujo estilo esta tela reusa.
