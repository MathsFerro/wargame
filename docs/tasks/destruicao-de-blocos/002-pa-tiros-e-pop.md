# 002 - Pá, tiros nos blocos e pop

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Sistema de destruição de blocos;

Linha do backlog:

> **Sistema de destruição de blocos:** blocos de terra (sem usar o Roblox Terrain) nas áreas escaváveis, além das estruturas, quebrados com a pá (que substitui a picareta) ou com tiros. A pá quebra o bloco de terra em 1 golpe, sem quique nem vermelho, com um "pop": o bloco some na hora para o jogo, o visual dele encolhe e pedacinhos de terra voam. Com tiros são precisos 3 para quebrar, e a cada um o bloco reage com o Spring (encolhe e quica) e fica mais vermelho conforme perde vida. Se o "pop" também aparece quando o terceiro tiro quebra o bloco, e a vida e o dano nas estruturas: a definir. (Dificuldade: Média · Custo: M)

Esta task amplia e altera a [001 - Sistema de destruição de blocos](001-destruicao-de-blocos.md), que entregou a picareta com 3 golpes, a vida no server (`applyDamage`) e a reação com Spring e vermelho.

### Objetivo

Deixar o jogador cavar rápido com a pá e abrir buracos com tiros, com um retorno visual claro em cada caso.

### Escopo

- A pá substitui a picareta: ferramenta, modelo provisório, config, Remote e pastas renomeados, sem sobras.
- A pá quebra o bloco de terra em 1 golpe, sem quique nem vermelho.
- Os tiros da pistola causam dano nos blocos e quebram em 3 acertos, com quique e vermelho.
- "Pop" em toda quebra (pá ou 3º tiro), visto por todos.
- Monte de blocos de terra sobre o chão atual, no lugar dos 5 blocos de teste.
- `ObjectPoolModule`, descrito no `architecture.md` e ainda não criado, para os objetos do pop.

### Fora de escopo

- Estruturas e construção (vida e dano seguem a definir).
- Roblox Terrain.
- Áreas escaváveis do mapa definitivo.
- Sons.
- ViewModel e animação da pá.
- Restauração dos blocos no reinício da partida, que ainda não existe.
- Dano da pá em jogadores.

### Regras e decisões

**Confirmadas com o usuário**

| Item | Valor |
| --- | --- |
| Tamanho do bloco | 4x4x4 studs |
| Vida do bloco | 75 |
| Pá | 1 golpe (dano igual à vida máxima do bloco) |
| Tiro | 25 por acerto (3 tiros) |
| Intervalo entre golpes | 0,5 s |
| Alcance da pá | 8 studs |

- A pá substitui a picareta.
- Um toque por golpe, com a mira no centro da tela.
- Golpe de pá não faz quique nem vermelho.
- Cada um dos dois primeiros tiros faz o bloco encolher, quicar e ficar mais vermelho, como a reação da task 001.
- O 3º tiro faz o mesmo pop da pá.
- No pop, o bloco some na hora para o jogo (colisão, mira e tiro); o visual dele encolhe e pedacinhos de terra voam.
- Com a pá equipada, a pistola fica guardada.
- O teste é feito em um monte de terra.
- A task 001 não será testada no Studio antes desta: o teste daqui cobre a base dela.

**Assumidas no plano aprovado**

- Tiro na cabeça (bônus de dano) não vale para blocos.
- O marcador de acerto continua só para jogadores.
- Os dois times quebram qualquer bloco.

**Valores iniciais**

- Monte: 6 x 3 x 4 blocos (largura x altura x profundidade), ou seja, 24 x 12 x 16 studs, apoiado no chão em `Y = 0`, no centro do mapa, onde estão os blocos de teste. Tamanho e posição ajustáveis em config.
- Os blocos de terra trocam o `WoodPlanks` por cor e material de terra.
- Números do pop (duração do encolhimento, quantidade, tamanho, velocidade e duração dos pedacinhos) ficam em `BlockConfig`, para ajuste no Studio. O pop deve ser curto, abaixo de 1 s.

**Definições técnicas**

- O dano e a quebra são decididos só no server. O client envia apenas a intenção de golpear ou atirar.
- O server avisa a quebra a todos os clients pelo Remote `BlockBroken` (só server para client), com CFrame, tamanho, cor e material do bloco. O client não deduz a quebra pelo sumiço da Part.
- A cópia visual e os pedacinhos existem só no client, vêm do pool, são ancorados e têm `CanCollide`, `CanTouch` e `CanQuery` desligados.
- Com a pá, a vida vai direto a zero: o client não deve aplicar quique nem vermelho quando a vida recebida for zero.

## Plano de execução

1. Renomear a picareta para pá (`Pickaxe` para `Shovel`), sem deixar referências antigas: `src/server/Pickaxe/` (service, controller e factory), `src/client/Pickaxe/` (service client e controller), `src/shared/PickaxeConfig.luau`, o Remote `PickaxeHit` para `ShovelHit` (`default.project.json`), `src/server/init.server.luau`, `src/server/Weapon/WeaponService.luau` e `src/client/Weapon/WeaponServiceClientController.client.luau`. O modelo provisório passa a ter formato de pá, o dano da pá usa `BlockConfig.MaxHealth`, e as validações do golpe continuam as mesmas. Atualizar os comentários que citam a picareta.
2. Dano dos tiros em blocos: adicionar `BlockDamage = 25` (`src/shared/WeaponConfig.luau`) e, quando o raio atingir um bloco, usar `DestructibleBlockService.canBeDamaged` e `applyDamage` (`src/server/Weapon/ShotResolver.luau`). O acerto em bloco não dispara `HitConfirmed`. A reação atual (`BlockReaction.luau`) já responde a qualquer perda de vida e é reaproveitada.
3. Aviso de quebra: dar ao `DestructibleBlockService` um observador de quebra, como o `WeaponService.observeAmmo`, chamado com os dados do bloco antes de destruí-lo (`src/server/DestructibleBlock/DestructibleBlockService.luau`); criar um controller que dispara `BlockBroken` para todos (`src/server/DestructibleBlock/DestructibleBlockController.server.luau`); declarar o Remote (`default.project.json`).
4. Criar o `ObjectPoolModule` conforme o `architecture.md`, com `Acquire`, `OnAcquire`, `OnRelease` e pré-aquecimento em lotes (`src/shared/Modules/ObjectPoolModule.luau`).
5. Criar o pop no client: ao receber `BlockBroken`, mostrar a cópia visual que encolhe com o `SpringModule` e os pedacinhos voando, todos do pool, devolvendo-os e destruindo a mola ao terminar (`src/client/DestructibleBlock/`, valores em `src/shared/BlockConfig.luau`). Ignorar a reação quando a vida recebida for zero (`DestructibleBlockServiceClientController.client.luau`).
6. Criar o monte de terra no server a partir da config, com blocos marcados com a tag `DestructibleBlock`, antes de os jogadores nascerem (`src/server/DestructibleBlock/`, `src/shared/BlockConfig.luau`, `src/server/init.server.luau`), e remover `Workspace.TestBlocks` (`default.project.json`).
7. Atualizar o GDD (`docs/game-design.md`): picareta para pá em Loadout, Combate, Construção, Terreno e Controles; blocos de terra sem Roblox Terrain; 1 golpe de pá ou 3 tiros; quique e vermelho só com tiros; pop em toda quebra.

Não há dados persistidos.

**Ação no Studio (usuário):** reiniciar o `rojo serve` e reconectar. Conferir se o monte não fica sobre uma base ou spawn do mapa; se ficar, ajustar a posição na config. Se `Workspace.TestBlocks` continuar no place aberto, apagá-la.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Pá | Equipar a pá e golpear um bloco uma vez | O bloco quebra com pop, sem quique nem vermelho |
| 2 | Tiros | Atirar 3 vezes no mesmo bloco | Os 2 primeiros deixam o bloco quicando e mais vermelho; o 3º faz o pop |
| 3 | Pá em bloco danificado | Atirar uma vez e golpear o bloco | O bloco quebra com pop em 1 golpe |
| 4 | Replicação | Test > Start Server com 2 jogadores; um cava e atira | Os dois veem a reação e o pop |
| 5 | Objetos do pop | Andar, mirar e atirar através dos pedacinhos | Não bloqueiam movimento, mira nem tiro |
| 6 | Túnel | Cavar um túnel no monte e atravessá-lo | O espaço fica livre assim que o bloco quebra |
| 7 | Várias quebras no celular | No emulador Mobile, mirar, tocar e quebrar muitos blocos seguidos | Sem travadas e sem pedacinhos sobrando no mapa |
| 8 | Troca de item e respawn | Alternar pistola e pá, segurando o gatilho; morrer e renascer | Só o item em uso age; a pistola volta com a mesma munição; a pá volta sem duplicar |
| 9 | Pedido inválido vindo do client | Na Command Bar do client, enviar em `ShovelHit` tipo errado, bloco fora do alcance ou atrás de outro e pedidos seguidos | Golpe recusado, sem erro no server e no máximo 1 golpe a cada 0,5 s |
| 10 | Tiro fora de bloco | Atirar no chão e em um jogador inimigo | O chão não muda; o dano no jogador e o marcador de acerto seguem como antes |

## Critérios de aceite

- [x] Não há mais picareta no jogo; o jogador nasce com a pá.
- [x] A pá quebra o bloco de terra em 1 golpe, sem quique nem vermelho.
- [x] 3 tiros quebram o bloco, com mola e mais vermelho nos 2 primeiros.
- [x] Toda quebra faz o pop, visto por todos os jogadores.
- [x] O bloco quebrado deixa de bloquear movimento, mira e tiro na hora.
- [ ] Os objetos do pop são reutilizados pelo pool e não interferem no jogo.
- [ ] O dano e a quebra são decididos só pelo server.
- [x] O monte de terra aparece no lugar dos 5 blocos de teste.
- [ ] No emulador Mobile, mirar, cavar e atirar funcionam.
- [ ] Não há erros no Output.

## Checklist

### Implementação

- [x] Picareta renomeada e transformada em pá
- [x] Dano dos tiros em blocos
- [x] Observador de quebra, controller e Remote `BlockBroken`
- [x] `ObjectPoolModule.luau`
- [x] Efeito de pop no client
- [x] Monte de terra e remoção de `Workspace.TestBlocks`
- [x] `docs/game-design.md` atualizado

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Validada pelo usuário no Studio em 2026-12-24 ("está tudo funcionando aparentemente"). Não houve confirmação específica de 2 jogadores, emulador Mobile, pool, Output e pedidos inválidos.
- A task 001 está em Test Pending (studio) e não foi validada. Os testes 1, 2, 4 e 8 daqui substituem os dela no que mudou.
- Há mudanças sem commit em arquivos que esta task também altera: não descartá-las.
- Depende do `SpringModule` (feature Spring Module) e altera arquivos da feature Sistema de tiro, ambas sem validação no Studio.
- O server não muda a cor do bloco: a cópia do pop usa a cor original, mesmo quando a quebra vem do 3º tiro. Se o usuário quiser o pop avermelhado, é um ajuste só no client.
- Vida e dano das estruturas continuam a definir, para a feature de construção.

## QA

**2026-12-24, só análise de código (sem Studio). Resultado: incompleto, sem bugs.** `stylua`, `selene` e `rojo build` passaram. Falta executar os cenários do plano de testes no Studio.

**Conferir no Studio:** golpe perdido com ping instável no ritmo máximo; pedacinhos descendo abaixo do chão; pedidos recusados em `ShovelHit` não contam para o intervalo.
