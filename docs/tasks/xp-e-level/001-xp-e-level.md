# 001 - XP e Level

- **Status:** Done
- **Criada em:** 2026-12-28

## Descrição

### Demanda original
"XP e Level". Item do backlog (Release 1.0.0): "cada jogador tem um nível e a XP acumulada, salvos no `DataService` e mantidos entre partidas e servidores. Os pontos ganhos na partida (kill, bônus de headshot, assist e os que entrarem no futuro) viram XP na hora em que são ganhos, 1 XP por ponto (valor inicial), e o nível sobe durante o jogo; a XP não zera quando a partida reinicia, e bonecos de teste, que não pontuam, não dão XP. A tela mostra uma barra de progresso com a XP atual e a necessária para o próximo nível e o número do nível, seguindo a ref `docs/refs/ui/Level/`, em textos em inglês e sem cobrir os controles no Mobile. XP, nível e subida de nível são contados e validados somente no server, um registro que falhou ao carregar não é sobrescrito, e os valores ficam em config."

**Depende de:** [scoreboard/001](../scoreboard/001-scoreboard.md) (pontos da partida) e [estatisticas-do-jogador/001](../estatisticas-do-jogador/001-contagem-de-estatisticas.md) (dados salvos).

### Objetivo
Dar progressão permanente ao jogador: os pontos da partida viram XP salva, a XP define o nível e o jogador vê o ganho na hora. O desbloqueio de itens por nível, do backlog, vai depender disto.

### Escopo
- XP total salva por jogador, entre partidas e servidores.
- Nível calculado a partir da XP, subindo durante o jogo.
- Widget de XP e nível ao ganhar XP.
- Aviso de subida de nível com texto, brilho e som.
- Nível dos jogadores no Scoreboard e no chat.

### Fora de escopo
- Desbloqueio de itens por nível e compra com Robux.
- Tela de Profile.
- XP por cura ou por outras ações.
- Modos de jogo e reinício de partida.
- Nível sobre o personagem.
- Ranking e proteção contra farm entre contas.

### Regras e decisões

**Confirmadas pelo usuário (perguntas e backlog)**
- 1 XP por ponto (valor inicial): kill 50, headshot +25, assistência 20. Bonecos de teste dão a XP de uma kill (mudança pedida em 2026-12-28), sem pontos no placar.
- Do nível 1 para o 2 são 500 XP, e cada nível seguinte pede 250 a mais. No total: 3.500 até o nível 5, 13.500 até o 10 e 52.250 até o 20.
- Sem nível máximo.
- Todos começam com 0 XP, sem cálculo retroativo sobre as estatísticas salvas.
- A barra aparece só ao ganhar XP (não na morte), no canto superior direito, acima do killfeed.
- Ao subir de nível: `Level Up!`, brilho e o som `ReplicatedStorage.Sounds.LevelUpSound`, só para o próprio jogador.
- O nível dos jogadores é visível no Scoreboard e no chat.
- A XP não zera quando a partida reinicia.
- Só o server conta e valida XP, nível e subida. Um registro que falhou ao carregar não é sobrescrito.
- Os valores ficam em config, e os textos são em inglês.

**Sugestões aceitas na aprovação do plano**
- Todos começam no nível 1.
- A barra mostra a XP dentro do nível atual, com separador de milhar (`1,234 / 2,000 XP`).
- O widget fica 7 s na tela, e um novo ganho reinicia o tempo. A prévia transparente mostra o ganho antes de a barra avançar; na subida de nível, a barra enche até o fim antes de o nível mudar.
- `Level Up!` com o número do nível ocupa o lugar do texto de XP por 2 s.
- O widget aparece também com o jogador morto ou na tela de loadout, se houver ganho (granada ou arame farpado).
- O brilho continua no gráfico `Low`.
- O killfeed desce de forma fixa (cerca de 32 px), mesmo com o widget escondido, para as linhas não pularem. Continua com 5 linhas.
- O Scoreboard ganha a coluna `LVL` (28 px) entre o nome e `SCORE`, e a janela passa de 640 para 656. A ordem das linhas não muda.
- No chat, o nome ganha o prefixo de nível (`[12] Nome:`). Cor, canal de time e balões não mudam.
- Enquanto os dados não carregam, ou sem sessão de dados, não há barra, `LVL` mostra `-` e o chat não tem prefixo.
- Salvar só a XP total e derivar o nível da config. Mudar a curva muda o nível de quem já joga.

**Detalhamento**
- O widget segue `docs/refs/ui/Level/LevelUIRef1.png`: texto branco com contorno escuro à esquerda, barra de cantos retos com contorno preto, trilho quase preto e preenchimento amarelo, e um losango escuro de borda clara com o número do nível na ponta direita. O ícone de setas no círculo branco da imagem não faz parte do jogo.
- O widget tem cerca de 270x28 px, com a mesma margem (8 px) e a mesma camada do killfeed (`DisplayOrder` 20): acima da tela de loadout e abaixo do Scoreboard. Não captura toques.
- A primeira publicação da XP (ao carregar os dados) não mostra o widget.
- A XP ganha enquanto os dados carregam é somada ao registro salvo quando ele chega.
- Registros antigos, sem a seção de progresso, começam com 0 XP sem perder os demais dados.

## Plano de execução

1. Criar `src/shared/ProgressionConfig.luau`: XP por ponto, curva, tempos, textos, cores, medidas e nomes dos atributos do `Player`. O som fica referenciado aqui pelo nome.
2. Criar `src/shared/Modules/LevelModule.luau`: a partir da XP total, devolve o nível, a XP dentro do nível e a XP necessária para o próximo.
3. Em `src/server/Data/DataSchema.luau`, criar a seção `Progress = { Xp = 0 }`, com validação de leitura e soma do que foi ganho durante o carregamento, como `mergeStats`.
4. Em `src/server/Data/DataService.luau`, incluir a seção na validação (`isReadable`) e no `attach`, somar e ler XP e avisar quando o carregamento termina, distinguindo com e sem sessão.
5. Em `src/server/Scoreboard/ScoreService.luau`, centralizar a concessão de pontos (kill com bônus e assistência) e expor `observePoints`, para qualquer fonte futura também dar XP.
6. Criar `src/server/Progression/ProgressionService.luau`: converte pontos em XP, salva pelo `DataService` e publica XP e nível em atributos do `Player`, só quando há sessão. Sem Remote; o client só lê. Iniciar em `src/server/init.server.luau` depois do `ScoreService` e antes de `TeamService.init()`.
7. Criar o widget e o controller em `src/client/Progression/`: mostra no ganho, controla os tempos, o `Level Up!`, o brilho e o som (no grupo `SFX`, por `src/client/Settings/SoundGroups.luau`), e libera conexões.
8. Em `src/client/KillFeed/KillFeedHud.luau`, descer a lista com a medida vinda da config.
9. Coluna `LVL` em `src/shared/ScoreboardConfig.luau`, `src/client/Scoreboard/ScoreboardRoster.luau` e `ScoreboardRow.luau`, mostrando `-` sem o atributo.
10. Criar o prefixo do chat em um único módulo em `src/client/Progression/`, com `TextChatService.OnIncomingMessage` e `PrefixText`. O callback não pode pausar: só lê o atributo do `Player`. Referência: <https://create.roblox.com/docs/chat/examples/group-chat-tags>.
11. Registrar as regras em `docs/game-design.md`.

## Plano de testes

Usar o servidor local com 2 jogadores e o acesso à API de DataStore habilitado. Para os cenários de subida de nível, reduzir a curva temporariamente na config.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Eliminar no corpo, eliminar na cabeça e dar uma assistência | +50, +75 e +20 XP; o widget aparece e some após 7 s; a prévia transparente aparece antes e a barra avança suavemente até ela; novo ganho reinicia o tempo |
| 2 | Boneco de teste | Eliminar um boneco no corpo e outro na cabeça | +50 e +75 XP, widget; Scoreboard e estatísticas não mudam |
| 3 | Subida de nível | Cruzar o limite do nível | Nível correto, sobra de XP correta, `Level Up!` por 2 s, brilho e som só para quem subiu |
| 4 | Persistência | Sair e voltar, e reiniciar o servidor | XP e nível mantidos |
| 5 | Registro antigo | Entrar com um jogador que já tem estatísticas | 0 XP, nível 1, estatísticas e settings intactos |
| 6 | Sem sessão de dados | Desligar o acesso à API e eliminar | Sem barra, `LVL` `-`, chat sem prefixo, nada sobrescrito |
| 7 | Ganho morto ou no loadout | Eliminar com granada ou arame e morrer ou abrir o loadout | O widget aparece por cima da tela de loadout |
| 8 | Celular 667x375 | Emular o aparelho com o killfeed cheio | Widget acima das linhas, sem sobreposição entre os dois; `Aim` e `Sprint` continuam respondendo ao toque |
| 9 | Scoreboard | Abrir com nomes longos, ganhar XP com ele aberto e subir de nível | Coluna `LVL` atualiza, nada se sobrepõe na janela e o widget fica por baixo dela |
| 10 | Chat | Enviar mensagem no canal geral e no de time | Prefixo `[N]` correto, com cor e canal mantidos |
| 11 | Client adulterado | Alterar os atributos de XP e nível pelo console do client | Server e outros jogadores não mudam, e nada é salvo |

## Critérios de aceite

- [ ] A XP é somada na hora, na proporção dos pontos, e persiste entre sessões.
- [ ] A curva segue 500 XP no primeiro nível e 250 a mais por nível, sem teto.
- [ ] O widget aparece só ao ganhar XP, no canto superior direito, acima do killfeed, no padrão da ref.
- [ ] A subida de nível tem texto, brilho e som, só para o próprio jogador.
- [ ] O nível aparece no Scoreboard e no chat.
- [ ] Bonecos de teste dão a XP de uma kill (mudança pedida em 2026-12-28), sem pontos no placar.
- [ ] Um registro que falhou ao carregar não é sobrescrito.

## Checklist

### Implementação
- [x] 1. `ProgressionConfig`
- [x] 2. `LevelModule`
- [x] 3. Seção `Progress` no `DataSchema`
- [x] 4. XP no `DataService`
- [x] 5. Concessão de pontos e `observePoints` no `ScoreService`
- [x] 6. `ProgressionService` e inicialização
- [x] 7. Widget, `Level Up!`, brilho e som no client
- [x] 8. Killfeed deslocado
- [x] 9. Coluna `LVL` no Scoreboard
- [x] 10. Prefixo de nível no chat
- [x] 11. GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-28, só código (Studio não testado): nenhum bug encontrado; resultado incompleto até o teste no Studio. Antes do QA foram aplicadas as três sugestões do code review (`StudioSounds`, halo menor e redesenhos do Scoreboard agrupados).
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: XP de kill, assistência, construção inimiga, cura e escudo, 200 e 50 no fim da partida, nível, widget, `LEVEL UP!` com os itens. Falta: sair e voltar, chat, sem sessão de dados, e o som, que não existe no place.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: a XP volta igual ao reabrir a sessão, prefixo `[nível]` no chat e nenhum nível sem sessão. Ainda falta: o som, que não existe no place.

- **2027-01-01, código e Studio:** **passou, sem bugs**. Conferidos com 3 jogadores: +50 no corpo, +75 na cabeça, +20 na assistência e +5 em construção inimiga. Falta o som: `LevelUpSound` não existe no place. Observação: ao subir de nível com a XP do fim da partida, o `LEVEL UP!` fica cerca de 3,5 s por cima do `VICTORY`; o GDD não trata esse caso, a decidir pelo usuário. `stylua`, `selene` e `rojo build` passaram.
- **2027-01-01, ajuste pedido pelo usuário:** com o resultado da partida na tela, o `LEVEL UP!` vai para um painel de uma linha na faixa livre abaixo da janela (`MatchResultState`, `BelowResult` em `ProgressionConfig`). Conferido no Studio, com partida e XP simuladas só no client, em 667x375, 800x360, 844x390, 640x480, 1024x768, 1378x772 e 1920x1080: nunca cobre a janela nem sai da tela, com e sem itens liberados, e fora do resultado continua no lugar de antes. `stylua`, `selene` e `rojo build` passaram. Sem code review.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Ação do usuário no Studio: colocar o áudio `LevelUpSound` em `ReplicatedStorage.Sounds`. Sem ele, o restante deve funcionar normalmente.
- `docs/refs/ui-guide.md` não existe: avisar o usuário antes de criar a UI. A base visual é `docs/refs/ui/Level/LevelUIRef1.png`.
- Em 667x375, pela estimativa feita a partir do código (não medida no Studio), o killfeed cheio já passa cerca de 60 px sobre a área de `Aim` e `Sprint`, e passaria a cerca de 95 px. A sobreposição é só visual. Conferir no emulador; reduzir o número de linhas muda uma regra do GDD e depende do usuário.
- `scoreboard/001` e `estatisticas-do-jogador/001`, das quais esta task depende, ainda aguardam teste no Studio.
- [tela-de-profile/001](../tela-de-profile/001-aba-de-profile-no-loadout.md) é independente, mas também altera o `DataService`: convém não desenvolver as duas ao mesmo tempo.
- A conferir no Studio (suspeitas do QA, não confirmadas): sem acesso à API, o `ProfileStore` pode abrir uma sessão só em memória, e então o cenário 6 mostraria a barra e o `LVL` sem salvar nada; em níveis altos, o texto de XP pode quebrar em duas linhas; o halo do level up ficou bem discreto.
- Rodar `wally install` antes de testar: `ServerPackages/` não está na pasta do projeto.
- 2026-12-28: o usuário informou que o `LevelUpSound` fica pendente.
- 2026-12-28: a pedido do usuário, bonecos de teste passaram a dar XP (`DoDummiesGiveXp`). A mudança é posterior ao code review e ao QA.
