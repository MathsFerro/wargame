# 001 - Mapa plano com barreiras, bases e decoração

- **Status:** Done
- **Criada em:** 2026-12-29

## Descrição

### Demanda original
"Criação do mapa plano com barreiras, bases e decoração".

É a primeira parte, sem o monte central, do item **Mapa com monte central** do backlog (Release 1.0.0): "mapa de 300 studs de largura por 800 de comprimento, já montado no Workspace, com chão plano de grama, visual limpo e nada que atrapalhe a visibilidade ou o gameplay: algumas florzinhas, tufos de grama e pouquíssimas árvores. Barreiras invisíveis de 200 studs de altura cercam o mapa, e a construção de blocos e peças do martelo passa a ir só até essa altura (hoje vai até 500). Há uma base de cada time em cada ponta do comprimento, um pouco afastada da borda, com o spawn e a pilha de terra, e com lugar para a bandeira do futuro modo Captura Bandeira."

O limite de construção ficou em 189, e não na altura das barreiras, para ninguém pular por cima delas (ver Regras e decisões).

### Objetivo
Trocar o chão de teste por um mapa de verdade, limitado e com uma base em cada ponta, onde já dá para jogar Azul contra Red.

### Escopo
- Chão plano de grama, com o topo em `Y = 0`, e área jogável de 300 (X) x 798 (Z) studs, centrada na origem.
- Barreiras invisíveis de 200 studs nos quatro lados e um teto invisível a 200.
- Limite de construção (blocos e martelo) de 500 para 189.
- Uma base por time, com três spawns, pilha de terra, piso na cor do time e área livre para a futura bandeira.
- Linha no chão marcando o limite do mapa, com a grama continuando além dele.
- Decoração leve: árvores, tufos de grama e flores.
- Poeira, em vez de faísca, ao atirar na grama.
- Bonecos de teste levados para a frente da base azul.
- Remoção dos objetos de teste e rascunhos do place.

### Fora de escopo
- Monte central grande (task separada, nesta mesma pasta).
- Bandeira, modo Captura Bandeira e proteção da área da bandeira contra construção.
- Modos de jogo e reinício de partida.
- Coberturas no campo.
- Proteção contra spawn kill.
- Chão cavável.

### Regras e decisões

**Tamanho e limites**
- Área jogável: X de -150 a 150 e Z de -399 a 399. As barreiras dos fundos ficam em Z = ±399, na borda de uma célula da grade, para a última construção encostar nelas (ajuste após o code review; a demanda original pedia 800 de comprimento).
- Barreiras de 200 studs de altura e teto invisível a 200. Ninguém sai pelos lados, cantos ou por cima.
- Construção até 189 studs: 63 blocos empilhados, ou 31 peças de 2 blocos de altura. O pulo do topo não alcança o teto.
- Barreiras e teto param balas e fazem a granada e a fumaça quicarem, sem código novo. A bala que para neles não mostra impacto nem faz som.
- A grama continua além do limite (600 x 1100), para não aparecer a borda contra o céu.

**Bases**
- Azul em -Z e Red em +Z, com o centro a 39 studs de cada ponta (Z = ±360).
- Três spawns por base, olhando para o centro do mapa.
- Uma pilha de terra por base, pelo `DirtPileMarker`, a 5 studs da borda do spawn externo.
- Área da bandeira: 12 x 12 studs livres, centrada em Z = ±330, sem nenhum objeto. Ela fica fora da margem sem construção, e protegê-la é da task da bandeira.
- A margem de 12 studs sem construção em volta de cada spawn não muda.

**Campo e decoração**
- Sem coberturas até o monte existir.
- O chão não é cavável.
- Deve ser possível construir no terreno: blocos, parede, rampa, barricada e arame farpado assentam no chão em todo o mapa (fora da margem dos spawns), inclusive sobre os pisos das bases, as linhas do limite e os tufos e flores. Pedido do usuário ao aprovar a implementação.
- O monte de blocos de teste na origem (`BlockConfig.Mound`) continua até o monte grande existir.
- Árvores com tronco que colide e para tiro, e copa só visual.
- Tufos e flores baixos (até 0,8 stud) e só visuais, para não esconder quem está deitado.
- Nada de decoração nas bases, na área da bandeira, nas pilhas nem sobre o monte central.
- No máximo 400 Parts em `Workspace.Map`.

**Efeito do teto a 200 nos outros sistemas** (conferido pelo código, não testado)
- Granada e fumaça lançadas para cima perto do topo quicam no teto.
- Tiro para o alto para no teto. O GDD diz que ele vai até o alcance da arma, e precisa de ajuste.
- Armas no chão e caixas não são afetadas: os raios partem do personagem ou do item, para baixo.
- Não há raios que partem do alto no código, e o spawn não é afetado.

**O que já existe no código e não muda**
- O Roblox escolhe o spawn pelo `TeamColor` do `SpawnLocation`; o `TeamService` não escolhe o ponto.
- A margem sem construção vale para qualquer `SpawnLocation`.
- A pilha de terra é criada sobre o marcador com a tag `DirtPileMarker` e o atributo `Team`.
- A grade dos blocos começa na origem, com o chão em `Y = 0`.
- `default.project.json` não mapeia o `Workspace`: o mapa vive só no place e não vai para o git.

## Plano de execução

1. O usuário salva uma cópia do place antes de qualquer mudança no Studio.
2. Conferir se `ReplicatedStorage.Models.Sandbag` existe, pois a barricada usa essa malha. O `Sandbag` solto no `Workspace` só é apagado depois disso.
3. Mudar `MaxHeight` para 189 (`src/shared/BlockPlacementConfig.luau`).
4. Incluir `Enum.Material.Grass` nos materiais de poeira (`src/shared/ShotEffectConfig.luau`).
5. Levar os bonecos de teste para a frente da base azul (`src/shared/TestDummyConfig.luau`): `faceSpawn` passa a mirar `(0, y, -360)`; `BlueDummy` em `(-4, 3, -310)`; `RedDummy` em `(6, 3, -310)`; imortal em `(16, 3, -306)`; mortal em `(-14, 3, -306)`; centro da fileira em `(0, 3, -290)`.
6. No Studio, criar `Workspace.Map` com o chão, as barreiras e o teto (tabela Estrutura).
7. No Studio, mover e criar os spawns e os marcadores nas bases (tabela Bases). O `SpawnLocation` e os dois `DirtPileMarker` atuais são reaproveitados.
8. No Studio, apagar o `Baseplate`, a Part de 300 x 1 x 800, a parede de 0,2 x 199,6 x 800 e o `Sandbag` solto.
9. No Studio, adicionar os pisos das bases, as linhas do limite e a decoração.
10. Conferir o `StreamingEnabled` do `Workspace` e testar as barreiras com ele como estiver.
11. Atualizar o `docs/game-design.md`: tamanho e limites do mapa, bases, limite de construção de 189 (nas seções Construção e Blocos, inclusive o encaixe das construções) e tiro para o alto parando no teto.
12. O usuário salva e publica o place.

Não há módulo novo, Remote, dado salvo nem mudança em `default.project.json`.

### Montagem no Studio (`Workspace.Map`)

Todas as peças são ancoradas. "Só visual" significa `CanCollide`, `CanQuery`, `CanTouch` e `CastShadow` desligados. "Invisível" significa `Transparency = 1`, com colisão e consultas ligadas e sem sombra. Tamanhos em X, Y, Z.

**Estrutura**

| Objeto | Tamanho | Centro | Propriedades |
| --- | --- | --- | --- |
| `Ground` | 600, 16, 1100 | 0, -8, 0 | Material `Grass`, colide |
| `Barriers.East` | 4, 200, 808 | 152, 100, 0 | Invisível |
| `Barriers.West` | 4, 200, 808 | -152, 100, 0 | Invisível |
| `Barriers.North` | 300, 200, 4 | 0, 100, 401 | Invisível |
| `Barriers.South` | 300, 200, 4 | 0, 100, -401 | Invisível |
| `Barriers.Ceiling` | 308, 4, 808 | 0, 202, 0 | Invisível |
| `Boundary` (4 linhas) | 0,2 de altura, 1 de largura | No contorno de X = ±150 e Z = ±399 | Só visual |

**Bases**

| Objeto | Azul | Red |
| --- | --- | --- |
| Três `BlueSpawn` / `RedSpawn`, 12 x 1 x 12, em `Map.Spawns` | X = -16, 0 e 16; Y = 0,5; Z = -360 | X = -16, 0 e 16; Y = 0,5; Z = 360 |
| Orientação Y dos spawns | 180 | 0 |
| `TeamColor` | `Bright blue` | `Bright red` |
| `DirtPileMarker`, 6 x 1 x 6 | -27; 0,5; -360 | 27; 0,5; 360 |
| `BaseFloor`, 70 x 0,05 x 40, na cor do time, só visual | 0; 0,025; -360 | 0; 0,025; 360 |
| Área da bandeira, 12 x 12, sem objeto | centro em 0, 0, -330 | centro em 0, 0, 330 |

- Spawns: ancorados, `Neutral = false`, `AllowTeamChangeOnTouch = false`, sem o decal padrão. Não pode sobrar `SpawnLocation` neutro.
- Marcadores: chamados `DirtPileMarker`, com a tag `DirtPileMarker` e o atributo `Team` = `Blue` ou `Red`.

**Decoração** (`Map.Decoration`)

| Item | Quantidade | Regras |
| --- | --- | --- |
| Árvores | 6, em X = ±135 e Z = -240, 0 e 240 | Tronco de 2 x 10 x 2 que colide; copa só visual, com até 12 de largura, a partir de 10 de altura |
| Tufos de grama | cerca de 60, com até 3 Parts cada | Só visual, até 0,8 de altura |
| Flores | cerca de 40, com até 3 Parts cada | Só visual, até 0,8 de altura |

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`, e conectar o `rojo serve`. Usar Test > Start Server.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Entrar com 4 clients e dar `Deploy` | Cada um nasce na base do seu time, olhando para o centro |
| 2 | Limites laterais | Encostar, pular e correr contra os quatro lados e cantos | Ninguém sai |
| 3 | Limite de altura | Empilhar até o máximo, pular no topo e tentar passar a barreira | Acima de 189 o fantasma some e o bloco não é colocado; não se passa por cima |
| 4 | Construção na borda | Colocar blocos, paredes e rampas junto às quatro barreiras | Nada atravessa a barreira nem fica apoiado só nela |
| 5 | Tiro e arremesso | Atirar e lançar granada e fumaça nas barreiras e no teto | A bala para sem efeito; a granada e a fumaça quicam |
| 6 | Pilhas de terra | Cavar cada pilha com jogadores dos dois times | Só o próprio time ganha terra |
| 7 | Margem do spawn | Construir dentro e fora da margem das duas bases | Recusado dentro, aceito fora |
| 8 | Grade no chão | Colocar blocos, rampas e paredes no chão plano | Assentam em `Y = 0`, sem vão |
| 9 | Decoração | Atirar através de tufos, flores e copas, e em um tronco; deitar entre os tufos | Só o tronco para a bala; quem está deitado continua visível |
| 10 | Impacto na grama | Atirar no chão | Poeira e `ImpactDirt` |
| 11 | Caixas e armas na borda | Soltar as duas caixas e morrer com arma junto à barreira | Ficam dentro do mapa |
| 12 | Bonecos | Ir até a frente da base azul | Os bonecos estão lá, virados para a base, e tomam dano |
| 13 | Mobile e distância | Atravessar o mapa no emulador Mobile | Sem travamento, e a barreira segura mesmo com streaming |

Não há Remote novo, portanto não há cenário de pedido inválido do client além do limite de altura, já validado no server (cenário 3).

## Critérios de aceite

- [ ] `Workspace.Map` existe, centrado na origem, com até 400 Parts.
- [ ] `Baseplate`, a Part de 300 x 1 x 800, a parede e o `Sandbag` solto foram removidos.
- [ ] A área jogável tem 300 x 798 studs, com o chão em `Y = 0`, e ninguém sai dela.
- [ ] O teto não é visível, e o muro e o teto param balas e fazem a granada quicar.
- [ ] A construção para em 189.
- [ ] Blocos e todas as construções podem ser colocados no terreno, inclusive sobre pisos, linhas, tufos e flores.
- [ ] Cada time nasce na própria base, com o centro a 39 studs da ponta, e usa a própria pilha.
- [ ] A linha do limite é visível, com grama além dela.
- [ ] A decoração não atrapalha tiro (fora os troncos), movimento nem visão de quem está deitado.
- [ ] Não há erros nem avisos de `[DirtPile]` no Output.
- [ ] O GDD registra o mapa, as bases e o limite de 189.
- [ ] O muro de concreto vai até 200 studs nos quatro lados, o tiro nele mostra faísca e som, e a construção encosta nele como antes.

## Checklist

### Implementação
- [ ] Cópia do place salva pelo usuário
- [x] `ReplicatedStorage.Models.Sandbag` conferido
- [x] `MaxHeight = 189` em `BlockPlacementConfig.luau`
- [x] `Grass` nos materiais de poeira em `ShotEffectConfig.luau`
- [x] Bonecos reposicionados em `TestDummyConfig.luau`
- [x] Chão, barreiras e teto em `Workspace.Map`
- [x] Spawns e marcadores nas duas bases
- [x] Baseplate e rascunhos removidos
- [x] Pisos das bases, linhas do limite e decoração
- [x] `StreamingEnabled` conferido (ligado; `Map.Barriers` com streaming `Persistent`)
- [x] `docs/game-design.md` atualizado
- [ ] Place salvo e publicado pelo usuário

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-29, só código: resultado `erro`, por 1 bug baixo e visual. Nada foi testado em jogo.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: construção até 189, margem de 12 studs do spawn, área da bandeira, muro e teto seguram a granada, arma no chão visível no piso da base (BUG-1 retestado). Falta: tiro no teto e desempenho no celular.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. Passou o que faltava: o tiro para no teto, sem impacto. O desempenho em celular real fica para o item **Teste de Performance** do backlog.

## Bugs encontrados

- [x] BUG-1 (baixa): a arma largada sobre o `BaseFloor` afunda no piso e fica quase toda escondida. O piso não colide e tem o topo em 0,2; a arma assenta em `Y = 0` (`src/server/DroppedWeapon/DroppedWeaponGround.luau`). Pela geometria, não visto em jogo. Corrigido no place (topo do piso em 0,05); correção não testada em jogo.

## Pendências e observações

- Implementação: `DeathCamServiceClientController` passou a alinhar a câmera ao spawn também no primeiro nascimento (fora do plano; o time Azul nascia olhando para a barreira).
- `ImpactDirt`, `ImpactHard` e `LevelUpSound` não foram encontrados em `ReplicatedStorage.Sounds` no playtest.
- Os bonecos de teste ficavam 1,5 stud enterrados. Corrigido em 2026-12-31 (`src/server/TestDummy/TestDummyService.luau`): o modelo era posicionado pela cabeça, e não pela raiz. Conferido em jogo: os 14 bonecos ficam com os pés no chão.
- O mapa vive só no place: mudanças nele não aparecem no git.
- Pedido posterior do usuário (2026-12-29): muro de concreto visível no limite, em `Workspace.Map.Walls` (8 studs de altura, 2 de espessura, face interna em X = ±150 e Z = ±399, `Persistent`). As quatro barreiras laterais passaram a ir de Y = 8 a 200, começando no topo do muro. `Workspace.Map` ficou com 516 Parts (172 do muro), acima do teto de 400 do critério de aceite. Não testado em jogo.
- Pedido posterior do usuário (2026-12-29): muro na altura máxima do jogo. `Workspace.Map.Walls` passou a ir de Y = 0 a 200, sem sombra, e as quatro barreiras laterais de `Map.Barriers` foram removidas (só o `Ceiling` fica). Vale no lugar das barreiras laterais descritas acima. Conferido só no editor, não testado em jogo.
- Pedido posterior do usuário (2026-12-29): muro em terra escura, lisa. As 172 peças de `Workspace.Map.Walls` passaram a `Material = Ground`, com `Panel` em 86,60,40, `Cap` em 70,48,32 e `Pillar` em 62,43,29. Vale no lugar do concreto descrito acima; o tiro nele passa a mostrar poeira e som de terra. Aplicado no editor, sem conferência visual nem teste em jogo.
- O estado do `Workspace` descrito aqui é o lido no place "War Game" em 2026-12-29; conferir antes de apagar.
- Com o mapa de 800 studs, o `StreamingEnabled` pode deixar partes distantes fora do client.
- Task do monte grande: 400 studs de comprimento por 150 de altura, em blocos de 3 studs, dá cerca de 6.700 Parts por bloco de espessura. Vai exigir outra solução técnica.
