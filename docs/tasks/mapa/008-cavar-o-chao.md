# 008 - Cavar o chão até a bedrock

- **Status:** Test Pending (code)
- **Criada em:** 2027-01-01
- **Novidade para o jogador:** "Dig 10 blocks deep into the ground on every map"

## Descrição

### Demanda original
"Deve ser possível cavar até uns 10 blocos para baixo em todo o terreno do mapa, colocar um bloco escuro como se fosse a bedrock quando chegar no limite (acha que ficaria muito pesado?), só não deve ser possível cavar onde os jogadores spawnam."

### Objetivo
Deixar os jogadores fazerem túneis e buracos em qualquer parte do mapa, nos três mapas.

### Escopo
- Chão cavável até 10 blocos (30 studs) abaixo de `Y = 0`, nos três mapas.
- Bedrock: camada escura e indestrutível no fundo.
- Áreas protegidas: spawn, uma pequena área em volta da bandeira e os laguinhos.
- Construir dentro dos buracos, para dar para sair com rampa ou escada.
- Bots evitam os buracos.

### Fora de escopo
- Mudar o monte, as trincheiras, as encostas, os morros e as colinas.
- Bots cavando ou construindo para sair de buracos.
- Tirar o dano dos tiros na terra do resto do mapa (item 9 de `docs/refinar.md`).

### Regras e decisões
Confirmadas com o usuário:
- **Profundidade:** 10 blocos.
- **Protegido, sem cavar em nenhuma profundidade:** a área do spawn, uma pequena área da bandeira e o que fica embaixo dos laguinhos.
- **O que abre buraco no chão:** só a pá e a granada. A granada abre pouco. Tiros não danificam o chão.
- **Terra:** cavar o chão com a pá dá terra, como no resto do mapa (2 com o passe de terra em dobro).
- **Bots:** evitam os buracos. Os que caírem e ficarem presos seguem a regra atual de bot preso.

Valores iniciais propostos (em `src/shared/`, ajustáveis após teste):
- **Área do spawn:** o piso de spawn, 300 studs de largura, alinhado para fora à grade de 3 studs.
- **Área da bandeira:** 15 x 15 studs em volta do `FlagMarker` (a zona de captura, de 12 x 12, arredondada para blocos inteiros).
- **Laguinhos:** o contorno da água e da margem, mais 1 bloco.
- **Granada no chão:** raio de blocos de 4,5 studs (cerca de 5 blocos, 1 de fundo). No resto da terra continua 8,3.

Seguem as regras atuais:
- Bloco sem apoio continua flutuando, assim como as coberturas fixas.
- O chão volta inteiro no fim da partida.
- Cada bloco cavado conta em `Blocks Destroyed`.
- A camada de cima continua com o visual de grama (ou o do piso que está lá).

## Plano de execução

O chão usa as faixas que já existem (`DirtMoundStrip`): poucas peças grandes, recortadas só onde cavam. Estimativa: cerca de 1.200 peças a mais por mapa, com faixas de até 48 x 48 studs (ficaram maiores, ver Pendências e observações).

1. Config do chão: profundidade, tamanho da faixa, cores, margens das áreas protegidas e raio da granada no chão (`src/shared/BlockConfig.luau`, `src/shared/ThrowableConfig.luau`).
2. Gerar as faixas do chão e a bedrock por código ao carregar o mapa, com as áreas protegidas como terra fixa, e restaurar no fim da partida (`src/server/DestructibleBlock/`, `src/server/Map/MapService.luau`, `src/server/Match/MatchService.luau`).
3. Aceitar faixas e blocos abaixo de `Y = 0`: recorte, grade e limites (`DirtMoundService.luau`, `BlockGridModule.luau`).
4. Tiros não recortam o chão, no server e na previsão do client (`src/server/Weapon/ShotResolver.luau`, `src/shared/Modules/ShotRayModule.luau`).
5. Granada com raio menor no chão (`src/server/Throwable/ExplosionResolver.luau`).
6. Construção, escada, caixas e armas no chão funcionando abaixo de `Y = 0` (`BlockPlacementModule.luau`, `LadderSnapModule.luau`).
7. Bots tratam o buraco como lugar a evitar (`src/server/Bot/`, `src/shared/BotNavigationConfig.luau`).
8. Ao carregar o mapa, por código: trocar o `Ground` maciço, descer o fundo da ilha para baixo da bedrock, fechar as laterais e estender as barreiras (`DirtFloorBuilder.luau`).
9. Atualizar o GDD (Terreno e escavação, Mapa, Arremessáveis, Construção).

Sem Remotes novos e sem dados salvos novos. Pá e granada já são decididas no server.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Cavar o chão com a pá até o fundo, nos três mapas | 10 blocos, terra entra no estoque, bedrock não quebra |
| 2 | Áreas protegidas | Pá e granada no spawn, na bandeira e nos laguinhos, e por um túnel ao lado | Nada quebra em nenhuma profundidade |
| 3 | Granada | Jogar no chão plano e no monte | Cratera pequena no chão; no monte, como antes |
| 4 | Tiros | Atirar no chão | Só o impacto, sem quebrar |
| 5 | Sair do buraco | Construir rampa e escada lá dentro | Constrói e dá para subir |
| 6 | Bots | Cavar nas rotas deles | Desviam; quem cai e fica preso volta à base |
| 7 | Fim de partida | Cavar, terminar a partida e trocar de mapa | O chão volta inteiro |
| 8 | Bordas | Cavar junto da barreira | Sem vazio visível nem queda para fora |
| 9 | Peso | Várias granadas e muita escavação, em celular | Sem queda perceptível de FPS |

## Critérios de aceite

- [ ] Dá para cavar 10 blocos para baixo em qualquer ponto não protegido do chão, nos três mapas.
- [ ] A bedrock aparece no fundo e não quebra.
- [ ] Spawn, área da bandeira e laguinhos não podem ser cavados.
- [ ] Só pá e granada abrem o chão, e a granada abre pouco.
- [ ] Cavar o chão dá terra.
- [ ] Bots não se acumulam presos em buracos.
- [ ] O chão volta inteiro na partida seguinte.

## Checklist

### Implementação
- [x] Config do chão
- [x] Geração das faixas e da bedrock
- [x] Recorte abaixo de `Y = 0`
- [x] Tiros não recortam o chão
- [x] Granada com raio menor no chão
- [x] Construção, escada, caixas e armas abaixo de `Y = 0`
- [x] Bots evitam buracos
- [x] Ajustes da ilha e das barreiras
- [x] GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Tufos, flores, pedras e árvores soltas somem quando cavam embaixo (confirmado com o usuário) e voltam no fim da partida. Trilhas e morrinhos, citados no GDD, não existem mais nos mapas.
- O chão, a ilha e as barreiras são ajustados por código ao carregar o mapa: nada muda no place.
- As faixas ficaram com até 96 x 96 studs: 1.120 peças a mais no Trenches e no Canyon e 2.080 no Forest.
- Feito junto com `mapa/009` (Bridge), que usa o mesmo `DirtFloorBuilder`.
- Montagem conferida por cálculo nos quatro mapas, no Studio: 100% do chão coberto, sem sobreposição. Falta o playtest.
- Tiros: a regra atual de `ShotResolver.luau` já impede que danifiquem qualquer terra, inclusive o chão, então não foi preciso uma regra só para ele.
- `stylua`: limpo nos arquivos desta task. `ShotRayModule.luau` está fora do formato por outra mudança em andamento.
- Testado em jogo até agora, só no Bridge e em parte: o chão carrega, a pá abre buracos nas duas primeiras camadas, com contorno, e as marcas dos bots são criadas. Faltam: chegar à bedrock, áreas protegidas, granada, tiro, construir no buraco, bots, restauração no fim da partida, os outros três mapas e o peso no celular.
- O peso em celular só se confirma medindo.
