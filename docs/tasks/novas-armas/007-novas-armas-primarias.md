# 007 - Novas armas primárias

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-31

## Descrição

### Demanda original
"Novas armas primárias; Deixe-as com a mira seguindo o estilo original da arma;". Item do backlog (Release 1.0.0):

> **Novas armas primárias:** seis armas para o slot da primária, cada uma com um papel próprio, liberadas pelo nível: M14 (1), P90 (4), FAMAS (9), AA-12 (14), VSS (16) e Minigun (20). Junto com elas, a Kar98k, já implementada no nível 1 e sem passe, vai para o nível 3 e ganha um Game Pass próprio, no jogo e no GDD; quem ainda não chegou ao nível perde o acesso a ela, salvo quem comprou o passe. A MP5 continua sendo a primária já marcada para quem é novo, e a M14 é livre para todos, sem Game Pass. **Cada arma é entregue completa:** modelo low-poly próprio em `Part`s (até 15), no estilo do guia `docs/refs/3d/armas-3d-ref.md`, com a receita em `docs/3d/models/`; 1ª pessoa com mira pela arma, recuo e recarga; item visto pelos outros jogadores; catálogo, tela de loadout (atributos com barras), barra de itens, killfeed, estatísticas por arma, armas no chão, sons de saque, tiro e recarga e, menos na M14, Game Pass próprio para liberar antes do nível. Os valores abaixo são sugestões iniciais, a confirmar. **M14:** semiautomática de média distância, que premia a pontaria sem exigir luneta; 24 de dano no corpo e 48 na cabeça, 20 em bloco, 3 tiros/s, pente de 15, recarga de 1,9 s, sem queda de dano e campo de visão 48 mirando. Modelo clássico, de madeira, com cano longo e carregador curto. **P90:** submetralhadora de pente grande, para túnel e para quem ainda erra muito, com cadência menor e alcance maior que os da Vector; 7,5 no corpo e 15 na cabeça, 8 em bloco, 10 tiros/s, pente de 50, recarga de 2,2 s, 100% do dano até 40 studs caindo até 50% a partir de 100 e campo de visão 55. Modelo moderno e compacto, com o carregador deitado em cima da caixa. **FAMAS:** rajada de 3 tiros, um modo de disparo que ainda não existe: cada toque solta uma rajada, e segurar o botão as repete com uma pausa entre elas, com a cadência da rajada e a pausa validadas no server; 13 no corpo e 26 na cabeça, 15 em bloco, 12 tiros/s dentro da rajada, 2,2 rajadas/s, pente de 30, recarga de 1,9 s, sem queda de dano e campo de visão 50. Modelo moderno, com o carregador atrás do punho e a alça de transporte alta. **AA-12:** escopeta automática, para limpar trincheira sem tomar o lugar da M870, que continua mais forte por tiro, com os projéteis em padrão fixo, o número de dano somado e a regra de headshot dela; 8 projéteis de 5 no corpo (40) e 7,5 na cabeça (60), 4 em bloco por projétil, anel a 5 graus, 1,8 tiro/s, pente de 8 reposto de uma vez, recarga de 2,4 s, alcance de 80 studs, 100% do dano até 15 studs caindo até 25% a partir de 45 e campo de visão 60. Modelo moderno, robusto, com carregador grande. **VSS:** rifle furtivo de média distância; como na MK23, o som do tiro só é ouvido de perto (60 studs) e os outros jogadores não veem o clarão nem o rastro; 18 no corpo e 36 na cabeça, 15 em bloco, 5 tiros/s, pente de 15, recarga de 2 s, 100% do dano até 120 studs caindo até 60% a partir de 250 e, ao mirar, a tela de luneta da AWM com pouco zoom e fixo (campo de visão 30). Modelo com silenciador grosso no cano inteiro, luneta pequena e coronha vazada de madeira. **Minigun:** prêmio de nível alto, para segurar posição e derrubar construções; os canos giram por 0,8 s antes do primeiro tiro e param aos poucos ao soltar, com o giro validado no server e visto pelos outros; 9 no corpo e 18 na cabeça, 15 em bloco, 12 tiros/s, pente de 200, recarga de 7 s, 100% do dano até 80 studs caindo até 60% a partir de 200 e o jogador andando a 10 com ela na mão, mesmo sem mirar (hoje a arma só deixa mais lento ao mirar). Modelo moderno e grande, com os canos em feixe girando na 1ª pessoa. Tempo de saque e velocidade mirando de cada arma, se a rajada do FAMAS termina ao soltar o botão no meio, se dá para correr e como é a mira com a Minigun, se mirar com ela já mantém os canos girando, e se os bonecos de teste deixam as armas novas no chão: a definir. A VSS depende do item **Novas armas secundárias**, que traz o som curto e o tiro oculto da MK23. _(Dificuldade: Média · Custo: G)_

Onde o item do backlog e esta task divergirem, vale a task.

### Objetivo
Hoje há sete primárias, e nenhuma é liberada depois do nível 13. A task entrega seis armas para o slot 1, cada uma com um papel próprio e com a mira no estilo da arma real, e dá uma recompensa a quem passa do nível 13 (AA-12, VSS e Minigun).

### Escopo
Cada arma completa:
- Modelo em `Part`s, com receita.
- 1ª pessoa: mira própria, recuo e recarga.
- Item visto pelos outros jogadores.
- Catálogo, loadout, barra de itens, killfeed, estatísticas, armas no chão e nomes dos sons.
- Nível e, menos na M14, Game Pass (ID 0 por enquanto).

Também entram:
- Kar98k no nível 3, com Game Pass próprio (ID 0).
- Mecânicas novas: rajada (FAMAS), luneta própria (VSS), giro dos canos e peso da arma (Minigun).
- Atualizações do GDD e do guia 3D.

### Fora de escopo
- Ícones de killfeed, desvio de precisão (desligado no jogo) e attachments.
- Peças móveis na recarga ou no tiro, fora os canos da Minigun.
- Criação dos passes e dos áudios.
- Arma Vector e lança-granadas M79.
- Correção dos tiros sem bala no fim do pente com ping alto.

### Regras e decisões

**Decisões do usuário**
- A mira segue o estilo original de cada arma.
- Uma task só, com a Minigun por último.
- **Minigun, mira:** o botão direito ou o `Aim` dá um zoom leve, com os tracinhos na tela e os canos já girando, sem atirar.
- **Minigun, corrida:** não se corre com ela na mão. `Shift` e analógico no fim não fazem nada, nem levantam quem está deitado. Sacá-la ou pegá-la do chão correndo para a corrida.
- **Minigun, giro:** 0,8 s para girar e 1,2 s para parar; apertar de novo retoma do ponto em que estava. Recarregar para os canos. Um som de giro em loop avisa quem está perto.
- **AA-12:** 2,2 tiros por segundo, e não 1,8, para ela eliminar mais rápido que a M870 em algum caso. A M870 continua mais forte por tiro e contra escudo.
- **FAMAS:** soltar o botão no meio termina os 3 tiros. Morte, troca de item, menu, perda de foco e recarga encerram a rajada.
- **Retículos:** o centro é vermelho, para ler bem no celular; o resto da luneta da VSS é preto.
- **VSS:** na luneta, a sensibilidade é 60% da `Aim Speed`.
- **Tiro automático no toque:** a FAMAS solta rajadas completas; a Minigun gira os canos com o inimigo na mira e só atira com o giro completo; a VSS só atira com a luneta toda aberta, como a AWM.
- **Peças:** no máximo 15 na arma vista pelos outros. O que passar disso só pode ser peça de mira e existe apenas na 1ª pessoa.
- **Bonecos de teste:** sorteiam entre todas as 13 primárias. Os modelos pré-criados por arma no chão caem de 4 para 2 em cada aparelho.

**Valores iniciais**

| Valor | M14 | P90 | FAMAS | AA-12 | VSS | Minigun |
| --- | --- | --- | --- | --- | --- | --- |
| `Id` e `SoundName` | `M14` | `P90` | `FAMAS` | `AA12` | `VSS` | `Minigun` |
| Nome na tela | M14 | P90 | FAMAS | AA-12 | VSS | Minigun |
| `MenuOrder` | 8 | 9 | 10 | 11 | 12 | 13 |
| Nível | 1 (livre, sem passe) | 4 | 9 | 14 | 16 | 20 |
| Corpo / cabeça | 24 / 48 | 7,5 / 15 | 13 / 26 | 8 x 5 / 8 x 7,5 | 18 / 36 | 9 / 18 |
| Dano em bloco | 20 | 8 | 15 | 8 x 4 | 15 | 15 |
| Tiros por segundo | 3 | 10 | 12 na rajada; 2,2 rajadas/s | 2,2 | 5 | 12 |
| Pente | 15 | 50 | 30 | 8 | 15 | 200 |
| Recarga (s) | 1,9 | 2,2 | 1,9 | 2,4 | 2 | 7 |
| Saque (s) | 0,4 | 0,3 | 0,35 | 0,45 | 0,4 | 0,8 |
| Alcance (studs) | 1800 | 1800 | 1800 | 80 | 1800 | 1800 |
| Queda de dano (studs) | não | 40 a 100, até 50% | não | 15 a 45, até 25% | 120 a 250, até 60% | 80 a 200, até 60% |
| Campo de visão mirando | 48 | 55 | 50 | 60 | 30 | 60 |
| Velocidade mirando | 11 | 12 | 12 | 11 | 10 | 10, sempre |

- A MP5 continua sendo a primária marcada por padrão. Quem está abaixo do nível 3 e não tem o passe perde o acesso à Kar98k.
- M14: segurar o botão repete o tiro na cadência dela, como em todas as armas.
- AA-12: 1 projétil no centro e 7 em anel a 5 graus, com o dano somado e a regra de headshot da M870. O pente é trocado de uma vez.
- VSS: tiro ouvido até 60 studs; só quem atira vê o clarão e o rastro. Impacto e som dele, arco de dano, killfeed e câmera de morte não mudam.
- Desvio de precisão: A definir. Os campos obrigatórios recebem os valores do rifle como provisórios (andando 1; no ar 2; por tiro 0,15; máximo 1,5), sem efeito com `Spread.IsEnabled = false`.
- Os `Id` são a chave das kills por arma salvas: não podem mudar depois de publicados.

**Tiros para eliminar** (vida 100, escudo 50, dentro do dano cheio; o tempo conta do primeiro tiro)

| Arma | Corpo: sem / com escudo | Cabeça: sem / com escudo | Tempo no corpo: sem / com escudo |
| --- | --- | --- | --- |
| M14 | 5 / 7 | 3 / 4 | 1,33 / 2,00 s |
| P90 | 14 / 20 | 7 / 10 | 1,30 / 1,90 s |
| FAMAS | 8 / 12 | 4 / 6 | 0,99 / 1,53 s |
| AA-12 (todos os projéteis) | 3 / 4 | 2 / 3 | 0,91 / 1,36 s |
| VSS | 6 / 9 | 3 / 5 | 1,00 / 1,60 s |
| Minigun | 12 / 17 | 6 / 9 | 0,92 / 1,33 s, mais 0,8 s de giro |
| M870 (referência) | 2 / 2 | 1 / 2 | 1,11 / 1,11 s |

**Modelos e miras** (clássico: madeira e os dois metais; moderno: só os dois metais)

| Arma | Estilo e forma | Mira | Comprimento |
| --- | --- | --- | --- |
| M14 | Clássico; cano longo e carregador curto | Aro traseiro perto do olho e massa entre duas abas | 3,05 studs |
| P90 | Moderno e compacto; carregador deitado em cima da caixa | Janela baixa integrada, com anel e ponto vermelhos | 1,75 stud |
| FAMAS | Moderno; carregador atrás do punho e alça de transporte alta | Massa e abertura no alto da alça de transporte | 2,3 studs |
| AA-12 | Moderno e robusto; carregador grande | Alça e massa altas, de ferro | 2,6 studs |
| VSS | Silenciador grosso no cano inteiro, luneta pequena e coronha vazada de madeira | Luneta PSO-1, com zoom fixo | 2,55 studs |
| Minigun | Moderno e grande; canos em feixe | Nenhuma, como na real: tracinhos e zoom leve | 2,6 studs |

- **Retículo da VSS:** seta central vermelha com a ponta no centro exato da tela, três setas abaixo, escala lateral e telêmetro simplificado embaixo, à esquerda. As setas de baixo são só enfeite: a bala não cai.

**Giro da Minigun**

| Situação | O que acontece |
| --- | --- |
| Apertar o gatilho parado | 0,8 s de giro e então atira |
| Zoom segurado | Os canos giram; com o giro completo, o tiro sai na hora |
| Soltar o gatilho sem zoom | Os canos param em 1,2 s; apertar antes disso retoma do ponto |
| Recarga pedida ou automática | Para o giro e tira o zoom. No fim, o gatilho ou o botão direito ainda segurado volta a girar; o `Aim` do toque fica desligado |
| `Shift` | Nada: não corre, não tira o zoom, não levanta e não desfaz o Lean |
| Analógico no fim | Anda a 10. Ao trocar de arma, a corrida volta em 0,3 s |
| Deitar ou inclinar | O giro continua, e vale a velocidade mais lenta (6 deitado) |
| Menu ou perda de foco | Solta o gatilho e o zoom e para o giro; fechar não retoma |
| Guardar, morrer ou sair | Giro zerado e lentidão liberada |
| Self-revive e arma pega do chão | Canos parados e pente preservado |
| Saque | Conta junto com o giro; o tiro exige os dois completos |
| Proteção ao nascer | Girar não a cancela; atirar cancela. O tiro automático não gira os canos durante ela |

**Outros casos de borda**
- FAMAS com 1 ou 2 balas atira as que tem e recarrega. O contador da rajada zera em morte, troca, menu, perda de foco e recarga.
- Um toque durante a pausa entre rajadas, solto antes de ela acabar, não atira, como já acontece no intervalo entre tiros das outras armas.
- Na luneta da VSS, scroll e pinça não mudam o zoom. No PC, o scroll troca de item, como fora da luneta.

## Plano de execução

Cada arma entra de uma vez, para o jogo funcionar ao fim de cada passo: uma arma no catálogo sem item no `ViewModelConfig` derruba a criação das Tools no server (`src/server/Weapon/WeaponToolFactory.luau:49`). Nenhum dado salvo muda. O único Remote novo é o do passo 8.

As linhas citadas foram conferidas em 2026-12-31 e podem mudar com as correções das tasks 006, `botoes-de-toque/001` e `assistencia-de-mira/001`; o nome da função é a referência.

**Em toda arma**

| Arquivo | O que entra |
| --- | --- |
| `src/shared/Modules/<Nome>ModelModule.luau` (novo) | Peças e `MuzzlePoint`, no padrão dos existentes; `Grip` obrigatória e, menos na Minigun, as peças de mira que o alinhamento usa |
| `docs/3d/models/<nome>/README.md` (novo) | Receita |
| `src/shared/ViewModelConfig.luau` (`ITEMS`, linha 1340) | Item da 1ª pessoa, a partir do de uma primária parecida: `MP5` (800), `M870` (840), `M249` (887), `AWM` (927) ou `KAR98K` (970) |
| `src/shared/HeldPoseConfig.luau:75` | Pose `WEAPON`, com as duas mãos |
| `src/shared/KillFeedConfig.luau:29` | `IconId = ""` |
| `src/shared/WeaponConfig.luau:400` | Entrada no catálogo |
| `src/shared/UnlockConfig.luau:5` e `:26` | Nível e passe 0 (a M14 não entra em nenhum dos dois) |
| `docs/game-design.md` | Valores da arma |

**Já deriva do catálogo, sem mudança:** slot 1, cards do loadout, Tools, pentes, validação de nível e passe, queda de dano, `Best Weapon`, efeitos de tiro, aviso de item liberado, armas no chão (`src/client/DroppedWeapon/DroppedWeaponModels.luau:84`) e sorteio dos bonecos de teste (`src/server/DroppedWeapon/DroppedWeaponService.luau:175`).

1. **M14 e Kar98k**
   - M14: aro de 8 lados com `createRingSegment` (`src/shared/Modules/WeaponPartModule.luau:56`), como no `Kar98kModelModule`. Os dois segmentos laterais (índices 2 e 6) se chamam `RearSightLeft` e `RearSightRight`: a média dos topos cai no centro do aro, sem código novo de alinhamento.
   - Nenhum segmento pode ter nome começado por `SightRing`, que some da arma no chão (`src/shared/DroppedWeaponConfig.luau:27`).
   - Kar98k: nível 3 em `REQUIRED_LEVELS` e passe 0 em `PASS_IDS` (`src/shared/UnlockConfig.luau`).
2. **AA-12**
   - `Pellets` com `Count` 8 e `RingAngle` 5, sem `ReloadsPerShell`.
   - Alça e massa altas, com postes, no padrão da MP5.
3. **P90**
   - Expor o retículo do `src/shared/Modules/HolographicSightModule.luau` (hoje local, `addReticle`, linha 136) para reuso, sem mudar a AK47.
   - Moldura baixa própria, de 4 ou 5 blocos. O retículo é só da 1ª pessoa.
4. **VSS**
   - Campo opcional de retículo no bloco `Aim` (`src/shared/ViewModelConfig.luau:68`), com `HasScope`, `SensitivityScale` 0,6 e sem `Zoom`. A ocular é o ponto de alinhamento.
   - Segundo desenho em `src/client/Weapon/ScopeOverlay.luau` (`createReticle`, linha 62), escolhido pelo item na mão, com as medidas em `src/shared/CombatHudConfig.luau` (`Scope`, linha 30). O da AWM não muda. O overlay é criado e atualizado em `src/client/ViewModel/ViewModelServiceClientController.client.luau`.
   - `ShootSoundMaxDistance` 60 e `HidesShotFromOthers`, já feitos para a MK23.
   - O tiro automático já espera a luneta aberta (`src/client/AimAssist/AutoFire.luau:36`).
5. **FAMAS**
   - Campo opcional `Burst` no tipo `Weapon` (`src/shared/WeaponConfig.luau:24`): 3 tiros e 2,2 rajadas por segundo. `FireRate` fica 12.
   - **Server** (`src/server/Weapon/WeaponService.luau`: `WeaponState`, linha 45; `fire`, linhas 302 a 316): guardar o horário previsto dos três últimos tiros. Um tiro só vale se já passaram 1/12 s do anterior e 1/2,2 s do terceiro anterior, com a soma ao horário previsto e a `FireRateTolerance` que já existem. Não usar um contador de rajada no server: um tiro perdido o deixaria fora de passo com o client.
   - **Client** (`src/client/Weapon/WeaponServiceClientController.client.luau`): contador de tiros restantes, iniciado no primeiro tiro e usado também pelo tiro automático. `update` (linha 362) continua chamando `tryFire` (222) enquanto ele for maior que zero, com a pausa contada como no server. Zera em `endLife` (97), `refreshHeldWeapon` (127), recarga, perda de foco (443) e `ActionLock.onLocked` (446).
   - **Loadout:** a barra mostra a cadência real, 6,6 tiros/s (`findValue` em `src/client/Loadout/LoadoutStats.luau:57`).
6. **Minigun: arma e peso**
   - Modelo, catálogo e item. Até o passo 8, ela atira sem giro.
   - Campo opcional `HeldWalkSpeed` (10) no tipo `Weapon`; `AimWalkSpeed` também 10.
   - Novo `src/server/Weapon/HeldWeaponSpeedService.luau`: pede e libera a velocidade ao sacar, guardar, morrer e sair, como mais uma origem do `src/server/Movement/WalkSpeedService.luau:10` (vale a mais lenta). Iniciado em `src/server/init.server.luau`.
   - Bloqueio da corrida em `src/shared/Modules/SprintBlockModule.luau`, pela arma na mão (`HeldItemModule.findWeapon`), sem depender de um atributo que chega com atraso ao client. O `src/server/Sprint/SprintService.luau` para a corrida em andamento ao sacá-la.
   - `requestSprint` (`src/client/Sprint/SprintServiceClientController.client.luau:74`) sai no começo com a Minigun na mão. O arame e a água continuam como hoje.
7. **Minigun: zoom**
   - Campo opcional `IsHipAim` no bloco `Aim`: muda só o campo de visão, a sensibilidade e o balanço; a arma fica no lugar.
   - `src/client/ViewModel/ViewModelAim.luau`: não chamar `getAimCFrame` (46), que exige alça e massa; `getBaseCFrame` (131) e `getTilt` (136) ficam como sem mirar.
   - `src/client/ViewModel/ViewModel.luau` (`getItemCFrame`, linhas 251 e 265): o ajuste de deitado continua com o zoom.
   - Os tracinhos continuam na tela (`findSpreadAngle`, linha 306 do controlador da arma), e o clarão de quem atira fica do tamanho normal (`playOwnFlash` em `src/client/ShotEffects/ShotEffects.luau:76`).
8. **Minigun: giro validado no server**
   - Campos opcionais no tipo `Weapon`: 0,8 s para girar e 1,2 s para parar. Tolerância de 0,1 s no bloco `Server` do `WeaponConfig` (linha 445).
   - Novo `src/shared/Modules/SpinModule.luau`: progresso de 0 a 1 calculado por horários, igual no server e no client, sem laço por frame.
   - Remote `SetSpinning` (`RemoteEvent`, um booleano) em `default.project.json`, junto dos demais `Set...` (linha 87).
   - Novos `src/server/Weapon/WeaponSpinService.luau` e `WeaponSpinController.server.luau`. O server guarda a **intenção** e só conta o giro com o jogador vivo, a Minigun na mão e sem recarga. Guardar em vez de recusar é necessário: quem saca é o client, e o pedido pode chegar antes da `Tool`.
   - Validação do Remote: valor que não é booleano ou igual ao atual é ignorado; ligar durante a recarga é descartado (o client desliga no começo dela e religa no fim); desligar nunca é descartado.
   - `WeaponService.fire` recusa o tiro antes do giro completo, logo depois da checagem do saque (linha 294), por uma consulta registrada no padrão de `setAimQuery` (246). A recusa não gasta bala.
   - Client: envia só quando muda o "quer girar" (gatilho, zoom ou alvo do tiro automático) e espera os 0,8 s inteiros antes do primeiro tiro. Durante o giro, `updateAutoFire` (271) não pode tratar a espera como alvo perdido.
9. **Minigun: canos e som**
   - Novo `src/client/ViewModel/ViewModelSpin.luau`, ligado em `ViewModel.luau` e atualizado depois do `PivotTo` (linha 309). No `ViewModelConfig` já existe um tipo `Spin` (106), do giro do tambor por tiro: usar outro nome, como `BarrelSpin`.
   - Para os outros jogadores, o server publica um atributo booleano no personagem, e cada client gira as peças dos canos da `Tool`, pelo `C0` dos `Weld` (`weldToHandle` em `WeaponToolFactory.luau:38`). É só visual.
   - Som `MinigunSpin` em loop, ouvido por quem está perto: tipo novo em `src/shared/WeaponSoundConfig.luau`, porque `src/client/WeaponSound/WeaponSounds.luau` hoje cria todos sem loop. Para ao fim do giro e ao guardar, morrer ou sair.
10. **Fechamento**
    - `ClientPoolSize` de 4 para 2 (`src/shared/DroppedWeaponConfig.luau:23`).
    - GDD: tabela de níveis (Kar98k incluída), itens com Game Pass, lista de primárias, tabelas de armas e de queda de dano, desvio "A definir", disparo em rajada, miras, luneta da VSS, giro e peso da Minigun, corrida, ajudas de mira no toque, bonecos de teste ("sete primárias" vira 13), pegar arma do chão sem interromper a corrida (exceção da Minigun), clarão e rastro ocultos, sensibilidade da luneta e pastas de som.
    - `docs/refs/3d/armas-3d-ref.md`: aro com `createRingSegment`, retículo reutilizável e peças de mira só da 1ª pessoa.
    - Nota em `docs/tasks/novas-armas/005-kar98k.md`: o critério "Liberada no nível 1, sem cadeado nem botão de compra" e o cenário 1 dos testes deixam de valer.
    - `stylua`, `selene src`, `rojo build`, code review e QA.

## Plano de testes

Para testar sem o nível, baixar temporariamente os `RequiredLevels`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Conta nova | Entrar, abrir `Primary` e dar `Deploy` | MP5 marcada, M14 livre; as outras cinco e a Kar98k bloqueadas no nível certo |
| 2 | Pedido inválido no loadout | Pedir `Deploy` com uma arma bloqueada, direto pelo Remote | `Item is locked`, e a escolha anterior fica |
| 3 | Loadout | Ver os 13 cards em 667x375 e em tela grande | Ordem por nível, o último alcançado rolando, barras corretas (FAMAS com 6,6 tiros/s) |
| 4 | Uso de cada arma | Atirar, mirar e recarregar no PC e no toque | Cadência, pente, recarga, saque, campo de visão e velocidade da tabela |
| 5 | Miras | Mirar com cada arma em um alvo pequeno, em 667x375 e em tela grande | O tiro vai no centro da mira, e nada tampa o alvo |
| 6 | Dano | Atingir com e sem escudo, perto e longe; atingir blocos e construções | Tiros conforme a tabela; queda só em personagens |
| 7 | FAMAS: rajada | Dar um toque curto, segurar, e atirar com 1 e com 2 balas | 3 tiros por toque; rajadas com pausa; com menos balas, atira as que há e recarrega |
| 8 | FAMAS: interrupção | No meio da rajada, morrer, trocar de item, abrir o menu e tirar o foco da janela | A rajada para, e nada continua depois |
| 9 | FAMAS: client modificado | Enviar tiros seguidos a 12 por segundo, sem a pausa | O server aceita no máximo 2,2 rajadas/s; os recusados não gastam bala nem dão dano |
| 10 | VSS com outro jogador | Atirar a 50 e a 100 studs dele | Ouve só a 50; não vê clarão nem rastro; vê o impacto |
| 11 | VSS: luneta | Mirar e usar o scroll e a pinça | O zoom não muda; o retículo é o próprio, e o da AWM continua igual |
| 12 | Minigun: giro | Apertar o gatilho; dar zoom por 1 s e atirar; soltar e apertar em 0,3 s | 0,8 s até o tiro; tiro imediato; retoma antes de 0,8 s |
| 13 | Minigun: client modificado | Enviar tiros sem pedir o giro | Recusados, sem gastar bala nem dar dano |
| 14 | `SetSpinning` inválido | Enviar texto, número e `nil`; repetir `true` muitas vezes | Ignorado, sem erro no console e sem acelerar o giro |
| 15 | Minigun: velocidade | Usar `Shift`, analógico no fim, deitar, inclinar e entrar no arame e na água | Não corre, o `Shift` não levanta nem tira o zoom, e vale a velocidade mais lenta |
| 16 | Minigun: troca correndo | Correr, sacá-la, guardá-la com o `Shift` ainda segurado | A corrida para ao sacar e volta 0,3 s depois de guardar |
| 17 | Minigun: recarga | Recarregar segurando o botão direito e o gatilho | Canos param; no fim da recarga, voltam a girar e a arma atira |
| 18 | Toque | Usar `Aim` e Lean com a Minigun; ligar `Auto Fire` com FAMAS, VSS e Minigun | Zoom e Lean normais; rajada completa; só com a luneta aberta; gira antes de atirar |
| 19 | Ping de 150 ms | Sacar a Minigun já segurando o gatilho; atirar rajadas com a FAMAS | Nenhum tiro legítimo é recusado |
| 20 | Dois ou mais clients | Um gira, atira, guarda e morre com a Minigun na frente do outro | O outro vê os canos girarem e pararem e ouve o giro, que não fica preso |
| 21 | Morte, chão e Self-revive | Morrer com cada arma, pegá-la do chão e reviver | Pente preservado; sem giro nem lentidão presos; todas as peças da arma visíveis no chão |
| 22 | Bonecos de teste | Eliminar vários | Deixam qualquer uma das 13 primárias |
| 23 | Regressão | Usar AWM, AK47, M870, Kar98k, Glock 18 e MK23 | Iguais a antes, fora o nível da Kar98k |

## Critérios de aceite

- [ ] As seis armas funcionam em loadout, barra de itens, killfeed, estatísticas e chão, com níveis e passes validados no server.
- [ ] A Kar98k exige o nível 3 ou o passe, a M14 é livre, e a MP5 continua marcada por padrão.
- [ ] Cada mira segue a arma real, é legível no celular, e o tiro vai no centro dela.
- [ ] A rajada da FAMAS e o giro da Minigun são limitados pelo server, e o tiro recusado não gasta bala.
- [ ] A AA-12 lança 8 projéteis por tiro e troca o pente de uma vez.
- [ ] A VSS tem luneta própria, com zoom fixo; os outros não veem o clarão nem o rastro e só ouvem o tiro de perto.
- [ ] Com a Minigun, há zoom leve com tracinhos, os canos giram antes do tiro, o jogador anda a 10 e não corre, e os outros veem o giro.
- [ ] A arma vista pelos outros tem até 15 peças e silhueta reconhecível no celular.
- [ ] As armas atuais não mudam, fora o nível da Kar98k.
- [ ] O GDD e o guia 3D estão atualizados.

## Checklist

### Implementação
- [x] M14 e Kar98k no nível 3
- [x] AA-12
- [x] P90 e retículo reutilizável
- [x] VSS e luneta própria
- [x] FAMAS e rajada validada no server
- [x] Minigun: arma, peso e bloqueio da corrida
- [x] Minigun: zoom leve
- [x] Minigun: giro validado no server
- [x] Minigun: canos girando e som em loop
- [x] Fechamento: `ClientPoolSize`, GDD, guia 3D e nota na 005

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

**31/12/2026, código e Studio: erro (1 bug baixo, anterior à task) e teste incompleto.** Nenhum critério testado desta task falhou.

- **Passou no Studio:** as seis armas (cadência, dano, recarga, zoom, velocidade), queda de dano, blocos, rajada da FAMAS, giro, zoom, recarga e corrida da Minigun, luneta da VSS e troca com a AWM, loadout e `Deploy` forjado, `SetSpinning` e `FireWeapon` inválidos, killfeed, armas no chão e as peças dos 27 itens na mão. Parte dos disparos foi feita por script, não por mouse ou teclado.
- **Só pelo código:** alcance do som de tiro, morte no meio da rajada, clarão oculto da VSS e canos vistos pelos outros.
- **A conferir:** Minigun no corpo com escudo cheio eliminou em 16 tiros, e não 17; o boneco provavelmente já tinha levado dano.
- **Não testado** (o Play foi reiniciado por outra pessoa ou sessão):
  - Celular em 667x375: miras, `Fire`, `Aim` e `Lean` com a Minigun e `Auto Fire` com a FAMAS e a Minigun.
  - Ping de 150 ms.
  - Dois jogadores: canos e giro da Minigun, clarão e rastro da VSS.
  - FAMAS: morrer e perder o foco da janela no meio da rajada.
  - Miras da AK47 e da M4A1, scroll da AWM, recargas da M870 e da Kar98k, tiro da Glock 18 e da MK23.
  - Self-revive com a Minigun, sons e uniformes.
- Durante o teste, outra sessão deixou o recuo visual mais forte (`Recoil` em `ViewModelConfig`): as miras não foram vistas com ele.

**31/12/2026, segunda rodada: incompleto.** Nada foi testado em jogo: o Play não iniciou pela ferramenta (`Start play hasn't finished yet`) e depois outro Play foi aberto no Studio. Pela leitura do código, a correção do BUG-1 está certa e não há bug novo. Tudo o que estava em "Não testado" continua assim. Durante o teste, outra sessão mudou o dano em construções (`ShotResolver`, `ShotPrediction`, `ShovelService`, `BlockPlacementService`): o dano das armas em blocos e construções precisa ser conferido de novo.

- **2027-01-01, código e Studio:** **passou; BUG-1 retestado e corrigido** (0 tiros adiantados em 30 trocas). Conferidos: dano em construção da FAMAS, M14, P90, AA-12 e VSS; giro e recarga da Minigun; morte no meio da rajada da FAMAS; Self-revive com a Minigun (180 balas, canos parados); miras da AK47 e da M4A1. Falta: os sons da arma, que não existem em `ReplicatedStorage.Sounds`, o dano da Minigun em construção, a perda de foco no meio da rajada e dois jogadores com a Minigun e a VSS. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- [x] BUG-1 (baixa, anterior à task): um tiro pode sair pela arma recém-sacada sem esperar o saque. Reproduzir: pedir um tiro e trocar de arma no mesmo instante; ocorreu em 1 de 5 trocas no meio da rajada da FAMAS, com a pistola atirando. `src/server/Equipment/DrawService.luau:34-40`, usado em `src/server/Weapon/WeaponService.luau:309-311`. Corrigido no `DrawService` e aprovado no code review; retestado no Studio em 2027-01-01 (0 tiros adiantados em 30 trocas).

## Pendências e observações

**Ações do usuário**
- **Sons (Studio):** em `ReplicatedStorage.Sounds`, uma pasta por arma. Sem eles, as armas funcionam em silêncio, com aviso no console.

| Pasta | Sons |
| --- | --- |
| `M14` | `M14Equip`, `M14Shoot`, `M14Reload` |
| `P90` | `P90Equip`, `P90Shoot`, `P90Reload` |
| `FAMAS` | `FAMASEquip`, `FAMASShoot`, `FAMASReload` |
| `AA12` | `AA12Equip`, `AA12Shoot`, `AA12Reload` |
| `VSS` | `VSSEquip`, `VSSShoot`, `VSSReload` |
| `Minigun` | `MinigunEquip`, `MinigunShoot`, `MinigunReload` e `MinigunSpin` (o giro, que precisa repetir sem emenda) |

- São 5 cópias do som de tiro por personagem, e um som maior é cortado: `MinigunShoot` e `FAMASShoot` devem ter até 0,4 s, e `P90Shoot`, até 0,5 s.
- Informar a duração audível de cada `Reload`, para o `ReloadSoundLength`.
- **Passes (Creator Hub, pode ficar para depois):** seis Game Passes, à venda e sem teste grátis, com o ID em `PASS_IDS` de `src/shared/UnlockConfig.luau`: `P90`, `FAMAS`, `AA12`, `VSS`, `Minigun` e `Kar98k`. Até lá, o botão `BUY` não aparece.

**Ordem em relação a outras tasks**
- `novas-armas/006`, `botoes-de-toque/001` e `assistencia-de-mira/001` estão em Test Doing (code) e mexem nos mesmos arquivos, com correções ainda não commitadas. Convém terminar os testes de código delas e commitar antes de implementar esta.
- A 006 é pré-requisito da VSS (som curto e tiro oculto) e já está no código.
- `novas-armas/005`: o critério "Liberada no nível 1, sem cadeado nem botão de compra" e o cenário 1 dos testes vencem com esta task. Se a 005 for testada depois, vale o nível 3.

**Pontos a observar**
- O aviso de som de cada tiro vai só para quem está ao alcance dele mais 40 studs, mas com todos por perto uma Minigun ainda gera até cerca de 350 envios por segundo. Medir com várias ao mesmo tempo.
- Com ping alto, 1 ou 2 tiros sem bala podem mostrar clarão e som no fim do pente. Já acontece com todas as armas e fica mais visível na Minigun, na FAMAS e na P90.
- Com os IDs cadastrados, as consultas de passe na entrada vão de 16 para 22 por jogador (`src/server/Player/PlayerPremiumItemsService.luau`). Conferir o limite do Roblox antes de cadastrá-los.

**Fontes das miras**
- FAMAS: https://www.forgottenweapons.com/rifles/famas-f1
- PSO-1 (VSS): https://en.wikipedia.org/wiki/PSO-1
- O desenho do retículo da P90 e as medidas da mira da AA-12 não têm fonte confiável: conferir com o usuário no Studio.
