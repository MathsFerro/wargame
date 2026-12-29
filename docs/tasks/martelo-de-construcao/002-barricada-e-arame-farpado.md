# 002 - Barricada de sacos de areia e Arame farpado

- **Status:** Done
- **Criada em:** 2026-12-28
- **Release:** 1.0.0

## Descrição

### Demanda original

Pedido: "Barricada de sacos de areia e Arame farpado". Itens do backlog (Release 1.0.0):

> **Barricada de sacos de areia:** nova construção do martelo, com sacos de areia empilhados e desencontrados, com 3 studs de altura e 6 de comprimento (2 blocos de largura por 1 de altura na grade), feita para servir de cobertura baixa. Entra no catálogo de construções e segue as regras delas (custo em terra, vida, dano por tiros e pá, vermelho do dano, regeneração, devolução ao dono e teto do servidor), com o visual em `Part`s, leve para o Mobile. Custo, vida, espessura, encaixe sobre outra barricada e se fica na célula ou na linha da grade, como a parede: a definir.

> **Arame farpado:** nova construção do martelo, em rolo de anéis no chão (concertina), com 2 studs de altura e 6 de comprimento. Os inimigos conseguem atravessar: enquanto estão dentro dele, tomam dano em intervalos e andam mais devagar, inclusive parados. O pulo não é bloqueado: quem passa por cima sem encostar não sofre nada. O dono e o time dele passam sem dano e sem slow. É destruído por pá, tiros e, no futuro, explosões. O contato, o dano e a velocidade reduzida são decididos e validados no server, com os valores em config, e o visual precisa ser leve, sem uma peça por farpa, para o Mobile. Custo em terra, vida, dano e intervalo, força do slow e se ele dura um tempo depois de sair, se as balas param no arame ou o atravessam, se dá para colocar em cima de blocos ou de outras construções, se a eliminação por ele conta kill para o dono e se o dano passa pelo escudo: a definir.

As decisões em "Regras e decisões" resolvem o que estava "a definir" e substituem o "destruído por tiros" do arame.

Task anterior da mesma feature: [martelo-de-construcao/001](001-martelo-parede-e-rampa.md), base desta, ainda em **Test Pending (code)**.

### Objetivo

Dar ao jogador duas construções novas no martelo: uma cobertura baixa, para se proteger e ainda atirar por cima, e um obstáculo que fere e atrasa o inimigo sem bloquear a passagem.

### Escopo

- Barricada (`Sandbags`) no catálogo do martelo, com modelo e fantasma.
- Arame farpado (`Barbed Wire`) no catálogo do martelo, com modelo e fantasma.
- Efeito do arame no server: contato, dano, lentidão, escudo e time.
- Ajustes para o tiro atravessar o arame, a pá acertá-lo e a célula dele ficar ocupada.
- Retorno ao jogador: interrupção da corrida, vinheta e som na vítima, e crédito da kill para o dono.
- Registro das regras no GDD (passo da implementação).

### Fora de escopo

- Explosões.
- Estatísticas novas (a kill entra nas que já existem).
- Assets, imagens ou sons subidos no Studio.

### Regras e decisões

**Comuns às duas construções**

- Custo de 4 de terra cada.
- Entram no menu do martelo, com fantasma, custo, aviso de terra insuficiente, vermelho do dano, tranco, regeneração, devolução de 50% ao dono e contagem no teto de 600.
- Construções colocadas e destruídas continuam fora das estatísticas.
- Os valores são iniciais e ficam em config.

**Barricada (`Sandbags`)**

- 6 studs de comprimento (2 blocos), 3 de altura (1 bloco) e 1,5 de espessura.
- Fica na linha da grade, como a parede, e não ocupa célula. Segue as mesmas regras de apoio e ocupação da parede.
- Empilha: mirando uma barricada com a barricada escolhida, a nova vai em cima (duas dão 6 studs).
- 1200 de vida: 80 tiros ou 16 golpes de pá (era 300; aumentada em 2026-12-28 a pedido do usuário). Os dois times a danificam.
- Visual: saquinhos em quatro fiadas desencontradas, como na imagem de referência do usuário: 14 cópias da malha `ReplicatedStorage.Models.Sandbag` (`assets/models/Sandbag.obj`), sobrepostos o bastante para não haver fresta, sem enchimento atrás, e o miolo, quase invisível, que colide e leva o tiro. Sem a malha no Studio, os sacos aparecem como elipsoides.

**Arame farpado (`Barbed Wire`): peça**

- Rolo de anéis no chão, com 6 studs de comprimento e 2 de altura, com até 30 `Part`s e nenhuma por farpa. Ocupa as células em que é colocado (2 blocos de largura), não a linha da grade.
- Não colide: dá para atravessar.
- Pode ser colocado em qualquer apoio válido (chão, bloco ou construção). Nada é construído na célula dele, ele não serve de apoio para blocos nem construções e fica flutuando se o apoio sair.
- 225 de vida: só a pá destrói, em 3 golpes (75 cada). Os dois times o danificam.
- A bala atravessa o arame: sem dano, impacto, som, tranco ou vermelho, e acerta o que estiver atrás.

**Arame farpado: efeito**

- Vale para inimigos do time em que o arame foi construído. O dono e o time dele passam sem dano e sem lentidão.
- 8 de dano a cada 0,5 s e velocidade 8, inclusive parado. A lentidão acaba ao sair. Vale a velocidade mais lenta: agachado continua 6.
- Qualquer parte do corpo dentro do rolo conta. Pular por cima sem encostar não causa nada, e o pulo não é bloqueado.
- Arames sobrepostos não somam. Sair e entrar de novo não acelera o dano.
- Dentro dele a corrida para e não recomeça.
- O escudo absorve primeiro. O dano no arame conta como dano para a regeneração de vida e a pausa da Caixa médica, como qualquer dano.
- A proteção ao nascer barra o dano, mas não a lentidão.
- Bonecos de teste inimigos tomam dano, sem contar estatísticas.
- A vítima tem vinheta e som de dano, sem arco de direção.
- O efeito é decidido só no server. Não há Remote novo vindo do client.

**Arame farpado: morte**

- A morte conta para o dono: killfeed com `Barbed Wire`, kill, +50 pontos e `+50 Coins`, e caveira.
- Sem marcador de acerto nem número de dano a cada intervalo. A câmera de morte fica parada, sem seguir nem destacar o dono.
- Assistência segue a regra atual (25 de dano nos 10 s antes da morte), e o dano do arame conta como dano do dono.
- Dono que troca de time ou sai: o arame fica no mapa, no time original, e passa a valer contra o ex-dono.
- Se o dono saiu do servidor, ninguém ganha a kill.
- Se o dono trocou de time e a vítima é colega atual dele, ou ele mesmo, ninguém ganha a kill; só a morte conta.

**Pá e arame**

- A área de acerto do arame é o volume do rolo. Um golpe que alcança o arame antes do corpo do inimigo acerta o arame.
- Um inimigo dentro do arame continua podendo ser acertado pela pá na parte do corpo mirada: o arame não pode fazer o server recusar o golpe.

## Plano de execução

### Etapa 1: barricada (jogável sozinha)

1. **Catálogo** (`src/shared/ConstructionConfig.luau`): novo `Id` e entrada `Sandbags` em `Catalog` e `Order` (custo 4, `Footprint` 2x1x1, `MaxHealth` 300, `IsOnGridLine`, `Stack` como o da parede, sem repetir ao segurar).
2. **Modelo** (`src/shared/Modules/ConstructionModelModule.luau`): builder com a peça principal que colide e leva dano e os detalhes como filhos, sem colisão nem raios, até 8 `Part`s no total. O fantasma (`src/client/BlockPlacement/BlockGhost.luau`) reaproveita o modelo. Conferir o recuo do tranco (`src/client/DestructibleBlock/BlockShape.luau`), o menu com mais itens e o encaixe em cima (`ConstructionModule.findSnap`). Ajustar `DirtMaterials` ou o material para o impacto do tiro ser poeira.

### Etapa 2: arame como peça

3. **Catálogo e modelo** (mesmos arquivos): entrada `BarbedWire`, `DisplayName` `Barbed Wire` (custo 4, `Footprint` 2x1x1, `MaxHealth` 225, sem `IsOnGridLine` e sem `Stack`). A peça principal é a área de acerto, sem colisão; os anéis são filhos. Até 30 `Part`s.
4. **Time na peça** (`src/server/Construction/ConstructionService.luau`): gravar o time do dono no momento da construção, em atributo. A devolução ao dono continua como está.
5. **Tiro atravessa** (`src/shared/Modules/ShotRayModule.luau`): ignorar o arame, como já faz com a raiz de quem está deitado. Server, mira e previsão usam o mesmo módulo.
6. **Pá acerta** (`src/shared/Modules/MeleeRayModule.luau`, `src/server/Shovel/ShovelService.luau`, `src/client/Shovel/ShovelTargeting.luau`): reconhecer o arame apesar de não colidir, e ignorá-lo ao conferir o alcance de um golpe em inimigo. Conferir o contorno, o tranco, o vermelho e o pop.
7. **Ocupação e apoio** (`src/shared/Modules/BlockSpaceModule.luau`): a célula do arame conta como ocupada e o arame não conta como apoio (inclusive em `touchesConstructionBelow` e na sustentação de peças de linha). Vale para server e fantasma.

### Etapa 3: efeito do arame

8. **Config** (`src/shared/BarbedWireConfig.luau`): dano 8, intervalo 0,5 s, velocidade 8, intervalo de conferência (cerca de 0,1 s) e tamanho da área.
9. **Service** (`src/server/BarbedWire/BarbedWireService.luau`, iniciado em `src/server/init.server.luau`): conferir quem está dentro, por consulta espacial no server (sem `Touched` do client), comparando o time da peça com o do personagem. Aplicar o dano com `CharacterDamageModule.apply` (escudo e proteção ao nascer já tratados) e um único relógio de dano por jogador. Liberar o estado na morte, na remoção do personagem, na saída do jogador e na destruição do arame.
10. **Lentidão** (`src/server/Movement/WalkSpeedService.luau`): nova origem de velocidade, pedida ao entrar e liberada ao sair.

### Etapa 4: retorno e crédito

11. **Corrida** (`src/server/Sprint/SprintService.luau`, `src/client/Sprint/`): interromper a corrida ao entrar e recusar novos pedidos enquanto dentro. O server marca o estado no personagem para o client parar o efeito de corrida.
12. **Vítima** (`src/server/CombatFeedback/`): vinheta e som pelo aviso de dano tomado, sem atacante, para não desenhar o arco. Não usar o aviso de acerto do dono.
13. **Crédito** (`BarbedWireService`): registrar o dano em `StatsService.reportDamage`; na eliminação, `StatsService.reportKill` (sem headshot), `KillFeedService.reportKill` e só o aviso de eliminação ao dono (caveira e `+50 Coins`). Não chamar `DeathCamService.reportElimination`. O nome `Barbed Wire` precisa aparecer no killfeed (`src/shared/KillFeedConfig.luau`, `src/client/KillFeed/KillFeedEntry.luau`).

### Etapa 5: documentação

14. **GDD** (`docs/game-design.md`): registrar as duas construções na tabela e as regras confirmadas, inclusive a exceção de que o arame não leva dano de tiro.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Menu e fantasma | Sacar o martelo e percorrer o menu com `Q`/`E` e pelo toque | `Sandbags` e `Barbed Wire` aparecem, custo 4 e 3, fantasma correto; sem terra, vermelho e aviso |
| 2 | Barricada: colocar e empilhar | Colocar no chão e outra em cima | Fica na linha da grade, 6x3x1,5; a segunda encaixa em cima |
| 3 | Barricada: cobertura | Deitar atrás; depois ficar em pé e atirar | Deitado fica coberto; em pé atira por cima |
| 4 | Barricada: dano | Destruir com tiros e depois com pá; danificar e esperar | 80 tiros ou 16 golpes; regenera após 10 s; dono recebe 2 de terra ao destruir |
| 5 | Arame: atravessar | Inimigo anda, corre, rasteja e pula através dele | 8 a cada 0,5 s e velocidade 8; corrida para; rastejando fica a 6; fora, volta ao normal |
| 6 | Arame: parado e pulo | Inimigo parado dentro; outro pula por cima sem encostar | Parado continua levando dano e lento; quem não encosta não sofre nada |
| 7 | Dono e aliado | Dono e aliado atravessam | Sem dano, sem lentidão, corrida normal |
| 8 | Escudo e proteção | Inimigo com escudo; inimigo recém-nascido | Escudo sai primeiro; com `ForceField`, sem dano e com lentidão |
| 9 | Tiro | Atirar através do arame em um inimigo atrás | Acerta o inimigo; arame sem dano, impacto ou tranco |
| 10 | Pá no arame | 3 golpes; golpear um inimigo dentro do rolo, acima do arame | Arame cai no 3º golpe, com contorno, tranco e vermelho; o golpe no inimigo é aceito |
| 11 | Morte | Deixar o inimigo morrer no arame; repetir com dano de um terceiro antes | Killfeed `Barbed Wire`, +50, caveira, sem número de dano; câmera parada; assistência ao terceiro |
| 12 | Dono troca ou sai | Dono troca de time e entra no arame; depois sair do servidor com inimigo dentro | Ex-dono toma dano; arame continua; após a saída ninguém ganha a kill |
| 13 | Construir em volta | Tentar construir na célula do arame e usar o arame como apoio; quebrar o bloco sob ele | Recusado; arame fica flutuando |
| 14 | Sobrepostos e reentrada | Dois arames lado a lado; entrar e sair rápido | Dano não soma nem acelera |
| 15 | Boneco de teste | Boneco inimigo dentro do arame até morrer | Toma dano; sem estatísticas nem pontos |
| 16 | Pedido inválido | Pelo console do client, pedir a construção com id inexistente, célula distante e sem terra | Recusado pelo server, sem gastar terra |
| 17 | Mobile e carga | Emulador em 667x375, muitas peças das duas | Menu utilizável e sem queda perceptível de desempenho |

## Critérios de aceite

- [ ] `Sandbags` e `Barbed Wire` aparecem no menu, com fantasma, custo 4 e 3, vermelho, regeneração, devolução e contagem no teto de 600.
- [ ] A barricada mede 6x3x1,5, fica na linha da grade, empilha e é destruída com 80 tiros ou 16 golpes.
- [ ] A barricada cobre um jogador deitado, e em pé dá para atirar por cima.
- [ ] O inimigo dentro do arame toma 8 de dano a cada 0,5 s e anda a 8, mesmo parado, e volta ao normal ao sair.
- [ ] Dono e aliados passam sem efeito.
- [ ] O escudo absorve o dano do arame primeiro, e a proteção ao nascer barra o dano, mas não a lentidão.
- [ ] O tiro atravessa o arame e acerta quem está atrás, sem efeito no rolo.
- [ ] A pá destrói o arame em 3 golpes e também acerta um inimigo que está dentro dele.
- [ ] Nada é construído na célula do arame, e ele não serve de apoio.
- [ ] A morte pelo arame aparece no killfeed e no placar, conta para o dono e a câmera não o revela.
- [ ] Arame de dono que trocou de time continua no time original; se o dono saiu, ninguém ganha a kill.
- [ ] Contato, dano, lentidão e kill são decididos só no server.

## Checklist

### Implementação
- [x] 1. Catálogo da barricada
- [x] 2. Modelo e fantasma da barricada
- [x] 3. Catálogo e modelo do arame
- [x] 4. Time gravado na peça
- [x] 5. Tiro atravessa o arame
- [x] 6. Pá acerta o arame e não perde o inimigo dentro dele
- [x] 7. Célula do arame ocupada e sem apoio
- [x] 8. Config do arame
- [x] 9. Service de contato e dano
- [x] 10. Lentidão
- [x] 11. Interrupção da corrida
- [x] 12. Vinheta e som na vítima
- [x] 13. Crédito da kill, assistência e killfeed
- [x] 14. Regras no GDD

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Junção em T de barricadas: as pontas do miolo foram recuadas como na parede (correção pedida pelo usuário após o review). Conferir no Studio nas duas ordens.
- Sugestões do review não aplicadas: filtrar o time antes da conferência peça a peça no service do arame e reduzir as `Part`s do arame. Desempenho ainda não medido.
- Quem está deitado ou agachado dentro do arame, com a cabeça abaixo de 2 studs, provavelmente não consegue cortá-lo de dentro (conferir no Studio).

- `martelo-de-construcao/001` está em Test Pending (code): um problema nela pode afetar esta task.
- **Decidido (2026-12-28):** se o dono trocou de time e o arame antigo mata um colega atual dele, ou ele mesmo, ninguém ganha a kill; só a morte conta.
- A kill pelo arame não toca `EliminationSound`, pela escolha de retorno discreto.
- Quem está deitado no arame fica inteiro dentro do volume: a pá de quem ataca tende a acertar o arame antes. Tiros não são afetados.
- Sem mudança prevista: a soltura das caixas, a checagem de levantar e a mira do martelo já ignoram peças sem colisão. Uma caixa pode, portanto, ficar dentro do arame.
- **Visual do arame (2026-12-28, pedido do usuário):** anéis redondos (cilindros, 10 lados) presos em três estacas de madeira, com dois fios entre elas. São 65 `Part`s de desenho por peça, 20 delas farpas, a pedido do usuário (o limite anterior era 30, sem farpas). A área de acerto não mudou. Conferir no Studio.
- **Tamanho do arame (2026-12-28, pedido do usuário):** a espessura passou de 2 para 6 studs, com três rolos lado a lado; a peça agora ocupa 2 x 1 x 2 células (área de acerto e de efeito junto). São 171 `Part`s por peça. Custo, vida e dano não mudaram. Conferir no Studio e medir o desempenho no celular.
- **Ajuste do arame (2026-12-28, pedido do usuário):** a espessura voltou a 2 studs (um rolo, 2 x 1 x 1 células), agora com 6 anéis, e o custo passou de 4 para 3 de terra. São 81 `Part`s por peça. Substitui o tamanho da linha anterior. Conferir no Studio.
- **Espessura do arame (2026-12-28, pedido do usuário):** 3 studs, com os anéis ovais (altura 2, mantida); área de acerto junto. Substitui a espessura da linha anterior. Conferir no Studio.
