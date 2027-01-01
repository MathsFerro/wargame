# 004 - Chão de madeira e Parede com janela

- **Status:** Test Done (studio)
- **Criada em:** 2026-12-31
- **Release:** 1.0.0

## Descrição

### Demanda original

Pedido: "Chão de madeira e Parede de metal com janela". Itens do backlog (Release 1.0.0):

> **Chão de madeira:** nova construção do martelo, uma plataforma horizontal de 6 x 6 studs no estilo da rampa de madeira (tábuas, ripas e vigas nas bordas, em `Part`s), para fazer segundo andar, teto e ponte. Encaixa no alto de paredes e rampas, na altura certa para andar da rampa para ele sem degrau, e continua para a frente a partir de outro chão, na mesma altura e no mesmo ângulo; paredes, rampas e barricadas podem ser construídas sobre ele. Sem nada por perto, sai no ponto mirado, em qualquer ângulo, como as demais. Colide, para tiros e serve de apoio, e segue as regras das construções (custo em terra, vida, dano por tiro, pá e granada, vermelho do dano, regeneração, devolução ao dono, XP, teto de 600 e peça que fica flutuando se o apoio sair). Entra no catálogo e no menu do martelo, e posição, encaixe, apoio e ocupação são validados no server, com os valores em config. O fantasma precisa ser fácil de usar no Mobile, inclusive para continuar uma ponte em pé sobre ela, olhando para o vazio. Custo, vida, espessura, prioridade do encaixe ao mirar o alto de uma parede (que hoje empilha outra parede), se dá para construí-lo por baixo, como teto, o nome em inglês e a ordem no menu: a definir. _(Dificuldade: Média · Custo: M)_

> **Parede de metal com janela:** nova construção do martelo, igual à parede de metal atual (chapa ondulada enferrujada, com postes e travessa de madeira, no volume de 6 x 6 x 0,9 studs), com uma abertura no meio para ver e atirar. Tiros, granadas e fumaça passam pela abertura, de cerca de 2 x 2 studs (valor inicial) e na altura da mira de quem está em pé; jogadores não passam por ela. O resto da parede colide e para tiros normalmente, e a peça inteira tem uma vida só: acertar qualquer parte dela conta na mesma vida e avermelha tudo. Encaixa ao lado e em cima como a parede atual, inclusive misturada com ela, e segue as regras das construções (custo em terra, dano por tiro, pá e granada, regeneração, devolução ao dono, XP e teto de 600). A visão pela abertura vale também para o que o server confere (tiro, explosão, Binóculo e aim assist), e o encaixe, a posição e o dano são validados nele, com os valores em config. Custo, vida em relação à da parede atual (450), tamanho e altura exatos da abertura, moldura da janela, o nome em inglês e a ordem no menu: a definir. _(Dificuldade: Média · Custo: M)_

As decisões em "Regras e decisões" resolvem o que estava "a definir".

Task anterior da mesma feature: [003 - Construção livre com encaixe](003-construcao-livre-com-encaixe.md), em **Done**, que define o ângulo livre, o encaixe e a validação usados aqui.

### Objetivo

Hoje não dá para fazer andares, tetos nem pontes, e a parede não permite atirar de trás dela. As duas peças abrem essas construções, com um toque por peça no celular.

### Escopo

- `Wood Floor` e `Window Wall` no catálogo, no menu, no modelo e no fantasma.
- Encaixe do chão em parede, rampa e outro chão.
- Encaixe das duas paredes entre si (ao lado e em cima) e na borda do chão.
- Dano, contorno da pá, explosão, apoio e ocupação funcionando em uma construção com várias peças que colidem.
- Validação no server e atualização do GDD (seção Construção).

### Fora de escopo

- Luminária, porta e botão de girar.
- Mudar as quatro peças atuais.
- Alinhar barricada e arame à borda do chão.

### Regras e decisões

**Peças (valores iniciais, em config)**

| Peça | Id | Custo | Vida | Tamanho (studs) |
| --- | --- | --- | --- | --- |
| `Wood Floor` | `Floor` | 6 | 300 | 6 x 0,5 x 6 |
| `Window Wall` | `WindowWall` | 10 | 450 | 6 x 6 x 0,9, com vão de 1,8 (largura) x 2 (altura) |

- **Menu:** `Metal Wall`, `Window Wall`, `Wood Ramp`, `Wood Floor`, `Sandbags`, `Barbed Wire`.
- As duas seguem as regras atuais das construções: dano (granada: 150), vermelho, tranco, regeneração, devolução, XP, teto de 600, limpeza no intervalo e peça flutuando se o apoio sair.

**Janela**

- O vão fica de 3,5 a 5,5 studs do pé da parede, centrado na largura, com moldura de madeira que não o invade. Passam tiros, granadas, fumaça, aim assist e Binóculo.
- Jogadores não passam. A largura é 1,8, e não 2, porque um jogador deitado caberia justo em 2 x 2.
- A granada sai um pouco à direita da cabeça: centralizado no vão, ela pode bater na moldura. A linha pontilhada mostra isso antes.
- Uma vida só: qualquer parte atingida conta nela, e cada golpe, tiro ou explosão conta uma vez.
- Encaixa ao lado e em cima da parede atual, e vice-versa.

**Chão**

- O topo fica rente ao topo da parede ou da rampa, sem degrau.
- **Mirando a face de uma parede:** sai no topo dela, para o lado de quem mira.
- **Mirando o topo da parede, ou em pé nela:** sai na direção do olhar.
- **Mirando a rampa, ou em pé nela olhando para o vazio:** sai logo depois da borda de cima, no ângulo dela.
- **Mirando outro chão, ou em pé nele olhando para o vazio:** continua na borda da direção do olhar, na mesma altura e ângulo.
- **Sem nada por perto:** livre, em qualquer ângulo.
- A borda encaixada em uma parede vai até o eixo dela (0,45 stud), e dois chãos se encontram ali.
- A ponte cresce sem pilares, como a regra de apoio atual já permite. Continua recusado construir sobre bandeira, na margem dos spawns, no lugar de um jogador ou atravessando o meio de outra peça.

**Paredes na borda do chão**

- As duas paredes se alinham à borda mirada, com o ponto a até 1,5 stud dela e o olhar a até 30 graus do ângulo do chão. Fora disso, o ângulo é livre. Depois de encaixada, a folga para soltar é de 0,5 stud e 5 graus.
- O ângulo é o do chão mais próximo do olhar. Das duas bordas que sobram, vale a do lado do ponto mirado; no canto, quem decide é o olhar.
- A parede fica centrada na borda, com o eixo na linha dela e a base no topo do chão. Coincide com a empilhada sobre a parede de baixo, se o chão estiver encaixado nela.
- Vale mirando o topo ou a lateral do chão, não por baixo. Em pé no chão, olhando para o vazio, vale o ponto sob os pés.
- Borda já ocupada: o fantasma fica vermelho, em vez de erguer outra parede logo atrás.
- **Prioridade:** peça mirada, depois ao lado de uma vizinha, depois livre.

**Segurança**

- O client continua enviando só peça, ponto, giro e peça de encaixe. O server recalcula borda e posição com a mesma função do fantasma e valida tudo como hoje, com as folgas atuais.

## Plano de execução

1. **Catálogo** (`src/shared/ConstructionConfig.luau`): as duas peças em `Id`, `Catalog` e `Order`, um grupo de empilhamento comum às duas paredes, o campo de encaixe na borda (só nelas) e as medidas do vão. A `WindowWall` usa o `SideGroup` `Line`, como a parede.
2. **Modelo da janela** (`src/shared/Modules/ConstructionModelModule.luau`): 4 `Part`s que colidem em volta do vão. Uma é a principal, com tags, atributos e vida; as outras são filhas dela, sem tag, com colisão e raios. Avaliar separar os modelos novos em outro módulo, pois o arquivo já passa de 300 linhas.
3. **Peça atingida → construção** (`src/shared/Modules/ConstructionModule.luau`): `findRoot(part)` retorna a peça principal, ou a própria peça se ela não for parte de uma construção. O client sempre envia a principal como encaixe, porque `BlockPlacementController.server.luau:44` exige a tag. Aplicar em:

   | Local (linhas atuais) | O que ajustar |
   | --- | --- |
   | `src/server/Weapon/ShotResolver.luau:94-95` | Dano na principal, com os projéteis da escopeta somados por ela |
   | `src/client/ShotEffects/ShotPrediction.luau:45-47` | Previsão do tranco na principal |
   | `src/server/Shovel/ShovelService.luau:73-79, 101, 183-189, 217` | Ponto e visão conferidos no pedaço atingido; vida e dano, na principal |
   | `src/client/Shovel/ShovelTargeting.luau:96-100` | Contorno na construção inteira |
   | `src/server/Throwable/ExplosionResolver.luau:230, 242-243` | Dano na principal, uma vez por explosão, sem repetir por pedaço |
   | `src/shared/Modules/BlockSpaceModule.luau:136-142, 190` | O pedaço não pode contar como cenário |
   | `src/shared/Modules/BlockSpaceModule.luau:213-215, 240-250` | Sobreposição e apoio pelo volume da principal, sem repetir |
   | `src/shared/Modules/BlockPlacementModule.luau:53, 72` | O pedaço conta como construção, e não como terreno |
   | `src/client/BlockPlacement/BlockTargeting.luau:118, 184, 190, 217-218` | Mira, apoio sob os pés e vizinhas pela principal |
   | `src/server/DestructibleBlock/DestructibleBlockService.luau:35-39` | Efeito de quebra do tamanho da peça inteira |

   Tranco e vermelho (`BlockShape.luau:62`, `BlockReaction.luau:39`) já percorrem os descendentes; tiro, aim assist, Binóculo e cobertura da granada usam raio.
4. **Modelo do chão** (`ConstructionModelModule`): tábuas, ripas e vigas no estilo da rampa, com o topo liso. A tábua fica cerca de 0,05 stud abaixo do topo do volume, para não piscar com o topo da parede no mesmo plano.
5. **Encaixes** (novo `src/shared/Modules/FloorSnapModule.luau`): chão a partir de parede, rampa e chão; parede a partir da borda. Usado pelo fantasma e pelo server.
   - O lado da face mirada é deduzido do lado do plano da parede em que o ponto está.
   - Para o chão, "topo da parede" tem folga de 0,1 stud, contada do topo da chapa que colide (0,15 abaixo do topo do volume). A folga atual de 0,5 (`ConstructionModule.luau:100`) mandaria o chão para o lado errado ao mirar o alto da face.
   - A base da parede fica no topo do volume do chão, sem descer para o terreno.
6. **Integração** (`BlockPlacementModule`, `BlockTargeting`, `ConstructionModule`, `src/shared/BlockPlacementConfig.luau`): prioridade, borda ocupada em vermelho (só no fantasma), distância até a borda e a folga dela em `SnapReach`. O encaixe lateral do chão vale nas 4 bordas (hoje são 2 pontas, `ConstructionModule.luau:169`), e o empilhar passa de "peça igual" (`:118`) para o grupo comum. O server usa sempre as folgas maiores (`src/server/BlockPlacement/BlockPlacementService.luau:29-32`) e recusa o ponto ou o giro que não sirvam para nenhum encaixe no alvo.
7. **Ponto mirado e ocupação:** em `ConstructionModule.luau:57-66`, folga menor para uma peça de 0,5 stud, senão mirar o topo dela é recusado. Em `BlockSpaceModule.isOccupied`, o próprio construtor não bloqueia o chão perto do alto da rampa, só com os pés até 1 stud abaixo do topo.
8. **GDD e ferramentas:** seção Construção de `docs/game-design.md` (tabela, menu, encaixes, borda e janela), `stylua`, `selene` e build do Rojo.

Não há Remote nem dado salvo novo.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Dano na janela | Tiro, escopeta e pá em cada um dos 4 lados do vão | Mesma vida; vermelho, tranco e contorno na peça inteira |
| 2 | Granada na janela | Explodir uma granada perto dela | 150 de dano, uma só vez |
| 3 | Passagem pelo vão | Tiro, granada, fumaça, aim assist e Binóculo pelo vão e pela chapa | Passam só pelo vão |
| 4 | Jogador no vão | Tentar passar em pé, pulando, inclinado e deitado sobre uma barricada | Não passa |
| 5 | Paredes misturadas | Parede e janela ao lado e em cima uma da outra, também a 45 graus | Encaixam nos dois sentidos |
| 6 | Rampa e chão | Construir uma rampa, dois chãos e andar por eles | Sem degrau, sem vermelho indevido perto do alto da rampa |
| 7 | Ponte e menu no Mobile | Em 667x375, 5 chãos em pé sobre a ponte, olhando para o vazio; percorrer o menu | Um toque por peça, sem oscilar; `Window Wall · 10` cabe no menu |
| 8 | Segundo andar, nas duas ordens | Parede de cima antes do chão, e chão antes da parede | As duas ordens são aceitas |
| 9 | Lugares recusados | Chão atravessando uma parede, sobre jogador, bandeira ou spawn | Fantasma vermelho e nada construído |
| 10 | Apoio quebrado | Deixar caixa e arma no chão sobre as peças novas e destruí-las | Caem até o próximo apoio |
| 11 | Pedido inválido | Pelo console do client: `NaN`, alvo que não é construção, fora de alcance | Recusado, sem gastar terra |
| 12 | Regressão | Construir, danificar e encaixar as quatro peças atuais | Igual a hoje |
| 13 | Bordas do chão | Mirar cada uma das 4 bordas com as duas paredes, com o chão a 0 e a 45 graus | Parede reta, centrada, com a base no topo do chão |
| 14 | Canto do chão | Mirar o canto olhando para cada lado | A borda segue o olhar, e as duas paredes fecham o canto |
| 15 | Mesma posição | Com o chão encaixado na parede, mirar a parede de baixo e depois a borda do chão | O fantasma fica no mesmo lugar |
| 16 | Borda comum a dois chãos | Mirar a borda dos dois lados e construir duas vezes | Mesma posição; a segunda parede é recusada |
| 17 | Fora das folgas | Olhar a mais de 35 graus, ou ponto a mais de 2 studs da borda | Ângulo livre |
| 18 | Por baixo e pela lateral | Mirar o chão por baixo e pela lateral com uma parede | Por baixo, regra livre; pela lateral, encaixa em cima |
| 19 | Toques seguidos | Dois toques na mesma borda, sem mover a mira | Uma parede só; o fantasma fica vermelho |
| 20 | Barricada e arame | Mirar a borda do chão com cada um | Ângulo livre, como hoje |
| 21 | Lado do chão | Com o chão escolhido, mirar a face, o alto da face e o topo da parede, dos dois lados | Na face, para quem mira; no topo, para onde se olha |
| 22 | Encaixe forjado | Pelo console do client: chão como alvo, com ponto ou giro incompatível | Recusado, sem gastar terra |

## Critérios de aceite

- [ ] Rampa, chão e segundo andar são percorridos sem degrau, e a ponte continua em pé sobre ela com um toque por peça.
- [ ] Tiros e granadas passam pelo vão; jogadores, não.
- [ ] A janela tem uma vida só, e cada golpe ou explosão conta uma vez.
- [ ] As duas paredes se misturam ao lado e em cima e se alinham à borda do chão, fechando os quatro lados sem fresta.
- [ ] Mirando a face de uma parede, o chão sai para o lado de quem mira.
- [ ] O server recalcula e valida posição, encaixe, apoio e ocupação.
- [ ] As peças atuais não mudam de comportamento.

## Checklist

### Implementação
- [x] 1. Catálogo
- [x] 2. Modelo da janela
- [x] 3. `findRoot` em todos os pontos listados
- [x] 4. Modelo do chão
- [x] 5. `FloorSnapModule`
- [x] 6. Integração, prioridade e folgas
- [x] 7. Ponto mirado e ocupação
- [x] 8. GDD e ferramentas

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- **2027-01-01, código e Studio:** **passou, sem bugs**. Conferidos: custo e vida, encaixes (ao lado, em cima, a 45 graus, bordas do chão, face da parede), rampa e ponte de 5 chãos sem degrau, tiro e granada pelo vão da janela, uma vida só nos quatro lados, 150 por explosão, jogador não passa pelo vão, arma e caixa caem quando o chão é destruído, pedidos forjados recusados sem gastar terra, e o menu em 568x320, 667x375 e 844x390. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- O passo 3 mexe em pá, explosão e ocupação, que valem para todas as construções; o teste 12 cobre a regressão.
- O jogador deitado no vão foi avaliado só pelas medidas; o teste 4 confirma.
- O fantasma pode oscilar com o olhar a 45 graus entre duas bordas, e a faixa de 1,5 stud pode pedir ajuste no celular (fica em config).
- Um chão livre ou girado sobre uma parede não coincide com ela: a borda dele e o empilhamento dão posições diferentes. É esperado.
- As linhas citadas são as do código em 2026-12-31 e podem mudar.
- Há muitas mudanças sem commit no repositório; convém um commit antes de implementar.
