# 001 - Granada de fumaça (Smoke)

- **Status:** Done
- **Criada em:** 2026-12-28
- **Release:** 1.0.0
- **Depende de:** [granada/001](../granada/001-granada.md) em **Done** e commitada

## Descrição

### Demanda original

> **Granada de fumaça (Smoke):** arremessável que solta uma nuvem de fumaça que tampa a visão de quem está fora e dentro dela, na cor do time de quem a lançou (azul ou red), sem causar dano. A fumaça é vista por todos e precisa tampar a visão da mesma forma em qualquer aparelho, inclusive no gráfico **Low**, para não dar vantagem a ninguém, sendo leve o bastante para várias nuvens ao mesmo tempo no Mobile. A nuvem é criada no ponto decidido pelo server e desenhada no client. Depende da estrutura de arremessáveis do item **Granada**. Duração, tamanho, quando a fumaça abre (tempo ou impacto), o que ela esconde da interface (marcadores de aliados, número de dano, highlight da câmera de morte) e o preço: a definir.

### Objetivo

Dar ao jogador um arremessável sem dano que corta a visão, para avançar ou fugir, como segundo item da estrutura de arremessáveis criada pela task da Granada.

### Escopo

- Smoke no catálogo de arremessáveis, escolhida na seção `Throwables` e usada no slot 5.
- Generalizar a estrutura da Granada para um arremessável que não explode.
- Item na mão, nuvem na cor do time, cobertura de visão e ajustes na interface.

### Fora de escopo

- Criar outra estrutura de arremessáveis: arremesso, trajetória, linha, unidades e slot 5 são os da Granada.
- Mudar o comportamento da Granada.
- Granada incendiária.
- Força de arremesso variável.
- Moedas, preço e compra.
- Estatísticas, pontos e killfeed (a fumaça não causa dano).
- Recorte da nuvem por paredes: a nuvem é uma esfera e pode aparecer do outro lado de uma parede.

### Regras e decisões

**Confirmadas pelo usuário**

- A fumaça espera a Granada ser validada e commitada, e reaproveita a estrutura dela.
- Arremesso igual ao da Granada: mesmo arco, linha pontilhada até o primeiro impacto, abre 1,5 s após o arremesso.
- Com a câmera dentro da nuvem, a tela fica quase toda coberta na cor do time, só com o HUD por cima. Somem tudo do mundo, inclusive o losango dos aliados e o highlight do eliminador.
- Com a câmera fora, olhando através da nuvem:

| Elemento | Atrás da nuvem |
| --- | --- |
| Número de dano | some |
| Contorno do aliado | some |
| Ícones, barra e anel das caixas e da pilha de terra | somem |
| Losango do aliado | continua visível (já atravessa paredes) |
| Highlight do eliminador | continua visível (já atravessa paredes) |

- Marcador e som de acerto não mudam, pois não dependem de visão.

**Comportamento comum do arremesso (regra da Granada)**

- Toque ou clique arremessa, com cerca de 60 studs de alcance; a granada quica em cenário, blocos, construções e caixas e atravessa personagens e arame farpado.
- 2 unidades por nascimento, repostas só ao renascer. Saque de 0,25 s e 1 s entre arremessos.
- Depois de arremessar, volta ao item anterior (ou à primária, se ele não puder ser sacado).
- Arremessar interrompe a corrida e a mira e **cancela a proteção ao nascer**. Os menus que bloqueiam o gadget bloqueiam o arremesso.
- Sem unidades, o slot 5 fica apagado com `0`, o scroll o pula e tocar nele ou na tecla `5` mostra `You're out of grenades`.
- Dono morre com a granada no ar: ela abre. Dono troca de time: vale o time do arremesso. Dono sai do servidor com a granada no ar: ela some.

**Da fumaça (plano aprovado)**

- Não causa dano. Balas, pá e jogadores atravessam a nuvem.
- Visual de `Part`s opacas, sem partículas, para a cobertura ser igual no `Low` e em qualquer nível gráfico do aparelho.
- Duração de 20 s, raio de 10,8 studs e teto de 12 nuvens no servidor (sai a mais antiga), em config.
- Liberada, mas não marcada: a Granada continua sendo o padrão do loadout.
- Depois de aberta, a nuvem continua se o dono morrer, trocar de time ou sair, e mantém a cor do time do arremesso.

**Valores iniciais (em config)**

- Cobertura de tela com transparência 0,05 e 25 peças por nuvem (17 bolas opacas e 8 fiapos semitransparentes).

## Plano de execução

Antes de começar, confirmar que a granada/001 está em Done e commitada e reconferir os arquivos abaixo: o levantamento foi feito antes da validação dela, e correções podem mudar o código.

1. Generalizar o catálogo: `Explosion` deixa de ser obrigatório no tipo `Throwable` (hoje toda entrada precisa dele) e cada item declara o que faz ao fim do `FuseDuration` (explodir ou abrir fumaça). Adicionar a `Smoke` (`MenuOrder` 2, `Count` 2, `FuseDuration` 2,5, liberada), mantendo `DefaultThrowable = "Grenade"`. Valores da nuvem (raio, duração, teto, bolas, cores por time, cobertura) em config própria. (`src/shared/ThrowableConfig.luau`, `src/shared/SmokeConfig.luau`, novo)
2. Generalizar o fim do voo no server: hoje `ThrowableService.update` sempre chama `ExplosionResolver.explode`. A Smoke cria a nuvem no ponto final e não passa pelo resolver. O client ainda precisa remover o projétil nos dois casos. (`src/server/Throwable/ThrowableService.luau`, `ExplosionResolver.luau`, módulo novo da nuvem em `src/server/Throwable/`)
3. Generalizar o fim do voo no client: hoje `onExploded` sempre toca `ExplosionEffect` e `ExplosionSound`. Decidir pelo arremessável daquele voo, para a Smoke não mostrar explosão. (`src/client/Throwable/ThrowableServiceClientController.client.luau`, `ThrowableProjectiles.luau`, `ThrowableServiceClient.luau`)
4. Item na mão da Smoke, visualmente diferente da granada, com pose e miniatura na barra e no loadout. (`src/shared/ViewModelConfig.luau`, `HeldPoseConfig.luau`, `InventoryConfig.luau`)
5. Conferir o que já deve funcionar pelo catálogo, sem código novo, e ajustar só o que estiver preso à Granada:
   - Tool e unidades por nascimento. (`ThrowableService.createTool`, `src/server/Equipment/StarterToolService.luau`)
   - Seção `Throwables` com descrição e recusa do server a item inexistente ou bloqueado. (`src/server/Loadout/`, `src/client/Loadout/`)
   - Slot 5, contador, aviso de slot vazio e volta ao item anterior. (`src/client/Inventory/InventoryServiceClientController.client.luau`)
   - Linha, interrupção de sprint e mira e fim da proteção ao nascer. (`src/client/Throwable/TrajectoryLine.luau`, `src/server/Sprint/SprintService.luau`)
6. Implementar a nuvem:
   - O server replica ponto, time e fim em um objeto persistente, para quem entra depois também ver, e remove ao fim do tempo ou do teto.
   - O client desenha as bolas com Object Pool, em posições fixas, sem frestas e iguais em todos os aparelhos, sem colisão, sombra nem consulta de raio. A nuvem cresce ao abrir, mexe de leve e encolhe no fim. (`src/client/Smoke/`, `src/shared/Modules/ObjectPoolModule.luau`)
7. Implementar o bloqueio de visão:
   - Cobertura de tela abaixo do HUD quando a câmera está dentro, inclusive na câmera de morte, com margem na borda para não piscar. Ela precisa cobrir também o losango dos aliados e o highlight do eliminador. (`src/client/Smoke/SmokeOverlay.luau`)
   - Teste geométrico de câmera e segmento contra as nuvens. (`src/shared/Modules/SmokeVolumeModule.luau`, reaproveitando `SegmentModule.luau`)
   - O número de dano passa a considerar a fumaça. (`src/client/CombatFeedback/LineOfSight.luau`, `DamageNumber.luau`)
   - Contorno dos aliados e ícones das caixas e da pilha devem ser tampados pelas peças opacas. Se no Studio eles aparecerem através da nuvem, escondê-los pelo mesmo teste geométrico.
8. Registrar as regras confirmadas em `docs/game-design.md` (arremessáveis, loadout e a lista do que o `Low` não desliga).

Não há Remote novo de pedido: o arremesso usa `ThrowItem` e suas validações.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Equipar a Smoke, `Deploy`, sacar no slot 5 e arremessar (toque e clique) | Linha visível, quica, abre em 1,5 s na cor do time, sem explosão, e some após 20 s; contador 2 para 1; volta ao item anterior |
| 2 | Loadout | Abrir `Throwables` em uma sessão nova | Granada marcada por padrão; Smoke liberada e equipável |
| 3 | Sem unidades | Usar as 2, rolar o scroll, tocar no slot 5 e na tecla `5`; renascer | Slot com `0`, scroll pula, aviso aparece; renascer devolve 2 |
| 4 | Dentro da nuvem | Entrar, sair e ficar na borda; morrer dentro dela | Tela coberta, HUD visível, sem piscar nem frestas |
| 5 | Através da nuvem | Com dois jogadores, boneco de teste e caixa atrás da nuvem, olhar de fora | Conforme a tabela de "Regras e decisões" |
| 6 | Atravessar | Atirar, golpear com a pá e andar pela nuvem; abrir sobre inimigo, construção e bloco | Nada é barrado; nada toma dano nem quebra |
| 7 | Gráficos | Comparar `Low`, `High`, níveis 1 e 10 do Studio e um celular real | Mesma cobertura |
| 8 | Granada no ar e persistência | Dono morre, troca de time e sai, antes e depois de abrir; outro jogador entra | Sair antes de abrir some a granada; nos demais casos a nuvem fica igual para todos, na cor do arremesso, até o fim |
| 9 | Ações | Arremessar correndo, mirando antes, agachado e com proteção ao nascer; com Settings e loadout abertos | Corrida e mira param, proteção é cancelada; menus bloqueiam |
| 10 | Carga | Abrir mais de 12 nuvens, com celular conectado | A mais antiga sai; sem queda perceptível |
| 11 | Regressão da Granada | Equipar a Grenade e arremessar | Explode como antes, com dano, efeito e som |
| 12 | Pedido inválido | Escolher id inexistente no loadout; arremessar sem unidade, sem o item, morto e com direção inválida | Server recusa |

## Critérios de aceite

- [ ] A Smoke é escolhida no loadout e aparece no slot 5 com 2 unidades; a Granada segue como padrão.
- [ ] Arremesso, linha, unidades e avisos se comportam como os da Granada.
- [ ] Abre em 1,5 s, sem explosão, no ponto decidido pelo server, para todos.
- [ ] A nuvem tem a cor do time e a mesma cobertura em `Low`, `High` e no celular.
- [ ] De dentro não se enxerga o mundo, e o HUD continua legível.
- [ ] Através dela, os elementos se comportam como na tabela de "Regras e decisões".
- [ ] A fumaça não causa dano nem bloqueia tiro, pá ou movimento.
- [ ] A Granada continua funcionando como antes.

## Checklist

### Implementação

- [x] Catálogo generalizado, Smoke e config da nuvem
- [x] Fim do voo generalizado no server
- [x] Fim do voo generalizado no client
- [x] Item na mão e miniatura da Smoke
- [x] Loadout, slot 5 e ações comuns conferidos
- [x] Nuvem replicada e desenhada
- [x] Cobertura de tela e ajustes na interface
- [x] GDD atualizado

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: teto de 12 nuvens, cor do time, cobertura igual em `Low` e `High`, tela coberta por dentro com o HUD visível, e no fim da partida a fumaça no ar não abre. Falta: elementos vistos através dela, dono que morre ou sai, e celular real.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: abre com o dono morto; se ele sai, a do ar some e a já aberta fica. Ainda falta: elementos vistos através dela e celular real.
- 2026-12-30, Studio (1 client): resultado **passou**. Passou o que faltava: com a câmera fora e olhando através da nuvem, somem o aliado com o contorno, a bandeira e o ícone, o estoque e a barra da Caixa de Terra; o número de dano também some, e o tiro atravessa. De dentro, a tela fica coberta e o HUD continua visível. O losango dos aliados foi conferido só pela propriedade `AlwaysOnTop`, porque a captura do Studio não mostra ícones por cima de tudo. Não testado em celular real.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Validação no Studio (ainda não aprovada): o usuário pediu que a nuvem tenha aspecto de fumaça, e não de bolas lisas.
- Visual refeito em 2026-12-29, seguindo a imagem de referência enviada pelo usuário: texturas de fumaça (`smoke_main`, do próprio Roblox) em `BillboardGui` sobre as bolas opacas, agora com 80% do raio (`SmokePuff.luau`). Falta validar no Studio: visual, cobertura, contorno dos aliados e ícones atrás da nuvem e desempenho no celular com várias nuvens.
- **Bloqueio:** não iniciar antes de a granada/001 estar em Done e commitada; outra sessão está trabalhando nela.
- **Reconferir o código** antes de implementar: nomes e pontos a generalizar podem mudar com as correções da Granada.
- O preço da Smoke fica a definir, com o sistema de moedas.
- Som ao abrir a fumaça não foi definido: a task não inclui som.
- O aviso `You're out of grenades` vale para os dois arremessáveis.
- O comportamento de `Highlight` e `BillboardGui` atrás das peças opacas precisa ser confirmado no Studio.
- O bloqueio de visão é desenhado no client, e um client modificado pode removê-lo; o server não tem como impedir.
