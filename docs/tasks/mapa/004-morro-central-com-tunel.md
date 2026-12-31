# 004 - Morro central com túnel

- **Status:** Done
- **Criada em:** 2026-12-29
- **Release:** 1.0.0

> Substituída pela [005](005-mapa-de-trincheiras.md): o morro com túnel saiu do place.

## Descrição

### Demanda original
"Vamos reformular esse mapa pra ser nessa estrutura: um túnel centralizado no meio no tamanho de 30x20, vai ter terras para cavar até do outro lado, e também para os lados; um terreno inclinado dessa forma igual na imagem."

Substitui o monte reto da [002](002-monte-central-escavavel.md) e os túneis da [003](003-tuneis-no-monte.md).

### Regras e decisões (confirmadas pelo usuário)
- Morro com o túnel no nível do chão, 36 studs de altura.
- Rampa lisa e não cavável.
- Só a boca do túnel; o resto é terra, com 90 studs entre uma boca e a outra.
- Terra cavável para os lados: 45 studs de cada lado do túnel.
- Dá para passar por cima do morro.
- Boca de 30 x 21 (20 não fecha na grade de 3).

### Escolhas iniciais, ajustáveis
- Rampas de 90 studs de comprimento (cerca de 22 graus) e topo de 90.
- Vala de 30 de largura em cada rampa, até a boca.
- Blocos colocados na rampa encaixam meio enterrados.

## Implementação
- [x] Miolo (55 faixas) e `Workspace.Map.Hill` montados no place; o monte antigo está em `ServerStorage.DirtMoundBackup`
- [x] Túneis antigos removidos do código e da config
- [x] `SlopeModule`: construção, levantar do agachado e caixas usam a superfície real da rampa
- [x] `docs/game-design.md` atualizado
- [x] `stylua`, `selene` e `rojo build`
- [ ] Place salvo e publicado pelo usuário

## Plano de testes
| # | Cenário | Resultado esperado |
| --- | --- | --- |
| 1 | Subir as rampas e atravessar por cima | Sem travar na emenda da rampa com o chão e o topo |
| 2 | Cavar de uma boca à outra e para os lados | Atravessa; a terra acaba na parede mais escura, a 45 studs de cada lado |
| 3 | Construir bloco, parede, rampa, barricada e arame na encosta | Fantasma encaixa na encosta; nada é recusado no ar sobre a rampa |
| 4 | Agachar e levantar na rampa; soltar caixa na rampa | Levanta; a caixa assenta na encosta |
| 5 | Granada e tiro na rampa | Poeira de terra, sem quebrar; a granada quica |
| 6 | Reiniciar a partida | Miolo volta inteiro |

## Critérios de aceite
- [ ] O formato está como o usuário pediu.
- [ ] Os cenários do plano de testes passam.

## QA

- 2026-12-31: encerrada como **substituída** pela [005](005-mapa-de-trincheiras.md), com a aprovação do usuário. Não teve teste próprio no Studio; o que vale hoje foi testado na task que a substituiu.

## Bugs encontrados
- Nenhum.

## Pendências e observações
- Conferido no Studio: visual, células válidas na encosta, levantar e apoio de caixa na rampa. Não testado: jogar com personagem (subir, cavar, construir).
- A moldura e o morro vivem só no place, fora do git.
- Nenhum `FlagMarker` existe no place (anterior a esta task): as bandeiras não são criadas.
