# 001 - Leaderboard global (Top 100)

- **Status:** Done
- **Criada em:** 2027-01-01
- **Novidade para o jogador:** `Check your stats and the Top 100 players` (na 1.0.0, no lugar da linha do Profile)

## Descrição

### Demanda original
"Leaderboard global (Top 100)". Item do backlog (Release 1.0.0):

> **Leaderboard global (Top 100):** ranking de todos os tempos, entre todos os servidores, com os 100 melhores jogadores em cada uma de seis categorias: maior nível (ordenado pela XP total), mais kills, mais headshots, mais bandeiras capturadas, mais vitórias e mais tempo de jogo. Não há ciclo semanal nem ranking que zera. É visto em uma aba nova da tela de loadout, `Top 100`, ao lado de `Loadout`, `Shop` e `Profile`, com a troca de categoria, posição, nome e valor em cada linha, o próprio jogador destacado quando está no top 100 e o valor dele mostrado mesmo quando não está, em textos em inglês, com rolagem e cabendo em 667x375. Nível, kills, headshots e tempo de jogo usam os valores que o `DataService` já salva. Vitórias e bandeiras só contam no ranking com pelo menos 1 jogador no time inimigo (na captura ou no fim da partida), para ninguém subir jogando só contra bots: são contadores próprios, salvos à parte e começando em 0, sem mudar os números do Profile. A XP feita contra bots continua valendo, porque já é metade. Os valores são publicados somente pelo server, em um `OrderedDataStore` por categoria com o `UserId` na chave, e quem já jogava entra no ranking ao voltar ao jogo. O server guarda o top 100 em cache e o atualiza a cada 5 minutos (valor inicial, em config), para não estourar os limites do DataStore, e o client só pede a leitura. Bots não aparecem, e o leaderboard nativo da lista de jogadores do Roblox não é usado, porque ela fica desativada. Valores iguais dividem a mesma posição, e a foto do avatar aparece só nos 3 primeiros, para a lista ficar leve no Mobile. As contas do criador ficam fora, por uma lista de `UserId` em config, e o Studio grava em um ranking separado do publicado. Não há recompensa para quem está no topo. Visual da aba e das linhas: a definir. _(Dificuldade: Alta · Custo: M)_

**Usa:** [estatisticas-do-jogador/001](../estatisticas-do-jogador/001-contagem-de-estatisticas.md), [xp-e-level/001](../xp-e-level/001-xp-e-level.md) e a tela de [tela-de-profile/001](../tela-de-profile/001-aba-de-profile-no-loadout.md).

### Objetivo
Hoje o jogador só vê os próprios números. O ranking permanente, entre todos os servidores, dá um objetivo de longo prazo e mostra como ele está em relação aos outros.

### Escopo
- Seis rankings: nível, kills, headshots, bandeiras capturadas, vitórias e tempo de jogo.
- Dois contadores novos salvos: vitórias e bandeiras com pelo menos 1 jogador real no time inimigo.
- Publicação só pelo server e cache do top 100, renovado a cada 5 min.
- Leitura pelo client, só como pedido.
- Aba `TOP 100` na tela de loadout, com seis categorias, lista com rolagem, foto nos 3 primeiros e linha própria fixa.

### Fora de escopo
- Recompensas e ranking semanal ou que zera.
- Perfil de outros jogadores.
- Posição exata de quem está fora do top 100.
- Leaderboard nativo do Roblox.
- Mudanças na XP ou nos números do Profile.

### Regras e decisões

**Decididas pelo usuário**
- **Visual:** categorias em grade 2 x 3 à esquerda e lista à direita, com os 3 primeiros em linhas maiores com foto e a linha do próprio jogador fixa embaixo.
- **Nível:** usa a XP total como está, inclusive a integral de fim de partida e de tempo jogado contra bots.
- **Contas excluídas:** as do criador e as de quem testa no Studio. A lista fica só no server, em `src/server/Leaderboard/LeaderboardExclusions.luau`, começa vazia, e o usuário passa os `UserId` antes de publicar.

**Aprovadas no plano**
- O `architecture.md` ganha uma exceção, só para os rankings: `src/server/Data/LeaderboardStore.luau` também acessa DataStore.
- A categoria de nível mostra `LVL 12` e, menor, `18,230 XP`.
- Empate no formato 1, 2, 2, 4. Na categoria de nível, só há empate com a XP total igual.
- Valor 0 não entra no ranking.
- Aparece o `DisplayName`.
- Conta excluída vê o próprio valor com `NOT RANKED`. Se já estava gravada, é filtrada da lista e removida do ranking.
- `FLAGS` e `WINS` mostram o aviso `ONLY VS REAL PLAYERS`, porque os números são menores que os do Profile.
- As quatro abas do topo passam a 82 px, para não irem por baixo do killfeed no celular.

**Contagem**
- `RankedWins` e `RankedFlagsCaptured` começam em 0, sem converter o que já foi salvo.
- Vale ter pelo menos 1 jogador no time inimigo no momento da captura ou no fim da partida. Bots não contam, e um time inimigo vazio também não.
- `Wins` e `FlagsCaptured`, usados no Profile, continuam contando como hoje.
- Kills e headshots já são só entre jogadores.

**Lista e valores**
- O valor da linha própria é o do momento do pedido. A lista vem do cache e pode estar alguns minutos atrasada.
- Contas excluídas e contas que o Roblox não devolve (como as banidas) saem da lista. As posições são calculadas depois disso, e a lista pode ter menos de 100 linhas.
- A aba abre sempre em `LEVEL`, e a tela de loadout continua abrindo em `Loadout`.
- Ao sair da lista de exclusão, a conta volta ao ranking na próxima vez que jogar.
- A exclusão vale também no ranking do Studio.

**Layout**

Valores iniciais, em pixels na medida de referência da tela, a conferir no Studio. A área mínima da aba é 580x206.

| Parte | Medida |
| --- | --- |
| Abas do topo | 82 de largura, vão de 6, área de toque de 44 de altura |
| Coluna das categorias | 178 de largura |
| Botões de categoria, 2 x 3 | 86 x 54 cada, vão de 6, texto 13 |
| Avisos abaixo dos botões | 26 de altura, até 2 linhas, texto 11 |
| Vão entre as colunas | 10 |
| Coluna da lista | 392 de largura (o que sobra) |
| Cabeçalho da lista | 18 de altura, texto 11 |
| Área com rolagem | 156 de altura no mínimo; cresce em telas altas |
| Linhas 1 a 3 | 32 de altura, foto de 28 |
| Linhas 4 a 100 | 22 de altura |
| Vão entre as linhas | 1 |
| Linha do próprio jogador | 28 de altura, fixa, 4 abaixo da lista |
| Colunas da linha | posição 44, nome com o que sobra, valor 150 |
| Texto das linhas | 13; a XP total, 11 |

- Aparecem 5 ou 6 linhas sem rolar, além da linha própria.
- Só os seis botões e as abas são tocáveis. As linhas não são.
- Categoria marcada em amarelo com texto escuro; as outras em `SelectedCardColor` com texto branco.
- A linha do jogador usa `SelectedCardColor` e barra amarela de 3 px à esquerda, na linha fixa e dentro da lista.
- Nome longo é cortado com reticências.

**Textos em inglês**

| Categoria (botão) | Título da coluna de valor | Exemplo de valor |
| --- | --- | --- |
| `LEVEL` | `LEVEL` | `LVL 12` e `18,230 XP` |
| `KILLS` | `KILLS` | `1,234` |
| `HEADSHOTS` | `HEADSHOTS` | `321` |
| `FLAGS` | `FLAGS CAPTURED` | `45` |
| `WINS` | `WINS` | `67` |
| `PLAY TIME` | `PLAY TIME` | `12h 05m` |

A aba é `TOP 100`. Os outros títulos da lista são `RANK` e `PLAYER`, e a posição aparece como `#1`.

| Situação | Texto |
| --- | --- |
| Carregando | `Loading...` |
| Lista vazia | `No players here yet. Be the first!` |
| Indisponível | `Top 100 is not available right now` |
| Jogador fora do top 100 | `NOT IN TOP 100` no lugar do nome, `-` na posição e o valor dele |
| Conta excluída | `NOT RANKED` no lugar do nome, `-` na posição e o valor dela |
| Dados do jogador não carregados | `STATS NOT AVAILABLE`, sem valor |
| Nome que não pôde ser lido | `Player` |
| Aviso fixo | `UPDATES EVERY 5 MIN` (os minutos vêm da config) |
| Segunda linha do aviso, em `FLAGS` e `WINS` | `ONLY VS REAL PLAYERS` |

- Com a mensagem de indisponível, tocar de novo na aba ou na categoria repete o pedido.
- Resposta de um pedido antigo (outra categoria, aba trocada ou tela fechada) é ignorada.

**Armazenamento**

| Categoria | Valor gravado | Jogo publicado | Studio |
| --- | --- | --- | --- |
| Nível | `Progress.Xp` | `Leaderboard_Level` | `LeaderboardStudio_Level` |
| Kills | `Stats.Kills` | `Leaderboard_Kills` | `LeaderboardStudio_Kills` |
| Headshots | `Stats.Headshots` | `Leaderboard_Headshots` | `LeaderboardStudio_Headshots` |
| Bandeiras | `Stats.RankedFlagsCaptured` | `Leaderboard_Flags` | `LeaderboardStudio_Flags` |
| Vitórias | `Stats.RankedWins` | `Leaderboard_Wins` | `LeaderboardStudio_Wins` |
| Tempo de jogo | `Stats.PlayTimeSeconds` | `Leaderboard_PlayTime` | `LeaderboardStudio_PlayTime` |

- Chave `User_<UserId>`, a mesma do `PlayerData`, no escopo padrão (`global`).
- Os nomes não podem mudar depois de publicados: o ranking começaria vazio, e os modelos de RTBF deixariam de valer.

## Plano de execução

As linhas citadas são as do código na criação da task.

1. **Config** (`src/shared/LeaderboardConfig.luau`): categorias na ordem dos botões, textos, medidas, intervalos de atualização, publicação e nova tentativa, limite de pedidos, prefixos dos dois ambientes e o tipo da resposta. Cores do `UiConfig` e do `SettingsConfig.Menu`.
2. **Contadores salvos:** `RankedWins` e `RankedFlagsCaptured` em `Stats` (`src/server/Data/DataSchema.luau:9-23, 71-85`) e em `CounterName` (`src/server/Data/DataService.luau:27-37`). `VERSION` continua 1: o `Reconcile` roda antes da validação (`DataService.luau:113-114`) e completa os registros antigos.
3. **Contagem:**
   - Criar em `src/shared/Modules/ParticipantModule.luau` uma função que diz se há jogador real no time inimigo, a partir da conta de `ScoreService.getTeamXpScale` (`src/server/Scoreboard/ScoreService.luau:36-49`). O `ScoreService` passa a usá-la, com o mesmo resultado de hoje: contra um time vazio e sem bots, a XP continua inteira.
   - Em `src/server/Match/MatchService.luau`, `onCapture` (`:175`) e `recordResults` (`:57`, ainda com os times formados) informam isso ao `src/server/Stats/StatsService.luau` (`:211-217`), que soma o contador normal e, se for o caso, o do ranking.
4. **Acesso aos rankings** (`src/server/Data/LeaderboardStore.luau`): abre os seis `OrderedDataStore` do ambiente (`RunService:IsStudio()`), grava com `SetAsync`, remove com `RemoveAsync` e lê uma página de 100 em ordem decrescente, com valor mínimo 1. Tudo com `pcall` e log. Grava o total, nunca um incremento, arredondado para inteiro.
5. **Publicação** (`src/server/Leaderboard/LeaderboardService.luau`, iniciado em `src/server/init.server.luau` depois do `StatsService`):
   - Ao carregar os dados (`DataService.observeSession`), a cada 5 min e na saída.
   - Na saída, `src/server/Player/PlayerController.server.luau` (`:14-21`) chama a publicação antes do `release`. Os valores são copiados na hora e a gravação roda em outra thread, sem atrasar o `release`.
   - Ler com `getXp` e `getStats`, que não pausam. Sem sessão (`getXp` devolve `nil`), não publica.
   - Gravar só o que mudou desde a última gravação aceita, com envios espaçados. Valor 0 e conta excluída não são gravados.
   - Falha de gravação fica para o ciclo seguinte. Liberar o estado de quem saiu.
6. **Cache e nomes** (`LeaderboardService` e `src/server/Leaderboard/LeaderboardNames.luau`):
   - Ler as seis categorias no início do servidor e a cada 5 min, espaçadas. O pedido do client nunca provoca leitura.
   - Falha mantém o cache anterior e tenta de novo depois de uma espera menor. Sem nenhum cache, a categoria fica indisponível, e não vazia.
   - Nomes por `UserService:GetUserInfosByUserIdsAsync`, em lote e guardados em memória. Quem está no servidor usa o `DisplayName` do `Player`. Os `UserId` negativos do teste local não vão na consulta.
   - Se a consulta funcionou e a conta não veio, a linha sai. Se a consulta falhou, aparece `Player` até a próxima atualização.
   - Filtrar as contas excluídas, pedir a remoção delas e só então calcular as posições com empate.
7. **Remote `GetLeaderboard`** (`RemoteFunction` em `default.project.json`) e `src/server/Leaderboard/LeaderboardController.server.luau`: valida a categoria (texto e existente na config), aplica o `RateLimiterModule` e o limpa na saída. Retorna `{ Success, Message }`, as linhas de uma categoria e a situação do próprio jogador (posição, fora da lista, excluído ou sem dados). Não espera os dados do jogador carregarem para devolver a lista.
8. **Formato de tempo:** mover `formatPlayTime` de `src/client/Profile/ProfileFormat.luau:16` para `src/shared/Modules/NumberFormatModule.luau`, usado pelas duas abas.
9. **Painel** (`src/client/Leaderboard/`): `LeaderboardServiceClient.luau` (`InvokeServer` com `pcall`), `LeaderboardPanel.luau` (estados e descarte de resposta antiga, no modelo do `ProfilePanel`) e `LeaderboardRow.luau`. As linhas são criadas uma vez e reaproveitadas ao trocar de categoria, e a lista volta ao topo. Foto por `rbxthumb`, só nas 3 primeiras linhas. Entrada pelo `EntranceModule`, só dos blocos da aba, e não das 100 linhas.
10. **Aba na tela de loadout:** quarta aba em `src/client/Loadout/LoadoutTabs.luau:14-21`, coluna em `LoadoutLayout.luau:173-174`, `TabWidth` e `TabGap` em `src/shared/LoadoutConfig.luau:110-113` e, em `LoadoutScreen.luau`, mostrar, repetir, fechar e destruir o painel.
11. **Documentos:**
    - `docs/game-design.md`: seção do leaderboard, quarta aba do loadout e os dois contadores novos.
    - `docs/refs/ui-guide.md`: linha de ranking, destaque dos 3 primeiros e grade de categorias, depois de aprovado o visual.
    - `docs/architecture.md`: exceção do `LeaderboardStore` na seção Dados.

    Essas mudanças fazem parte da implementação, não da criação desta task.

## Plano de testes

No Studio, com **Enable Studio Access to API Services** ligado, salvo onde indicado. Para não esperar 5 min, reduzir os intervalos da config durante o teste e restaurá-los depois.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Jogar, ganhar XP, esperar a publicação e a atualização, abrir `TOP 100` | O jogador aparece na categoria certa, destacado, com o valor do Profile |
| 2 | Troca de categoria | Tocar nas seis, inclusive depressa | Título, valores e avisos certos; só a última categoria tocada aparece |
| 3 | Vitória e captura só contra bots | Capturar e vencer sem jogador no time inimigo | O Profile sobe; `WINS` e `FLAGS` do ranking, não |
| 4 | Vitória e captura contra jogador | 2 clients, um em cada time; capturar e vencer | Sobem o Profile e o ranking |
| 5 | XP da bandeira | Capturar contra time só de bots e contra time com jogador | Metade e inteira, como antes |
| 6 | Registro antigo | Entrar com uma conta salva antes da task | Abre sem aviso de formato inválido, com os contadores do ranking em 0 |
| 7 | Empate | Gravar 4 contas no ranking do Studio, com a 2ª e a 3ª iguais | Posições 1, 2, 2, 4 |
| 8 | Lista vazia e valor 0 | Abrir uma categoria sem ninguém | `No players here yet. Be the first!`; quem tem 0 não aparece |
| 9 | Lista com 100 | Preencher o ranking do Studio com mais de 100 contas | 100 linhas, rolagem fluida, foto só nas 3 primeiras |
| 10 | Fora do top 100 | Com a lista cheia, entrar com um valor menor | `NOT IN TOP 100`, `-` e o valor próprio |
| 11 | Conta excluída | Pôr em `LeaderboardExclusions.luau` uma conta já gravada | Sai da lista e do ranking; vê `NOT RANKED` e o próprio valor |
| 12 | Conta banida e falha de nomes | Gravar o ID de uma conta banida; depois forçar erro na consulta | A linha some no primeiro caso; aparece `Player` no segundo |
| 13 | API desligada | Desligar o acesso à API e abrir a aba | `Top 100 is not available right now`; partida, `Deploy` e Profile funcionam |
| 14 | Falha depois de haver cache | Forçar erro na leitura com a lista já carregada | A lista anterior continua |
| 15 | Sem sessão de dados | Forçar `DataService.getXp` a devolver `nil` | Nada é publicado; `STATS NOT AVAILABLE` na linha própria |
| 16 | Saída do servidor | Com 2 clients, ganhar XP e sair antes da publicação periódica | O valor final é publicado e o registro é salvo |
| 17 | Pedido inválido | Pelo console do client, chamar `GetLeaderboard` com número, tabela, texto inexistente e em sequência | Tudo recusado, sem erro no server e sem nova leitura do DataStore |
| 18 | Celular 667x375 | Emular o aparelho com killfeed e widget de XP na tela; nome de 20 letras, nível de 3 dígitos e XP acima de 1 milhão | Nada cortado nem sobreposto; alvos de pelo menos 44 px |
| 19 | Tela grande | Abrir em 1920x1080 | A lista cresce e as colunas continuam alinhadas |
| 20 | Regressão do loadout | `Equip`, `Deploy`, `Confirm`, `T`, `Shop`, `Profile` e morrer com a aba aberta | Igual a antes; a tela abre em `Loadout` e a aba atual se mantém na morte |
| 21 | Jogo publicado | Entrar em dois servidores e comparar depois da atualização | Mesma lista, sem os dados do ranking do Studio |

## Critérios de aceite

- [ ] As seis categorias mostram até 100 jogadores na ordem certa, sem bots nem contas excluídas.
- [x] Com os dados carregados, o jogador sempre vê o próprio valor, e fica destacado quando está na lista.
- [x] Vitórias e bandeiras do ranking só contam com jogador real no time inimigo, e os números do Profile e a XP não mudam.
- [ ] Valores iguais dividem a mesma posição.
- [ ] O client não altera nenhum valor nem provoca leitura do DataStore.
- [x] Falha do DataStore não trava a tela, a partida nem o salvamento.
- [ ] O Studio e o jogo publicado usam rankings separados.
- [x] Em 667x375 nada é cortado, e todo alvo de toque tem pelo menos 44 px.

## Checklist

### Implementação
- [x] 1. `LeaderboardConfig`
- [x] 2. Contadores `RankedWins` e `RankedFlagsCaptured`
- [x] 3. Contagem com jogador real no time inimigo
- [x] 4. `LeaderboardStore`
- [x] 5. Publicação na carga, periódica e na saída
- [x] 6. Cache, nomes, empates e exclusões
- [x] 7. Remote `GetLeaderboard`
- [x] 8. Formato de tempo compartilhado
- [x] 9. Painel da aba
- [x] 10. Aba `TOP 100` na tela de loadout
- [x] 11. GDD, `ui-guide.md` e `architecture.md` atualizados

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Build do Rojo sem erros
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## QA

- **01/01/2027, só código:** incompleto. Nenhum bug. Falta o teste no Studio, que não foi autorizado. Os cenários 1 a 20 passaram na leitura do código, e o 21 só pode ser verificado com o jogo publicado.
- **Depois do code review:** a pedido do usuário, as categorias passaram a ser gravadas ao mesmo tempo na saída do jogador, e o client espera 0,15 s antes de pedir a lista ao trocar de categoria. As duas mudanças foram revisadas de novo e aprovadas.
- **OBS-1 (baixa):** uns 17 toques seguidos nas categorias ainda mostram `Top 100 is not available right now`; um novo toque resolve.
- **OBS-2 (baixa):** a conta excluída só é apagada do DataStore quando aparece entre os 100 lidos. Fora deles continua gravada, sem efeito visível.
- **OBS-3 (conferir no Studio):** em 667x375, com 3 linhas ou mais, o killfeed cobre o título da coluna de valor; com 4 ou 5, também os valores das primeiras linhas.
- **Dúvidas para o usuário:** uma segunda conta parada no time inimigo libera vitórias e bandeiras no ranking; no empate em 3º lugar, a 4ª linha é `#3`, mas pequena e sem foto. A dúvida sobre os `UserId` excluídos em `src/shared` foi resolvida: a lista foi para o server.

## Bugs encontrados

- Nenhum.

## Pendências e observações

### Pendências da implementação

- **Contas excluídas no server (decisão do usuário, 01/01/2027):** feito. A lista de `UserId` saiu de `src/shared/LeaderboardConfig.luau` e está em `src/server/Leaderboard/LeaderboardExclusions.luau`, para o client não conseguir lê-la.
- **Validação do usuário (01/01/2027 10:20):** testou no Studio, funcionou, e o visual foi aprovado. O `ui-guide.md` foi atualizado. O usuário não detalhou os cenários: ficam desmarcados os critérios que só foram conferidos pelo código (100 linhas, empate e client modificado) e a separação entre Studio e jogo publicado, que depende de publicar (teste 21).

### Ações do usuário

- **Para testar:** ligar o acesso à API no Studio, em File > Experience Settings > Security > Enable Studio Access to API Services. O registro dos jogadores (`PlayerData`) é o mesmo do jogo publicado: o que for ganho no teste fica salvo na conta.
- **Antes de publicar:** passar os `UserId` das contas do criador e de quem testa no Studio.
- **Exclusão de dados (RTBF):** no Creator Hub, em Configurations > Data stores manager > RTBF Deletion, criar os modelos abaixo, com escopo `global`. O `{UserId}` precisa ser escrito exatamente assim. O do `PlayerData` só é necessário se ainda não houver.

| Tipo | Data store | Padrão da chave |
| --- | --- | --- |
| `STANDARD` | `PlayerData` | `User_{UserId}` |
| `ORDERED` | `Leaderboard_Level` | `User_{UserId}` |
| `ORDERED` | `Leaderboard_Kills` | `User_{UserId}` |
| `ORDERED` | `Leaderboard_Headshots` | `User_{UserId}` |
| `ORDERED` | `Leaderboard_Flags` | `User_{UserId}` |
| `ORDERED` | `Leaderboard_Wins` | `User_{UserId}` |
| `ORDERED` | `Leaderboard_PlayTime` | `User_{UserId}` |

Os seis do Studio (`LeaderboardStudio_...`) também guardam `UserId` de quem testa. Cadastrá-los da mesma forma.

### Riscos

- **Limites do DataStore:** por servidor, o Roblox permite por minuto 5 + 2 por jogador leituras de lista e 30 + 5 por jogador gravações. O uso previsto é de 1,2 leitura por minuto e até 1,2 gravação por minuto por jogador, além das gravações na entrada e na saída.
- **Servidor fechando cheio:** 24 jogadores podem gerar 144 gravações de uma vez, e a fila aceita 30. Parte pode se perder e se corrige quando o jogador volta. Não atrasar o desligamento por isso.
- **Lote de nomes:** o limite de 200 contas por consulta e a ausência das contas banidas vêm do fórum do Roblox, não da documentação. Conferir no teste 12.
- **Dados do Studio:** uma conta que testa no Studio e não está na lista de exclusão leva para o ranking público o que ganhou nele.
- **VIP, 2x XP e ficar parado** aceleram os rankings de nível e de tempo. Aceito.

### Observações

- Não há imagem de referência de ranking em `docs/refs/ui/`. A base é o `ui-guide.md`, com a tela de loadout e o Scoreboard.
- Com as contas de teste na lista de exclusão, elas aparecem como `NOT RANKED` também no Studio. Para testar de novo, é preciso tirá-las da lista temporariamente.
