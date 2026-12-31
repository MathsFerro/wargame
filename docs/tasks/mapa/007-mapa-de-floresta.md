# 007 - Mapa de floresta

- **Status:** Done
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
- [x] Foto do mapa no `MapConfig` (`120419583428524`)
- [x] Place salvo pelo usuário (30/12/2026)
- [ ] Place publicado pelo usuário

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
- [x] Os cenários do plano de testes passam.

## QA

- 2026-12-31 (Studio, 1 client, emulador 667x375): **passou** no que faltava. Cenário 3: 1 de terra por bloco quebrado no morro. Cenário 7: `Shift` e `W` reais em arame inimigo, 22 vira 8 e a corrida só volta depois de sair. Cenário 8: o tronco para o tiro, e a copa não. Cenário 9: o Forest saiu na votação e carregou por troca. Cenário 10: 47 quadros por segundo no emulador, com o Studio limitado a 2 núcleos; em aparelho real não foi medido.

## Bugs encontrados
- [x] (code review, 30/12/2026) Pular sem parar anulava quase toda a lentidão da água e permitia correr nela. Corrigido em `WaterService.luau` e `BlockSpaceModule.luau`: também conta como na água quem está no ar sobre ela, sem nenhum apoio entre os pés e a superfície. Testado em jogo, por script: 10 travessias (7 correndo e pulando, 2 andando e pulando, 1 andando), todas a 10 depois da entrada; a 16 na grama do canto e em cima de uma barricada, parado ou pulando. Em uma rodada anterior, as medidas do canto e da barricada saíram com o personagem abaixo do chão, sem causa achada; na repetição limpa, não aconteceu.
- Code review da correção: aprovado em 30/12/2026.
- [ ] (code review, menor) Ao levantar na margem, o server pode marcar "na água" por um instante e parar a corrida. Opcional.

## Pendências e observações
- O mapa vive só no place, fora do git.
- Conferido por script em Edit: faixas na grade, chão sem buracos, os dois lados iguais, topo em 42 studs, nenhuma árvore dentro da terra ou da água.
- O mapa foi remontado em 30/12/2026, porque o Studio fechou sem salvar. A margem dos laguinhos ficou mais próxima da altura da grama, para tirar a linha escura em volta.
- Playtests pelo Claude em 30/12/2026 (1 jogador, por script, sem teclado nem toque, com dados simulados na segunda leva):
  - Cenário 1, passou: o server carregou o `Forest`, sem avisos `[Map]` nem `[DirtMound]`.
  - Cenário 2, passou: 5 faixas de base a base (X = 12, ±70 e ±125) em 31 a 33 s, sem travar, inclusive por cima dos morros.
  - Cenário 3, passou: o bloco quebra com a pá, com 8 tiros de MP5 (10 de dano cada) e com a granada. O ganho de terra não foi visto, porque o estoque estava cheio.
  - Cenário 4, passou: 22 correndo vira 10 na água, a corrida é recusada, dá para sair andando e volta a 16.
  - Cenário 5, passou: a barricada foi construída no laguinho, e em cima dela a velocidade é 16.
  - Cenário 6, passou: quem morreu na água renasceu a 16. A água também funciona no mapa que entra por troca.
  - Cenário 7, parcial: com o atributo do arame ligado à mão, a corrida é recusada. Um arame inimigo de verdade não foi testado.
  - Cenário 8, passou por raio no client: os 44 troncos param, e as copas não colidem nem param raios. Não foi feito com tiro de arma.
  - Cenário 9, passou uma vez: apareceram 2 opções, o `Forest` venceu e foi carregado, com a foto na votação e no loading.
  - Cenário 10, não testado: no Studio do PC, 59 FPS e 70 mil triângulos em cena, o que não representa um celular.
- 667 faixas de terra e cerca de 1.300 peças de cenário: medir no celular.
