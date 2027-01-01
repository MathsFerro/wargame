# 001 - Starter Pack

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-31

## Descrição

### Demanda original
Item do backlog (Release 1.0.0, `docs/backlog.md`, linha 71): "**Starter Pack:** pacote vendido por 15 Robux, em um Game Pass de compra única e permanente, sempre à venda, com três itens: a **Arma Vector**, liberada para sempre; 2 **Self-revive**, somados ao saldo do jogador; e XP em dobro por 20 minutos, só para quem comprou. O boost dobra só a XP, não os pontos do Scoreboard; os 20 minutos começam no primeiro `Deploy` depois da compra e pausam no intervalo, com o jogador offline e enquanto uma **Ração** vale para o time dele, com o tempo restante salvo no `DataService`, e a XP nunca passa de 2x. Enquanto ele estiver ativo, um ícone pequeno logo acima do contador de terra mostra o efeito (`2x XP`) e o tempo restante, aparecendo e sumindo junto com o contador; com mouse, passar o cursor sobre o ícone mostra uma explicação curta em inglês, e no toque ele é só informativo, sem ser clicável nem capturar toques. A Vector vale enquanto o jogador tiver o passe; os Self-revive e o boost são entregues uma única vez por jogador, com a entrega registrada no `DataService` junto com o que foi creditado, para não se perder nem se repetir ao reentrar ou trocar de servidor, inclusive em compra feita fora do jogo ou com os dados ainda carregando. O card da Vector na tela de loadout aparece bloqueado, indicando o Starter Pack em vez de um nível, com o botão de compra que mostra o preço lido do Roblox. A posse é verificada no server pelo `PlayerPremiumItemsService`, sem ser salva no DataStore, como nos demais passes. O pacote também é vendido no **Menu de Shop**. Os cards mostram os três itens do pacote, em inglês. Depende dos itens **Arma Vector** e **Self-revive**, e o XP em dobro deve servir de base também para a **Ração**. O texto da explicação, o desenho do ícone e o visual do pacote: a definir. _(Dificuldade: Alta · Custo: M)_"

**Relacionadas:**
- [008 - Arma Vector](../novas-armas/008-arma-vector.md): a arma, o bloqueio só por passe e o ID que ainda está em 0.
- [001 - Respawn em 8 segundos e Self-revive](../self-revive/001-respawn-em-8-segundos-e-self-revive.md): o saldo e a compra na tela de morte.
- [002 - Loja como aba do loadout](../menu-de-shop/002-loja-como-aba-do-loadout.md): o card que hoje mostra `COMING SOON`.
- [002 - Liberação de itens com Robux](../desbloqueio-de-itens/002-liberacao-com-robux.md): posse, preço e janela de compra dos passes.
- [001 - XP e Level](../xp-e-level/001-xp-e-level.md): o crédito de XP.
- [001 - Participantes e preenchimento](../bots/001-participantes-e-preenchimento.md): 50% da XP contra bots, em andamento nos mesmos arquivos.

### Objetivo
Vender por 15 Robux, em um Game Pass de compra única, a Vector permanente, 2 Self-revive e 2x XP por 20 min só para quem comprou. A Vector e o Self-revive já existem no código; faltam a venda do pacote, a entrega e a XP em dobro.

### Escopo
- Entrega única dos 2 Self-revive e do boost, registrada no `DataService`.
- Boost pessoal de XP, com o tempo restante salvo.
- Ícone `2x XP` com o tempo, logo acima do contador de terra.
- Compra no card da aba `Shop` e no painel da Vector no loadout.
- GDD atualizado.

### Fora de escopo
- Ração, boost de time e anúncio de compra. O multiplicador e o ícone já ficam prontos para ela.
- XP de arma em dobro.
- Novo bônus para quem reembolsa e compra de novo.

### Regras e decisões

**Decididas pelo usuário**
- **Pacote:** 15 Robux, em um Game Pass de compra única, com a Vector, 2 Self-revive e 2x XP por 20 min só para quem comprou.
- **XP:** só ela dobra, nunca os pontos do Scoreboard, com teto de 2x.
- **Pausas:** intervalo, offline e, no futuro, a Ração do time.
- **Relógio:** começa no primeiro nascimento depois da compra, inclusive no respawn automático. Corre vivo ou esperando o respawn, e para também na escolha de time e na tela de loadout sem personagem. Parado, a XP não dobra.
- **Entrega:** uma única vez por jogador, inclusive em compra feita fora do jogo ou com os dados carregando.
- **Vector:** vale enquanto o jogador tiver o passe. A posse é conferida no server e não é salva.
- **Ícone:** pequeno, acima da terra, aparecendo e sumindo com ela. Não é clicável nem captura toques.
- **Explicação:** hover no PC e, quando o boost começa, ela aparece sozinha por 5 s ao lado do ícone, também no celular.
- **Números na tela:** a eliminação continua `+50`, porque são pontos. Cura, escudo, tempo jogado e resultado da partida mostram a XP dobrada.

**Seguem a recomendação, sem confirmação específica do usuário**
- A XP do fim da partida também dobra (200 vira 400; 50 vira 100) para quem estava jogando com o boost ativo.
- O Self-revive conta como nascimento para iniciar o relógio.
- A explicação automática aparece só no início do boost, e não a cada retomada.
- Dobram todas as fontes de XP do jogador, inclusive Binóculo e bots.
- O tempo continua correndo com o menu de Settings aberto.
- Card: `Vector + 2 Self-Revives + 2x XP 20 min`. Depois da compra, `OWNED`.
- Explicação: `Double XP! Time only runs while you play.`
- Ícone: selo amarelo `2x XP`, desenhado por código, com o tempo (`19:59`) ao lado. Só aparece depois que o boost começa.
- Comprado, a Vector já fica marcada no loadout, como nos outros passes. Não há aviso extra da entrega.

**Casos de borda**

| Caso | Comportamento |
| --- | --- |
| Compra com o jogador vivo | A Vector destrava na hora; o relógio espera o próximo nascimento |
| Sem sessão de dados (carregando, falha ou perdida) | A Vector funciona; os Self-revive e o boost chegam quando houver sessão |
| Dois servidores | Só a sessão ativa entrega e gasta |
| Queda do servidor antes de gravar | Marca, saldo e boost voltam juntos; a próxima entrada entrega de novo, sem duplicar |
| Reembolso | Perde a Vector; a marca fica, e comprar de novo não repete o bônus |
| Compra na tela de morte | Só soma ao saldo; não aciona o revive automático nem o aviso `Self-Revive saved for later` |
| Caixa médica ou de Shields rendendo com o dono na tela de loadout | O relógio está parado, então a XP não dobra |
| Fim da partida | Quem estava vivo ou esperando o respawn recebe em dobro; quem estava na tela de loadout, não |

## Plano de execução

As linhas são as de 31/12/2026 e podem mudar com o trabalho dos bots.

1. **Dados** (`src/server/Data/DataSchema.luau`, `src/server/Data/DataService.luau`)
   - Em `Purchases` (30) e `getDefaults` (51): marca de entrega e boost (segundos restantes e se já começou). O `Reconcile` preenche os registros antigos.
   - Validar os campos em `isPurchasesReadable` (133): booleanos, e segundos sem negativo, `NaN` nem infinito.
   - Função de entrega, no padrão de `creditSelfRevives` (151): muda marca, saldo e boost juntos, sem pausar a thread, e não faz nada se a marca já existir. Exige sessão ativa, por `findPurchases` (336), e pede uma gravação em seguida.
   - Funções para ler, iniciar e descontar o boost, também só com sessão ativa.
2. **Boost** (`src/server/Progression/XpBoostService.luau`, novo; `src/shared/XpBoostConfig.luau`, novo; `src/server/init.server.luau`)
   - Começa no primeiro personagem criado depois da entrega, com `TeamService.isPlaying` (`TeamService.luau:393`) verdadeiro.
   - Desconta o tempo a cada 1 s, só com `isPlaying`, no padrão de `sample` do `PlayTimeRewardService` (65).
   - Expõe `getMultiplier(player)`: 2 com o relógio correndo e tempo restante; senão, 1. É o ponto que a Ração vai usar, sem somar multiplicadores.
   - Publica o estado em atributos do `Player`: a hora do fim no relógio do server (`GetServerTimeNow`) enquanto corre. Só muda ao iniciar, pausar, retomar e acabar. Sem Remote.
   - Duração, multiplicador, textos, cores e medidas ficam na config.
3. **XP** (`src/server/Progression/ProgressionService.luau`)
   - `addXp` (41), por onde passa toda a XP do jogador, aplica o multiplicador depois do arredondamento e devolve o valor creditado.
   - `addListedXp` (50) e `rewardMatch` (108) passam a informar esse valor. O client já mostra o número recebido.
   - Não mudam: `onKill` (85, XP de arma), `ScoreService` e o `+50` do client (`src/shared/CombatHudConfig.luau:100`).
   - O fim da partida não precisa de exceção: `recordResults` roda antes de `TeamService.endRound` (`src/server/Match/MatchService.luau:125`).
4. **Entrega** (`src/server/Player/StarterPackService.luau`, novo; `src/server/init.server.luau`)
   - Tenta quando os dados carregam (`DataService.observeSession`) e quando a posse é confirmada, em qualquer ordem.
   - `PlayerPremiumItemsService`: aviso de posse confirmada, em `queryOwnership` (26). A posse já usa o campo `Owned`, que ignora o teste grátis.
   - `PlayerProductsService`: função pública para republicar o saldo, porque `publish` (20) é local. Não chamar `notifyCredit` (27), que aciona o `ReviveService`.
5. **Ícone** (`src/client/XpBoost/`, novo; `src/client/DirtCounter/DirtCounterHud.luau`)
   - Mesma visibilidade (`HudVisibility`) e mesma escala (`HealthHudLayout.computeOwnScale` e `ScreenScaleModule.createRoot`) do contador de terra, com a posição calculada a partir dele.
   - O `+N` da terra (`createGain`, 73, e `bindSprings`, 82) sobe nesse mesmo lugar: vai para o lado enquanto o ícone aparece.
   - Nenhum elemento é botão nem `Active`. A explicação aparece por 5 s no início do boost e no hover com mouse.
   - Em 1ª pessoa o cursor fica preso no centro: na prática, o hover só acontece com o menu de Settings aberto.
6. **Loja** (`src/shared/ShopConfig.luau`, `src/client/Shop/ShopContent.luau`, `src/client/Shop/ShopPanel.luau`)
   - `createStarterPack` (344): texto com os três itens e três estados, preço do Roblox, `OWNED` e `COMING SOON`. Reaproveitar `createBuyButton` (259), que fica acima do hitbox do card.
   - Preço, posse e compra pelo `LoadoutPassServiceClient`, com o passe da Vector (`UnlockConfig.PassIds.Vector`).
   - Redesenhar o card quando chegar preço ou posse, junto do que já acontece em `LoadoutServiceClientController.client.luau` (377 a 387).
   - O painel da Vector no loadout já mostra `BUY` com um ID real: só conferir.
7. **GDD** (`docs/game-design.md`): Loadout, Loja, XP e nível, Monetização, Contador de terra e Self-revive.
8. **Validação:** `stylua src`, `selene src`, `rojo build`, code review e QA.
9. **ID do passe, sempre por último** (`src/shared/UnlockConfig.luau`): trocar o 0 de `PASS_IDS.Vector`. Com ele, a venda abre sozinha na loja e no loadout.

## Plano de testes

Nada foi testado no Studio até a criação desta task. Com o ID em 0 não há compra: para os cenários de entrega, XP e ícone, simular a posse no server temporariamente e desfazer antes da entrega. A compra real só se confirma no jogo publicado, porque a de teste do Studio pode não aparecer como posse.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal (publicado, com ID) | Comprar pelo card da loja e, com outra conta, pelo painel da Vector | Preço do Roblox; Vector liberada e marcada; +2 Self-revive; card `OWNED` |
| 2 | Cancelar (publicado, com ID) | Abrir a compra e cancelar | Nada muda |
| 3 | ID em 0 | Abrir a loja e o painel da Vector | `COMING SOON` na loja, sem `BUY` no loadout e sem compra |
| 4 | Entrega única | Receber o pacote, sair, reentrar e trocar de servidor | Saldo não aumenta de novo; o tempo restante continua |
| 5 | Dados carregando | Confirmar a posse antes de a sessão abrir, e depois na ordem inversa | Uma só entrega, assim que houver os dois |
| 6 | Falha de dados | Entrar com o passe e sem acesso ao DataStore; depois reentrar com acesso | Primeiro, só a Vector; depois, o resto; registro intacto |
| 7 | Compra fora do jogo (publicado, com ID) | Comprar na página do jogo e entrar | Tudo entregue na entrada |
| 8 | Início do relógio | Receber o pacote vivo, morrer e renascer sozinho; repetir com `Deploy` e com Self-revive | Sem ícone até o nascimento; então `20:00` começa a cair |
| 9 | Pausas | Passar por morte, respawn, `Edit Loadout`, intervalo, loading, escolha de time e Settings aberto | Corre vivo, esperando o respawn e com o Settings aberto; para nos demais |
| 10 | Fontes de XP | Com e sem boost: kill, headshot, assistência, Binóculo, construção inimiga, bandeira, cura, escudo, tempo jogado, bot e boneco | XP exatamente em dobro; pontos do Scoreboard e log `[WeaponXp]` iguais |
| 11 | Relógio parado | Deixar uma Caixa médica curando aliados e ficar na tela de loadout | XP sem dobrar |
| 12 | Fim da partida | Terminar vivo, esperando o respawn e na tela de loadout | `+400 XP` ou `+100 XP` nos dois primeiros; valor normal no último |
| 13 | Números na tela | Eliminar, curar aliado, dar escudo e completar 2 min | `+50` na eliminação; os demais com o valor dobrado |
| 14 | Fim do boost | Deixar o tempo acabar no meio da partida | O ícone some e a XP volta ao normal |
| 15 | Tela | Ver ícone, explicação e `+N` da terra em 667x375, tablet e PC | Nada coberto nem cortado; o analógico funciona sob o ícone |
| 16 | Explicação | Iniciar o boost, renascer várias vezes e passar o mouse com o Settings aberto | 5 s só no início; no hover, sempre |
| 17 | Compra na tela de morte (publicado, com ID) | Morrer e comprar o passe; receber a entrega morto também com a posse simulada | O saldo sobe sem reviver sozinho nem mostrar o aviso |
| 18 | Client forjado | Alterar pelo console os atributos de boost, posse e saldo | Nada muda no server |
| 19 | Regressão | Conferir compra do Self-revive, XP sem boost, contador de terra e registro antigo | Tudo como antes |

## Critérios de aceite

- [ ] Cada jogador recebe os 2 Self-revive e o boost uma única vez, gravados junto com a marca de entrega.
- [ ] A XP nunca passa de 2x, e pontos do Scoreboard e XP de arma não mudam.
- [ ] O tempo só corre jogando e sobrevive à saída e à troca de servidor.
- [ ] A Vector segue a posse do passe, e o teste grátis não libera nem entrega nada.
- [ ] O preço vem do Roblox, e a compra só abre pelo toque no botão.
- [ ] O card mostra os três itens e, depois da compra, `OWNED`.
- [ ] O ícone cabe em 667x375, não captura toques, e a explicação aparece no início do boost e no hover.
- [ ] A Ração pode usar o mesmo multiplicador e o mesmo ícone.

## Checklist

### Implementação
- [x] 1. Dados: marca de entrega, saldo e boost
- [x] 2. `XpBoostService` e config
- [x] 3. Multiplicador na XP e valores mostrados
- [x] 4. `StarterPackService` e aviso de posse
- [x] 5. Ícone, explicação e `+N` da terra
- [x] 6. Card da loja
- [x] 7. GDD
- [x] 8. `stylua src`, `selene src` e `rojo build`
- [ ] 9. ID do passe, por último

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário
- [ ] Compra real confirmada pelo usuário no jogo publicado

## Bugs encontrados

- Nenhum.

## QA

- 31/12/2026, só pelo código (Studio não autorizado). Resultado: **incompleto**, sem bugs encontrados. `stylua --check`, `selene` e `rojo build` passaram. Nada foi executado em jogo.
- Falta no Studio: ícone, explicação, hover e `+N` da terra em 667x375, tablet e PC, com a compra simulada. Só no jogo publicado: compra real, cancelamento, compra fora do jogo e persistência entre servidores.

- **2027-01-01, código e Studio:** **passou, sem bugs**, com a posse simulada. Conferidos: 2 Self-revive e 20 min de 2x XP, com o relógio a partir do primeiro nascimento; `Deploy` com a Vector no nível 1; ícone e tempo na tela; card `✔ OWNED`. Falta a compra real, que depende do ID do passe, e a reentrada com dados salvos. `stylua`, `selene` e `rojo build` passaram.

## Pendências e observações

**Ações do usuário**
- Criar o passe no Creator Hub por 15 Robux, com o teste grátis desligado, e informar o ID **só depois** de o pacote estar validado com a posse simulada.
- Testar a compra real no jogo publicado, depois de cadastrado o ID.

**Riscos e observações**
- **Trabalho paralelo:** os bots mexem em `ProgressionService` e `MatchService`, e a Vector está sem commit. Convém commitar as duas antes de implementar.
- **Queda do servidor:** os dados são gravados a cada 5 min, então uma queda pode devolver até cerca de 5 min de boost, a favor do jogador.
- **Compra fora do jogo com o jogador já no servidor:** a entrega vem só ao reentrar ou ao fechar uma janela de compra.
- **Sem recibo:** Game Pass não tem recibo ([`Enum.ReceiptType`](https://create.roblox.com/docs/reference/engine/enums/ReceiptType)); por isso a entrega depende da posse e da marca salva.
- **Espaço do ícone:** em 667x375, por cálculo, ele cabe entre a terra e a coluna de botões do toque. Falta confirmar no Studio.
