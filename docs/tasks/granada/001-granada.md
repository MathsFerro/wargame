# 001 - Granada

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-28

## Descrição

### Demanda original
Pedido do usuário: "Granada (explosiva)", item do backlog (Release 1.0.0):

> **Granada:** primeiro item arremessável, que o jogador lança para causar dano em área, com um VFX de explosão low-poly visto por todos. Traz a estrutura que os outros arremessáveis reaproveitam: catálogo em config, seção **Throwables** do loadout (hoje apagada, com `Coming soon`), slot 5 da barra de itens (já reservado, tecla `5`), item na mão visto também pelos outros jogadores, toque ou clique para arremessar e trajetória decidida no server. Sem fogo amigo, como no resto do jogo, e a explosão danifica as construções. O jogador leva um só tipo de arremessável (granada, fumaça ou incendiária), escolhido no loadout, e recebe 2 unidades a cada nascimento: as usadas voltam quando ele renasce. A escolha, o arremesso, a quantidade e o dano são validados no server; o VFX roda no client, por Object Pool e leve para o Mobile. Força e arco do arremesso, se há mira de trajetória, se quica, tempo até explodir, raio, dano e queda com a distância, se paredes e blocos protegem, dano em blocos e construções, se fere o próprio dono, se o escudo absorve e o preço: a definir.

### Objetivo
Dar ao jogador uma forma de atingir inimigos atrás de cobertura e de atacar estruturas, e criar a estrutura de arremessáveis que Smoke e incendiária vão reaproveitar. Hoje só existem o slot 5 reservado e a seção `Throwables` com `Coming soon`.

### Escopo
- Catálogo de arremessáveis em config.
- Seção `Throwables` do loadout.
- Slot 5 da barra de itens (tecla `5`), com a quantidade.
- Granada na mão, visível para os outros jogadores.
- Linha de trajetória, arremesso, voo e explosão.
- Dano em personagens, blocos, construções, caixas e arame farpado.
- VFX low-poly e som da explosão.

### Fora de escopo
- Granada de fumaça e incendiária.
- Moedas, compra e desbloqueio por nível ou Robux.
- Pegar granadas no chão.
- Aviso de granada inimiga.

### Regras e decisões

Valores iniciais, em config.

**Arremesso**
- Arco com quique, explode 1,5 s após o arremesso, alcance de cerca de 60 studs.
- Linha pontilhada sempre que a granada está na mão, até o primeiro impacto. Toque ou clique arremessa.
- 2 unidades por nascimento, repostas só ao renascer.
- Saque de 0,25 s e 1 s entre arremessos.
- Depois de arremessar, volta para o item anterior.
- A granada quica em cenário, blocos, construções e caixas, e atravessa personagens e arame farpado.

**Dano em personagens** (vida 100, escudo até 50)
- 100 até 4,6 studs do centro, caindo em linha reta até 30 aos 16,1 studs (raio da explosão).
- Cobertura que tape o corpo todo (bloco, construção ou cenário) anula o dano. Caixas, personagens e arame não protegem.
- Fere o próprio dono com dano total. Aliados não sofrem dano.
- O escudo absorve primeiro. A proteção ao nascer barra o dano, e arremessar cancela a própria.
- Morrer pela própria granada conta só a morte, sem kill nem linha no killfeed.

**Mundo**
- Blocos de terra a até 6,9 studs quebram, sem dar terra.
- Construções dos dois times levam 150 no raio inteiro (16,1 studs), mesmo atrás de cobertura: 3 granadas para a parede e 2 para a rampa. A barricada (1200 de vida) tem dano próprio de explosão, 600, e cai com 2. Destruir a própria devolve 50% do custo.
- Caixas médica e de Shields inimigas, sem cobertura, são destruídas na hora. Arame farpado inimigo no raio também. As caixas e o arame do próprio time ficam intactos.
- A pilha de terra é indestrutível.

**Loadout e barra**
- Granada liberada e já marcada. Preço: a definir, com o sistema de moedas.
- Sem unidades, o slot fica apagado com `0`, o scroll o pula e tocar nele ou na tecla `5` mostra `You're out of grenades`.

**Eliminação e retorno**
- `Grenade` no killfeed (texto, sem imagem), +50 pontos, assistência normal e sem headshot. A kill conta nas estatísticas por arma.
- A câmera de morte destaca quem arremessou.
- Número de dano por alvo, um só marcador de acerto e som por explosão, e arco de dano apontando para a explosão.

**Casos de borda**
- Dono morre com a granada no ar: ela explode e a kill conta.
- Dono troca de time: ela segue valendo pelo time do arremesso.
- Dono sai do servidor: a granada some.

**Ações e visual**
- Arremessar interrompe a corrida e a mira. Os menus que bloqueiam o gadget bloqueiam a granada.
- Sem tremor de câmera. No gráfico `Low` saem a fumaça e os pedacinhos; o clarão e a linha continuam.

## Plano de execução

1. Criar o catálogo e a trajetória, usada pela linha, pelo projétil visual e pelo server (`src/shared/ThrowableConfig.luau`, `src/shared/Modules/ThrowableTrajectoryModule.luau`).
2. Adicionar o slot `Throwable` ao loadout e ativar a seção, com o server recusando item inexistente ou bloqueado (`src/shared/LoadoutConfig.luau`, `src/server/Loadout/LoadoutService.luau`, `src/server/Loadout/LoadoutController.server.luau`, `src/client/Loadout/`).
3. Criar o item na mão e o slot 5, com quantidade, tecla `5` e scroll (`src/shared/ViewModelConfig.luau`, `src/shared/HeldPoseConfig.luau`, `src/shared/InventoryConfig.luau`, `src/server/Equipment/StarterToolService.luau`, `src/client/Inventory/`).
4. Criar o service e o controller do arremesso, que validam jogador vivo, item na mão, saque, intervalo, quantidade, origem e direção (inclusive `NaN` e infinito) e limitam a frequência dos pedidos, simulam o voo e decidem a explosão (`src/server/Throwable/`, `src/server/init.server.luau`).
5. Declarar os Remotes do pedido de arremesso, do voo, da explosão e da quantidade (`default.project.json`).
6. Aplicar o dano, calculando a cobertura antes de danificar estruturas, para a parede quebrada não deixar de proteger na mesma explosão. Reutilizar `CharacterDamageModule`, `DestructibleBlockService` e `DeployableBoxService`, que precisa aceitar o time do arremesso (`src/server/Throwable/`, `src/server/DeployableBox/DeployableBoxService.luau`).
7. Ligar o retorno do combate: posição da explosão no arco de dano, um marcador e som por explosão, killfeed, estatísticas, câmera de morte e interrupção da corrida (`src/server/CombatFeedback/CombatFeedbackService.luau`, `src/client/Weapon/WeaponServiceClientController.client.luau`, `src/shared/KillFeedConfig.luau`, `src/server/Sprint/SprintService.luau`).
8. Criar no client a entrada, a linha de trajetória, o projétil e a explosão low-poly, com `ObjectPoolModule` (`src/client/Throwable/`).
9. Agrupar o aviso dos blocos quebrados por uma explosão e limitar os pedacinhos (`src/server/DestructibleBlock/`, `src/client/DestructibleBlock/`).
10. Atualizar o GDD: arremessáveis, loadout, troca de item, escudo, construções, arame farpado e caixas (`docs/game-design.md`).

**No Studio:** adicionar o som `ReplicatedStorage.Sounds.ExplosionSound`.

## Plano de testes

Testar no Studio com 2 ou mais jogadores e os bonecos de teste.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Escolher a granada, dar `Deploy`, sacar pelo slot 5 e arremessar | Linha visível, granada segue o arco, explode em 1,5 s e o slot mostra 1 |
| 2 | Queda do dano | Explodir no centro, no meio e na borda, com e sem escudo | Dano de 100 a 30 conforme a distância, com o escudo absorvendo primeiro |
| 3 | Cobertura | Ficar atrás de parede, bloco e barricada, em pé e agachado | Corpo todo tapado não toma dano |
| 4 | Dono e aliados | Explodir perto de si e de um aliado | Dono toma dano total, aliado não toma; morte própria sem kill nem killfeed |
| 5 | Proteção ao nascer | Arremessar protegido e atingir um inimigo protegido | A de quem arremessa é cancelada; a do alvo barra o dano |
| 6 | Estruturas | Explodir blocos, cada construção, caixas e arame dos dois times | Valores das regras; caixas e arame do próprio time ficam intactos |
| 7 | Granada no ar | Morrer, trocar de time e sair com a granada no ar | Comportamento dos casos de borda |
| 8 | Sem unidades | Usar as 2, rolar o scroll, tocar no slot 5 e renascer | Slot com `0`, scroll pula, aviso aparece e volta com 2 |
| 9 | Celular e gráficos | Jogar em 667x375, em `High` e `Low` | Controles cabem, linha e clarão visíveis nos dois |
| 10 | Desempenho | Explodir várias granadas seguidas no monte de terra | Sem travamento perceptível |
| 11 | Pedido inválido do client | Pedir arremesso sem unidade, sem o item, morto, fora do intervalo e com direção inválida | O server recusa, sem erro no Output |

## Critérios de aceite

- [ ] A granada é escolhida no loadout e aparece no slot 5 com 2 unidades, repostas só ao renascer.
- [ ] A linha vai até o primeiro impacto e a granada a segue.
- [ ] Explode em 1,5 s, na mesma posição e com o mesmo efeito para todos.
- [ ] Dano, cobertura, blocos, construções, caixas e arame seguem os valores das regras.
- [ ] Aliados nunca sofrem dano, e o dono sofre dano total.
- [ ] Kill, assistência, pontos, killfeed e câmera de morte funcionam.
- [ ] O server recusa arremesso sem unidade, sem o item, morto, fora do intervalo ou com direção inválida.
- [ ] Não há erros no Output nem travamento perceptível no celular.

## Checklist

### Implementação
- [x] Catálogo e módulo de trajetória
- [x] Slot `Throwable` no loadout
- [x] Item na mão e slot 5
- [x] Service e controller do arremesso
- [x] Remotes
- [x] Dano em personagens, blocos, construções, caixas e arame
- [x] Retorno do combate, killfeed, estatísticas e corrida
- [x] Linha, projétil e explosão no client
- [x] Aviso de blocos agrupado e limite de pedacinhos
- [x] GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: dano por distância, cobertura, dano próprio, escudo, construções, arame, caixa inimiga destruída, quique no muro e no teto, 2 unidades e aviso sem unidades. Falta: aliado e alvo protegido na explosão, granada no ar com morte, troca ou saída do dono, e o som, que não existe no place.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: aliado ileso, dono e inimigo feridos; com o dono morto explode e a kill conta; com o dono em outro time vale o time do arremesso, sem kill de quem virou aliado. Ainda falta: alvo protegido e o som, que não existe no place.
- 2026-12-30, Studio (2 clients locais): resultado **incompleto**. Passou também: o alvo com a proteção ao nascer sai ileso, e sem ela é ferido. Falta só o som: `ReplicatedStorage.Sounds.ExplosionSound` não existe no place.

- **2027-01-01, código e Studio:** **passou, sem bugs**. Conferidos: 150 por explosão em porta, janela, rampa e chão e 600 na barricada, uma vez cada; a granada passa pelo vão da janela; o arame do próprio time fica intacto. Falta só o som: `ExplosionSound` não existe no place. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- O arame farpado e a barricada estão sem commit e mexem em arquivos em comum; recomendado validar e commitar antes de implementar.
- Falta o som `ReplicatedStorage.Sounds.ExplosionSound` no Studio.
- Bloco quebrado só volta no reinício da partida, que ainda não existe: granadas podem desgastar o monte central.
- Preço da granada: a definir.
