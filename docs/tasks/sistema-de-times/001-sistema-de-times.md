# 001 - Sistema de times (Azul e Red)

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Sistema de times (Azul e Red)

Linha do backlog:

> **Sistema de times (Azul e Red):** dois times de até 15 jogadores, com spawn na base de cada um. Quem entra vai para o time com menos jogadores (sorteio em caso de empate). Se já houver um amigo no servidor, tenta colocar no time dele, desde que o time não fique com mais de 2 jogadores de vantagem e tenha vaga; senão, vai para o outro. Botão **Switch Team** (layout a definir), liberado somente se o outro time tiver pelo menos 2 jogadores a menos; quem troca vivo morre sem contar kill e renasce na base nova após a espera normal. A atribuição e a troca são decididas e validadas no server. _(Dificuldade: Média · Custo: M)_

Acréscimo do usuário, sobre a câmera de morte:

> Quando o player morrer; a camera deve permanecer no local da morte e ficar acompanhando apenas na rotação o jogador que o matou; Deve colocar um highlight vermelho no jogador que o eliminou durante essa camera de morte;

### Objetivo

Dividir os jogadores em dois times equilibrados, cada um nascendo na própria base, com aliados e inimigos fáceis de reconhecer no celular. Ao morrer, o jogador vê onde está quem o eliminou.

### Escopo

- Times `Blue` e `Red`, com até 15 jogadores cada, atribuídos na entrada, e spawn por base.
- `ForceField` de 3 s ao nascer e respawn de 5 s controlado pelo server.
- Identificação por cor no chat e contorno nos aliados. Sem nome nem barra de vida acima dos personagens.
- Personagens no modelo R6.
- Troca de time completa no server e no client, com o botão criado e oculto por config.
- Câmera de morte parada no local da morte, que só gira para acompanhar o eliminador, com highlight vermelho nele através das paredes.

### Fora de escopo

- Exibir o botão `Switch Team` e definir o layout final e a confirmação dele.
- Placar, contagem de kills, modos de jogo, reinício de partida e rebalanceamento de times.
- Cor do time nos braços da 1ª pessoa.
- Layout das bases e outras proteções de base.
- Informações na tela de morte (nome, arma, vida do eliminador, contagem regressiva).

### Regras e decisões

**Confirmadas com o usuário**

| Item | Regra |
| --- | --- |
| Times | 2, com até 15 jogadores cada |
| Entrada | Time com menos jogadores; empate é sorteado |
| Amigo no servidor | Time do amigo, se houver vaga e o time não ficar com mais de 2 jogadores de vantagem; senão, o outro |
| Troca | Só se o outro time tiver pelo menos 2 jogadores a menos |
| Troca de quem está vivo | Morre sem contar kill e renasce na base nova após a espera normal |
| Autoridade | Atribuição e troca decididas e validadas no server |
| Proteção ao nascer | `ForceField` de 3 s |
| Identificação | Cor do time no chat e contorno nos aliados. Sem pintar o avatar e sem nome nem barra de vida acima dos personagens (revisto em 2026-12-24) |
| Modelo dos personagens | R6, inclusive os bonecos de teste |
| Botão `Switch Team` | Funcionalidade implementada, botão oculto por enquanto |
| Câmera de morte | Fica no local da morte e acompanha o eliminador apenas na rotação |
| Highlight do eliminador | Vermelho, só durante a câmera de morte, visível através das paredes |

**Decisões após o QA**

- Atirar durante a proteção ao nascer cancela o `ForceField`.
- Durante a câmera de morte e antes do primeiro spawn, a mira e os botões Fire e Reload ficam escondidos.
- A regra do amigo vale também para amigos que entram quase juntos (BUG-1).

**Definições assumidas (aprovadas com o plano, ajustáveis)**

- Os times se chamam `Blue` (`Bright blue`) e `Red` (`Bright red`).
- Com amigos nos dois times, o jogador vai para o que tem mais amigos, respeitando vaga e margem; no empate, o menor.
- A margem de 2 da regra do amigo é medida já contando quem está entrando.
- Não há rebalanceamento quando alguém sai.
- Um jogador morto também pode trocar de time e já renasce na base nova.
- A troca não tem cooldown além do rate limit.
- O highlight dos aliados não atravessa paredes (`Occluded`) e tem borda e leve preenchimento em cor forte do time (revisto em 2026-12-24).
- O highlight do eliminador usa `AlwaysOnTop` e também preenchimento vermelho, para não se confundir com o contorno dos aliados do time `Red`.
- A câmera de morte dura até o respawn (5 s).
- Morte sem eliminador (queda, reset, troca de time): a câmera fica parada, sem highlight.
- Se o eliminador morrer, a câmera acompanha o corpo; se sair do jogo, para de girar.

**Definições técnicas**

- `Players.CharacterAutoLoads = false`: o server faz o primeiro spawn só depois de definir o time e controla o respawn.
- A consulta de amizade usa `IsFriendsWithAsync` com `pcall` e tempo limite; se falhar, o jogador é tratado como sem amigos. Quem sai durante a consulta é descartado. Não há pausa entre contar os jogadores e atribuir o time.
- O pedido de troca não leva argumentos: o server escolhe o outro time e valida vaga, margem e rate limit. A resposta é `{ Success, Message }`, com `Message` em inglês.
- Só a vítima recebe o aviso de quem a eliminou. O client não envia nada nesse fluxo.
- Nome e chat usam o comportamento nativo do Roblox pela `TeamColor`, inclusive o canal de time com a tag `[Team]`.
- Contorno: um `Highlight` por aliado, sem o próprio jogador, reaproveitado no respawn (troca do `Adornee`). O limite de instâncias de `Highlight` no client comporta os 14 aliados e o eliminador.
- A câmera de morte gira com o `SpringModule`. A mola e o highlight são destruídos no respawn.
- Nomes, cores, limites, margens, tempos, flag do botão, aparência dos highlights e valores da mola ficam em config.

## Plano de execução

Não há dados persistidos.

1. Criar as configs de times (nomes, cores, 15 por time, margens, proteção de 3 s, respawn de 5 s, `IsSwitchButtonVisible = false`, contorno dos aliados) e da câmera de morte (highlight e mola) (`src/shared/TeamConfig.luau`, `src/shared/DeathCamConfig.luau`).
2. Declarar `Teams.Blue` e `Teams.Red` com `AutoAssignable = false`, `Players.CharacterAutoLoads = false`, o `RemoteFunction` `SwitchTeam` e o `RemoteEvent` `PlayerEliminated` em `ReplicatedStorage.Events` (`default.project.json`).
3. Criar as regras de entrada, amigos e troca (`src/server/Team/TeamAssigner.luau`).
4. Criar o service que atribui o time, faz o spawn e o respawn, aplica a troca, mata quem troca vivo sem gerar kill e define `Duration = 3` nos `SpawnLocation` (`src/server/Team/TeamService.luau`).
5. ~~Pintura do corpo~~: removida a pedido do usuário em 2026-12-24.
6. Criar a entrada do Remote de troca, com rate limit, e inicializar o service (`src/server/Team/TeamController.server.luau`, `src/server/init.server.luau`).
7. Criar o service que avisa a vítima de quem a eliminou, ligado ao Remote como no killfeed, e chamá-lo junto de `KillFeedService.reportKill` (`src/server/DeathCam/DeathCamService.luau`, `src/server/DeathCam/DeathCamController.server.luau`, `src/server/Weapon/WeaponService.luau`).
8. Criar o contorno dos aliados, atualizado em entrada, saída, respawn e troca de time (`src/client/Team/AllyHighlights.luau`).
9. Criar o botão oculto, a comunicação e o script de entrada, com o estado liberado ou bloqueado lido de `Teams` e a conferência de `Success` (`src/client/Team/TeamSwitchButton.luau`, `src/client/Team/TeamServiceClient.luau`, `src/client/Team/TeamServiceClientController.client.luau`).
10. Criar a câmera de morte: ao morrer, câmera `Scriptable` na posição atual, com a rotação seguindo o eliminador e o highlight nele; no novo personagem, restaurar a câmera em 1ª pessoa e destruir highlight e mola. Deve funcionar se o aviso chegar antes ou depois do `Died` e não brigar com o controle de câmera e o balanço já existentes (`src/client/DeathCam/`, conferindo `src/client/Weapon/WeaponServiceClientController.client.luau` e `src/client/Camera/CameraSway.luau`).
11. Registrar no design as regras de times, a proteção, a identificação, o botão oculto e a câmera de morte (`docs/game-design.md`).

**Ações no Studio (usuário)**

- Em Game Settings > Avatar, definir Avatar Type como `R6`.
- Criar `BlueSpawn` e `RedSpawn` em `Workspace.Spawns` (pode haver mais de um por base), com `TeamColor` `Bright blue` ou `Bright red`, `Neutral = false`, `AllowTeamChangeOnTouch = false` e `Anchored = true`.
- Apagar o `SpawnLocation` neutro e os times criados à mão para testes anteriores.
- Definir 30 jogadores por servidor nas configurações do jogo.
- Conferir se o lugar usa `TextChatService` com os canais padrão.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`. Reiniciar o `rojo serve` e reconectar, por causa da mudança no `default.project.json`. Usar Test > Start Server.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Entrar com 4 clients | 2 por time, cada um na sua base, com pistola e picareta |
| 2 | Respawn | Morrer por tiro e, depois, cair do mapa | Renasce uma única vez em 5 s, na base do time |
| 3 | Proteção | Atirar em quem acabou de nascer | Sem dano por 3 s; com dano depois |
| 4 | Fogo amigo e killfeed | Atirar em um aliado e eliminar um inimigo | Aliado sem dano; killfeed com as cores dos times |
| 5 | Avatar | Entrar com avatar com roupa e chapéu | Avatar em R6, com as cores e roupas originais; tiro na cabeça continua valendo |
| 6 | Chat e nome | Escrever no chat geral e no canal do time; olhar os outros personagens, inclusive depois de levarem dano | Cores dos times no chat; canal do time só entre aliados; sem nome nem barra de vida acima de ninguém |
| 7 | Contorno dos aliados | Olhar aliados e inimigos, atrás de parede, após respawn e troca | Só aliados, sem sobras nem duplicatas e nunca através de parede |
| 8 | Câmera de morte | Ser eliminado e o eliminador andar para trás de uma parede | A câmera não se move, só gira; highlight vermelho visível através da parede |
| 9 | Fim da câmera de morte | Esperar o respawn e morrer de novo várias vezes | Câmera em 1ª pessoa, sem highlight restante nem erro |
| 10 | Morte sem eliminador | Cair do mapa | Câmera parada no local, sem highlight |
| 11 | Eliminador morre ou sai | Durante a câmera de morte, matar o eliminador e, depois, desconectá-lo | Segue o corpo; ao sair, para de girar, sem erro |
| 12 | Troca liberada | Com diferença de 2 ou mais, pedir a troca pela Command Bar do client, vivo e morto | Time, base e cores novos após o respawn; sem linha no killfeed |
| 13 | Pedido inválido vindo do client | Pedir troca sem a margem, repetir em sequência e enviar argumentos extras | `Success = false` quando bloqueada, sem erro no server e sem furar a regra |
| 14 | Botão oculto | Jogar no emulador Mobile | O botão `Switch Team` não aparece |
| 15 | Amigos | Jogo publicado, com contas amigas | Amigo no mesmo time, dentro da margem |

A regra do amigo não se testa no servidor local do Studio, que usa jogadores sem amizades. O limite de 15 por time e os casos de margem com muitos jogadores são conferidos por revisão de código ou com mais contas.

## Critérios de aceite

- [ ] O novo jogador vai para o time certo (menor ou do amigo, respeitando vaga e margem) e nasce na base dele.
- [ ] Nenhum time passa de 15 jogadores.
- [ ] O respawn leva 5 s e a proteção dura 3 s.
- [ ] Chat e contorno identificam os times, inclusive após respawn e troca, sem nome nem barra de vida acima dos personagens.
- [ ] Ao morrer, a câmera fica no local e só gira acompanhando o eliminador.
- [ ] O eliminador fica com highlight vermelho através das paredes, só durante a câmera de morte.
- [ ] No respawn, a câmera volta à 1ª pessoa.
- [ ] A troca é validada no server, não gera kill e o botão fica oculto pela config.
- [ ] Fogo amigo e killfeed respeitam os times.
- [ ] Não há erros no Output.

## Checklist

### Implementação

- [x] `TeamConfig.luau` e `DeathCamConfig.luau`
- [x] Times, `CharacterAutoLoads` e Remotes em `default.project.json`
- [x] `TeamAssigner.luau`
- [x] `TeamService.luau`
- [x] Pintura removida (`TeamAppearance.luau` apagado)
- [x] `TeamController.server.luau` e inicialização
- [x] Aviso do eliminador (`src/server/DeathCam/` e `WeaponService.luau`)
- [x] `AllyHighlights.luau`
- [x] Botão oculto e comunicação da troca (`src/client/Team/`)
- [x] Câmera de morte (`src/client/DeathCam/`)
- [x] Decisões registradas no `docs/game-design.md`

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-24, análise de código (sem Studio): resultado `erro`, com 1 bug de gravidade baixa. Nada executado em jogo.
- 2026-12-24, reteste por código (sem Studio): BUG-1 corrigido na análise, as duas regras novas conferem e nenhum bug novo. Resultado `incompleto`, por falta de teste em jogo.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: sem fogo amigo, respawn em 5 s, proteção de 3 s, `SwitchTeam` recusado em 2x1 e aceito em 2x0, nascimento na base nova. Falta: chat do time e câmera de morte seguindo o eliminador. A entrada automática e a regra de amigos foram trocadas pela 002.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **passou**. Passou o que faltava: a câmera de morte aponta e acompanha o eliminador, com o highlight só para a vítima; o canal de time e o nome na cor do time aparecem no chat de quem envia. A entrega das mensagens aos outros não foi vista: os jogadores locais do Studio não a recebem, e o jogo não a altera.

## Bugs encontrados

- [x] BUG-1 (baixa): amigos que entram quase juntos podem cair em times opostos. Se B, amigo de A, entra durante a consulta de amizade de A e a consulta de B termina antes, nenhum considera o outro. `src/server/Team/FriendQuery.luau` e `TeamService.luau`. Deduzido do código, não reproduzido. Corrigido e retestado só por código; sem comprovação em jogo.

## Pendências e observações

- `docs/refs/ui-guide.md` não existe: o botão oculto sai provisório.
- A task altera arquivos de features ainda não validadas no Studio (Sistema de tiro, Killfeed e Spring Module).
- Com `StreamingEnabled`, o personagem de um eliminador distante pode não existir no client da vítima, e a câmera e o highlight falhariam. Conferir essa propriedade do `Workspace` na implementação.
- 2026-12-24, ajuste pedido pelo usuário: pintura do corpo removida e modelo R6 adotado. Passou por `stylua`, `selene` e build do Rojo, sem nova passada do `code-reviewer` nem teste no Studio.
