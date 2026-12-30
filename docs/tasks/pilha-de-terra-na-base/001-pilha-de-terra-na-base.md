# 001 - Pilha de terra na base

- **Status:** Cancelada (feature removida em 2026-12-29, fora do quadro kanban)
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

O usuário pediu: "Pilha de terra na base". Linha do `docs/backlog.md` (Release 1.0.0):

> **Pilha de terra na base:** cada base tem um monte de terra que nunca acaba, onde o jogador cava com a pá para reabastecer o estoque de blocos, sem depender da terra que sobra no mapa. Cada golpe de pá na pilha dá +1 de terra, no alcance e na cadência atuais da pá, até o máximo carregado; a pilha não perde vida nem quebra, e os tiros não dão terra. Golpe, alcance e estoque são validados no server. Se o time inimigo também pode usar a pilha, o visual e o tamanho dela, o efeito e o som a cada golpe e se os golpes contam nas estatísticas: a definir.

Sobre o que o jogador percebe a cada golpe, o usuário respondeu:

> Pedacinhos de terra, som de terra ouvidos por quem está perto; A pilha tem animação de spring quando toma o hit; roda apenas no client do jogador que está batendo nela; Também deve subir um +1 no canto inferior esquerdo, onde também você deve adicionar uma UI bem pequena e clean mostrando o bloco de terra e a quantidade; Toda vez que adicionar +1 bloco de terra, o número sobe e faz uma animaçãozinha, quando gasta com algo ele faz uma animação e pisca vermelho

### Objetivo

Dar a cada time uma fonte de terra na própria base, que nunca acaba, para o jogador não depender da terra que sobra no mapa, e deixar claro na tela quanto ele tem, ganha e gasta.

### Escopo

- Uma pilha de terra por base, criada por código sobre um marcador posicionado no Studio.
- Golpe de pá na pilha do próprio time dá +1 de terra, com contorno de mira.
- Reação ao golpe: mola na pilha, pedacinhos de terra e som de terra.
- Contador de terra no canto inferior esquerdo (cubo de terra, `atual/máximo` e `+1`), com animação no ganho e no gasto.
- Máximo carregado de 30 para 60, a pedido do usuário. A quantidade ao nascer não muda.
- Atualização do GDD com a pilha, o contador e a nova regra de coleta.

### Fora de escopo

- Martelo de construção e construções.
- Mapa e monte central.
- Vida ou dano na pilha e uso pelo time inimigo.
- Estatísticas, moedas e sons novos.
- Qualquer mudança nas alterações de construção não commitadas do repositório.

### Regras e decisões

**Confirmadas com o usuário**

- Só o próprio time cava a pilha.
- A pilha é criada por código sobre um marcador que o usuário posiciona em cada base.
- A cada golpe saem pedacinhos de terra, e quem está perto ouve o som de terra.
- A pilha balança com mola, só no client de quem está batendo nela.
- O contador é limpo, mostra o bloco de terra e a quantidade, e um `+1` sobe junto dele. A pedido do usuário, ficou maior (cerca de 112x40 px) e mostra `atual/máximo` (ex.: `30/60`), com o máximo enviado pelo server.
- O máximo carregado é 60.
- O número anima ao ganhar terra; ao gastar, anima e pisca vermelho.
- No toque, o contador fica no canto inferior esquerdo, fora do círculo do analógico de movimento, sem cobri-lo nem capturar toques.
- O contador reage a qualquer ganho (inclusive quebrar blocos fora da pilha) e a qualquer gasto. O reset do estoque ao renascer não anima.
- O contador aparece com o jogador vivo, com qualquer item. Fica oculto antes do primeiro spawn, com o jogador morto e na tela de loadout. O número do slot 6 da barra de itens continua.
- Golpes na pilha não contam nas estatísticas.
- Com o estoque cheio, o golpe tem o mesmo efeito visual e sonoro, sem `+1`.
- `docs/refs/ui-guide.md` não existe (usuário avisado): o contador segue o padrão das UIs atuais, com animações pelo `SpringModule`.

**Ícone (pedido do usuário depois da primeira entrega)**

- Um ícone de pá sobre a pilha do próprio time sinaliza onde dá para pegar terra (`src/client/DirtPile/DirtPileIcon.luau`, valores em `DirtPileConfig.Icon`). Paredes e blocos o escondem. Sem code review. No Studio, só foi conferido que ele aparece sobre a pilha do próprio time (time Blue).

**Golpe**

- Cada golpe aceito dá +1 de terra, até o máximo carregado (o valor vigente em `BlockPlacementConfig.CarryLimit`).
- Valem o alcance, a cadência e o saque atuais da pá (`src/shared/ShovelConfig.luau`).
- A pilha não perde vida nem quebra. Os tiros param nela, com poeira e som de impacto na terra, e não dão terra.
- Cavar a pilha interrompe a corrida, como todo golpe, e não cancela a proteção ao nascer.
- A pilha do inimigo não ganha contorno, não reage com mola, não solta pedacinhos e não dá terra.
- A mola toca na hora no client de quem bate, sem esperar o server. Pedacinhos e som de quebra de terra só saem com o golpe aceito pelo server.
- Os pedacinhos são vistos por todos, como na quebra de bloco, e somem no gráfico `Low`.
- O som de terra vem de `ReplicatedStorage.Sounds.Dirt`, com as mesmas distâncias da quebra de bloco.

**Marcador (montado pelo usuário no Studio)**

- Uma `Part` ancorada por base, chamada `DirtPileMarker`, com a tag `DirtPileMarker`.
- Atributo `Team` (texto): `Blue` ou `Red`.
- O centro da face de baixo do marcador é o centro da base da pilha. O server esconde o marcador e tira dele a colisão e o raycast.
- Posição: o centro do marcador fica entre 4 e 6 studs da borda do `SpawnLocation`, na horizontal, dentro da margem de 12 studs sem construção. Assim a pilha não cobre o spawn e não dá para colocar blocos em cima nem em volta.

**Pilha (visual provisório)**

- Montinho de cerca de 6x3x6 studs, em poucas `Parts` ancoradas de material `Ground`, na cor da terra.
- As peças levam a tag `DirtPile` e **não** levam `DestructibleBlock`.

**Contador no celular (667x375)**

- Com cerca de 112x40 px (valor inicial), não cabe entre o círculo do analógico e a barra de itens em 667x375: fica no canto inferior esquerdo, logo acima da barra de vida (que já está acima do analógico). O `+1` sobe acima dele.
- Em celular com pelo menos cerca de 790 px de largura, fica entre o analógico e a barra de itens, rente à base.
- Com mouse e teclado fica acima da barra de vida; no tablet por toque, no canto inferior esquerdo, abaixo do analógico.
- Posição e tamanho ficam em config e precisam ser ajustados no Studio, inclusive em tablet.

## Plano de execução

1. Criar a config com as tags, o atributo de time, o tamanho e a cor da pilha, a terra por golpe (1) e os valores da mola (`src/shared/DirtPileConfig.luau`).
2. Criar uma pilha por marcador no server, avisando no Output se faltar marcador ou `Team`, e iniciar antes do `TeamService` (`src/server/DirtPile/DirtPileFactory.luau`, `src/server/init.server.luau`).
3. Criar a regra no server: conferir se a pilha é do time do jogador e somar com `BlockInventoryService.add` (`src/server/DirtPile/DirtPileService.luau`).
4. Adicionar em `ShovelService.hit` o caminho para peça com a tag `DirtPile`, conferindo ponto, alcance, visão (vale qualquer peça da mesma pilha) e cadência, sem passar pelo dano de bloco (`src/server/Shovel/ShovelService.luau`).
5. Criar o `UnreliableRemoteEvent` `DirtPileDug`, só do server para o client, disparado a cada golpe aceito (`default.project.json`, `src/server/DirtPile/DirtPileController.server.luau`).
6. Incluir no contorno de mira a pilha do próprio time, contornando o montinho inteiro (`src/client/Shovel/ShovelTargeting.luau`, `src/client/Shovel/ShovelTargetHighlight.luau`).
7. Criar a mola local, disparada no golpe e liberada ao terminar (`src/client/DirtPile/DirtPileReaction.luau`, `src/client/Shovel/ShovelServiceClientController.client.luau`).
8. Reaproveitar os pedacinhos do `BlockPop` (expondo-os sem a cópia que encolhe) e o `BlockBreakSound` ao receber `DirtPileDug` (`src/client/DirtPile/DirtPileServiceClient.luau`, `src/client/DirtPile/DirtPileServiceClientController.client.luau`, `src/client/DestructibleBlock/BlockPop.luau`).
9. Informar em `BlockCountChanged` se a mudança é o reset do nascimento (`src/server/BlockPlacement/BlockInventoryService.luau`, `src/server/BlockPlacement/BlockPlacementController.server.luau`, `src/client/BlockPlacement/BlockPlacementServiceClient.luau`).
10. Criar o contador em tela própria, com cubo de terra, número, `+N`, pulso no ganho e vermelho no gasto, sem capturar toques (`src/client/DirtCounter/DirtCounterHud.luau`, `src/client/DirtCounter/DirtCounterServiceClientController.client.luau`, `src/shared/DirtCounterConfig.luau`).
11. Registrar no GDD a pilha, o contador e a nova regra de coleta (`docs/game-design.md`).

**Remotes e dados:** um Remote novo (`DirtPileDug`), sem pedido vindo do client. O golpe usa o `ShovelHit` já existente. Nada é salvo no `DataService`.

**Validações no server:** pá na mão e sacada, jogador vivo, time igual ao da pilha, ponto sobre a peça, alcance, visão, cadência e limite do estoque.

**Ação no Studio (usuário)**

- Reiniciar o `rojo serve`, por causa do Remote novo em `default.project.json`.
- Montar um `DirtPileMarker` por base, como descrito em Regras e decisões.
- Conferir se há sons em `ReplicatedStorage.Sounds.Dirt`.

**Atenção na implementação:** há trabalho de construção não commitado que toca `BlockPlacementController`, `BlockPlacementServiceClient` e `default.project.json`. Reler esses arquivos antes de editar e só acrescentar o necessário.

## Plano de testes

O nascimento enche o estoque, então é preciso gastar terra antes de testar o ganho.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Gastar 3 blocos e golpear a pilha do time 3 vezes | +1 por golpe, mola, pedacinhos, som e `+1` no contador |
| 2 | Estoque cheio | Golpear a pilha com o máximo carregado | Efeitos sem `+1`, número igual |
| 3 | Pilha inimiga | Golpear a pilha da outra base | Sem contorno, mola, pedacinhos ou terra |
| 4 | Tiros | Atirar na pilha | Poeira e som de impacto; a pilha não quebra e não dá terra |
| 5 | Gasto | Colocar um bloco | O contador anima e pisca vermelho |
| 6 | Reset | Gastar, morrer e renascer | Volta ao valor inicial sem animar; oculto enquanto morto |
| 7 | Dois clients | Um cava; o outro observa de perto e de longe | O outro vê os pedacinhos e ouve o som só de perto; não vê a mola |
| 8 | Construção | Tentar colocar blocos sobre a pilha e em volta dela | Não permite |
| 9 | Mobile | Emulador em 667x375 e em tablet, com toque e com mouse | O contador não cobre analógico, barra de itens nem botões; o toque passa por ele |
| 10 | Pedido inválido | Disparar `ShovelHit` pelo client de longe, sem a pá, rápido demais e na pilha inimiga | O server recusa, sem dar terra |
| 11 | Gráfico `Low` | Golpear a pilha com `Quality` em `Low` | Sem pedacinhos; som, mola e contador continuam |
| 12 | Regressão | Quebrar um bloco de terra com a pá e outro com tiros | Blocos quebram como antes; o da pá soma +1 e anima o contador |
| 13 | Marcador ausente | Iniciar sem um marcador ou sem o atributo `Team` | Aviso no Output e o jogo segue |

## Critérios de aceite

- [ ] Cada base com marcador tem uma pilha, que nunca quebra.
- [ ] Cada golpe aceito na pilha do próprio time dá +1, até o máximo carregado.
- [ ] O inimigo e os tiros não tiram terra da pilha.
- [ ] Time, alcance, visão, cadência e estoque são validados no server.
- [ ] A mola aparece só para quem bate; os pedacinhos, para todos; o som, para quem está perto.
- [ ] O contador mostra a quantidade certa, anima no ganho, pisca vermelho no gasto e não anima no nascimento.
- [ ] No celular, o contador não cobre o analógico, a barra de itens nem os botões, e não captura toques.
- [ ] `stylua`, `selene` e o build do Rojo passam sem problemas novos.

## Checklist

### Implementação
- [x] 1. `DirtPileConfig`
- [x] 2. Criação das pilhas sobre os marcadores
- [x] 3. `DirtPileService`
- [x] 4. Golpe na pilha no `ShovelService`
- [x] 5. Remote `DirtPileDug`
- [x] 6. Contorno de mira na pilha do próprio time
- [x] 7. Mola local
- [x] 8. Pedacinhos e som
- [x] 9. Reset do nascimento em `BlockCountChanged`
- [x] 10. Contador de terra
- [x] 11. GDD atualizado

### Verificação
- [ ] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-26 (só código): incompleto, sem bugs encontrados. Nada testado no Studio e `stylua` não instalado. O contador maior, o formato atual/máximo e o máximo de 60 vieram depois e não passaram por QA nem code review.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- O repositório tem trabalho de construção incompleto: `src/server/Construction/ConstructionService.luau` chama `DestructibleBlockService.observeDestroyed`, que não existia no momento da análise. Não faz parte desta task.
- A pilha soma pelo `BlockInventoryService`, então funciona com qualquer máximo carregado.
- O mapa não é sincronizado pelo Rojo: sem os marcadores no Studio, não há pilha.
- A posição e o tamanho do contador no toque são provisórios até o ajuste no Studio.
