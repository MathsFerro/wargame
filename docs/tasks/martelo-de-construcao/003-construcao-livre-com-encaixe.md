# 003 - Construção livre com encaixe

- **Status:** Done
- **Criada em:** 2026-12-30
- **Release:** 1.0.0

## Descrição

### Demanda original

Pedido: "Construção livre com encaixe". Item do backlog (Release 1.0.0):

> **Construção livre com encaixe:** reformula o martelo para parede, rampa, barricada e arame farpado saírem do grid, como no Tunnel War. Sem nada por perto, a peça aparece no ponto mirado, virada para onde o jogador olha, em qualquer ângulo, sem botão de girar. Perto de outra peça, o encaixe é automático quando possível: gruda ao lado da ponta seguindo o mesmo ângulo, empilha ao mirar em cima e, na rampa, continua a subida. O bloco de terra sai do martelo, que fica só com parede, rampa, barricada e arame: os jogadores não colocam mais terra, e a pá continua cavando a terra do mapa (que segue em blocos) e juntando a terra gasta nas construções. A peça pode entrar um pouco no chão ou na encosta, para não flutuar em terreno irregular; as pontas podem se sobrepor um pouco para fechar cantos, mas uma peça não atravessa o meio da outra. O fantasma também passa a aparecer mais perto do jogador que hoje (sugestão inicial: até 10 studs para as construções, contra o alcance atual de 20). Posição, ângulo, apoio, ocupação (jogadores, cenário, margem dos spawns e área da bandeira) e encaixe são validados no server, com os valores em config, e o fantasma precisa ser fácil de usar no Mobile, com um toque por peça. Catálogo, custo, vida, dano, regeneração, devolução, teto de 600 e visual das peças continuam como estão. Muda as regras do GDD dos blocos colocados, do grid de quadrados, da parede na linha da grade, das quatro direções e do encaixe. O que fazer com a estatística de blocos colocados (`Blocks Placed` no Profile), distância exata do fantasma, distância em que o encaixe puxa, quanto as peças podem se sobrepor e entrar no chão, e como fica o apoio entre peças giradas: a definir.

As decisões em "Regras e decisões" resolvem o que estava "a definir".

Tasks anteriores da mesma feature: [001 - Martelo, parede e rampa](001-martelo-parede-e-rampa.md), base desta, ainda em **Test Pending (code)**, e [002 - Barricada de sacos de areia e Arame farpado](002-barricada-e-arame-farpado.md), em **Done**. Esta task substitui as regras de grade, direção e encaixe das duas.

### Objetivo

Deixar a construção fluida, como no Tunnel War: a peça vai para onde o jogador olha, em qualquer ângulo, e se encaixa sozinha nas vizinhas, com um toque por peça no celular.

### Escopo

- Parede, rampa, barricada e arame farpado saem do grid, com o ângulo seguindo o olhar.
- Encaixe automático: ao lado da ponta, por cima (peça igual) e, na rampa, continuando a subida.
- Fantasma mais perto, preso ao alcance.
- A peça pode entrar um pouco no chão ou na encosta e se sobrepor um pouco a outra.
- Saída do `Dirt Block` do martelo e do código de bloco colocado.
- `Blocks Placed` vira `Structures Built`.
- Validação de posição, ângulo, apoio, ocupação e encaixe no server.
- Registro das regras novas no GDD (passo da implementação).

### Fora de escopo

- Botão de girar.
- Peças novas no catálogo.
- Mudanças de custo, vida, dano, regeneração, devolução, teto de 600 e visual das peças.
- A terra do mapa: continua em blocos, cavada com a pá como hoje.

### Regras e decisões

**Confirmadas pelo usuário**

- **Cantos:** o encaixe ao lado, em linha reta e com o mesmo ângulo, só acontece quando o olhar está a até cerca de 30 graus do ângulo da peça vizinha. Fora disso, o ângulo é livre, o que permite fechar cantos.
- **Alcance:** o fantasma fica preso a 10 studs, assentado no chão abaixo ou encaixado, inclusive quando se mira além disso ou para o céu.
- **Sobreposição:** até cerca de 1 stud nas pontas, inclusive entre tipos diferentes. Uma ponta pode encostar no meio de outra peça (em T), sem atravessá-la.
- **Apoio:** basta encostar no chão, na terra, no cenário ou em outra construção (menos o arame). Se o apoio sair, a peça continua flutuando.
- **Estatística:** `Blocks Placed` vira `Structures Built`, passa a contar as peças construídas e mantém o número já salvo.
- **Mirar uma peça igual** (decidido após o code review): mirando perto da ponta, a nova encaixa ao lado; mirando o meio ou o topo, vai em cima.
- **Fantasma sempre visível** (pedido no teste): com o martelo na mão, o fantasma não some; quando a construção é inválida, fica vermelho.

**Comportamento**

- Um toque ou clique constrói uma peça. Segurar não repete.
- Sem nada por perto, a peça vai para o ponto mirado, virada para o olhar horizontal de quem constrói, em qualquer ângulo. A rampa sobe para longe dele.
- Empilhar: mirando uma parede ou barricada com a mesma peça escolhida, a nova vai em cima, copiando o ângulo dela.
- Rampa: mirando uma rampa, ou em pé sobre ela, e olhando no sentido da subida (até 30 graus, valor inicial), a nova continua para a frente e para cima. A rampa pode nascer onde o próprio construtor está.
- O menu fica com `Metal Wall`, `Wood Ramp`, `Sandbags` e `Barbed Wire`, nesta ordem, e começa em `Metal Wall`.
- Sem terra suficiente e no teto de 600, o comportamento atual se mantém.

**Arame farpado**

- Encaixa pela ponta, não se sobrepõe a nada e não serve de apoio.
- Nada é construído no volume dele (antes, na célula).
- Contato, dano, lentidão, pá, granada, tiro atravessando e crédito da kill não mudam.

**Ocupação**

- Continuam as regras atuais, aplicadas ao volume girado da peça: não se constrói sobre jogadores (exceto a rampa sobre o próprio construtor), caixas soltas, cenário, área da bandeira, margem de 12 studs dos spawns nem acima de 189 studs. Os braços de quem está deitado não contam.
- Armas no chão continuam sem atrapalhar a construção.

**Efeito no jogo**

- Sem o bloco, não dá mais para tapar túneis e buracos com terra nem fazer degrau de 1 bloco: para subir, só com rampa. A terra serve apenas para construir.

**Valores iniciais (em config)**

| Valor | Inicial |
| --- | --- |
| Alcance do fantasma, da cabeça até o ponto | 10 studs |
| Distância em que o encaixe puxa | 2 studs |
| Entrada no chão ou na encosta | até 2 studs |
| Sobreposição entre peças | até 1 stud |
| Ângulo para encaixe lateral e continuação de rampa | até 30 graus |

## Plano de execução

Três etapas, cada uma testável no Studio. Nomes de Remote e da ferramenta (`PlaceBlock`, `Hammer`) podem ser mantidos.

### Etapa 1: ângulo livre e nova validação

1. **Catálogo e valores** (`src/shared/ConstructionConfig.luau`, `src/shared/BlockPlacementConfig.luau`): remover `Block` de `Id`, `Catalog` e `Order`; trocar os campos da grade (`IsOnGridLine`, `IsTileAligned`, `TileCells`) pelas medidas em volume e pelas regras de encaixe; alcance 10, entrada no chão e sobreposição.
2. **Volumes girados** (novo módulo em `src/shared/Modules/`): interseção entre caixas orientadas, com a folga permitida. `GetPartBoundsInBox` compara a caixa envolvente alinhada aos eixos e serve só como busca ampla.
3. **Geometria** (`src/shared/Modules/ConstructionModule.luau`): substituir direções 1 a 4, células, âncora e quadrado por um CFrame a partir de posição e ângulo, o mesmo no server e no fantasma. Manter `find` e `isPassable`.
4. **Regra de colocação** (`src/shared/Modules/BlockPlacementModule.luau`, `src/shared/Modules/BlockSpaceModule.luau`): alcance, visão, apoio por encostar, ocupação, altura, spawn e bandeira pelo volume girado. Manter `isCharacterPart`, `getFeetHeight` e `isStanding`, usadas por outras features. Conservar `SlopeModule` nas encostas e morrinhos.
5. **Remote e server** (`src/server/BlockPlacement/`, `src/server/Construction/ConstructionService.luau`): o client envia a intenção (peça, ponto mirado, ângulo e, se houver, a peça em que quer encaixar). O server valida tipos, valores finitos, se a peça de encaixe é uma construção existente, limite de pedidos, saque, terra e teto, e recalcula ele mesmo o CFrame final. Remover a criação de bloco colocado.
6. **Client** (`src/client/BlockPlacement/`, `src/client/Construction/`): nova mira com o fantasma preso ao alcance e assentado no chão; remover `TileTargeting.luau` e a repetição ao segurar. O cálculo por frame precisa ser leve no celular.
7. **Estatística** (`src/server/Stats/StatsService.luau`, `src/shared/ProfileConfig.luau`): contar todas as peças e mostrar `STRUCTURES BUILT`, mantendo o campo salvo `BlocksPlaced` para não perder o número.

### Etapa 2: encaixe

8. **Encaixe** (`ConstructionModule` e `BlockPlacementModule`): lado, empilhar e rampa, com o server conferindo o mesmo cálculo. Prioridade fixa (sugestão: peça mirada, depois lado, depois livre) e uma folga antes de trocar de opção, para o fantasma não oscilar.

### Etapa 3: integrações e GDD

9. **Integrações:** conferir e ajustar, junto a peças a 45 graus, o arame (`src/server/BarbedWire/`), a soltura de caixas (`src/server/DeployableBox/DeployableBoxPlacement.luau`), o levantar do agachar (`src/shared/Modules/CrouchSpaceModule.luau`), o dano da granada (`src/server/Throwable/ExplosionResolver.luau`), as armas no chão (`src/server/DroppedWeapon/`) e a limpeza do mapa no intervalo. Remover o que sobrar do bloco colocado (`DirtBlockFactory` continua em uso pela terra do mapa).
10. **GDD** (`docs/game-design.md`): atualizar Construção, Arame farpado, Estatísticas, Profile e as menções a colocar bloco (proteção ao nascer, deitado, corrida).

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Ângulo livre | Construir as quatro peças olhando em vários ângulos | A peça sai no ângulo do olhar, igual ao fantasma, com um toque |
| 2 | Alcance | Mirar perto, longe e para o céu | O fantasma não passa de 10 studs e assenta no chão ou encaixa |
| 3 | Encaixe ao lado e cantos | Mirar a ponta de uma peça alinhado e depois com mais de 30 graus | Alinhado, continua reto; fora disso, ângulo livre e o canto fecha |
| 4 | Empilhar e rampas | Empilhar paredes e barricadas giradas; subir 4 rampas em sequência | Cada peça encaixa na anterior e o personagem chega ao topo |
| 5 | Sobreposição | Sobrepor pontas, fazer um T, tentar atravessar e repetir no mesmo lugar | Até 1 stud e o T são aceitos; o resto é recusado |
| 6 | Terreno | Construir em morrinhos, encostas, rampas do morro e beira de trincheira | Entra até 2 studs, sem flutuar à toa; mais que isso é recusado |
| 7 | Apoio | Construir encostado em cenário, terra e peça; destruir o apoio; usar o arame como apoio | Encostar basta; a peça fica flutuando; o arame não apoia |
| 8 | Áreas protegidas | Construir com peça girada junto à bandeira, aos spawns e no limite de altura | Recusado em qualquer ângulo |
| 9 | Ocupação | Construir sobre jogador em pé, deitado e sobre caixa; rampa onde se está | Recusado, exceto a rampa no próprio construtor e a área dos braços do deitado |
| 10 | Arame | Arame girado: contato, pá, granada, tiro através e encaixe pela ponta | Como hoje, com a área acompanhando o ângulo |
| 11 | Caixas e agachar | Soltar caixas e levantar junto a peças a 45 graus | A caixa não entra na peça e não há recusa longe dela |
| 12 | Menu e terra | Percorrer o menu; cavar com a pá | Sem `Dirt Block`; a pá continua juntando terra |
| 13 | Pedido inválido | Pelo console do client: peça inexistente (inclusive `Block`), `NaN`, ponto distante, instância qualquer como encaixe, sem terra, em rajada | Recusado pelo server, sem criar peça nem gastar terra |
| 14 | Estatística | Comparar o Profile antes e depois de construir | `Structures Built` parte do número antigo e soma cada peça |
| 15 | Mobile, 2 jogadores e carga | Emulador em 667x375, 2 clients e muitas peças | Um toque por peça, sem oscilação do fantasma nem queda perceptível de desempenho |

## Critérios de aceite

- [x] Cada construção é colocada em qualquer ângulo com um toque, dentro de 10 studs.
- [x] O encaixe lateral, o empilhamento e a subida de rampas funcionam sem botão extra, e dá para fechar um canto.
- [x] Sobreposição além de cerca de 1 stud e atravessar outra peça são recusados.
- [x] Encostar no chão, na terra, no cenário ou em outra construção basta como apoio.
- [x] O martelo não oferece bloco de terra, e a pá continua juntando terra.
- [x] Bandeira, spawns, altura, jogadores e caixas continuam protegidos com peças giradas.
- [x] O server recusa pedidos fora de alcance, sem apoio, ocupados ou sem terra.
- [x] O Profile mostra `Structures Built` com o número anterior preservado.

## Checklist

### Implementação
- [x] 1. Catálogo e valores
- [x] 2. Interseção de volumes girados
- [x] 3. Geometria com ângulo livre
- [x] 4. Regra de colocação
- [x] 5. Remote e server, sem bloco colocado
- [x] 6. Mira e fantasma no client
- [x] 7. `Structures Built`
- [x] 8. Encaixe
- [x] 9. Integrações
- [x] 10. GDD

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30 (código e Studio): **erro**. BUG-1 confirmado corrigido com o jogador parado; BUG-2 encontrado. Passaram: quatro peças em ângulo livre pelo Remote, fantasma igual à peça criada, alcance, bandeira, spawn, altura, sem terra e `Structures Built`. Não testados no Studio: encaixes (lado, empilhar, rampas, emenda), sobreposição, terreno e apoio, arame com contato, caixas e agachar a 45 graus, pedidos inválidos, 2 jogadores e Mobile.
- 2026-12-31 (código e Studio, 1 client, emulador 667x375): **passou**. BUG-1 e BUG-2 retestados e corrigidos: o fantasma não some em nenhum ângulo de olhar, e 6 de 6 toques andando a 22 studs/s construíram, uma peça por toque. Passaram também: encaixes e sobreposição (até 1 stud, cantos e T), 4 rampas subidas a pé, bandeira com três peças em 5 ângulos, spawn, altura, terreno, apoio, jogador em pé e deitado, caixa solta, arame a 45 graus (contato, dano, tiro através, pá e granada), 17 pedidos inválidos, sem terra e rajada sem criar nem gastar, menu sem bloco de terra, fantasma sem oscilar no limite do encaixe, pá juntando terra e `Structures Built`. Não testados: 2 jogadores construindo ao mesmo tempo, muitas peças no mapa e atraso de rede real.

## Bugs encontrados

- [x] BUG-1 (média, relatado pelo usuário): o fantasma da construção some quando o lugar é inválido; deve continuar visível, em vermelho. Corrigido; conferido pelo desenvolvedor no Play (parede), aguardando reteste do QA.
- [x] BUG-2 (alta): andando para a frente, o fantasma branco no limite do alcance não constrói, sem aviso (5 de 5 a 16 studs/s; olhar uns 5 graus para baixo, andar e clicar). Causa provável: o server vê o personagem atrasado, e `RangeTolerance = 1` em `src/shared/BlockPlacementConfig.luau` é pouco. Corrigido no código (alcance do server compensa o atraso, com teto em config); ainda não retestado no Studio.

## Pendências e observações

- `martelo-de-construcao/001` ainda está em Test Pending (code): um problema nela pode afetar esta task.
- Há muitas mudanças sem commit no repositório, inclusive em arquivos que esta task altera (por exemplo, `BlockPlacementModule.luau` e `BlockSpaceModule.luau`). Convém fazer um commit antes de começar.
- O maior risco é a interseção de peças giradas: as consultas de volume do Roblox sozinhas recusariam espaços livres ou aceitariam peças dentro de outras.
- Conferir no Studio se os valores iniciais (alcance, puxão do encaixe, entrada no chão e sobreposição) são confortáveis no celular.
