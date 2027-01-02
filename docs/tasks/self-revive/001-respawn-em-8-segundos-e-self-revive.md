# 001 - Respawn em 8 segundos e Self-revive

- **Status:** Done
- **Criada em:** 2026-12-30
- **Release:** 1.0.0

## Descrição

### Demanda original

"Respawn em 8 segundos e self-revive". São dois itens do [backlog](../../backlog.md), Release 1.0.0:

- **Respawn em 8 segundos:** o tempo de espera para renascer passa de 5 para 8 segundos, contados da morte, inclusive para quem usa `Edit Loadout` e para quem troca de time. O valor continua em config, e a contagem na tela e a validação no server acompanham. Os bonecos de teste mantêm o tempo próprio.
- **Self-revive:** consumível, comprado somente com Robux, que faz o jogador morto renascer na hora, no lugar em que morreu, com 100% de vida e a proteção ao nascer, como estava antes de morrer, menos o escudo. Usado por um botão `Revive` na tela de morte e vendido também na aba `Shop`, em pacotes de 1 e de 3.

O texto completo do segundo item está no backlog. Os preços iniciais de lá (25 e 59 Robux) foram substituídos pelo usuário por **15 (x1) e 35 (x3)**. As pontas que o item deixava "a definir" estão decididas abaixo.

### Objetivo

Dar mais peso à morte (8 s de espera) e criar o primeiro consumível pago do jogo, que devolve o jogador à luta no mesmo lugar e com o mesmo equipamento. É também o primeiro Developer Product: a base de recibos servirá depois para a Ração.

### Escopo

- Espera de 8 s no respawn, no `Deploy` depois de `Edit Loadout` e na troca de time.
- Uso do Self-revive pela tela de morte, decidido e validado no server.
- Compra do x1 pela tela de morte e do x1 e do x3 pela aba `Shop`.
- Saldo salvo por jogador e processamento de recibos de Developer Products.
- Atualização do GDD e do `architecture.md`.

### Fora de escopo

- Ração, Starter Pack e Arma Vector.
- Reviver aliados, moedas, sons e efeitos novos.
- Mudar o tempo dos bonecos de teste (3 s).

### Regras e decisões

**Respawn**

- 8 s contados da morte (valor inicial, em `src/shared/TeamConfig.luau`).
- O Self-revive é a única forma de voltar antes disso.

**O que o revive devolve**

- 100% de vida, sem escudo, em pé, com `ForceField` de 3 s, cancelado pelas mesmas ações de sempre (atirar, entre outras). Sem limite de usos.
- Os itens **daquela vida**: primária (inclusive a pega do chão), secundária, pentes, terra, granadas ou fumaças restantes e gadget, com a recarga dele correndo normalmente.
- Troca de loadout feita em vida só vale na morte seguinte.
- A arma caída sai do chão, se ainda for a dele. Se outro jogador já a pegou, ou se ela expirou, quem revive volta com a mesma arma e as balas que tinha na morte, e o outro fica com a dele.
- A direção ao voltar é a de antes da morte, e não a do centro do mapa.

**Quando vale**

- Em toda morte, inclusive reset, menos queda do mapa e troca de time. Quem troca de time depois de morto também perde o revive daquela morte.
- Só durante a espera do respawn, com a partida em andamento.
- Tocar em `Edit Loadout` desiste do revive naquela morte. O mesmo vale para a tecla `T`, o botão do loadout no topo e quem morre com a tela de loadout aberta, que não vê o botão `Revive`.

**O que não muda**

- Kill, morte, pontos, XP e sequência da eliminação continuam contando.
- A bandeira de quem a carregava fica caída no local, com as regras de sempre.

**Local**

- O jogador volta ao ponto da morte. Sem apoio, desce até o próximo.
- Ocupado, ou sem espaço para ficar em pé, vai ao ponto livre mais próximo, a até 10 studs (valor inicial).
- Sem ponto livre, o pedido é recusado e nada é gasto.

**Botão na tela de morte**

- À esquerda do `Edit Loadout`, em inglês. Um toque usa, sem confirmação.
- Toques nos primeiros 0,5 s depois que ele aparece são ignorados (valor inicial), para quem morre atirando não gastar sem querer.
- No toque, os dois ficam no terço de cima da tela, fora do analógico, do pulo e dos botões de ação. O `Edit Loadout` fica sempre no mesmo lugar, com ou sem o `Revive`.
- Com saldo, mostra a quantidade (`REVIVE x2`). Sem saldo, mostra o preço do x1 lido do Roblox, e o toque abre a compra.

**Compra na tela de morte**

- Enquanto a janela está aberta, o respawn espera até 120 s (valor inicial).
- Confirmada, o jogador revive sozinho. Cancelada, segue o respawn normal: o tempo que falta para os 8 s ou, se já passaram, na hora.
- Se a janela fechar com a compra feita, o respawn espera até mais 10 s (valor inicial) pelo recibo, 130 s no total.
- Compra que não chega a tempo, partida encerrada ou revive recusado: o item fica no saldo, e quem comprou vê uma vez `Self-Revive saved for later`, em branco, também se já tiver nascido ou estiver na tela de loadout. A compra da loja e o revive que deu certo não mostram o aviso. Quem decide é o server.
- Sem ponto livre, a compra nem abre.

**Loja**

- Seção `SELF-REVIVE` entre a Ração e `PASSES`, com os cards x1 e x3 lado a lado.
- Em 667x375 a aba passa a rolar para mostrar o Starter Pack.
- Os cards têm botão de compra com o preço lido do Roblox, e a janela só abre pelo toque nele.
- A compra feita pela loja só soma ao saldo; não revive sozinha.

**Preços, saldo e dados**

- 15 Robux (x1) e 35 (x3), definidos no Creator Hub. Só os IDs ficam em config.
- O saldo é salvo por jogador no `DataService`.
- Sem dados carregados, não há compra nem uso.
- Produto sem ID, fora de venda ou sem preço: `COMING SOON` na loja e nenhum botão de compra na tela de morte. Quem tem saldo continua usando.

**Segurança**

- O client envia só a intenção. O server decide morte, time, partida, saldo, local e frequência dos pedidos.
- O aviso de fim da janela de compra só controla a espera. Quem credita é o recibo.

**Casos de borda**

| Caso | Comportamento |
| --- | --- |
| Recibo chega antes do fim da janela | Credita na hora e revive 1 s depois de a janela fechar; sem ela fechar, revive 30 s depois do crédito |
| Janela fecha com compra antes do recibo | O respawn continua preso pela folga de 10 s, sem nascer entre os dois |
| `Edit Loadout` com a janela aberta | Encerra a espera; o jogador nasce só no `Deploy`. A compra, se confirmada, vai para o saldo |
| Fim da partida com a janela aberta | `endRound` encerra a espera. A compra, se confirmada, vai para o saldo |
| Recibo depois do limite | Credita e mostra o aviso. A espera pertence àquela morte, então o recibo não age em outra |
| Revive automático recusado (sem ponto livre) | O item fica no saldo, o aviso aparece e o respawn segue |
| Recibo atrasado de uma morte com a compra da morte atual pendente | O recibo que chegar primeiro revive na morte atual; o seguinte vira saldo, com o aviso. Um recibo nunca revive em uma morte sem compra pendente |
| Recibo que não chega depois de a janela fechar com a compra | A compra é lembrada por 2 min (valor inicial) e depois esquecida. Ela não atrapalha a compra de outra morte |
| Recibo de uma compra já esquecida | Só soma ao saldo, sem aviso |
| Compra do x1 na loja nos 2 min seguintes a um recibo que não chegou | O recibo da loja não se distingue do atrasado, e o aviso pode aparecer. O saldo fica certo |
| Arma expirada (20 s) durante a espera | Volta com a arma e as balas guardadas na morte |
| Marcador da arma reaproveitado pelo pool | Comparar o `Drop` da morte, e não o `Part`, para não apagar a arma de outro jogador |
| Primária pega do chão antes de morrer | Volta com ela; na morte seguinte vale o loadout |
| Primária trocada em vida pelo `T`/`Confirm` | Volta com a daquela vida; a escolha nova vale na morte seguinte |
| Pente vazio na morte | As balas são aplicadas antes de sacar, para a recarga automática começar |
| Falha ao criar o personagem, ou partida encerrada durante o nascimento | Nada é gasto: o item só sai do saldo depois de o jogador voltar. Se veio de uma compra na tela de morte, aparece o aviso |
| Jogador sai do servidor durante o nascimento | Nada é gasto |
| Sessão de dados perdida durante o nascimento | O jogador volta sem gastar; o erro o favorece |
| Dois pedidos quase juntos, ou pedido no limite dos 8 s | Um só nascimento e no máximo 1 item gasto |
| Jogador sai do servidor durante a compra | O recibo não é confirmado sem a gravação, e o Roblox o entrega de novo |

## Plano de execução

1. **Respawn:** `RespawnDelay = 8`. O valor já alimenta `scheduleRespawn`, `checkDeploy` e a contagem da tela de loadout (`src/shared/TeamConfig.luau`).
2. **Schema:** seção de compras com o saldo de Self-revive e os últimos 100 `PurchaseId`, valores padrão e validação do que está salvo. O `Reconcile` completa os registros antigos (`src/server/Data/DataSchema.luau`).
3. **Dados:** consultar (nil sem sessão), gastar e registrar uma compra. Saldo e `PurchaseId` são gravados juntos, e o registro só responde sucesso quando o ID aparece em `LastSavedData`. Um `PurchaseId` já registrado não credita de novo (`src/server/Data/DataService.luau`).
4. **Produtos:** config com os IDs (0 enquanto não existirem) e a quantidade de cada pacote. Service com o tratamento dos recibos, que responde `NotProcessedYet` sem sessão ou sem gravação confirmada, publica o saldo em um atributo do `Player` só para exibição e avisa quando uma compra é creditada (`src/shared/ProductConfig.luau`, `src/server/Player/PlayerProductsService.luau`).
5. **Itens da vida:** guardar o que foi entregue no nascimento e a primária atual, e permitir uma entrega a partir deles. Ler e restaurar a terra, e ler as unidades do arremessável e aceitar a quantidade inicial (`src/server/Equipment/StarterToolService.luau`, `src/server/BlockPlacement/BlockInventoryService.luau`, `src/server/Throwable/ThrowableService.luau`).
6. **Arma no chão:** `add` devolve o `Drop`, e o service guarda o de cada morte e permite retirá-lo (`src/server/DroppedWeapon/DroppedWeaponGround.luau`, `src/server/DroppedWeapon/DroppedWeaponService.luau`).
7. **Ponto livre:** config do revive (raio de busca, esperas e intervalo entre pedidos) e módulo que acha onde cabe um personagem em pé (`src/shared/ReviveConfig.luau`, `src/server/Revive/ReviveSpot.luau`).
8. **Nascimento no local:** caminho de revive no `TeamService`, com o local, a direção e o time da morte, e a espera da compra ligada àquela morte. `holdRespawn`, `switchTeam`, `endRound` e a saída do jogador encerram a espera (`src/server/Team/TeamService.luau`).
9. **Revive:** service que valida, confere o saldo, acha o ponto, cancela o respawn, nasce, gasta e restaura. O gasto só vem com o jogador de volta, então uma falha não custa nada. Entre conferir o saldo e encerrar a morte (`TeamService.revive`) não pode haver pausa, nem entre gastar e entregar os itens: é o que impede dois revives com um item. Avisa, por um segundo Remote (`SelfReviveSaved`), a compra que ficou no saldo. Controller com o Remote `Revive` (`RemoteFunction`, sem argumentos), limite de pedidos e abertura da compra do x1 pelo server quando não há saldo (`src/server/Revive/ReviveService.luau`, `src/server/Revive/ReviveController.server.luau`, `src/server/init.server.luau`, `default.project.json`).
10. **Botão:** `Revive` à esquerda do `Edit Loadout`, visível só quando o revive é possível, com quantidade ou preço (`src/client/Revive/`, `src/client/Loadout/LoadoutEditButton.luau`, `src/client/Loadout/LoadoutServiceClientController.client.luau`).
11. **Câmera:** no revive, usar a direção de antes da morte (`src/client/DeathCam/DeathCamServiceClientController.client.luau`).
12. **Loja:** seção `SELF-REVIVE` com os dois cards, preços e compra (`src/shared/ShopConfig.luau`, `src/client/Shop/ShopContent.luau`, `src/client/Shop/ShopPanel.luau`, `src/client/Loadout/LoadoutScreen.luau`).
13. **Documentação:** no GDD, o respawn de 8 s, o Self-revive, a direção do nascimento, a loja (que passa a vender e a rolar no celular) e a monetização. No `architecture.md`, os Developer Products no `PlayerProductsService`, com o `PlayerPremiumItemsService` só para Game Passes (`docs/game-design.md`, `docs/architecture.md`).

### Arquivos críticos e o que reutilizar

| Arquivo | Reutilizar | Mudar |
| --- | --- | --- |
| `src/server/Team/TeamService.luau` | `spawnCharacter`, `cancelRespawn`, `scheduleRespawn`, `holdRespawn`, `collectCharacter` | Revive, espera da compra e time da morte |
| `src/server/Equipment/StarterToolService.luau` | `deliver`, `createTools`, `takePrimary` | Guardar e entregar os itens da vida |
| `src/server/DroppedWeapon/DroppedWeaponGround.luau` | `add`, `take`, `recycle` | `add` devolve o `Drop` |
| `src/server/DroppedWeapon/DroppedWeaponService.luau` | `onDeath` | Guardar e retirar o `Drop` da morte |
| `src/server/Weapon/WeaponService.luau` | `getAmmo`, `setAmmo` | Nada previsto |
| `src/server/BlockPlacement/BlockInventoryService.luau` | `setCount` | Ler e restaurar a terra |
| `src/server/Throwable/ThrowableService.luau` | `createTool` | Ler as unidades e aceitar a quantidade |
| `src/server/Gadget/GadgetService.luau` | `createTool`, que já respeita a recarga | Nada previsto |
| `src/server/Data/DataSchema.luau` | `getDefaults`, modelo de `isProgressReadable` | Seção de compras |
| `src/server/Data/DataService.luau` | `attach`, `waitForLoad`, `observeSession` | Saldo e recibos |
| `src/server/Loadout/LoadoutController.server.luau` | Modelo de `isAllowedNow` | Nada previsto |
| `src/server/Revive/ReviveSpot.luau` (novo) | `SceneryModule.findSupport`, `BlockSpaceModule.getFeetHeight`, `VolumeModule.intersects`, `SlopeModule.touches`; `CrouchSpaceModule.canStand` como modelo | Medir o corpo inteiro em pé |
| `src/client/Loadout/LoadoutServiceClientController.client.luau` | `onDeath`, `editAfterDeath`, `onIntermission`, `closeMenus` | Quando o botão `Revive` aparece |
| `src/client/DeathCam/DeathCamServiceClientController.client.luau` | `faceSpawnDirection` | Direção do revive |
| `src/client/Loadout/LoadoutPassServiceClient.luau` | Modelo de `loadPrice` e `getPrice`, com `InfoType.Product` | Nada previsto |
| `src/client/Shop/ShopContent.luau` | `createBlock`, `createHitbox`, `getHeight` | Seção nova |

### Riscos

- **Recibo perdido ou entregue duas vezes:** gravar saldo e `PurchaseId` juntos e só confirmar ao Roblox depois da gravação.
- **Disputa entre revive, respawn e fim da partida:** conferir o saldo e encerrar a morte sem pausa no meio, e gastar só depois de o jogador voltar.
- **Restauração sobrescrita:** pentes e terra são repostos no `CharacterAdded`. A restauração precisa vir depois.
- **Aparição na base:** o personagem nasce no `SpawnLocation` e é movido. Não criar um `SpawnLocation` temporário no local: ele bloquearia construções em volta.
- **API de recibos:** a documentação oferece `ProcessReceipt` (um por jogo) e `BindReceiptHandler` (por produto). Preferir a segunda, que deixa a Ração registrar o próprio tratamento, se funcionar no Studio.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Respawn | Morrer e esperar; repetir com `Edit Loadout` e `Deploy` e com troca de time; matar um boneco | 8 s em todos; a contagem começa em 8; boneco em 3 s |
| 2 | Revive completo | Com pente parcial, terra gasta, 1 granada, gadget em recarga e escudo, morrer e tocar em `Revive` | Volta na hora, no local e na direção anterior, com vida cheia, sem escudo, 3 s de proteção e tudo como estava; saldo cai 1 |
| 3 | Loadout trocado em vida | Trocar a primária e o gadget pelo `T`, morrer, reviver e morrer de novo sem reviver | Volta com os itens daquela vida; no respawn, com os novos |
| 4 | Arma pega do chão | Pegar uma arma, atirar, morrer e reviver | Volta com ela e as balas dela, e a arma some do chão |
| 5 | Arma já levada ou expirada | Outro jogador pega a arma antes do revive; depois, deixar passar 20 s com a janela de compra aberta | Volta com a mesma arma e balas; a do outro jogador não some |
| 6 | Pente vazio | Morrer com 0 balas e reviver | A recarga começa no saque |
| 7 | Local ocupado | Outro jogador constrói sobre o local; morrer rastejando em um vão de 1 bloco; cavar o apoio | Volta em pé no ponto livre mais próximo ou no apoio abaixo, sem ficar preso |
| 8 | Sem ponto livre | Fechar toda a volta e pedir o revive | Recusado, saldo igual e respawn normal |
| 9 | Mortes sem revive | Cair do mapa; trocar de time vivo e morto | Sem revive. No reset, o revive funciona |
| 10 | Portador da bandeira | Morrer com a bandeira e reviver | A bandeira fica caída e pode ser pega de novo |
| 11 | Estatísticas | Ser eliminado e reviver | Kill, morte, pontos e sequência iguais aos de uma morte comum |
| 12 | Desistência | Morrer e tocar em `Edit Loadout`; morrer com a tela de loadout aberta | Sem botão `Revive`; nasce só no `Deploy` |
| 13 | Compra na tela de morte | Sem saldo, tocar em `Revive` e confirmar a compra simulada, antes e depois dos 8 s | Não nasce na base durante a espera e revive sozinho |
| 14 | Compra cancelada ou demorada | Cancelar antes e depois dos 8 s; deixar a janela aberta por mais de 120 s | Respawn normal, uma única vez |
| 15 | Janela aberta e outro evento | Com a janela aberta, tocar em `Edit Loadout`; repetir com o fim da partida | A espera acaba, e a compra confirmada vai para o saldo |
| 16 | Recibo repetido | Entregar o mesmo `PurchaseId` duas vezes | Credita uma vez |
| 17 | Sem dados carregados | Simular a falha de sessão | Sem compra e sem uso; o recibo não é confirmado |
| 18 | Pedido inválido do client | Chamar `Revive` vivo, sem time, no intervalo, com argumentos e muitas vezes seguidas, inclusive no limite dos 8 s | Recusado sem erro; no máximo 1 item gasto e um só personagem |
| 19 | Fim da partida no revive | Encerrar a partida no instante do uso; repetir saindo do servidor | O personagem é recolhido e nada é gasto |
| 20 | Loja | Abrir `Shop` com e sem IDs, em 667x375 e em tela grande | x1 e x3 lado a lado, com o preço do Roblox ou `COMING SOON`; a rolagem alcança o Starter Pack |
| 21 | Tela de morte | Morrer em 667x375 e em tela grande, com e sem saldo | `Revive` e `Edit Loadout` sem sobreposição e sem cobrir a mira nem os controles |
| 22 | Compra real | No jogo publicado, comprar cada pacote, sair e voltar | Saldo correto, creditado uma vez |
| 23 | Toque acidental | No celular, morrer com o dedo no `Fire` e tocar repetidamente; tocar no `Revive` assim que ele aparece | Nada é gasto nem comprado nos primeiros 0,5 s; o `Edit Loadout` não se move |
| 24 | Aviso de compra guardada | Comprar pela tela de morte e, antes do recibo, tocar em `Edit Loadout`; repetir com o fim da partida, sem ponto livre e com o recibo depois do limite; comprar pela loja; comprar e reviver | `Self-Revive saved for later` uma vez por compra nos quatro primeiros, visível também na tela de loadout e já nascido; nenhum aviso nos dois últimos |
| 25 | Recibo atrasado ou perdido | Simular a janela fechada com compra e sem recibo na morte A; morrer de novo e comprar na morte B. Repetir entregando o recibo de A com a compra de B pendente; repetir comprando o x1 na loja antes e depois de 2 min | Na morte B, o primeiro recibo revive; o segundo, se chegar, vira saldo com um aviso. Na loja, depois de 2 min, nenhum aviso |

## Critérios de aceite

- [ ] Sem Self-revive, ninguém renasce antes de 8 s, e os bonecos continuam em 3 s.
- [ ] O revive volta ao local da morte com vida cheia, sem escudo, 3 s de proteção e o mesmo equipamento.
- [ ] A arma própria não fica também no chão.
- [ ] Cada uso gasta exatamente 1, e uma falha não gasta nada.
- [ ] Cada compra é creditada uma única vez e continua após reconectar.
- [ ] A compra na tela de morte revive sozinha dentro do limite; depois dele, fica no saldo.
- [ ] Sem dados carregados, não há compra nem uso.
- [ ] Os preços exibidos são os do Roblox.
- [ ] `Revive` e `Edit Loadout` não se sobrepõem em 667x375, e os cards x1 e x3 ficam lado a lado.
- [ ] GDD e `architecture.md` descrevem o comportamento novo.

## Checklist

### Implementação

- [x] 1. Respawn de 8 s
- [x] 2. Schema de compras
- [x] 3. Saldo e recibos no `DataService`
- [x] 4. `ProductConfig` e `PlayerProductsService`
- [x] 5. Itens da vida, terra e arremessáveis
- [x] 6. Arma da morte no chão
- [x] 7. `ReviveConfig` e ponto livre em pé
- [x] 8. Nascimento no local e espera da compra
- [x] 9. `ReviveService`, controller e Remote
- [x] 10. Botão `Revive`
- [x] 11. Direção da câmera no revive
- [x] 12. Seção `SELF-REVIVE` na loja
- [x] 13. GDD e `architecture.md`

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário
- [ ] Compra real testada no jogo publicado

## QA

- **2026-12-30, código e Studio (um jogador):** erro. O revive, o saldo e as recusas funcionaram; compras só por simulação, com Marketplace falso, porque os IDs são 0. Ficaram 1 bug alto, anterior a esta task, e 3 baixos.
- **Não testado:** compra real e preços (20 e 22), troca de time (1 e 9), cenários com outro jogador (5, 10 e 11, e se o personagem pisca na base), dedo no `Fire` em celular real (23) e saída do servidor no instante do revive (19).
- **Medido:** a busca de ponto livre leva de 0,1 a 0,6 ms no caso normal e de 11 a 22 ms no server com o local todo fechado.
- **Confirmado em 667x375:** o `LEVEL UP!` cobre os botões da tela de morte por 3,5 s, e o aviso `Self-Revive saved for later` passa por cima da mira por cerca de 4 s.
- **Reteste, código e Studio (um client):** incompleto. Nenhuma regressão no nascimento e na morte comuns; achado o BUG-5. Fim da partida forçado por script e queda do mapa por teleporte. Falta o revive depois das correções, que precisa de saldo de teste.
- **2026-12-31, reteste final, Studio (um client):** sucesso, sem bugs novos. Passaram o BUG-5 nas duas resoluções, o revive depois das correções, a queda do mapa, o fim da partida durante o revive e com o botão na tela, o `Edit Loadout`, os pedidos repetidos e o botão em 667x375 e 1920x1080. Morte, queda e fim da partida foram simulados por script.
- **Continua sem teste:** compra real e preços, fim real da partida, cenários com outros jogadores, saída do servidor durante o revive e celular real. Em 667x375 no simulador, o toque na metade de cima do `Revive` não chegou ao botão; a causa provável, não confirmada, é o painel de estatísticas do Studio. Conferir em um celular.

- **2027-01-01, código e Studio:** **passou, sem bugs**. Conferidos: revive depois de morrer para bot e para jogador, com a arma já pega por outro (os dois ficam com a deles), com a Vector do chão e a Minigun, na escada e com mais de 50 de terra; troca de time viva e morta recusada sem gastar; botões da tela de morte em 568x320, 667x375, 844x390 e tablet. Falta: compra real (IDs em 0) e sair do servidor no instante do revive. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- [x] BUG-1 (alta, anterior a esta task): se a partida acaba no instante em que o personagem está nascendo (`Deploy` ou revive), o jogador recebe `You can't deploy right now` durante toda a partida seguinte. Reproduzido com o fim da partida forçado por script; janela de 11 a 19 ms. `src/server/Team/TeamService.luau`: `onCharacterAdded` desfaz o `isAwaitingDeploy` antes de conferir se o personagem ainda é o atual. Corrigido e retestado no Studio no `Deploy`, no respawn automático e durante o revive.
- [x] BUG-2 (baixa, anterior a esta task): na queda do mapa, o client não abre a tela nem a câmera de morte, e `T` abre a tela de loadout como se o jogador estivesse vivo. O respawn funciona. `LoadoutServiceClientController` e `DeathCamServiceClientController` dependem de `Humanoid.Died`, que não dispara nesse caso. Corrigido e retestado no Studio.
- [x] BUG-3 (baixa): em 1920x1080, o texto de `Revive` e `Edit Loadout` não cresce com o botão. `fitText`, em `src/client/Loadout/LoadoutEditButton.luau`, usa um `UITextSizeConstraint` que não acompanha a escala. Corrigido e retestado no Studio.
- [x] BUG-4 (baixa): na loja, em 667x375, a borda direita dos blocos é cortada pela barra de rolagem; em 1920x1080, a barra aparece sem nada para rolar. `src/client/Shop/ShopPanel.luau`. Corrigido e retestado em 667x375; em tela grande sobrou o BUG-5.
- [x] BUG-5 (baixa): na loja, em 1920x1080, sobra um risco vertical de cerca de 1 px na borda direita, porque a barra ainda é desenhada com `ScrollBarThickness = 0`. `fitScrollBar`, em `src/client/Shop/ShopPanel.luau`. Corrigido e retestado no Studio.

## Pendências e observações

**Ação do usuário no Creator Hub**

- Criar os Developer Products `Self-Revive x1` (15 Robux) e `Self-Revive x3` (35 Robux) e informar os IDs, que entram em `src/shared/ProductConfig.luau`.
- Deixar a venda fora do jogo desligada até a validação.

**Ação do usuário no Studio**

- Reiniciar o `rojo serve` e reconectar, por causa do Remote `Revive` no `default.project.json`.
- Manter ligado o acesso aos DataStores, para testar o saldo. Não há nada a montar no mapa.
- A compra do teste 22, no jogo publicado, gasta Robux.

**A conferir no Studio durante a implementação**

- A ordem real entre o fim da janela de compra e a chegada do recibo. O plano aceita as duas.
- Se os `CharacterAdded` que repõem pentes e terra terminam antes de `LoadCharacterAsync` retornar.
- Se o `ForceField` continua depois de mover o personagem e se os outros jogadores não o veem na base por um instante.
- Se `BindReceiptHandler` funciona com compras simuladas.
- Quando o Roblox entrega de novo um recibo respondido com `NotProcessedYet`: as fontes consultadas divergem.

**Observações**

- A pedido do usuário, o ícone do Self-revive na loja é uma seringa, e as imagens dos produtos estão em `assets/images/products/`.
- Depois do QA, por decisão do usuário, o `LEVEL UP!` passou a ficar abaixo dos botões da tela de morte e o aviso `Self-Revive saved for later`, abaixo da mira. Retestado no Studio.
- Na correção do BUG-2, o server passou a publicar o atributo `IsDead`, usado por vários controllers do client. O aviso `Infinite yield possible` em alguns services, quando a partida acaba durante um nascimento, pode continuar; não trava o jogo.
- Code review aprovado na terceira passada, sem problemas obrigatórios. Sugestões em aberto, para decidir depois de ver no Studio: o `LEVEL UP!` cobre os botões da tela de morte em 667x375; o aviso `Self-Revive saved for later` pode encostar na mira; medir no MicroProfiler o custo do `ReviveSpot.find` com o local todo fechado.
- O aviso indevido na compra do x1 pela loja também pode aparecer uma vez, mesmo depois dos 2 min, se o fim da janela de compra da tela de morte nunca chegar ao server. O saldo fica certo.
- O `backlog.md` continua com os preços 25 e 59; valem os desta task.
- Se o servidor cair entre o uso e a gravação, o item gasto pode voltar ao saldo. O erro favorece o jogador.

**Tasks relacionadas**

- [loadout/001](../loadout/001-tela-de-loadout-e-deploy.md) e [loadout/002](../loadout/002-tela-de-loadout-no-padrao-da-referencia.md): `Edit Loadout`, `Deploy`, contagem e a janela da loja. Retestar.
- [armas-dropadas-na-morte/001](../armas-dropadas-na-morte/001-armas-dropadas-na-morte.md): queda, troca e tempo das armas no chão. Retestar.
- [menu-de-shop/002](../menu-de-shop/002-loja-como-aba-do-loadout.md): aba que recebe a seção nova; deixa de caber sem rolar em 667x375.
- [sistema-de-times/001](../sistema-de-times/001-sistema-de-times.md) e [sistema-de-times/002](../sistema-de-times/002-escolha-de-time-e-placar.md): respawn, proteção, câmera de morte e troca. Os 5 s citados na 001 passam a 8.
- [estatisticas-do-jogador/001](../estatisticas-do-jogador/001-contagem-de-estatisticas.md): registro salvo que ganha a seção de compras, e a contagem da morte, que não muda.
- [captura-a-bandeira/002](../captura-a-bandeira/002-partida-e-resultado.md): o fim da partida, que passa a encerrar a espera da compra.
