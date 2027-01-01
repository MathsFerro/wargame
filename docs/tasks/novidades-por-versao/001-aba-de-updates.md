# 001 - Aba de Updates

- **Status:** Test Pending (studio)
- **Criada em:** 2027-01-01
- **Release:** 1.0.0

## Descrição

### Demanda original
`/new-feature Novidades por versão (Updates)`. Item do backlog (Release 1.0.0):

> **Novidades por versão (Updates):** aba nova da tela de loadout, ao lado das que já existem, que mostra o que mudou no jogo, agrupado por versão, da mais nova para a mais antiga, só para leitura. Cada versão traz o número e uma lista de linhas curtas em inglês, fáceis de ler no celular e para crianças. A `1.0.0` apresenta o que o jogo tem no lançamento, em um resumo de cerca de 10 a 15 linhas agrupadas por categoria (como armas, construção, gadgets, mapas e bots), e as versões seguintes, como uma `1.0.1` só com correções, listam o que mudou nelas. Só entra o que o jogador percebe: mudanças internas e itens do backlog ainda não feitos não aparecem. Os textos ficam em uma config em `src/shared/`, de modo que registrar uma mudança ou abrir uma versão nova não exige mexer na tela. O registro faz parte do fluxo de trabalho: quando uma task vai para **Done**, a linha dela entra na versão em andamento, o que inclui ajustar as skills do projeto. Quando há uma versão que o jogador ainda não viu, a aba mostra um selo `NEW` até ser aberta; a última versão vista é salva por jogador no `DataService` e validada no server, e sem dados carregados o selo não aparece. A tela continua abrindo em `Loadout`, com o `Deploy` (ou `Confirm`) no rodapé, e a aba segue o padrão visual do projeto (`docs/refs/ui-guide.md`), com rolagem. As abas precisam continuar cabendo em 667x375 com alvo de toque de 44 px, inclusive junto com a `Top 100` do item **Leaderboard global**, o que pode exigir abas mais estreitas. Nome da aba (sugestão: `UPDATES`), posição entre as outras, se a data de lançamento aparece, se quem entra pela primeira vez vê o selo e as linhas da `1.0.0`: a definir.

**Tasks relacionadas, na mesma tela:** [tela-de-profile/001](../tela-de-profile/001-aba-de-profile-no-loadout.md) e [menu-de-shop/002](../menu-de-shop/002-loja-como-aba-do-loadout.md).

### Objetivo
O jogador ver, em poucas linhas, o que o jogo oferece e o que mudou, e ser avisado quando houver versão nova. O registro entra no fluxo de conclusão das tasks, para a lista não ficar desatualizada.

### Escopo
- Aba `UPDATES` na tela de loadout, a última à direita, só leitura, com rolagem, em inglês, da versão mais nova para a mais antiga.
- Textos em config: a 1.0.0 por categoria; as seguintes em lista simples.
- Selo `NEW`, com a última versão vista salva por jogador.
- Ajuste do fluxo de Done, do template de task, do GDD e do `ui-guide.md`.

### Fora de escopo
- Aba Top 100.
- Pop-up, imagens, tradução, data de lançamento e recompensa por ler.
- Edição dos textos fora do código.
- Mudanças internas e itens do backlog ainda não feitos.

### Regras e decisões

**Confirmadas pelo usuário**
- O selo `NEW` fica na aba até ela ser aberta.
- Quem entra pela primeira vez, ou tem dados sem esse registro, não vê o selo: a versão atual é gravada, e o selo só aparece na próxima.
- A versão do topo da config é a em andamento. Ao concluir uma task, a skill pergunta se ela já foi publicada; se sim, abre a próxima.
- A 1.0.0 é um resumo por categoria, sem citar loja nem itens pagos, cujos IDs estão em 0 (`src/shared/UnlockConfig.luau` e `src/shared/ProductConfig.luau`).

**Do plano aprovado**
- As abas passam de 110 para 82 px de largura, com vão de 6 (eram 90 e 8 no plano aprovado). São as medidas da task [leaderboard/001](../leaderboard/001-leaderboard-global.md), em desenvolvimento ao mesmo tempo, que altera a mesma config.
- O selo é vermelho, parado, à direita da aba, e não captura toques.
- A lista aparece mesmo sem dados carregados; só o selo depende deles.
- Linha acrescentada a uma versão já vista não reacende o selo.
- Task que volta de Done com a linha já publicada: se o jogador percebe a correção, ela entra como linha nova na versão em andamento, e a antiga fica como foi publicada (confirmado pelo usuário após o QA). Se a versão da linha ainda não foi publicada, a linha é revista.
- Uma versão só é aberta junto com a primeira linha dela.
- A tela continua abrindo em `Loadout`. `Deploy`/`Confirm`, `T`, a contagem do respawn e o escurecimento do fundo não mudam. Quem morre com a aba aberta fica nela, e o aviso amarelo continua só em `Loadout`.

**Dados e segurança**
- O client avisa só "abri a aba", sem enviar versão. O server grava a versão dele, com rate limit, e ignora qualquer argumento.
- A versão salva nunca diminui.
- A comparação é por número: `1.0.10` é maior que `1.0.9`.
- Sem sessão de dados, não há selo nem gravação.

| Caso de borda | Comportamento |
| --- | --- |
| Jogador novo, ou registro antigo sem o campo | Sem selo; a versão atual é gravada assim que os dados carregam |
| Dados carregando, falha ou sessão perdida | Lista normal, sem selo; nada é gravado |
| Aba aberta antes de os dados chegarem | O client lembra e avisa o server quando eles chegam; o selo não aparece |
| Servidores em versões diferentes | O server antigo não mostra o selo nem diminui o valor salvo |
| Rollback | O valor salvo continua maior, sem selo. Relançar com o mesmo número não avisa quem já viu |
| Versão salva ilegível | Vale como vazia, e não invalida o registro (o `isReadable` do `DataService` encerraria a sessão inteira) |
| Saída do servidor sem abrir a aba | O selo continua na próxima entrada |

**Textos da 1.0.0 (usar exatamente estes)**

| Categoria | Linhas |
| --- | --- |
| `GAME` | `Capture the Flag: first team to 5 wins!`<br>`Sprint, crawl and lean around corners` |
| `WEAPONS` | `21 weapons, from pistols to the Minigun`<br>`Throw grenades or hide in smoke`<br>`Pick up weapons dropped on the ground` |
| `BUILDING` | `Dig dirt and use it to build`<br>`Build walls, ramps, floors, ladders and more`<br>`Fix damaged builds with your hammer` |
| `GADGETS` | `Heal your team or give them shields`<br>`Drop a Dirt Box or mark enemies with Binoculars` |
| `MAPS` | `3 maps: Trenches, Canyon and Forest`<br>`Vote for the next map after every match` |
| `BOTS` | `12 vs 12: bots fill the empty spots` |
| `PROGRESS` | `Earn XP, level up and unlock new gear`<br>`Check your stats in the Profile tab` |

As 21 armas são 13 primárias (sem a Vector, que é do Starter Pack) e 8 secundárias.

**Larguras das abas em 667x375**

A janela tem 600 px no fator 1, e as abas vão de x = 10 a no máximo 590. O texto de 7 letras em tamanho 18 ocupa até 75,6 px (`FontCharacterWidth` 0,6). O selo foi calculado com cerca de 28 px, mais 4 de vão.

| Abas | Largura | Vão | Fim das abas | Fim com o selo |
| --- | --- | --- | --- | --- |
| 3 (hoje) | 110 | 8 | 356 | não há |
| 4 | 110 | 8 | 474 | 506 |
| **4 (esta task)** | **82** | **6** | **356** | **388** |
| 5 | 110 | 8 | 592, passa de 590 | 624, sai da janela |
| **5 (com a Top 100)** | **82** | **6** | **444** | **476** |

Com 82 px sobram 3,2 px de cada lado do texto, e o alvo de toque fica em 82x44. A aba tem cerca de 580x219 px de área, então a 1.0.0 rola.

## Plano de execução

1. **Config e versões:** criar `src/shared/UpdatesConfig.luau`, com as versões (a do topo é a em andamento), os textos acima, as medidas, as cores próprias, o nome do atributo e o limite de pedidos. Uma versão aceita linhas por categoria ou lista simples. Criar `src/shared/Modules/VersionModule.luau`, que valida e compara versões `X.Y.Z` por número.
2. **Dados:** acrescentar `Meta.LastSeenUpdate = ""` ao tipo e aos padrões de `src/server/Data/DataSchema.luau` (linhas 57 e 94). O `Reconcile` preenche o campo ausente, sem subir o `VERSION`. Em `src/server/Data/DataService.luau`, criar a leitura e a gravação, só com sessão ativa. Não incluir o campo no `isReadable` (linhas 95-102): valor ilegível é tratado como vazio.
3. **Server:** declarar o `RemoteEvent` `UpdatesSeen`, sem argumentos, em `default.project.json` (junto de `GetProfile`, linha 168). Criar `src/server/Updates/UpdatesService.luau` e `UpdatesController.server.luau`, e chamar o `init` em `src/server/init.server.luau`.
   - Ao carregar a sessão (`DataService.observeSession`): com o campo vazio ou ilegível, gravar a versão atual; senão, publicar no `Player` o atributo de versão não vista quando a salva for menor.
   - Ao receber `UpdatesSeen`: aplicar o rate limit (`src/server/Modules/RateLimiterModule.luau`, limpo na saída), gravar a versão do server se for maior que a salva e retirar o atributo.
   - Sessão perdida retira o atributo.
4. **Client:** criar `src/client/Updates/UpdatesPanel.luau` e `UpdatesServiceClient.luau`, com a estrutura de `src/client/Profile/`, mas sem estado de carregamento. Montar os blocos com `src/client/Settings/SettingsElements.luau`, tendo `ProfileElements.createSection` como modelo. Extrair a rolagem de `src/client/Shop/ShopPanel.luau` (linhas 33-90) para um módulo comum e usá-lo nas duas abas, sem mudar a loja. A lista volta ao topo ao abrir a aba.
5. **Integração na tela de loadout:**
   - `src/client/Loadout/LoadoutTabs.luau` (linhas 14-21): a aba e o método que mostra o selo, à direita dela.
   - `src/client/Loadout/LoadoutLayout.luau` (linhas 16-28 e 165-177): a área da aba, na largura toda.
   - `src/client/Loadout/LoadoutScreen.luau` (linhas 94-124, 146-182, 202-209 e 281-295): mostrar, criar, fechar e destruir o painel. O arquivo já tem quase 300 linhas: a lógica fica no painel.
   - `src/shared/LoadoutConfig.luau` (linha 110): `TabWidth` de 110 para 82 e `TabGap` de 8 para 6, se a task da Top 100 ainda não tiver mudado.
   - O selo some na hora em que a aba é aberta, sem esperar o server.
6. **Fluxo de trabalho:**
   - `.claude/skills/start-dev-pending/implementation.md`, etapa 5: ao confirmar o Done, perguntar se a versão do topo já foi publicada e, se sim, abrir a próxima, com o número confirmado pelo usuário. Se o jogador percebe a mudança, propor a linha em inglês e gravá-la em `src/shared/UpdatesConfig.luau`; senão, registrar "nenhuma" na task. Tudo antes do commit da etapa 6, para ir junto nele.
   - Na mesma etapa: task que volta de Done e é concluída de novo tem a linha revista, não duplicada. Enquanto a 1.0.0 estiver em andamento, o resumo só muda se surgir algo que ele não cobre, sem passar de 15 linhas.
   - `.claude/skills/new-feature/template_task.md`: campo "Novidade para o jogador" (a linha em inglês ou "nenhuma").
   - `docs/task-status.md`: citar o registro da novidade na regra do Done.
   - As skills `/qa`, `/start-dev-pending` e `/new-feature` já remetem ao `implementation.md` e não mudam.
7. **Documentação:** registrar a aba, o selo e as regras em `docs/game-design.md` (abas da tela de loadout) e o selo de aba em `docs/refs/ui-guide.md`.

## Plano de testes

Código: `stylua`, `selene` e build do Rojo. Os testes de versão salva no Studio exigem o acesso à API do DataStore ligado, porque sem ele o ProfileStore só simula a sessão. Para trocar de versão, altere temporariamente a do topo de `UpdatesConfig`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Abrir `UPDATES` antes do primeiro spawn, vivo e morto | Lista com os textos aprovados; `Deploy`/`Confirm` funcionam |
| 2 | Telas | 667x375 e tela grande, com e sem selo e com killfeed longo | Abas sem corte, toque de 44 px e rolagem até o fim |
| 3 | Versão nova | Entrar com a `1.0.0`, subir a config para `1.0.1`, entrar, abrir a aba e reentrar | O selo aparece, some ao abrir e não volta |
| 4 | Comparação por número | Salvar `1.0.9` e subir a config para `1.0.10` | O selo aparece |
| 5 | Rollback ou server antigo | Salvar `1.0.2`, voltar a config para `1.0.1` e abrir a aba | Sem selo; o valor salvo continua `1.0.2` |
| 6 | Sem dados | Simular falha de sessão; em outra rodada, abrir a aba durante o carregamento | Lista normal, sem selo e sem erro; na segunda, o selo não aparece depois |
| 7 | Primeira entrada e registro antigo | Entrar com registro novo e com um sem o campo | Sem selo, versão atual gravada e demais dados intactos |
| 8 | Valor salvo ilegível | Gravar um valor inválido em `Meta.LastSeenUpdate` e entrar | Sem selo, versão atual gravada e sessão mantida |
| 9 | Pedido inválido vindo do client | Disparar `UpdatesSeen` em sequência e com argumentos pelo console do client | Limite aplicado, argumentos ignorados, só a versão do server é gravada |
| 10 | Regressão | `Equip`, loja (rolagem e compra), Profile, reabrir a tela e morrer com `UPDATES` aberta | Tudo igual a antes; a tela abre em `Loadout`, e a morte mantém a aba |
| 11 | Fluxo de Done | Simular a conclusão de uma task visível e de uma interna, com a versão já publicada e não publicada | Linha proposta só na visível; versão nova só quando a do topo já foi publicada |

## Critérios de aceite

- [ ] A aba mostra as versões da mais nova para a mais antiga, em inglês, e a tela continua abrindo em `Loadout`.
- [ ] A 1.0.0 mostra exatamente os textos aprovados, por categoria.
- [ ] As quatro abas e o selo cabem em 667x375, com espaço calculado para a quinta.
- [ ] O selo aparece só com versão não vista e dados carregados, nunca na primeira entrada, e some de vez ao abrir a aba.
- [ ] O client não consegue escolher a versão gravada.
- [ ] Incluir uma linha ou versão exige mexer só na config.
- [ ] O fluxo de Done propõe e registra a novidade, e pergunta se a versão já foi publicada.

## Checklist

### Implementação
- [x] 1. `UpdatesConfig` e `VersionModule`
- [x] 2. Campo no `DataSchema` e leitura e gravação no `DataService`
- [x] 3. Remote, service, controller e atributo no server
- [x] 4. Painel, comunicação e rolagem comum no client
- [x] 5. Aba, selo e largura das abas na tela de loadout
- [x] 6. Fluxo de Done, template e `task-status.md`
- [x] 7. GDD e `ui-guide.md`

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Build do Rojo sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- **2027-01-01, só pela análise do código:** nenhum bug no código do jogo e 1 bug de gravidade baixa no fluxo de Done (BUG-1). Os cenários 1 e 3 a 10 estão de acordo no código; o 2 (telas) depende do Studio, e o 11 falha só no caso do BUG-1. Nada foi executado no Studio.
- **2027-01-01, código e Studio (incompleto):** BUG-1 corrigido e nenhum bug novo.
  - **Passou no Studio:** início sem erros nem avisos `[Updates]`; cinco abas em 667x375 e 1378x772 sem corte; aba antes do primeiro spawn, vivo e morto; rolagem e volta ao topo; rajada no Remote; loja, Profile, Top 100 e `Equip`.
  - **Passou só simulado:** selo `NEW` (atributo ligado à mão: testa o client e o Remote).
  - **Não testado:** comparação real de versões e gravação da versão vista, registro antigo ou ilegível, falha de dados e toque em aparelho real.

## Bugs encontrados

- [x] BUG-1 (baixa): o fluxo de Done pode abrir uma versão sem nenhuma linha, e o selo `NEW` apareceria para todos sem novidade. Acontece quando uma task volta de Done e a linha dela já saiu em uma versão publicada, ou quando a linha proposta é recusada depois de a versão ter sido aberta. Arquivo: `.claude/skills/start-dev-pending/implementation.md`, etapa 5. Corrigido em 2027-01-01; retestado pelo QA na leitura do fluxo.

## Pendências e observações

- **Alvo de toque:** o code review calculou cerca de 42 px em 667x375, mas o QA mediu no Studio 81,9 x 43,96 px por aba.
- **Falta para concluir:** o usuário vai testar o selo com uma versão nova de verdade (cenários 3 a 5).
- **Killfeed:** confirmado no Studio em 667x375. Com a Top 100 na tela, uma linha com mais de cerca de 150 px, na segunda posição da lista, cobre o selo por até 5 s, e uma de 216 px cobre também o fim do texto `UPDATES`. Uma linha comum (121 px) não chega lá. O usuário decidiu aceitar como está.
- **Top 100 em paralelo:** a task leaderboard/001 está em Dev Doing e altera `LoadoutTabs`, `LoadoutLayout`, `LoadoutScreen`, `LoadoutConfig`, `DataSchema`, `DataService`, `init.server.luau` e `default.project.json`. Reler cada arquivo antes de editar e preservar as mudanças dela. Conferir as duas juntas no Studio.
- **Top 100:** quando for feita, entra antes de `UPDATES`, que continua a última.
- **Publicar no meio de uma versão:** quem já a viu não recebe selo pelas linhas seguintes. Por isso, cada publicação com novidade deve fechar a versão.
- **Itens pagos:** quando os IDs forem cadastrados, a loja pode entrar como uma linha na versão em andamento.
- **Linhas do código:** os números citados são de 2027-01-01 e podem mudar.
