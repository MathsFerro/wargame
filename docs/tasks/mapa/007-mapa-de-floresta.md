# 007 - Mapa de floresta

- **Status:** Dev Doing
- **Criada em:** 2026-12-30
- **Release:** 1.0.0

## Descrição

### Demanda original
"Vamos criar um novo mapa, ele vai ser de floresta, vai ter alguns morros de terra (cavável) e também várias árvores (mas não muitas); Deve ter também pequenos laguinhos (poucos);"

### Regras e decisões (confirmadas pelo usuário)
- Terceiro mapa, ao lado do Trenches e do Canyon.
- Poucos morros e grandes: 3, de 30 a 45 studs de altura, com corredores de floresta entre eles.
- Laguinhos rasos, que se atravessam andando mais devagar, sem dano.
- O tronco das árvores é cobertura indestrutível; jogadores e tiros atravessam a copa.

### Escolhas iniciais, ajustáveis (não confirmadas)
- Id e nome `Forest`.
- Morro central com 42 studs de altura e um por lado com 33, em degraus de 1 bloco, sem túnel pronto.
- 44 árvores (carvalhos e pinheiros) e 4 laguinhos com 1,2 stud de profundidade.
- Na água o jogador anda a 10 e não corre, como no arame. Bonecos de teste não são afetados.
- Release 1.0.0.

## Implementação
- [x] `ServerStorage.Maps.Forest` montado no place, sem mudar os outros mapas
- [x] `Forest` em `src/shared/MapConfig.luau`
- [x] Água: `src/server/Water/WaterService.luau` e `src/shared/WaterConfig.luau`
- [x] Bloqueio da corrida em comum para arame e água (`src/shared/Modules/SprintBlockModule.luau`)
- [x] `docs/game-design.md` atualizado
- [x] `stylua`, `selene` e `rojo build`
- [x] Visual conferido no Studio
- [x] Foto do mapa no `MapConfig` (`120419583428524`); falta vê-la na votação e no loading
- [ ] Place salvo e publicado pelo usuário

## Plano de testes
| # | Cenário | Resultado esperado |
| --- | --- | --- |
| 1 | Ligar o servidor até sortear o Forest | Mapa completo, sem avisos `[Map]` nem `[DirtMound]` no console |
| 2 | Atravessar de uma base à outra pelos corredores e por cima dos morros | Nenhum ponto trava |
| 3 | Cavar, atirar e explodir os morros | Quebra em blocos de 3 studs e dá terra na pá |
| 4 | Entrar em um laguinho andando e correndo | Anda a 10 e a corrida para; ao sair, volta ao normal |
| 5 | Construir uma peça no laguinho e andar em cima dela | Constrói, e em cima dela não há lentidão |
| 6 | Morrer ou trocar de mapa dentro da água | Renasce a 16 |
| 7 | Correr em um arame inimigo | Continua como antes |
| 8 | Atirar no tronco e na copa | O tronco para o tiro; a copa não |
| 9 | Fim de partida | A votação sorteia 2 dos 3 mapas |
| 10 | Jogar no emulador Mobile | Sem travamento |

## Critérios de aceite
- [ ] O mapa está como o usuário quer.
- [ ] Os cenários do plano de testes passam.

## Bugs encontrados
- Nenhum.

## Pendências e observações
- O mapa vive só no place, fora do git.
- Conferido por script em Edit: faixas na grade, chão sem buracos, os dois lados iguais, topo em 42 studs, nenhuma árvore dentro da terra ou da água.
- O mapa foi remontado em 30/12/2026, porque o Studio fechou sem salvar. A margem dos laguinhos ficou mais próxima da altura da grama, para tirar a linha escura em volta.
- Playtest pelo Claude em 30/12/2026 (1 jogador, por script, sem teclado nem toque):
  - Cenário 1: o server sorteou e carregou o `Forest`, sem avisos `[Map]` nem `[DirtMound]`.
  - Cenário 3, só a pá: o bloco atingido some e a faixa se divide. O ganho de terra não foi visto, porque o estoque estava cheio.
  - Cenário 4: 22 correndo vira 10 na água, a corrida é recusada, dá para sair andando e volta a 16.
  - Cenário 7: com o atributo do arame ligado à mão, a corrida é recusada. Um arame inimigo de verdade não foi testado.
  - Cenários 2, 5, 6, 8, 9 e 10: não testados.
- 667 faixas de terra e cerca de 1.300 peças de cenário: medir no celular.
