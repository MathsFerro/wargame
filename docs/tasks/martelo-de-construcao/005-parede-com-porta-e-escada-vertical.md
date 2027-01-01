# 005 - Parede com porta e Escada vertical

- **Status:** Test Done (studio)
- **Criada em:** 2026-12-31
- **Release:** 1.0.0

## Descrição

### Demanda original

Itens do backlog (Release 1.0.0):

> **Parede de metal com porta:** nova construção do martelo, igual à parede de metal atual (chapa ondulada enferrujada, com postes e travessa de madeira, no volume de 6 x 6 x 0,9 studs), com um vão de porta no meio, aberto até o chão e sem porta. Jogadores dos dois times passam por ele andando e correndo, sem agachar nem enroscar, e tiros, granadas e fumaça também passam. O resto da parede colide e para tiros normalmente, e a peça inteira tem uma vida só: acertar qualquer parte dela conta na mesma vida e avermelha tudo. Encaixa ao lado e em cima como a parede atual, inclusive misturada com ela e com a **Parede de metal com janela**, e segue as regras das construções (custo em terra, dano por tiro, pá e granada, regeneração, devolução ao dono, XP e teto de 600). O vão vale também para o que o server confere (tiro, explosão, Binóculo e aim assist), e o encaixe, a posição e o dano são validados nele, com os valores em config. Compartilha com a parede com janela a base de peça vazada: a que for feita primeiro a cria, e a outra a reaproveita. Largura e altura do vão (sugestão inicial: 3 x 5,25 studs), custo, vida em relação à da parede atual (450), se dá para construir dentro do vão (como um arame farpado para fechá-lo), o que acontece com o vão quando a peça entra no chão em terreno irregular, o nome em inglês e a ordem no menu: a definir. _(Dificuldade: Média · Custo: M)_

> **Escada vertical:** nova construção do martelo, uma escada de mão de madeira, reta e fina, que encosta em uma face vertical e serve para subir sem gastar o espaço de uma rampa. Encaixa em construções (paredes, barricadas e a borda do **Chão de madeira**), na terra do mapa (como o paredão do Canyon e as trincheiras) e no cenário, menos nos muros do limite do mapa, alinhada à face mirada, e continua para cima ao mirar em outra escada. Jogadores dos dois times, inclusive o inimigo, sobem andando contra ela e descem do mesmo jeito, sem botão novo, com o teclado ou com o analógico, e no alto saem para cima da estrutura sem ficar presos. Na escada, o item fica guardado: não se atira, mira, recarrega, cava, constrói nem usa gadget ou arremessável, e ele volta à mão ao sair dela; quem sobe continua vulnerável, e os outros jogadores veem o personagem subindo. Não se corre, inclina nem deita nela, e pular solta o jogador. Muda a regra do GDD de que só se sobe com rampa. Segue as regras das construções (custo em terra, vida, dano por tiro, pá e granada, vermelho do dano, regeneração, devolução ao dono, XP, teto de 600 e peça que fica flutuando se o apoio sair). Posição, encaixe, ocupação e o bloqueio das ações são validados no server, com os valores em config, e o fantasma precisa ser fácil de usar no Mobile. Custo, vida, tamanho (sugestão inicial: 2 studs de largura por 6 de altura, a da parede), velocidade de subida, se quem carrega a bandeira sobe normalmente, se os tiros passam entre os degraus, o tempo de saque ao sair dela, o nome em inglês e a ordem no menu: a definir. _(Dificuldade: Alta · Custo: M)_

As decisões e os valores iniciais em "Regras e decisões" resolvem o que estava "a definir".

Task anterior da mesma feature, da qual esta depende: [004 - Chão de madeira e Parede com janela](004-chao-de-madeira-e-parede-com-janela.md), já implementada e em **Test Doing (code)**. Ela traz a peça com várias partes que colidem (`addSolid`, `findRoot`, `findSolidVolume`), o empilhamento entre paredes e o encaixe na borda do chão, reaproveitados aqui.

### Objetivo

Hoje não dá para entrar e sair de uma base fechada sem derrubar uma parede, e só se sobe com rampa, que ocupa muito espaço. A porta e a escada resolvem os dois, com um toque por peça no celular.

### Escopo

- `Door Wall` e `Wood Ladder` no catálogo, no menu, no modelo e no fantasma.
- Porta: vão atravessável, limite próprio de entrada no chão e encaixe com as outras paredes.
- Escada: encaixe em face vertical, continuação para cima, subida, e item mantido na mão.
- Bloqueio das ações na escada, validado no server.
- Atualização do GDD.

### Fora de escopo

- Porta que abre e fecha, e botão de girar.
- Melhoria visual do menu do martelo: a troca continua só pela anterior e a próxima (`Q`, `E` e setas).
- Mudar as peças atuais.
- Escada solta, sem face atrás.
- Fechar o vão com outra peça dentro dele.

### Regras e decisões

**Decididas pelo usuário**

- A escada é fina e usa primeiro a subida do Roblox (estado `Climbing`), validada por um protótipo no Studio. Se ele falhar, vale o **plano B**: movimento próprio, com a mesma escada fina. Não engrossar a peça nem adiá-la.
- A porta entra no máximo 0,5 stud no chão. Acima disso, o fantasma fica vermelho.
- Os tiros passam entre os degraus: só trilhos e degraus param a bala.
- A escada encaixa em construções, terra e cenário, menos nos muros do limite do mapa.
- Os dois times sobem em qualquer escada.
- O item continua na mão e visível durante a subida, com as ações bloqueadas. Mudança pedida pelo usuário em 2026-12-31: antes, o item era guardado.

**Valores iniciais (sugeridos, ainda não confirmados pelo usuário; todos em config)**

| Peça | Id | Custo | Vida | Tamanho (studs) |
| --- | --- | --- | --- | --- |
| `Door Wall` | `DoorWall` | 8 | 450 | 6 x 6 x 0,9, com vão de 3 (largura) x 5,5 (altura) |
| `Wood Ladder` | `Ladder` | 4 | 150 (10 tiros da M4A1, 2 golpes de pá ou 1 granada) | 2 x 6 x 0,5 |

- **Velocidade de subida:** cerca de 8 studs/s.
- **Menu:** `Metal Wall`, `Window Wall`, `Door Wall`, `Wood Ramp`, `Wood Floor`, `Wood Ladder`, `Sandbags`, `Barbed Wire`.
- As duas seguem as regras das construções: dano, vermelho, tranco, regeneração, devolução, XP, teto de 600, limpeza no intervalo e peça flutuando se o apoio sair.

**Porta**

- Vão centrado, aberto até o pé, sem soleira. Um jogador em pé tem 5 studs de altura: com 0,5 enterrado, ainda passa.
- Pular dentro do vão bate a cabeça no alto, sem prender.
- Encaixa ao lado, em cima e na borda do chão como as outras paredes, e mistura com elas.
- Nenhuma peça é construída dentro do vão, porque o volume da parede conta inteiro. Um arame pode ficar encostado na frente ou atrás (suposição).
- Ao lado de uma parede enterrada mais de 0,5 stud, o encaixe usa a mesma base, e a porta fica vermelha.

**Escada: onde fica**

O ângulo vem da face, e não do olhar. Sem face vertical na mira, o fantasma fica vermelho.

| Face mirada | Posição |
| --- | --- |
| Frente ou trás de parede e barricada | Encostada no volume da peça, na mesma base dela, deslizando com a mira |
| Borda do chão de madeira | Topo rente ao do chão |
| Terra e cenário | Pé no chão, se ele estiver até 6 studs abaixo do ponto; senão, na altura mirada |
| Outra escada, inclusive mirando entre os degraus | Em cima dela, no mesmo ângulo |
| Rampa, arame, pontas das paredes e muros do limite | Recusado |

- **Coluna:** se já houver uma escada na mesma face, logo abaixo do ponto, a nova continua dela, sem vão entre as duas.
- **Porta e janela:** a escada desliza para a lateral, com o centro a 2 studs do meio. Não cobre o vão da janela; na porta, avança 0,5 stud e deixa 2,5 livres.
- **Face mais baixa que 6 studs** (barricada, trincheira): a escada passa do topo, e o jogador sobe até o fim e passa por cima.
- Não há encaixe lateral entre escadas.

**Escada: durante a subida**

- Sobe-se andando contra ela e desce-se andando para trás, com teclado ou analógico. No alto, continuar andando leva para cima da estrutura.
- Pular solta o jogador. Não se corre, inclina nem deita, e quem já está deitado não sobe.
- O item fica na mão ao entrar e ao sair, sem novo saque. Quem estava de mãos vazias continua assim. A última unidade de um arremessável, jogada já na escada, dá lugar à primária.
- Não se atira, mira, dá zoom, gira os canos, recarrega, cava, constrói, usa gadget, arremessa nem troca de item. A recarga em andamento é cancelada, e a de pente vazio recomeça ao sair.
- No client, os botões e os desenhos dessas ações somem na escada (suposição).
- Pular ou andar ao lado de uma escada não bloqueia as ações.
- Pegar arma do chão fica bloqueado. Os prompts da bandeira e da Caixa de Shields funcionam (suposições).
- O portador da bandeira sobe normalmente, pois o GDD não lhe dá limitações.
- Escada destruída com alguém nela: a pessoa cai, e as ações voltam.

**Segurança**

- O client continua enviando só peça, ponto, giro e peça de encaixe. O server encontra a face por conta própria e calcula posição, ângulo, apoio e ocupação.
- Não há Remote novo para a subida: o server decide quem está na escada pela posição. O estado do Humanoid, que o client controla, só acelera a detecção.

## Plano de execução

1. **Protótipo da escada no Studio, antes de tudo.** Escada provisória montada no Studio, sem entrar no código: 2 trilhos e 6 degraus de 0,4 stud de altura, um por stud, com o último rente ao topo. `WalkSpeed` de cerca de 11,4, porque um relato da comunidade diz que a subida usa 70% dele.

   Testar com R6, em 1ª pessoa, no PC e no toque emulado, em cinco montagens: parede com chão atrás, barricada, faixa de terra, borda de chão e três escadas empilhadas.

   | Critério | Passa se, em cada montagem e entrada |
   | --- | --- |
   | Começar a subir andando contra ela | 10 de 10, em até 0,5 s |
   | Sair no alto só andando, sem pular | 10 de 10, em até 1 s, sem voltar a cair |
   | Descer a partir do meio | 10 de 10, sem soltar |
   | Entrar pelo topo para descer | 8 de 10 |
   | Pular | Solta sempre, sem agarrar de novo por 0,3 s |
   | Velocidade | Ajustável para 7 a 9 studs/s |
   | Lado de trás da parede | Nunca sobe |
   | Outro client | Vê a subida animada |

   - **Ajustes permitidos:** até 3 geometrias, com degraus de 0,3 a 0,5 stud e espaçamento de 1 a 2, sem engrossar a peça.
   - **Falha:** qualquer critério não cumprido depois das 3 tentativas. Nesse caso, seguir com o plano B no passo 7.
   - Registrar em Pendências a geometria, os números e o caminho escolhido.
   - Conferir também se o server enxerga o estado `Climbing`.
2. **Catálogo** (`src/shared/ConstructionConfig.luau`):
   - As duas peças em `Id`, `Catalog` e `Order`, e as medidas do vão em `Door`.
   - A porta repete os campos da `WindowWall` (`AimGroup`, `FloorAnchor`, `SnapsToFloorEdge` e `SideGroup`).
   - Campos novos: limite próprio de entrada no chão, exigência de face vertical e quais peças aceitam escada (frente e trás, ou bordas).
   - `SideGroup` passa a ser opcional. `ConstructionModule.findSideSnap` (linha 221) precisa tratar o vazio, senão duas peças sem grupo contariam como iguais.
3. **Modelo da porta** (`src/shared/Modules/WallModelModule.luau`):
   - Três peças que colidem: uma lateral como principal, a outra e o alto por `addSolid`.
   - `addWood` (41-52) cria a travessa de ponta a ponta, atravessando o vão: na porta ela vira dois pedaços.
   - Sem nervuras no vão, e moldura sem soleira que não o invade.
   - Registrar em `BUILDERS` (`ConstructionModelModule.luau:229`).
4. **Limite de entrada no chão** (`BlockSpaceModule.luau`, `BlockPlacementModule.luau`):
   - `getMaxEmbed` (164) recebe só o tamanho e é usado em dois lugares: `findBaseHeight` (58-80) e `isOccupied` (191). Os dois passam a usar o limite da construção.
   - Trocar só o número não basta: hoje a peça para no limite e pode sobrar no ar do lado baixo. Na porta, se descer até o ponto mais baixo exigir entrar mais de 0,5 stud, o lugar é recusado.
   - A sonda dos cantos usa o próprio limite como alcance. Na porta, ela precisa continuar olhando 2 studs, ou não vê o desnível.
5. **Modelo da escada** (novo `src/shared/Modules/LadderModelModule.luau`): um trilho como principal; o outro trilho e os degraus por `addSolid`, com a geometria do passo 1. O espaçamento continua regular entre duas peças empilhadas.
6. **Encaixe da escada** (novo `src/shared/Modules/LadderSnapModule.luau`, usado pelo fantasma e pelo server):
   - **Face:** raio curto, que começa pouco antes do ponto, na direção da cabeça. Vale se a face for quase vertical. O padrão de refazer o raio é o de `castToPoint` (`ShovelService.luau:85`).
   - **Construção:** `findRoot` e a face do volume. O lado é o de quem mira, para a borda interna do vão não virar a escada.
   - **Coluna:** procurar uma escada na face, junto ao ponto e logo abaixo dele. É necessário porque o raio passa entre os degraus e acerta a parede.
   - **Muros do limite:** pela área jogável, meia medida de `BlockConfig.Mound.BlockCount` x `BlockSize` (X = ±150, Z = ±399), com margem de 2 studs (valor inicial). O código não tem outra forma de reconhecê-los.
   - **`BlockPlacementModule.resolve` (95):** a peça que exige face usa este módulo, com ou sem peça de encaixe, e nunca o lugar livre.
   - **`BlockTargeting`:** `findGroundPoint` (148-159) leva a mira de lado para o chão. A escada usa o ponto da face e não passa por `findBeside`. Sem face, `evaluate` não devolve posição, e o fantasma sumiria: mostrar em vermelho no ponto mirado.
7. **Subida**
   - **Se o protótipo passou:** usar o estado `Climbing`, sem movimento próprio.
   - **Plano B** (novo `src/client/Ladder/LadderClimb.luau`):
     - `Climbing` desligado, para as duas subidas não disputarem o personagem.
     - Começa quando o jogador anda contra o volume da escada, pela mesma geometria do server.
     - A cada passo da física, o quanto ele anda contra a escada vira velocidade para cima, e o quanto se afasta, para baixo. Parado, fica onde está.
     - Com os pés no topo, um impulso curto para a frente o põe sobre a estrutura. Descendo, solta ao tocar o chão.
     - Entrada pelo topo: andar para trás na borda, com a escada logo abaixo.
     - Pular solta e impede agarrar de novo por 0,3 s.
     - A animação de subir toca no Animator do personagem, para os outros a verem.
     - Morte, escada destruída, deitar e o começo do intervalo encerram a subida e devolvem a física normal.
     - Vale a mesma tabela de critérios do passo 1.
8. **Server** (novos `src/server/Ladder/LadderService.luau` e `src/shared/LadderConfig.luau`, iniciado em `src/server/init.server.luau`), no padrão do `WaterService`, com conferência a cada 0,1 s:
   - **Está na escada:** raiz junto ao volume de uma escada, pés sem apoio (`BlockSpaceModule.isStanding`) e, além disso, a menos de 12 studs/s na vertical, medidos pela mudança de altura entre duas conferências, por mais de 0,15 s (valores iniciais, em `LadderConfig`). No alto de um pulo ao lado, a velocidade só fica assim por cerca de 0,12 s. Vale só a posição, como no plano B; o estado do Humanoid não é usado.
   - **Ao entrar:** atributo `IsClimbing` no personagem, item memorizado, corrida, inclinação, mira, giro e recarga parados.
   - **Durante:** o item memorizado continua na mão, e uma troca é desfeita.
   - **Ao sair:** recomeça a recarga de pente vazio e troca o arremessável sem unidades pela primária.
   - **Limpeza:** morte, saída do servidor e troca de personagem.
9. **Bloqueios no server:**
   - `DrawService.isDrawn` (87) recusa com o atributo. Tiro, pá, construção, gadget, arremesso e Binóculo já passam por ele. Ler só o atributo evita dependência circular.
   - `DroppedWeaponService.pickUp` (117) recusa, porque `swapPrimary` saca a arma nova.
   - `LeanService.setLean` (140) recusa. `CrouchService` (114) já recusa quem está sem apoio.
   - `SprintBlockModule.ATTRIBUTES` (9) ganha o atributo, e `SprintService.init` (192-193) observa a entrada na escada.
   - `WalkSpeedService`: nova origem `Ladder`.
10. **Client** (novo `src/client/Ladder/LadderState.luau`):
    - Barra de itens (`InventoryServiceClientController`): `selectSlot` (134) e o scroll ignoram a troca.
    - Prompt de arma no chão escondido.
    - Agachar: comando desligado ao entrar, `Climbing` desativado enquanto deitado.
    - Não usar o `ActionLock`: ele também esconderia os prompts da bandeira e da Caixa de Shields.
11. **GDD e ferramentas:**
    - `docs/game-design.md`: "só as seis construções" e "para subir, só com rampa" (407-409), tabela, visual, menu, encaixe, entrada da porta no chão, regras da escada, lista de peças que dão XP (675) e o que bloqueia corrida, inclinação e itens.
    - `stylua`, `selene` e build do Rojo.

Não há Remote nem dado salvo novo. Dano de tiro, pá e granada já vale para peças com várias partes (`ShotResolver.luau:95`, `ShovelService.luau:188`, `ExplosionResolver.luau:156-168`), e o XP já vale para qualquer construção: só testar.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Passar pela porta | Andar, correr, inclinar, pular e rastejar pelo vão, no PC e no toque, com os dois times | Não enrosca |
| 2 | Porta em terreno irregular | Construir nos morrinhos do Trenches e na borda de um degrau de terra | Passável, ou fantasma vermelho; nunca mais de 0,5 enterrada |
| 3 | Dano na porta | Tiro e pá em cada lateral e no alto; uma granada | Uma vida só; a granada conta uma vez |
| 4 | Pelo vão da porta | Tiro, granada, fumaça, aim assist e Binóculo | Passam pelo vão e param na chapa |
| 5 | Paredes misturadas | Porta ao lado, em cima e na borda do chão, com parede e janela, a 0 e 45 graus | Encaixam nos dois sentidos |
| 6 | Dentro do vão | Tentar construir cada peça no vão; arame encostado na frente | Recusado; o arame é aceito |
| 7 | Subir e descer | Em parede, barricada, terra, cenário e borda do chão, no PC e no toque | Sai no alto e desce sem travar |
| 8 | Escadas empilhadas | Três em uma parede alta e no paredão do Canyon | Subida contínua, sem vão entre elas |
| 9 | Mirar entre os degraus | Com a escada escolhida, mirar a parede por trás dela | Continua para cima |
| 10 | Faces recusadas | Rampa, arame, ponta de parede, céu e os quatro muros do limite, nos três mapas | Fantasma vermelho, nada construído |
| 11 | Escada em porta e janela | Mirar perto do vão, dos dois lados | Fica na lateral; a porta continua passável |
| 12 | Ações na escada | Tentar atirar, mirar, recarregar, cavar, construir, usar gadget, arremessar, trocar de item, pegar arma, correr, inclinar e deitar | Nada acontece |
| 13 | Item na mão | Subir e sair com cada item, recarregando, com pente vazio, com gadget em recarga, arremessando a última granada e de mãos vazias | O item fica visível na mão; sem saque ao sair; a recarga de pente vazio recomeça; a granada vazia dá lugar à primária |
| 14 | Ao lado da escada | Pular e atirar encostado nela, por 30 s | O tiro não é recusado |
| 15 | Tiro na escada | Atirar nos degraus, entre eles e em quem sobe | Só trilhos e degraus param; quem sobe leva dano |
| 16 | Interrupções | Destruir a escada, morrer nela, usar Self-revive e acabar a partida durante a subida | Cai, renasce ou é recolhido sem ficar preso; as ações voltam |
| 17 | Bandeira e escudo | Subir com a bandeira; usar os dois prompts na escada | Funcionam |
| 18 | Outro jogador | Dois clients: um sobe, o outro assiste; escada do time inimigo | Subida visível, com o item na mão; os dois times sobem |
| 19 | Pedido inválido de construção | Pelo console do client: `NaN`, ponto sem face, face de muro do limite, alvo falso, fora de alcance | Recusado, sem gastar terra |
| 20 | Ação forjada na escada | Pelo console do client: equipar uma Tool e enviar tiro, golpe, construção, gadget e arremesso | Recusado; a troca de Tool é desfeita |
| 21 | Mobile | Em 667x375, construir as duas peças e percorrer as oito do menu | Um toque por peça; nomes e custos cabem |
| 22 | Regressão | Construir, danificar e encaixar as seis peças atuais, inclusive em encostas | Sem mudança |

## Critérios de aceite

- [ ] Os dois times passam pela porta andando e correndo, sem enroscar.
- [ ] A porta nunca entra mais de 0,5 stud no chão, e o fantasma fica vermelho quando precisaria.
- [ ] A porta tem uma vida só e mistura com a parede e a janela.
- [ ] A escada continua fina e cumpre a tabela de critérios do passo 1 na versão final.
- [ ] A escada encaixa em construções, terra e cenário, e nunca nos muros do limite.
- [ ] Os tiros passam entre os degraus.
- [ ] Na escada, nenhuma ação com item é aceita pelo server, e o item continua visível na mão.
- [ ] O server recalcula e valida face, posição, apoio e ocupação.
- [ ] As peças atuais não mudam de comportamento.

## Checklist

### Implementação
- [x] 1. Protótipo da escada, com o resultado registrado
- [x] 2. Catálogo
- [x] 3. Modelo da porta
- [x] 4. Limite de entrada no chão
- [x] 5. Modelo da escada
- [x] 6. Encaixe da escada
- [x] 7. Subida (nativa ou plano B)
- [x] 8. `LadderService`
- [x] 9. Bloqueios no server
- [x] 10. Client
- [x] 11. GDD e ferramentas

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- **2027-01-01, código e Studio:** **passou, sem bugs**. Conferidos: porta atravessada correndo, recusada com desnível acima de 0,5 e aceita no plano; escada em todos os apoios, na lateral da porta e da janela, e recusada em rampa e muro do limite; subida a cerca de 8 studs/s, ações bloqueadas (inclusive forjadas), tiros entre os degraus, recarga só ao sair, escada destruída, morte, Self-revive e fim de partida na subida, e subida com a bandeira. Não testados: prompt da Caixa de Shields na escada e um segundo jogador assistindo à subida. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- A decidir pelo usuário (2027-01-01): o `Wood Floor` é aceito dentro do vão da porta, rente ao chão, pela folga `HeightOverlap` de 0,5 stud. Dá para passar normalmente, mas o GDD diz que nada é construído no vão.
- **Item na mão (2026-12-31):** o usuário pediu que a escada não esconda mais o item. As medições abaixo que citam guardar e devolver o item são da regra anterior. A mudança passou em `stylua`, `selene` e build, sem teste no Studio; conferir os cenários 12, 13, 14, 18 e 20, e como o item na mão se sobrepõe à escada e à animação de subida.
- **Dependência da 004:** ela está em revisão de código e ainda pode mudar. As linhas citadas são as do código em 2026-12-31; reconferir antes de começar.
- **Mudanças sem commit:** há muitas no repositório. Convém um commit antes de implementar.
- **Protótipo:** o passo 1 exige o Studio. O comportamento da subida do Roblox em uma escada fina ainda não foi testado, e os 70% de velocidade vêm só de relato da comunidade.
- **Protótipo (2026-12-31): a subida nativa falhou, e vale o plano B.** Medido no Studio com R6 em 1ª pessoa e movimento enviado por script no client, com degraus de 0,4, 0,3 (um por stud) e 0,5 (a cada 1,5 stud).
  - **Nativa:** começar e sair passaram nas três geometrias; descer do meio (10 de 10) e a velocidade (cerca de 8,5 studs/s) foram medidos só na primeira. Entrar pelo topo falhou sempre nas três, inclusive andando devagar, e pular agarrava de novo na maioria das vezes.
  - **Plano B (`LadderClimb`), na geometria de 0,4:** nas seis montagens (parede com chão atrás, parede sozinha, barricada, terra, borda de chão e três empilhadas), começar, sair e descer 10 de 10, em até 0,1 s e 0,36 s; entrar pelo topo 10 de 10 (5 de 5 nas empilhadas; não se aplica à barricada, mais baixa que a escada); velocidade de 7,9 studs/s; pular pelo teclado 10 de 10, com 0,35 s até agarrar de novo; pelas costas, nunca sobe (15 de 15).
  - **`LadderService`:** com a regra atual (passo 8), guardou e devolveu a MP5 em 10 de 10 e, em uma passada cada, pistola, pá, martelo, granada e Caixa de Terra; as mãos vazias continuaram vazias; nenhum item guardado em 30 s de pulos ao lado. A regra pede 0,15 s, mas, com as conferências a cada 0,1 s e a rede, o item sumiu na tela 0,55 a 0,70 s depois do comando de andar, a 4 a 5 studs de altura: até lá, o server ainda pode aceitar ações.
  - **Não medidos:** toque, um segundo client de verdade (o server vê a animação tocando) e a construção das duas peças pelo martelo.
- **Altura alcançável (a confirmar com o usuário):** não se constrói na escada, e o alcance é de 10 studs. Pelas contas, do chão chega-se a cerca de 24 studs (4 escadas). O paredão do Canyon, com 45, pede um apoio no meio, como um nicho cavado ou um chão de madeira.
- **A confirmar com o usuário:** os valores iniciais e as suposições marcadas em "Regras e decisões".
- **Terra em degraus:** a escada é reta e não acompanha a face que recua. É esperado.
- **Quem está colado na face** ocupa o lugar da escada, e o fantasma pode ficar vermelho até dar um passo para trás. Avaliar no celular.
- **Saída tapada:** um chão construído do mesmo lado da escada, no topo dela, bloqueia a passagem. É regra do jogo, não defeito.
