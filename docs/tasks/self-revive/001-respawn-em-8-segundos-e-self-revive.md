# 001 - Respawn em 8 segundos e Self-revive

- **Status:** Test Doing (code)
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

- Ao lado do `Edit Loadout`, em inglês. Um toque usa, sem confirmação.
- Com saldo, mostra a quantidade (`REVIVE x2`). Sem saldo, mostra o preço do x1 lido do Roblox, e o toque abre a compra.

**Compra na tela de morte**

- Enquanto a janela está aberta, o respawn espera até 30 s (valor inicial).
- Confirmada, o jogador revive sozinho. Cancelada, segue o respawn normal: o tempo que falta para os 8 s ou, se já passaram, na hora.
- Se a janela fechar com a compra feita, o respawn espera até mais 10 s (valor inicial) pelo recibo, 40 s no total.
- Compra que não chega a tempo, partida encerrada ou revive recusado: o item fica no saldo.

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
| Recibo chega antes do fim da janela | Credita e revive; o fim da janela é ignorado |
| Janela fecha com compra antes do recibo | O respawn continua preso pela folga de 10 s, sem nascer entre os dois |
| `Edit Loadout` com a janela aberta | Encerra a espera; o jogador nasce só no `Deploy`. A compra, se confirmada, vai para o saldo |
| Fim da partida com a janela aberta | `endRound` encerra a espera. A compra, se confirmada, vai para o saldo |
| Recibo depois do limite | Só credita. A espera pertence àquela morte, então o recibo não age em outra |
| Revive automático recusado (sem ponto livre) | O item fica no saldo e o respawn segue |
| Arma expirada (20 s) durante a espera | Volta com a arma e as balas guardadas na morte |
| Marcador da arma reaproveitado pelo pool | Comparar o `Drop` da morte, e não o `Part`, para não apagar a arma de outro jogador |
| Primária pega do chão antes de morrer | Volta com ela; na morte seguinte vale o loadout |
| Primária trocada em vida pelo `T`/`Confirm` | Volta com a daquela vida; a escolha nova vale na morte seguinte |
| Pente vazio na morte | As balas são aplicadas antes de sacar, para a recarga automática começar |
| Falha ao criar o personagem, ou partida encerrada durante o nascimento | O item é devolvido ao saldo |
| Dois pedidos quase juntos, ou pedido no limite dos 8 s | Um só nascimento e no máximo 1 item gasto |
| Jogador sai do servidor durante a compra | O recibo não é confirmado sem a gravação, e o Roblox o entrega de novo |

## Plano de execução

1. **Respawn:** `RespawnDelay = 8`. O valor já alimenta `scheduleRespawn`, `checkDeploy` e a contagem da tela de loadout (`src/shared/TeamConfig.luau`).
2. **Schema:** seção de compras com o saldo de Self-revive e os últimos 100 `PurchaseId`, valores padrão e validação do que está salvo. O `Reconcile` completa os registros antigos (`src/server/Data/DataSchema.luau`).
3. **Dados:** consultar (nil sem sessão), gastar, devolver e registrar uma compra. Saldo e `PurchaseId` são gravados juntos, e o registro só responde sucesso quando o ID aparece em `LastSavedData`. Um `PurchaseId` já registrado não credita de novo (`src/server/Data/DataService.luau`).
4. **Produtos:** config com os IDs (0 enquanto não existirem) e a quantidade de cada pacote. Service com o tratamento dos recibos, que responde `NotProcessedYet` sem sessão ou sem gravação confirmada, publica o saldo em um atributo do `Player` só para exibição e avisa quando uma compra é creditada (`src/shared/ProductConfig.luau`, `src/server/Player/PlayerProductsService.luau`).
5. **Itens da vida:** guardar o que foi entregue no nascimento e a primária atual, e permitir uma entrega a partir deles. Ler e restaurar a terra, e ler as unidades do arremessável e aceitar a quantidade inicial (`src/server/Equipment/StarterToolService.luau`, `src/server/BlockPlacement/BlockInventoryService.luau`, `src/server/Throwable/ThrowableService.luau`).
6. **Arma no chão:** `add` devolve o `Drop`, e o service guarda o de cada morte e permite retirá-lo (`src/server/DroppedWeapon/DroppedWeaponGround.luau`, `src/server/DroppedWeapon/DroppedWeaponService.luau`).
7. **Ponto livre:** config do revive (raio de busca, esperas e intervalo entre pedidos) e módulo que acha onde cabe um personagem em pé (`src/shared/ReviveConfig.luau`, `src/server/Revive/ReviveSpot.luau`).
8. **Nascimento no local:** caminho de revive no `TeamService`, com o local, a direção e o time da morte, e a espera da compra ligada àquela morte. `holdRespawn`, `switchTeam`, `endRound` e a saída do jogador encerram a espera (`src/server/Team/TeamService.luau`).
9. **Revive:** service que valida, acha o ponto, cancela o respawn, gasta, nasce, restaura e devolve o item se algo falhar. Entre conferir e gastar não pode haver pausa. Controller com o Remote `Revive` (`RemoteFunction`, sem argumentos), limite de pedidos e abertura da compra do x1 pelo server quando não há saldo (`src/server/Revive/ReviveService.luau`, `src/server/Revive/ReviveController.server.luau`, `src/server/init.server.luau`, `default.project.json`).
10. **Botão:** `Revive` ao lado do `Edit Loadout`, visível só quando o revive é possível, com quantidade ou preço (`src/client/Revive/`, `src/client/Loadout/LoadoutEditButton.luau`, `src/client/Loadout/LoadoutServiceClientController.client.luau`).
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
- **Disputa entre revive, respawn e fim da partida:** conferir, cancelar o respawn e gastar sem pausa no meio, com devolução se o nascimento falhar.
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
| 14 | Compra cancelada ou demorada | Cancelar antes e depois dos 8 s; deixar a janela aberta por mais de 30 s | Respawn normal, uma única vez |
| 15 | Janela aberta e outro evento | Com a janela aberta, tocar em `Edit Loadout`; repetir com o fim da partida | A espera acaba, e a compra confirmada vai para o saldo |
| 16 | Recibo repetido | Entregar o mesmo `PurchaseId` duas vezes | Credita uma vez |
| 17 | Sem dados carregados | Simular a falha de sessão | Sem compra e sem uso; o recibo não é confirmado |
| 18 | Pedido inválido do client | Chamar `Revive` vivo, sem time, no intervalo, com argumentos e muitas vezes seguidas, inclusive no limite dos 8 s | Recusado sem erro; no máximo 1 item gasto e um só personagem |
| 19 | Fim da partida no revive | Encerrar a partida no instante do uso | O personagem é recolhido e o item volta ao saldo |
| 20 | Loja | Abrir `Shop` com e sem IDs, em 667x375 e em tela grande | x1 e x3 lado a lado, com o preço do Roblox ou `COMING SOON`; a rolagem alcança o Starter Pack |
| 21 | Tela de morte | Morrer em 667x375 e em tela grande, com e sem saldo | `Revive` e `Edit Loadout` sem sobreposição e sem cobrir a mira nem os controles |
| 22 | Compra real | No jogo publicado, comprar cada pacote, sair e voltar | Saldo correto, creditado uma vez |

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
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário
- [ ] Compra real testada no jogo publicado

## Bugs encontrados

- Nenhum.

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

- O `backlog.md` continua com os preços 25 e 59; valem os desta task.
- Se o servidor cair entre o uso e a gravação, o item gasto pode voltar ao saldo. O erro favorece o jogador.

**Tasks relacionadas**

- [loadout/001](../loadout/001-tela-de-loadout-e-deploy.md) e [loadout/002](../loadout/002-tela-de-loadout-no-padrao-da-referencia.md): `Edit Loadout`, `Deploy`, contagem e a janela da loja. Retestar.
- [armas-dropadas-na-morte/001](../armas-dropadas-na-morte/001-armas-dropadas-na-morte.md): queda, troca e tempo das armas no chão. Retestar.
- [menu-de-shop/002](../menu-de-shop/002-loja-como-aba-do-loadout.md): aba que recebe a seção nova; deixa de caber sem rolar em 667x375.
- [sistema-de-times/001](../sistema-de-times/001-sistema-de-times.md) e [sistema-de-times/002](../sistema-de-times/002-escolha-de-time-e-placar.md): respawn, proteção, câmera de morte e troca. Os 5 s citados na 001 passam a 8.
- [estatisticas-do-jogador/001](../estatisticas-do-jogador/001-contagem-de-estatisticas.md): registro salvo que ganha a seção de compras, e a contagem da morte, que não muda.
- [captura-a-bandeira/002](../captura-a-bandeira/002-partida-e-resultado.md): o fim da partida, que passa a encerrar a espera da compra.
