# 002 - Partida e resultado

- **Status:** Done
- **Criada em:** 2026-12-29
- **Release:** 1.0.0

## Descrição

### Demanda original
"Modo Captura a Bandeira"

Do item do backlog, a parte desta task:

"A partida dura 45 minutos: vence quem fizer 5 capturas primeiro ou, no fim do tempo, quem tiver mais capturas (placar igual dá empate). Ao acabar [...] começa outra partida, com a contagem do Scoreboard zerada e sem zerar a XP. Placar dos times com cronômetro no topo da tela (ref `docs/refs/ui/Placar/`), tela de vitória, derrota ou empate, e contagem de vitórias, derrotas, empates e bandeiras capturadas nas estatísticas."

Sobre o intervalo, palavras do usuário: "Renasce sozinho; Mescla os times, mas mantem os amigos no mesmo time (se não for possível jogue-o para o outro time mesmo)".

Depende da [001 - Bandeira e capturas](001-bandeira-e-capturas.md). A limpeza do mapa é a [003 - Reinício do mapa](003-reinicio-do-mapa.md).

### Objetivo
Dar começo, fim e recompensa à partida, e começar a próxima sem ninguém precisar sair do servidor.

### Escopo
- Partida de 45 minutos ou 5 capturas, com cronômetro no placar.
- Resultado de vitória, derrota ou empate.
- Novo sorteio dos times e renascimento automático.
- Scoreboard e placar zerados.
- Pontos, XP e estatísticas da bandeira.

### Fora de escopo
- Limpar o mapa e restaurar o monte (003).
- Telas de estatísticas e ranking.
- Coluna de capturas no Scoreboard.
- Sons, música e animação de vitória.
- Rebalanceamento de times durante a partida.

### Regras e decisões

**Partida**
- Começa junto com o servidor.
- Dura 45 minutos. Acaba antes na quinta captura de um time.
- No fim do tempo vence quem tiver mais capturas. Placar igual dá empate.

**Intervalo**
- O resultado fica 10 s na tela (valor inicial).
- Os personagens são recolhidos, sem contar morte nem deixar arma no chão.
- `Deploy`, `Switch Team` e a bandeira ficam bloqueados.
- Depois, a tela de loadout abre para todos, e cada um nasce ao tocar em `Deploy` (mudança pedida em 2026-12-29).
- Quem está na tela de loadout continua nela.

**Times** (confirmado)
- A cada nova partida os times são sorteados de novo, com os amigos juntos.
- Respeita os limites atuais: até 15 por time e no máximo 2 de vantagem.
- Amigo que não couber vai para o outro time.

**Recompensas** (confirmado)
- Capturar dá 100 pontos e devolver dá 25. Pegar não dá nada. Os pontos viram XP.
- Devolução pelo retorno automático não dá pontos.

**Estatísticas**
- Vitória, derrota ou empate conta para quem está em um time no fim da partida. Quem saiu não recebe.
- `FlagsCaptured` conta para quem capturou.

**O que zera e o que fica**
- Zeram: bandeiras, placar, cronômetro, Scoreboard e sequência de kills.
- Ficam: XP, nível, estatísticas salvas e escolha de loadout.

**Valores**
- Em `src/shared/MatchConfig.luau` e `src/shared/ScoreConfig.luau`.

## Plano de execução

1. Criar `src/shared/MatchConfig.luau` (duração, limite de capturas, tempo do resultado) e os pontos de captura e devolução em `src/shared/ScoreConfig.luau`.
2. Criar o `MatchService` (`src/server/Match/MatchService.luau`) com os estados jogando e resultado, publicando em atributos o estado, o fim do tempo e o vencedor. Inicializar em `src/server/init.server.luau`. O fim por capturas vem de um observador do `FlagService`.
3. Cronômetro no placar (`src/client/Flag/`), calculado a partir do fim publicado pelo server.
4. No `TeamService` (`src/server/Team/TeamService.luau`): recolher os personagens, recusar `Deploy` e `Switch Team` no resultado e renascer depois. Antes de remover o corpo, desligar as conexões de morte e retirar a primária (`StarterToolService.takePrimary`), para não contar morte nem largar arma.
5. Novo sorteio reaproveitando `src/server/Team/TeamAssigner.luau` e os amigos já consultados pelo `FriendQuery`, um jogador por vez em ordem sorteada, sem pausar a thread.
6. Zerar bandeiras e placar (`FlagService`), Scoreboard (`src/server/Scoreboard/ScoreService.luau`) e sequência (`StatsService.resetStreak`).
7. Pontos de captura e devolução por `ScoreService.reward`. Vitórias, derrotas, empates e bandeiras capturadas pelo `StatsService` (`src/server/Stats/StatsService.luau` e `src/server/Data/DataService.luau`), contados antes do novo sorteio.
8. Tela de resultado (`src/client/Match/`), com `VICTORY`, `DEFEAT` ou `DRAW` e o placar final, seguindo `docs/refs/ui-guide.md`.
9. Atualizar o `docs/game-design.md`: duração, fim, intervalo, sorteio de times, pontos, Scoreboard e estatísticas.

## Plano de testes

Para testar, reduzir na config a duração e o limite de capturas, e restaurar os valores no fim.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Fim por capturas | Fazer a quinta captura | Resultado na hora; outra partida começa sozinha |
| 2 | Fim por tempo e empate | Deixar o tempo acabar com placar diferente e igual | Vitória e derrota corretas; empate |
| 3 | Virada | Encerrar com um jogador vivo, um morto e um na tela de loadout | A tela de loadout abre para vivo e morto, e o outro continua nela; ninguém nasce sem `Deploy`; sem morte somada nem arma no chão |
| 4 | Times | Várias viradas com amigos e com número ímpar | Sorteio novo, amigos juntos quando cabe, no máximo 2 de vantagem |
| 5 | Entrada e saída | Entrar e sair durante o resultado | Sem erro; quem entra recebe time e espera o fim |
| 6 | Recompensas | Capturar, devolver e encerrar; sair e voltar | +100 e +25 no Scoreboard e na XP; estatísticas salvas uma vez |
| 7 | Zeragem | Conferir Scoreboard, placar e cronômetro na partida nova | Zerados; XP mantida |
| 8 | Pedido inválido | Disparar `Deploy`, `SwitchTeam` e `SetFlagHeld` pelo console no resultado | Recusados |
| 9 | Tela | Cronômetro e resultado em 667x375 e em tela grande | Cabem sem cobrir o essencial |

## Critérios de aceite

- [ ] A partida acaba por capturas ou por tempo, e outra começa sozinha.
- [ ] O resultado mostra vitória, derrota ou empate correto para cada time.
- [ ] Os times são sorteados de novo dentro dos limites.
- [ ] Pontos, XP e estatísticas são contados uma vez, só pelo server.
- [ ] Recolher os personagens não conta morte nem larga arma.
- [ ] Os valores ficam em 45 minutos e 5 capturas.
- [ ] O GDD registra a partida, o intervalo e as recompensas.
- [ ] Não há erros nem avisos novos no Output.

## Checklist

### Implementação
- [x] Configs da partida e dos pontos
- [x] `MatchService`
- [x] Cronômetro no placar
- [x] Recolhimento, bloqueio e renascimento
- [x] Novo sorteio dos times
- [x] Zeragem
- [x] Pontos e estatísticas
- [x] Tela de resultado
- [x] `docs/game-design.md` atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: com 3 jogadores: fim na 5ª captura, empate no tempo, XP de 200 e 50, estatísticas, ninguém nasce sozinho, pedidos recusados no intervalo, zeragem. Falta: ver a tela de resultado em 667x375 e entrar no servidor durante o resultado.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. Passou o que faltava: a tela de resultado e a votação cabem em 667x375; quem entra durante o resultado vê `Choose a Team`, tem a escolha e o `Deploy` recusados com `Wait for the next match`, não recebe XP da partida e nasce na partida nova.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Depois do code review foram corrigidas a morte no último instante e a câmera de morte no intervalo; essas duas correções não foram revisadas nem testadas.

- Sem a 003, a partida nova começa com o mapa, as caixas e os objetos soltos da anterior.
- Scoreboard, XP e estatísticas ainda não foram validados no Studio.
- O tempo do resultado (10 s) é sugestão do Product Owner.
