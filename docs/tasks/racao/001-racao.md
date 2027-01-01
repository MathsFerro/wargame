# 001 - Ração (2x XP para o time)

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-31

## Descrição

### Demanda original
Item do backlog (Release 1.0.0, `docs/backlog.md`, linha 74): "**Ração (XP Boost do time):** produto de compra repetível (Developer Product), vendido no destaque do **Menu de Shop** por 79 Robux (preço inicial), que dá XP em dobro por 15 minutos a todo o time de quem comprou, anunciando o nome dele. O boost dobra só a XP, não os pontos do Scoreboard. Ele acompanha quem comprou: se os times forem sorteados de novo, passa a valer para o time dele na partida seguinte, e o tempo pausa no intervalo. Com quem comprou offline, o tempo não conta: se ele sair do servidor, ou se o servidor fechar, o boost para de valer para o time, o tempo restante fica salvo no `DataService` e volta a valer, para o time em que ele estiver, quando ele jogar de novo. Outra compra para o mesmo time soma mais 15 minutos, sem virar 4x: com Rações de mais de um jogador no mesmo time, o tempo é gasto uma de cada vez, começando pela ativada antes, com as outras pausadas. A compra é processada e validada no server, sem cobrar sem entregar nem entregar duas vezes, e o preço mostrado é o do Roblox. Na tela, todo o time vê o mesmo ícone de `2x XP` do **Starter Pack**, acima do contador de terra e com as mesmas regras, com o tempo restante do boost em uso. O texto da explicação do ícone e o do anúncio da compra: a definir. _(Dificuldade: Alta · Custo: M)_"

**Depende de:** [001 - Starter Pack](../starter-pack/001-starter-pack.md), de onde vêm o multiplicador, o relógio pessoal e o ícone. Ele está em implementação: antes de começar esta task, reler o código real, porque nomes e arquivos podem mudar.

**Relacionadas:**
- [001 - Respawn em 8 segundos e Self-revive](../self-revive/001-respawn-em-8-segundos-e-self-revive.md): o caminho dos recibos, que muda aqui.
- [002 - Loja como aba do loadout](../menu-de-shop/002-loja-como-aba-do-loadout.md): o destaque `RATION`, hoje com `COMING SOON`.
- [001 - XP e Level](../xp-e-level/001-xp-e-level.md): o crédito de XP.
- [002 - Partida e resultado](../captura-a-bandeira/002-partida-e-resultado.md): a XP final e o intervalo.
- [001 - Participantes e preenchimento](../bots/001-participantes-e-preenchimento.md): mexe em `MatchService` e `ProgressionService`.

### Objetivo
Vender por 79 Robux, quantas vezes o jogador quiser, 15 min de 2x XP para o time inteiro de quem comprou. O destaque da loja já existe, mas ainda não vende nada.

### Escopo
- Compra no destaque `RATION` da aba `Shop`.
- Tempo salvo por comprador e fila de Rações por time.
- Pausa do boost pessoal do Starter Pack enquanto a Ração vale.
- Ícone `2x XP` com a fonte e o tempo do boost em uso.
- Anúncio com o nome do comprador.
- GDD atualizado.

### Fora de escopo
- XP de arma, pontos do Scoreboard e bots (não têm XP).
- Presentear outro jogador e outros tipos de boost.

### Regras e decisões

**Decididas pelo usuário**
- **Produto:** Developer Product repetível, com preço inicial de 79 Robux, que dá 15 min de 2x XP ao time do comprador.
- **XP:** só ela dobra, nunca 4x.
- **Time:** a Ração acompanha o comprador para o time dele na partida seguinte.
- **Pausas:** intervalo e comprador offline, com o restante salvo.
- **Fila:** outra compra soma 15 min. Com vários compradores no time, gasta-se uma Ração por vez, da ativada antes para a mais nova.
- **Boost pessoal:** o do Starter Pack pausa enquanto a Ração vale.
- **Relógio:** começa quando o comprador nasce na partida, ou na hora se já nasceu nela. Corre até o intervalo ou a saída dele, mesmo que ele fique no loadout ou parado.
- **Ícone:** o mesmo do Starter Pack, com as mesmas regras.
- **Anúncio:** ao lado do ícone, por 5 s, no lugar da explicação automática. Quem está morto vê ao renascer. Só o time que recebe vê.

**Seguem a recomendação, sem confirmação específica do usuário**
- Só recebe 2x quem está vivo ou esperando o respawn, como no Starter Pack. A XP do fim da partida também dobra.
- O comprador no loadout ou parado mantém a Ração para o time, mas ele próprio só recebe 2x enquanto joga, como qualquer aliado.
- O ícone mostra o tempo da Ração em uso, não a soma da fila.
- Comprador que sai e volta, ou muda de time, vai para o fim da fila do time. Comprar de novo soma tempo sem mudar o lugar na fila.
- Anúncio: `{name} gave your team 2x XP!`, com o `DisplayName`, uma vez por compra, quando ela começa a valer. Se entrar na fila, ou somar tempo à que já vale, sai na hora, com `+15 min`. Nome longo é cortado.
- Compra feita antes de nascer na partida: o anúncio espera o nascimento do comprador.
- Aliado morto ou na tela de loadout vê o anúncio ao nascer, só se a Ração ainda estiver ativa ou na fila. Com mais de um esperando, aparecem um de cada vez.
- Reentrada e partida nova não anunciam de novo.
- Hover: `Team double XP from {name}!`.
- O botão continua disponível com uma Ração ativa, sem limite de compras nem confirmação extra.
- Comprar durante o intervalo é permitido: o tempo fica salvo e começa quando o comprador nascer.
- O texto da loja continua: `Your whole team gets 2x XP for 15 minutes`.

**Casos de borda**

| Caso | Comportamento |
| --- | --- |
| Recibo atrasado, com o comprador no loading ou sem time | O tempo fica salvo e começa quando ele nascer |
| Sem sessão de dados | Nada é creditado; o recibo fica pendente e o Roblox o reenvia |
| Comprador sai ou perde a sessão de dados | A Ração dele para, e a próxima da fila assume |
| Partida nova junta dois compradores | Vale a ordem de ativação; a que está em uso não é interrompida |
| Fila vazia ou Ração parada | O boost pessoal volta a correr do tempo em que parou |
| Aliado que entra depois | Recebe 2x assim que nascer |
| Compra com o comprador morto | Vale para o time na hora; não aciona o revive automático |

## Plano de execução

As linhas são as de 31/12/2026, antes do Starter Pack, e podem mudar.

1. **Produto e dados** (`src/shared/ProductConfig.luau`, `src/server/Data/DataSchema.luau`, `src/server/Data/DataService.luau`, `src/server/Player/PlayerProductsService.luau`)
   - Produto `Ration`, com ID 0 e 900 s. O tipo `Product` (4) hoje só prevê Self-revive.
   - Segundos restantes em `Purchases`, com validação em `isPurchasesReadable` (133): sem negativo, `NaN` nem infinito. O `Reconcile` preenche os registros antigos.
   - `creditSelfRevives` (`DataSchema`, 151, e `DataService`, 365) vira um crédito que aceita os dois produtos e grava o ganho e o `PurchaseId` juntos.
   - `grantReceipt` (45) continua confirmando só depois de `waitForPurchaseSave`. `ReceiptIds` segue com 100, dividido pelos dois produtos.
   - `observeCredit` avisa a fila. O `ReviveService` já ignora outros produtos (`onCredit`, 267).
   - Funções para ler e descontar o tempo, só com sessão ativa.
2. **Fila** (módulo novo em `src/server/Progression/`; `src/server/init.server.luau`)
   - Uma fila por time, na ordem de ativação. O comprador entra ao nascer na partida ou na hora do crédito, se já nasceu nela.
   - `TeamService.isPlaying` não serve para o relógio do comprador, porque fica falso no `Edit Loadout`: guardar que ele já nasceu nesta partida.
   - A cada 1 s, desconta só a Ração em uso, com a sessão do comprador ativa.
   - Sai da fila quem sai do servidor, perde a sessão ou muda de time; a troca de time o põe no fim da outra.
3. **Multiplicador** (`XpBoostService.getMultiplier`, do Starter Pack)
   - 2 com Ração ou boost pessoal, nunca 4, para quem está com `TeamService.isPlaying` verdadeiro.
   - O relógio pessoal para enquanto a Ração vale para o jogador.
4. **Partida** (`src/server/Match/MatchService.luau`)
   - Avisar o fim depois de `recordResults` (125), para a XP final ainda dobrar, e o começo em `startMatch` (155), no padrão de `BotService.endRound`.
   - Não usar o atributo de estado para pausar: ele muda para `Result` (123) antes da XP final.
   - Na pausa, manter a ordem de ativação e zerar o "já nasceu nesta partida".
5. **Estado para o client**
   - Fonte, hora do fim (`GetServerTimeNow`) e nome do comprador em atributos do `Player`, só para exibir. Mudam só nas transições, sem envio por segundo.
   - O server guarda os anúncios que cada aliado ainda não viu e libera um por vez, com o aliado vivo. Descarta o da Ração que já acabou ou saiu da fila.
6. **Ícone e anúncio** (`src/client/XpBoost/`, do Starter Pack, e a config dele)
   - Ícone com o tempo da Ração em uso e, no hover, o nome do comprador.
   - Anúncio no lugar da explicação automática, por 5 s, sem capturar toques.
7. **Loja** (`src/client/Shop/ShopContent.luau`, `src/client/Shop/ShopPanel.luau`, `src/shared/ShopConfig.luau`)
   - Em `createFeatured` (185), botão com o preço do Roblox, por `createBuyButton` (259), acima do hitbox.
   - Entrar na lista de ofertas que o `ShopPanel` já atualiza e compra pelo `ProductServiceClient`.
   - `COMING SOON` sem ID, sem preço ou sem dados.
8. **GDD** (`docs/game-design.md`): Loja, XP e nível, Monetização, Partida e intervalo.
9. **Validação:** `stylua src`, `selene src`, `rojo build`, code review e QA.
10. **ID do produto, sempre por último** (`src/shared/ProductConfig.luau`): com ele, a venda abre.

## Plano de testes

Nada foi testado no Studio até a criação desta task. Com o ID em 0, simular o crédito no server temporariamente e desfazer antes da entrega. A compra real fica para o jogo publicado.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal (com ID) | Comprar vivo, cancelar outra e comprar de novo | Preço do Roblox; 15 min para o time; cancelar não muda nada; soma para 30 min |
| 2 | Recibos | Repetir o mesmo `PurchaseId`; creditar sem sessão e com os dados carregando | Um só crédito, sem perda |
| 3 | Dois times | Dar Ração a um jogador, com aliado e inimigo em jogo | Só o time do comprador recebe 2x |
| 4 | Fila | Dois compradores no mesmo time | Uma gasta por vez, da ativada antes; nunca 4x; a segunda começa quando a primeira acaba |
| 5 | Relógio do comprador | Creditar antes do primeiro nascimento; depois morrer, abrir `Edit Loadout` e ficar parado | Só começa no nascimento; depois não para, e o time segue com 2x |
| 6 | Comprador sai | Sair com tempo restante e voltar, no mesmo servidor e em outro | Para para o time; o tempo volta no fim da fila, sem novo anúncio |
| 7 | Troca de time | Trocar o comprador de time pelo server | A Ração passa ao outro time, no fim da fila |
| 8 | Fim da partida | Terminar com Ração ativa e escolher o outro time na seguinte | XP final em dobro; pausa no intervalo; vale no novo time quando ele nasce |
| 9 | Compra no intervalo | Creditar durante o intervalo | Tempo salvo; anúncio e relógio só no nascimento |
| 10 | Quem recebe | Aliado vivo, esperando o respawn, no loadout e recém-chegado | 2x só jogando; o recém-chegado recebe ao nascer |
| 11 | Fontes de XP | Kill, assistência, cura, tempo jogado e bot, com e sem Ração | XP em dobro exato; Scoreboard e log `[WeaponXp]` iguais |
| 12 | Boost pessoal | Ativar a Ração com o boost pessoal correndo e deixá-la acabar | O pessoal pausa e volta do mesmo tempo; o ícone troca de fonte |
| 13 | Anúncio | Comprar com aliados vivos, mortos e no loadout, e duas vezes seguidas | 5 s ao lado do ícone; mortos veem ao nascer; um por vez; o inimigo não vê |
| 14 | Tela | Ícone, anúncio com nome longo e destaque da loja em 667x375, tablet e PC | Nada coberto nem cortado; o analógico funciona |
| 15 | Client forjado | Alterar os atributos pelo console | Nada muda no server |
| 16 | ID em 0 | Abrir a loja | `COMING SOON`, sem compra |
| 17 | Regressão do Self-revive | Creditar x1 e x3, comprar na tela de morte, repetir recibo e entrar com registro antigo | Saldo, revive automático e aviso como antes |

## Critérios de aceite

- [ ] Cada compra credita 15 min uma única vez, gravados junto com o `PurchaseId`.
- [ ] Todo o time que está jogando recebe 2x, nunca mais que isso.
- [ ] Pontos do Scoreboard e XP de arma não mudam.
- [ ] No mesmo time, só uma Ração é gasta por vez.
- [ ] O tempo pausa no intervalo e com o comprador offline, e acompanha o time dele.
- [ ] O boost pessoal não é gasto enquanto a Ração vale.
- [ ] O ícone mostra o boost em uso, e o time vê o anúncio com o nome do comprador.
- [ ] O preço vem do Roblox, e a compra só abre pelo toque no botão.

## Checklist

### Implementação
- [x] 1. Produto, dados e crédito dos dois produtos
- [x] 2. Fila por time
- [x] 3. Multiplicador e pausa do boost pessoal
- [x] 4. Fim e começo da partida
- [x] 5. Estado e anúncios para o client
- [x] 6. Ícone e anúncio na tela
- [x] 7. Destaque da loja
- [x] 8. GDD
- [x] 9. `stylua src`, `selene src` e `rojo build`
- [ ] 10. ID do produto, por último

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário
- [ ] Self-revive retestado
- [ ] Compra real confirmada pelo usuário no jogo publicado

## Bugs encontrados

- Nenhum.

## QA

- 31/12/2026, só pelo código (Studio não autorizado). Resultado: **incompleto**, sem bugs encontrados. `stylua --check`, `selene` e `rojo build` passaram. Nada foi executado em jogo.
- As quatro correções do code review foram conferidas pelo código e passaram.
- Falta no Studio, com 2 ou mais clientes: fila de dois compradores, Ração sobre o boost pessoal, anúncio, fim de partida com troca de time e reteste do Self-revive. Só no jogo publicado: compra real.
- Sugestões não aplicadas: `getActive` devolver nil quando o próximo da fila tem 0 s; isolar cada observador do laço da Ração, que agora também move o boost pessoal.

- **2027-01-01, código e Studio:** **passou, sem bugs**, com o crédito simulado. Conferidos: começa só no nascimento, soma 15 min com `+15 min`, pausa no intervalo e o boost pessoal, `+400 XP` na vitória e volta na partida seguinte no time novo. Com 3 jogadores: uma Ração gasta por vez, anúncio só para o time, e a do segundo comprador começa quando o primeiro sai. Falta a compra real, que depende do ID do produto, e sair e voltar com tempo restante. `stylua`, `selene` e `rojo build` passaram.

## Pendências e observações

**Ações do usuário**
- Criar o Developer Product no Creator Hub por 89 Robux (preço revisto em 31/12/2026) e informar o ID **só depois** da validação com o crédito simulado.
- Testar a compra real no jogo publicado, depois de cadastrado o ID.

**Riscos e observações**
- **Base do Starter Pack:** esta task conta com o multiplicador em um só lugar, o relógio pessoal aceitando outra condição de pausa e o atributo do ícone indicando a fonte. Conferir no código antes de começar.
- **Compras pagas:** o crédito é o mesmo caminho do Self-revive, que precisa ser retestado.
- **Queda do servidor:** a compra confirmada não se perde, mas até cerca de 5 min de tempo já gasto podem voltar, a favor do jogador.
- **Trabalho paralelo:** `MatchService` e `ProgressionService` também são alterados pelos bots e pelo Starter Pack.
