# 006 - Construção com hits do martelo

- **Status:** Test Done (studio)
- **Criada em:** 2026-12-31
- **Release:** 1.0.0

## Descrição

### Demanda original

Item do backlog (Release 1.0.0):

> **Construção com hits do martelo:** as peças do martelo deixam de ficar prontas na hora. O toque ou clique só posiciona a obra, gastando a terra, e ela precisa de 3 hits do martelo para ser construída, um a cada 0,35 s (cerca de 1 s por peça). Os hits são automáticos: basta ficar com o martelo na mão e apontado para a obra, dentro do alcance, sem segurar nenhum botão, o que deixa o dedo livre no Mobile; desviar a mira, afastar-se ou guardar o martelo para os hits, e os já dados continuam contando. O dono e os aliados podem bater na mesma obra, e os hits somam, então mais de um jogador termina mais rápido; a peça continua sendo de quem a posicionou. A cada hit, o martelo dá a batida e a obra reage com uma animação de mola (`SpringModule`), vista por todos. Até o terceiro hit, a obra é só um desenho transparente: jogadores, tiros e granadas passam por ela, e ela não serve de cobertura nem de apoio; pronta, vira a construção normal, com a vida cheia. A obra que fica 20 s sem receber hit some e devolve toda a terra ao dono, piscando nos últimos 5 s. Vale para todas as peças do catálogo, inclusive o arame farpado, que só fere e deixa lento depois de pronto. Posição, terra, hits, intervalo, alcance, visão, time e tempo da obra são decididos e validados no server, com os valores em config, e a animação é só visual, leve no Mobile. Muda as regras do GDD de que um toque constrói a peça sem tempo de obra nem golpes; encaixe, custo, vida, dano, regeneração e teto de 600 das peças prontas não mudam. O que acontece se houver um jogador dentro da obra no terceiro hit, se dá para encaixar uma peça nova em uma obra ainda não pronta (como rampas em sequência e pontes), se o inimigo vê a obra e pode destruí-la, quantas obras cada jogador pode ter ao mesmo tempo e se elas contam no teto, a devolução quando o dono está com a terra cheia, morto ou fora do servidor, o destino da obra se ele trocar de time, quando a peça conta em `Structures Built`, os sons do hit e da conclusão e como o progresso aparece: a definir. _(Dificuldade: Média · Custo: M)_

"Regras e decisões" resolve o que estava "a definir".

Tasks anteriores da mesma feature:

- [001 - Martelo, parede e rampa](001-martelo-parede-e-rampa.md) (Done)
- [002 - Barricada de sacos de areia e Arame farpado](002-barricada-e-arame-farpado.md) (Done)
- [003 - Construção livre com encaixe](003-construcao-livre-com-encaixe.md) (Done)
- [004 - Chão de madeira e Parede com janela](004-chao-de-madeira-e-parede-com-janela.md) (Test Doing (code)); **esta task depende dela**
- [005 - Parede com porta e Escada vertical](005-parede-com-porta-e-escada-vertical.md) (Dev Doing); **esta task depende dela**

### Ajustes do usuário (31/12/2026)

Substituem o que o texto abaixo diz sobre número de hits, alcance e progresso:

- **5 hits** em vez de 3, no mesmo intervalo (cerca de 1,75 s por peça). Onde se lê "terceiro hit", vale o quinto.
- **Perto para bater:** do ponto mais próximo da obra até a cabeça, até 6 studs na horizontal e 10 na vertical (valores iniciais). Sai a regra do alcance maior para a peça que o encaixe deixou longe.
- **Barra de progresso** sobre a obra, com um martelo e 5 gomos, vista só pelo time que pode bater (vermelha com o lugar ocupado; some a mais de 40 studs; escondida por paredes e blocos).

### Objetivo

Hoje um toque cria a peça pronta, com a vida cheia. Com a obra, erguer cobertura custa tempo e atenção, e o time pode ajudar. No celular continua um toque por peça, sem segurar botão.

### Escopo

- Obra para todas as peças do catálogo, inclusive porta e escada.
- Hits automáticos do dono e dos aliados, somados.
- Expiração com devolução da terra.
- Animação de mola, progresso, sons e atualização do GDD.

### Fora de escopo

- Encaixe, custo, vida, dano, regeneração e devolução das peças prontas.
- Menu do martelo.
- XP para quem ajuda.
- Martelada vista no corpo pelos outros jogadores: eles veem a obra reagir.

### Regras e decisões

**Decisão do usuário**

- Um toque posiciona a obra e gasta a terra. São 3 hits, um a cada 0,35 s, sem segurar botão: basta o martelo na mão, apontado para a obra e no alcance.
- Parar no meio mantém os hits já dados. Dono e aliados somam, e a peça continua do dono.
- Até o terceiro hit, a obra é só um desenho: não colide, não para tiros nem granadas e não é apoio. O arame não fere nem deixa lento.
- Pronta, vira a construção normal, com a vida cheia.
- 20 s sem hit: some e devolve toda a terra, piscando nos últimos 5 s.
- **Encaixe:** só em peça pronta. Rampas em sequência, pontes e escadas empilhadas esperam cerca de 1 s por peça.
- **Mira:** a obra recém-posicionada recebe hits de quem a posicionou enquanto o olhar ficar a até 15 graus da direção do toque e no alcance. As demais exigem a mira nelas.
- **Jogador dentro no terceiro hit:** o hit não conta, e a obra fica avermelhada até o lugar liberar. O martelo continua tentando.

**Valor inicial (aprovado com o plano; em config quando for número)**

| Ponto | Regra |
| --- | --- |
| Inimigo | Vê a obra, mas não a danifica nem a remove |
| Obras por jogador | Sem limite (mudado em 31/12/2026; antes, 3); vale só o teto de 600 |
| Teto de 600 | Cada obra já conta nele |
| Lugar da obra | Fica reservado: nenhuma outra peça a atravessa |
| Caixa solta dentro no terceiro hit | Espera, como com um jogador |
| Prazo de 20 s | Só hit aceito o renova |
| Fantasma | Some enquanto se bate, e o toque não posiciona outra peça; volta quando a obra termina ou a mira desvia |
| Devolução | O que passar de 60 se perde; dono fora do servidor não recebe |
| Dono troca de time ou sai | A obra fica no time original, e os aliados podem concluí-la |
| Apoio cavado durante a obra | Ela continua e fica pronta flutuando, como as peças de hoje |
| Fim da partida | Some, sem devolução |
| `Structures Built` | Conta na conclusão, para o dono; se ele saiu, não conta |
| Rampa e chão | Quem bate pode estar no lugar, como o construtor hoje |
| Corrida | Bater conta como ação contínua e a interrompe |
| Bloqueios | Menu, tela de loadout, escada e saque param os hits |
| Proteção ao nascer | Bater não a cancela |
| Progresso | A obra fica mais opaca a cada hit, nas cores da peça, sem texto nem barra |
| Sons | `HammerHitSound` e `ConstructionCompleteSound`, até 40 studs |

**Porta e escada (consequência das regras acima)**

- **Porta:** quem está no vão conta como jogador dentro, porque a ocupação usa o volume inteiro da peça. A porta só fica pronta quando ele sair.
- **Escada:** só é escalável depois de pronta. Quem está em uma escada pronta não bate.

**Segurança**

- O client avisa só qual obra está batendo e quando para. O server conta os 0,35 s e valida martelo, saque, vida, time, alcance, visão, ritmo e ocupação.
- **Limite conhecido:** o server não confere se a mira está na obra. Um client modificado ganharia pouco com isso, porque os hits já são automáticos.

## Plano de execução

Referências pelo nome das funções: as linhas ainda vão mudar com a 004 e a 005.

**Representação da obra**

- **No server:** uma única `Part` invisível, com `CanCollide`, `CanTouch` e `CanQuery` desligados e a tag `ConstructionSite`, **sem** as tags `Construction` e `DestructibleBlock`. Assim tiro, pá, granada, apoio, arame e escada a ignoram.
- **No client:** cada um monta o desenho transparente com `ConstructionModelModule.build`. As 81 peças do arame só replicam quando ele fica pronto.
- **Atributos** da obra: peça, volume, dono, time, hits, prazo e bloqueada, com nomes próprios. `ConstructionModule.find`, `findVolume` e `isPassable` reconhecem uma construção pelos atributos dela, e não pela tag: repetir os nomes faria a obra passar por peça pronta.

**Passos**

1. **Config** (novo `src/shared/ConstructionSiteConfig.luau`): hits, tempos, limite por jogador, folgas, mola, opacidades, sons, tag e atributos.
2. **Geometria e lugar reservado** (novo `src/shared/Modules/ConstructionSiteModule.luau`; `src/shared/Modules/BlockSpaceModule.luau`):
   - Lista de obras mantida pela tag, raio contra o volume e ponto mais próximo dele, com o `VolumeModule`.
   - `crossesConstruction` passa a considerar as obras. A busca atual (`findAround`) não as acha, por causa do `CanQuery`. Usar as mesmas folgas de ponta e a exceção do arame.
   - `isSupported`, `BlockTargeting` e `LadderSnapModule.findColumn` continuam sem ver a obra: ela não é apoio nem encaixe.
3. **Pasta e teto** (novo `src/server/BlockPlacement/PlacedRegistry.luau`): extrair de `BlockPlacementService.luau` a pasta, `setPlacedCount`, a parte de `addToWorld` que conta e o `removeAll`, sem mudar o comportamento. Na conclusão, a peça assume a vaga da obra sem a contagem subir nem descer, para `LimitReachedAttribute` não oscilar perto de 600.
4. **Criar com dono gravado** (`src/server/Construction/ConstructionService.luau`): `create` recebe o UserId e o nome do time gravados ao posicionar, em vez do `Player`, porque o dono pode ter saído ou trocado de time.
5. **Obra no server: abrir, expirar e limpar** (novo `src/server/ConstructionSite/ConstructionSiteService.luau`, iniciado em `src/server/init.server.luau`):
   - Abrir com o limite por jogador; prazo renovado só por hit aceito; ao expirar, devolver o custo com `BlockInventoryService.add`.
   - Fim da partida: `MatchService.resetMap` remove as obras sem devolver a terra e sem deixar prazo correndo.
   - Saída do jogador: encerra os hits dele; as obras ficam até concluir ou expirar.
6. **Obra no server: bater e concluir** (`ConstructionSiteService.luau`):
   - Começar e parar por jogador, com o intervalo contado no server. Desviar e voltar não acelera.
   - A cada hit, conferir vida, martelo na mão, `DrawService.isDrawn` (que já recusa quem está na escada), time, alcance com `MovementTrail.getDrift` e visão.
   - No terceiro hit, conferir de novo a ocupação com `BlockSpaceModule.isOccupied`, que já cobre jogador e caixa solta. Passar quem está batendo como construtor, com `IgnoresBuilder` e `BuilderStep` da peça. Ocupada: marcar como bloqueada, sem contar o hit nem renovar o prazo.
   - Não repetir `crossesConstruction` na conclusão: a obra acharia a si mesma.
7. **Ligação** (`BlockPlacementService.place`, `src/server/Stats/StatsService.luau`, `src/server/Progression/PlayTimeRewardService.luau`):
   - `place` valida como hoje, gasta a terra e abre a obra. O limite por jogador é conferido antes de gastar.
   - `StatsService` conta na conclusão, para o dono, se ele estiver no servidor.
   - O tempo jogado conta posicionar e bater como atividade.
8. **Remote** (`default.project.json`; novo `src/server/ConstructionSite/ConstructionSiteController.server.luau`):
   - `SetHammering` (`RemoteEvent`), com a obra ou `nil`. Validar classe, tag e se está no `workspace`.
   - Limitar com o `RateLimiterModule` só o começo. Parar nunca é descartado.
   - `BlockPlaced` (fumaça) passa a sair na conclusão.
9. **Client: alvo e ritmo** (novo `src/client/ConstructionSite/`; `src/client/BlockPlacement/BlockPlacementServiceClientController.client.luau`):
   - Escolher a obra: a mirada ou a recém-posicionada, dentro dos 15 graus. Avisar o server só quando ela muda.
   - Tocar a martelada (`ViewModelHands.swing`) a cada 0,35 s.
   - Parar com `ActionLock`, morte, troca de item, saque e escada (`LadderState.isClimbing`).
   - Esconder o fantasma e ignorar o toque enquanto se bate. Sem limite de obras por jogador.
10. **Client: visual** (`src/client/ConstructionSite/`; `src/client/BlockPlacement/BlockGhost.luau`):
    - Extrair de `BlockGhost` o desenho transparente (`makeGhostly`) para reutilizar. Ele desliga colisão e raios de todas as partes, inclusive as que colidem na peça pronta (porta, janela e escada).
    - `ObjectPoolModule` por tipo de peça; mola que move a obra sem mudar o tamanho; opacidade por hit; vermelho de bloqueada; pisca nos últimos 5 s.
    - Opacidade, vermelho e pisca continuam no gráfico `Low`.
11. **Sons** (`src/client/ConstructionSite/`): `HammerHitSound` a cada hit e `ConstructionCompleteSound` na conclusão, no local da obra, até 40 studs, com `StudioSounds`. O padrão de emissor com pool é o de `BoxSounds.luau`. Sem os arquivos, tudo funciona sem som.
12. **Corrida** (`src/server/Sprint/SprintService.luau`, `src/client/Sprint/SprintServiceClientController.client.luau`): bater vale como ação contínua, no client e no server, com `Shift` e analógico. A corrida volta 0,3 s depois de parar de bater. Ver o risco abaixo.
13. **GDD e ferramentas** (`docs/game-design.md`): seções Construção (incluindo Escada vertical), Arame farpado, Estatísticas, Corrida e Arte e áudio. Rodar `stylua`, `selene src` e `rojo build`.

Não há dado salvo novo.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Construir cada peça do catálogo com um toque, sem mover a mira | 3 hits, cerca de 1 s, vida cheia |
| 2 | Interromper | Desviar, afastar-se, guardar o martelo e abrir menu no meio; voltar | Para; os hits dados continuam contando |
| 3 | Dono, aliado e inimigo | Dono e aliado batendo juntos; inimigo tentando | Soma e termina antes; o inimigo não conta |
| 4 | Mira fora da obra | Ponte, barricada, arame e parede empilhada, em 667x375 | Os hits começam sem mexer a mira |
| 5 | Obra é só desenho | Andar, atirar e lançar granada por ela; soltar uma caixa em cima; tentar encaixar nela | Tudo passa, e nada encaixa nem se apoia |
| 6 | Lugar ocupado | Jogador e, depois, caixa dentro no terceiro hit; jogador no vão da porta | Fica avermelhada e conclui ao liberar |
| 7 | Expiração | 20 s sem hit: estoque parcial, cheio, dono morto e fora do servidor | Pisca, some e devolve conforme a regra |
| 8 | Dono troca de time e sai | Concluir a obra com um aliado do time original | Conclui; a peça fica no time original |
| 9 | Arame e escada não prontos | Inimigo dentro do arame; tentar subir na escada | O arame não fere nem deixa lento; a escada não se sobe |
| 10 | Escada pronta | Subir em uma escada olhando para uma obra ao alcance | Não bate |
| 11 | Limites | Teto de 600, quarta obra e fim da partida com obras abertas | Contagem certa, recusa e nenhuma obra sobrando |
| 12 | Perto do teto | Concluir uma obra com 599 e com 600 no servidor | O fantasma dos outros não pisca em vermelho |
| 13 | Latência | Ping de 150 a 250 ms, com toques seguidos | Nenhum hit perdido nem peça em dobro |
| 14 | Pedido inválido | Pelo console do client: obra inimiga, distante, atrás de parede, instância errada, em massa | Recusados |
| 15 | Corrida | `Shift` e, depois, analógico no máximo durante os hits | A corrida não liga e desliga |
| 16 | `CanQuery` | Obra com raio, `GetPartBoundsInBox` e `GetPartBoundsInRadius` passando por ela | Nenhuma consulta a retorna |
| 17 | Gráfico `Low` | Bater, bloquear e deixar expirar | Opacidade, vermelho e pisca aparecem |
| 19 | Perto para bater | Posicionar a 9 studs; depois chegar perto | Não bate de longe; bate ao chegar a cerca de 6 studs |
| 20 | Barra de progresso | Obras baixas e altas, dono, aliado e inimigo, atrás de parede e de fumaça, lugar ocupado, 667x375 | 5 gomos enchem por hit; o inimigo não vê; vermelha se ocupado |
| 21 | Peças altas | Parede sobre parede, escada sobre escada, rampas e pontes | Dá para concluir estando perto |
| 18 | Regressão | Encaixe, dano, regeneração e devolução de 50% das peças prontas | Sem mudança |

## Critérios de aceite

- [ ] Nenhuma peça fica pronta sem 5 hits validados no server.
- [ ] Só bate quem está perto da obra.
- [ ] A obra mostra a barra com o martelo ao time que pode bater.
- [ ] Com um toque e a mira parada, a peça se conclui sozinha, no PC e no Mobile.
- [ ] A obra não colide, não para tiros, não é apoio e não causa efeito.
- [ ] Dono e aliados somam hits; inimigos, não.
- [ ] Ninguém fica preso dentro de uma peça recém-concluída.
- [ ] A escada só é escalável depois de pronta, e escalando não se bate.
- [ ] A obra parada some em 20 s e devolve a terra que couber.
- [ ] `Structures Built` só sobe na conclusão.
- [ ] As peças prontas se comportam como hoje.

## Checklist

### Implementação
- [x] 1. Config
- [x] 2. Geometria e lugar reservado
- [x] 3. Pasta e teto (`PlacedRegistry`)
- [x] 4. `ConstructionService.create` com dono gravado
- [x] 5. Obra no server: abrir, expirar e limpar
- [x] 6. Obra no server: bater e concluir
- [x] 7. Ligação com `place`, estatísticas e tempo jogado
- [x] 8. Remote `SetHammering`
- [x] 9. Client: alvo e ritmo
- [x] 10. Client: visual
- [x] 11. Sons
- [x] 12. Corrida
- [x] 13. GDD e ferramentas

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado (antes dos ajustes de 31/12/2026)
- [x] Ajustes de 31/12/2026: 5 hits, perto para bater e barra de progresso (`stylua`, `selene` e `rojo build` sem erros)
- [x] Code review dos ajustes
- [ ] Testes no Studio confirmados pelo usuário

## QA

- **2027-01-01, código e Studio:** **passou, sem bugs**. Conferidos: 5 hits em cerca de 1,9 s, pausa e retomada, lugar ocupado, expiração com devolução (também com o dono em outro time), obra fora de raios e buscas de volume, arame em obra sem efeito, corrida, teto de 600, gráfico `Low`. Com 3 jogadores: dono e aliado somam hits, o inimigo não bate nem com pedido forjado, e `Structures Built` conta só para o dono. Com 220 ms de ping: conclui em 2,2 s, sem peça em dobro nem hit perdido. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- **Corrigido (code review dos ajustes, 31/12/2026):** com um único alcance de 6 studs, a terceira escada empilhada e a terceira fileira de paredes eram posicionadas, mas do chão só recebiam hits pulando. A distância na horizontal (6) passou a ser separada da altura (10).

## Pendências e observações

**Antes de começar**

- **Ordem:** a implementação só começa depois do código da 005 pronto e da validação da 004. A 005 está sendo implementada em outra sessão, nos mesmos arquivos (`BlockPlacementModule`, `BlockSpaceModule`, `DrawService`, `SprintService`, entre outros).
- **Reconferir nomes e linhas** no começo: os citados aqui são os do código em 2026-12-31, com a 005 ainda em andamento.
- **Testes da 004 que mudam de resultado com esta task:** o 7 ("um toque por peça" na ponte: o toque continua um só, mas cada peça espera os hits) e o 19 (toques seguidos na mesma borda: enquanto se bate, o fantasma some em vez de ficar vermelho). Validar a 004 antes evita confundir a mudança com defeito. O teste 21 da 005 também cita um toque por peça.

**No Studio (usuário)**

- Subir `HammerHitSound` e `ConstructionCompleteSound` em `ReplicatedStorage.Sounds`.

**Riscos e detalhes técnicos**

- **Corrida oscilando:** o intervalo dos hits (0,35 s) é maior que a retomada da corrida (0,3 s, `MovementConfig.ResumeDelay`). Só interromper a cada hit faria a corrida ligar e desligar. `SprintState.setActionHeld` também não basta: no client, ele só segura a corrida pelo analógico, e não pelo `Shift`. Uma opção é um atributo no personagem, publicado pelo server e lido pelo `SprintBlockModule`, que os dois lados já usam.
- **`CanQuery` em buscas de volume:** a documentação consultada não confirmou que uma `Part` com ele desligado fica fora de `GetPartBoundsInBox` e semelhantes. O projeto já conta com isso, mas é preciso confirmar no Studio (teste 16) antes de seguir além do passo 2.
- **Folgas sem valor no plano aprovado:** como ponto de partida técnico, 0,5 stud em volta do volume para contar como mirada, e alcance de 10 studs da cabeça até o ponto mais próximo da obra, com as tolerâncias de server da colocação. Ajustar no Studio.
- **Entre o toque e a chegada da obra:** com ping alto, o fantasma ainda aparece por um instante. O lugar reservado recusa a segunda peça no mesmo ponto, mas um toque com a mira já em outro lugar abre outra obra. Conferir no teste 13.
- **Obra bloqueada na mira:** enquanto ela espera o lugar liberar, o fantasma fica escondido, e é preciso desviar a mira para posicionar outra peça.
- **Rampa concluída sobre outro jogador:** só quem dá o terceiro hit é ignorado na ocupação. Se um aliado bate e o dono está dentro, a obra espera.
- **Bots:** a task [001 - Participantes e preenchimento](../bots/001-participantes-e-preenchimento.md), em Dev Doing, pode mudar services comuns. Conferir junto com a 005.
