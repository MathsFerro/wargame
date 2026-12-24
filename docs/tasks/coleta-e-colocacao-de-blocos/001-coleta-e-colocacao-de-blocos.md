# 001 - Coleta e colocação de blocos

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Coleta e colocação de blocos:

Linha do backlog:

> **Coleta e colocação de blocos:** o jogador tem 10 blocos a cada respawn e ganha mais ao destruir terra com a pá. O bloco colocado é igual à terra, com a mesma vida, e também pode ser destruído e coletado. Posicionamento em grade, como no Minecraft, respeitando os blocos ao redor: encaixa na face de um bloco ou no chão, sem sobrepor. Quantidade, posição e permissão são validadas no server. Máximo carregado, coleta por tiro, alcance, onde é permitido colocar e o que acontece com bloco sem apoio: a definir. _(Dificuldade: Alta · Custo: M)_

Tasks anteriores relacionadas:

- [destruicao-de-blocos/001](../destruicao-de-blocos/001-destruicao-de-blocos.md): vida do bloco no server (`applyDamage`), tag `DestructibleBlock` e reação ao dano.
- [destruicao-de-blocos/002](../destruicao-de-blocos/002-pa-tiros-e-pop.md): pá, tiros nos blocos, pop e monte de terra.

### Objetivo

O jogador gasta blocos para montar cobertura e passagens, e repõe o estoque cavando com a pá.

### Escopo

- Item `Block` na barra de itens, com bloco fantasma visível só para o dono.
- Colocação em grade, validada no server.
- Contagem de blocos por jogador no server, com o limite obtido por jogador.
- Coleta de blocos ao quebrar terra com a pá.
- Contador de blocos provisório na tela.
- Pistola guardada com o bloco na mão.
- Bloco na mão em 1ª pessoa, pelo ViewModel.

### Fora de escopo

- Venda de blocos ou de limite por Robux.
- Construções grandes, moedas e tela de loadout.
- Mapa definitivo, bases e áreas escaváveis.
- Outros tipos de bloco.
- Reinício de partida (os blocos colocados somem só ao reiniciar o servidor).
- Sons e HUD definitiva.
- Queda ou quebra de bloco sem apoio.

### Regras e decisões

**Confirmadas com o usuário**

| Item | Valor |
| --- | --- |
| Forma de colocar | Item `Block` na barra, com fantasma; um toque coloca um bloco |
| Blocos ao nascer | 10 |
| Máximo carregado | 10 |
| Coleta | 1 bloco por terra quebrada com a pá; tiro não dá bloco |
| Alcance de colocação | 20 studs |
| Intervalo entre colocações | 0,25 s |
| Altura máxima | 24 studs (6 blocos) a partir de `Y = 0` |
| Margem em volta de cada spawn | 12 studs (3 blocos) |
| Teto de blocos colocados no servidor | 600 |
| Bloco sem apoio | Fica flutuando |

- É permitido colocar em todo o mapa, respeitando a altura e a margem dos spawns.
- A cada nascimento o estoque volta a 10, inclusive depois de morte ou troca de time.
- Com o estoque em 10, a pá quebra o bloco, mas não soma.
- Bloco colocado também dá 1 bloco quando quebrado com a pá.
- O bloco colocado é igual à terra: 4x4x4 studs, 75 de vida, 1 golpe de pá ou 3 tiros, mesma reação, mesmo pop e mesmo som. Os dois times o quebram.
- O bloco encosta na face de um bloco ou no chão, sem ocupar o lugar de outro bloco, de um jogador (inclusive o próprio) ou do cenário.
- Pular e colocar um bloco embaixo dos pés é permitido.
- Colocar um bloco não cancela o `ForceField`.
- O teto de 600 conta só os blocos colocados que existem no momento, sem o monte. Bloco quebrado libera vaga. No teto, o pedido é recusado sem gastar bloco.

**Assumida no plano, a conferir no teste**

- O fantasma só aparece onde a colocação é válida, e some com 0 blocos.

**Definições técnicas**

- Todos os valores ficam em config. O limite carregado é obtido por jogador no server, mesmo sendo hoje igual para todos, para uma venda futura não exigir reescrever a regra.
- A grade é definida em um único módulo de `Shared`, usado pelo client e pelo server, e alinhada ao monte atual (chão em `Y = 0`).
- A margem do spawn vale para a área em volta de cada `SpawnLocation`, em qualquer altura.
- O client envia só a intenção: a célula desejada e o ponto mirado. Quantidade, posição, material e vida são decididos no server.
- O server recusa quando: o jogador não está vivo com o `Block` na mão; os valores não são do tipo esperado, inteiros (na célula) e finitos; a célula está fora do alcance, sem linha de visão, sem apoio, ocupada, acima da altura ou na margem de um spawn; não há saldo; o intervalo não passou; ou o teto foi atingido. Acessórios não contam como ocupação.
- O server aceita uma pequena tolerância de rede no intervalo e no alcance, como na pá (valores em config).
- Entre conferir o saldo e o teto e criar o bloco não pode haver yield.
- O pedido recusado retorna `{ Success = false, Message }`, com `Message` em inglês, e não gasta bloco.
- Os blocos colocados são Parts ancoradas com a tag `DestructibleBlock`, criadas pela mesma fábrica do monte.
- O contador é visual provisório: `docs/refs/ui-guide.md` não existe. Os textos ficam em inglês.
- Não há dados persistidos.

## Plano de execução

1. Criar a config (quantidades, alcance, intervalo, tolerâncias, altura, margem e teto) e a grade, com a conversão entre célula e posição (`src/shared/BlockPlacementConfig.luau`, `src/shared/Modules/BlockGridModule.luau`).
2. Extrair `createBlock` do monte para uma fábrica de bloco de terra, usada pelo monte e pela colocação, sem mudar o monte (`src/server/DestructibleBlock/DirtBlockFactory.luau`, `src/server/DestructibleBlock/DirtMoundFactory.luau`).
3. Declarar os `RemoteEvent` `PlaceBlock` (client para server) e `BlockCountChanged` (server para client) em `ReplicatedStorage.Events` (`default.project.json`).
4. Criar o estoque no server: contagem e limite por jogador, 10 a cada nascimento, gasto, ganho até o limite, aviso de mudança e limpeza na saída do jogador (`src/server/BlockPlacement/BlockInventoryService.luau`).
5. Criar a regra de colocação, com a entrega da Tool `Block`, todas as validações, o teto global e a entrada do Remote (`src/server/BlockPlacement/BlockPlacementService.luau`, `BlockPlacementController.server.luau`, `BlockToolFactory.luau`), e inicializar antes do `TeamService` (`src/server/init.server.luau`).
6. Somar 1 bloco ao estoque quando o golpe da pá quebra um bloco, usando a API pública do estoque (`src/server/Shovel/ShovelService.luau`).
7. Guardar a pistola com o `Block` na mão, como já acontece com a pá, sem duplicar a regra para cada ferramenta: no server, recusar tiro e recarga; no client, esconder ViewModel, botões e contador de munição (`src/server/Weapon/WeaponService.luau`, `src/client/Weapon/WeaponServiceClientController.client.luau`).
8. Mover o raio do centro da tela para um módulo comum, usado pela pá e pela colocação (`src/shared/Modules/CenterRayModule.luau`, `src/client/Shovel/ShovelServiceClientController.client.luau`).
9. Criar o client: envio do pedido no toque, fantasma na célula de destino e contador de blocos (`src/client/BlockPlacement/`).
10. Adicionar o `Block` ao ViewModel por configuração, com os braços e o mesmo tempo de saque de 0,25 s da pistola e da pá, validado no server (`src/client/ViewModel/`, `src/shared/ViewModelConfig.luau` e o controle de saque criado em [camera-em-primeira-pessoa/001](../camera-em-primeira-pessoa/001-viewmodel-em-primeira-pessoa.md)).
11. Registrar no GDD (`docs/game-design.md`) as regras desta task (máximo carregado, coleta só pela pá, alcance, intervalo, altura, margem dos spawns, teto, bloco sem apoio e item na barra) e, em Progressão e monetização, a venda de limite de blocos por Robux como ideia futura, não implementada.

**Ação no Studio (usuário):** reiniciar o `rojo serve` e reconectar, por causa do `default.project.json`. Conferir se o chão do mapa está em `Y = 0` e se há um `SpawnLocation` em cada base. Não há montagem nem upload de assets.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Equipar o `Block`, mirar no chão e em cada face de um bloco, e tocar | O bloco encaixa na grade, onde o fantasma mostrou, e o contador desce 1 |
| 2 | Estoque zerado | Gastar os 10 blocos e tocar de novo | Contador em 0, sem fantasma e sem colocação |
| 3 | Coleta pela pá | Cavar com o estoque abaixo de 10 e depois em 10, no monte e em um bloco colocado | Soma 1 por bloco; em 10, quebra e não soma |
| 4 | Coleta por tiro | Gastar um bloco e quebrar outro com 3 tiros | O contador não muda |
| 5 | Respawn e troca de time | Gastar blocos, morrer, renascer e trocar de time | Volta a 10, com um único item `Block` na barra |
| 6 | Bloco colocado | Test > Start Server com 2 jogadores; um coloca, o outro golpeia e atira | Os dois veem o bloco, a reação e o pop; 1 golpe ou 3 tiros quebram |
| 7 | Locais proibidos | Tentar sobre um jogador, sobre si mesmo, dentro do cenário, acima de 24 studs, a menos de 12 studs de um spawn e além de 20 studs | Sem fantasma, nada é colocado e nada é gasto |
| 8 | Embaixo dos pés | Pular e colocar um bloco embaixo de si | O bloco é colocado e o personagem apoia nele |
| 9 | Bloco sem apoio | Quebrar o bloco que sustenta outro | O de cima continua no lugar |
| 10 | Troca de item | Alternar pistola, pá e bloco, segurando o gatilho; tocar logo após equipar o bloco | Só o item em uso age; a pistola volta com a mesma munição; o saque de 0,25 s é respeitado |
| 11 | Pedido inválido vindo do client | Na Command Bar do client, enviar em `PlaceBlock` tipo errado, `NaN`, infinito, célula fracionária, distante ou ocupada, sem o item na mão e muitos pedidos seguidos | Recusado, sem erro no server, sem gasto e no máximo 1 bloco a cada 0,25 s |
| 12 | Teto global | Reduzir o teto na config, colocar até atingi-lo, quebrar um bloco e colocar de novo | Recusa no teto sem gastar; a quebra libera a vaga. Restaurar 600 depois |
| 13 | Celular | No emulador Mobile e em um celular real, colocar, cavar, atirar e girar a câmera | Tocar coloca; girar a câmera não coloca sem querer; o contador não cobre botões nem a barra de itens |
| 14 | Desempenho | Encher o mapa até perto do teto em um celular real | Sem queda perceptível de desempenho |

## Critérios de aceite

- [ ] O jogador nasce com 10 blocos e nunca passa de 10.
- [ ] Um toque coloca um bloco na posição do fantasma, na grade e encostado em um bloco ou no chão.
- [ ] O bloco colocado se comporta como a terra do monte.
- [ ] Só a pá repõe o estoque.
- [ ] Alcance, intervalo, altura, margem dos spawns, jogadores e teto são respeitados.
- [ ] O server decide quantidade e posição, mesmo com o client modificado.
- [ ] Com o bloco na mão, a pistola não age.
- [ ] O fantasma aparece só para o dono.
- [ ] O GDD registra as regras e a venda de limite por Robux como ideia futura.
- [ ] Funciona no Mobile, sem erros no Output.

## Checklist

### Implementação

- [x] Config e grade dos blocos
- [x] Fábrica única do bloco de terra
- [x] Remotes `PlaceBlock` e `BlockCountChanged`
- [x] Estoque de blocos no server
- [x] Colocação no server, Tool `Block` e inicialização
- [x] Coleta pela pá
- [x] Pistola guardada com o bloco na mão
- [x] Raio do centro da tela compartilhado
- [x] Client: pedido, fantasma e contador
- [x] `Block` no ViewModel, com tempo de saque
- [x] `docs/game-design.md` atualizado

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-24: análise de código, sem Studio. Resultado: erro (3 bugs baixos). Segurar para colocar no toque, mapa e desempenho não foram testados.
- 2026-12-24: reteste das correções por análise de código. Nenhum bug nem regressão; falta o Studio.

## Bugs encontrados

- [x] BUG-1 (baixa): no teto de blocos do servidor o fantasma continua aparecendo e o pedido é recusado sem aviso. Reproduzir com `MaxPlacedBlocks` reduzido (`src/client/BlockPlacement/BlockTargeting.luau`). Corrigido em 2026-12-24, retestado por análise de código.
- [x] BUG-2 (baixa): um client modificado coloca o bloco dentro das próprias pernas, porque a tolerância do pulo vale mesmo sem pulo (`src/shared/Modules/BlockSpaceModule.luau`). Corrigido em 2026-12-24, retestado por análise de código.
- [x] BUG-3 (baixa, fora desta task): a pá alcança 12 studs no código e 10 no GDD (`src/shared/ShovelConfig.luau`). O usuário decidiu manter 12; GDD atualizado em 2026-12-24.

## Pendências e observações

- **Ordem:** implementar depois de [camera-em-primeira-pessoa/001](../camera-em-primeira-pessoa/001-viewmodel-em-primeira-pessoa.md), em Dev Doing, que altera os controladores da arma e da pá e cria o ViewModel genérico e o tempo de saque. O passo 10 depende dela; revisar os passos 7 e 8 contra o código que ela entregar.
- [camera-em-terceira-pessoa/001](../camera-em-terceira-pessoa/001-camera-em-terceira-pessoa.md) altera o mesmo raio de mira. A que for implementada depois precisa cobrir a colocação em 3ª pessoa.
- A feature altera arquivos do Sistema de tiro, ainda em Test Pending (studio).
- Os valores de 600 (teto), altura e margem são iniciais e ficam em config, para ajuste nos testes.
- Vender limite de blocos por Robux é ideia futura. Antes de planejar, definir o formato (sugestão: aumento modesto e permanente por Game Pass, para reduzir o risco de "pagar para vencer"), verificar a compra no server pelo `PlayerPremiumItemsService`, ainda inexistente, e conferir a política de monetização na documentação oficial do Roblox.
- A implementação foi concluída depois dessa marcação: os itens de implementação, `stylua` e `selene` foram marcados pelo relatório do desenvolvedor. O raio compartilhado é o `AimRay`, já existente. Testes no Studio não foram executados.
- 2026-12-24: no teste do usuário, o alcance de 10 studs era curto e o fantasma sumia às vezes. Alcance aumentado para 20 studs; a task voltou de Done para teste.
- 2026-12-24: a pedido do usuário, entraram a batida leve ao colocar, a fumacinha (Remote `BlockPlaced`, vista por todos) e o bloco some da mão com o estoque zerado. Falta testar no Studio.
- 2026-12-24: a pedido do usuário, segurar passou a colocar continuamente, o cubo do ViewModel foi recuado e o server ganhou tolerância para colocar embaixo dos pés durante o pulo. Falta testar no Studio.
- Code review de 2026-12-24 (aprovado), a conferir no Studio: no toque, `Tool.Activated` pode só disparar ao soltar o dedo, e segurar não colocaria continuamente.
- Sugestões em aberto do review: `UnreliableRemoteEvent` no `BlockPlaced` e não repetir o pedido da mesma célula com ping alto.
- Limites conhecidos: um client modificado no ar ainda usa a tolerância de 2 studs; pulando sobre um degrau fora da grade ou sobre outro jogador, o server pode recusar um bloco que o fantasma mostrou.
- Testar também no Studio: fantasma some no teto reduzido e volta ao quebrar; Alt+Tab segurando para de colocar; fumacinha some a mais de 100 studs e respeita o limite de 6.
