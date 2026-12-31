# 001 - Scoreboard

- **Status:** Done
- **Criada em:** 2026-12-27

## Descrição

### Demanda original
"Scoreboard". Item do backlog (Release 1.0.0): "**Scoreboard (Tab):** quadro com os jogadores da partida atual em duas colunas, o próprio time à esquerda e o adversário à direita, cada uma ordenada por quem tem mais pontos acumulados na partida. Cada jogador aparece com pontos, kills, assists e deaths. Os pontos vêm, por enquanto, das eliminações: +50 por kill, +25 de bônus por headshot e +20 por assist, os mesmos valores já mostrados na tela ao eliminar, em config; curar outros jogadores e outras ações passam a dar pontos no futuro, sem refazer a contagem. No PC, o quadro aparece enquanto o `Tab` está segurado; no celular, um botão no topo, ao lado do de Settings, abre e fecha. Pontos e estatísticas da partida são contados somente pelo server, separados das estatísticas salvas no `DataService`, e zeram quando a partida reinicia; enquanto os modos de jogo não existem, a partida dura o tempo do servidor. Textos em inglês e tela que caiba no Mobile."

Sobre os pontos, nas palavras do usuário: "Os pontos são os que o player ganha eliminando outros jogadores (+50 kill, 25+ headshot, 20 assist)... por enquanto são esses, no futuro vai ganhar pontos com heal em outros players e outras coisas".

**Depende de:** [estatisticas-do-jogador/001](../estatisticas-do-jogador/001-contagem-de-estatisticas.md), que detecta kill, headshot, assistência e morte no server.

### Objetivo
O jogador ver, durante a partida, quem está em cada time e quanto cada um pontuou.

### Escopo
- Quadro em duas colunas, com o próprio time à esquerda e o adversário à direita, cada uma ordenada por pontos.
- Cada linha com nome, `Score`, `Kills`, `Assists` e `Deaths`.
- Abertura pelo `Tab` no PC e por um botão no toque.
- Contagem da partida no server, em memória.
- Dica de tecla `[Tab] Scoreboard`.

### Fora de escopo
- Placar do topo com cronômetro (`docs/refs/ui/Placar/`, do item Modo Team Deathmatch).
- Total de pontos ou kills por time.
- Reinício de partida e função de zerar a contagem (entram com os modos de jogo).
- Gravar pontos no `DataService` ou mudar o que já é salvo.
- Pontos por cura e outras ações.
- Moedas reais, ping, avatar e perfil de outros jogadores.

### Regras e decisões

**Confirmadas pelo usuário**
- Kill vale 50, headshot soma mais 25 e assistência vale 20.
- O visual segue o estilo de `docs/refs/ui/Loadout/` (o mesmo do menu de Settings), sem criar o `ui-guide.md` antes.
- Só no toque o quadro aberto bloqueia as mesmas ações do menu de Settings, e o personagem continua andando. No PC nada é bloqueado.
- Trocar de time mantém os números. Sair do servidor zera: quem volta começa do zero.

**Do plano aprovado**
- Bonecos de teste não pontuam nem aparecem no quadro. A tela de eliminação continua mostrando `+50 Coins` neles.
- Kill com a pá conta. A pá não tem headshot.
- Assistência segue o `src/shared/StatsConfig.luau` (25 de dano nos 10 s antes da morte).
- Queda do mapa e reset somam death. Troca de time não.
- O quadro abre em qualquer momento: vivo, morto, antes do primeiro spawn e na tela de loadout.
- Desempate: mais kills, depois menos deaths, depois o nome.
- `Tab` não age com o chat em uso nem com o Settings aberto. Abrir o Settings ou perder o foco da janela fecha o quadro.
- O botão do quadro aparece só para quem joga por toque, ao lado do de Settings.
- A dica `[Tab] Scoreboard` aparece junto das outras teclas, com as regras delas. Por ser o texto mais longo, fica por último. Não depende de o jogador estar vivo.
- O quadro fica acima do killfeed.
- 15 linhas por coluna cabem em 667x375 sem rolagem.

**Detalhamento**
- O nome é o `DisplayName`, como no killfeed. Nomes longos são cortados com reticências.
- A linha do próprio jogador fica destacada. Os títulos `BLUE` e `RED` usam a cor do time.
- Quem entra aparece com zero em tudo. Quem sai some do quadro.
- Jogador ainda sem time não aparece. Se o próprio jogador ainda não tiver time, `BLUE` fica à esquerda.
- Com o quadro aberto, números, entradas, saídas, trocas de time e ordem se atualizam na hora.
- Os valores de pontos têm uma única fonte (`ScoreConfig`), da qual a tela de eliminação também passa a ler. Quando houver economia, moedas e pontos se separam.
- Textos em inglês.

## Revisão visual (2026-12-29)

Pedido do usuário: aplicar aqui o padrão de UI aprovado na tela de loadout ([ui-guide.md](../../refs/ui-guide.md)). Cores mais claras, corpo opaco, faixa na cor do time nos títulos das colunas e linha do próprio jogador com barra amarela. Regras de funcionamento não mudam; o visual atual está no [GDD](../../game-design.md). Conferido no Studio em 667x375; falta o code review desta revisão.

## Plano de execução

Não há Remote novo: o server grava atributos no `Player`, que replicam para todos, e o client só lê e ordena. Como o client não envia nada, não há pedido a validar, e alterar um atributo no client não afeta o server nem os outros jogadores.

1. Criar `src/shared/ScoreConfig.luau` com os pontos (50, 25 e 20) e os nomes dos atributos, e fazer `CoinReward` em `src/shared/CombatHudConfig.luau` ler os três valores dele.
2. Em `src/server/Stats/StatsService.luau`, expor observadores de kill (com quem eliminou e se foi headshot), morte e assistência, aceitando vários. Hoje `observeAssists` aceita um só, usado por `src/server/CombatFeedback/CombatFeedbackController.server.luau`, e o aviso de assistência precisa continuar. Kill de boneco continua ignorada, e a troca de time continua fora de `reportDeath`.
3. Criar `src/server/Scoreboard/ScoreService.luau`: somar pontos, kills, assistências e deaths e publicar nos atributos do `Player`, começando em zero na entrada. Nada é guardado depois que o jogador sai. Inicializar em `src/server/init.server.luau`, antes do `TeamService`.
4. Criar `src/shared/ScoreboardConfig.luau` (tecla, medidas, textos, cores e `DisplayOrder`) e, em `src/client/Scoreboard/`, o controller, o quadro, a linha e o botão. O quadro reaproveita `SettingsElements` e a paleta de `SettingsConfig.Menu`, atualiza só enquanto está aberto e desconecta os observadores ao fechar.
5. Ligar a entrada: `Tab` segurado (ignorando `isGameProcessed` e o Settings aberto, e fechando ao perder o foco), botão na faixa do topo sem sobrepor o de `src/client/Settings/SettingsButton.luau`, visibilidade por `TouchInput`, `ActionLock` com dono próprio só no toque e fechamento quando `SettingsMenuState` abrir.
6. Adicionar a linha `[Tab] Scoreboard` em `src/shared/KeyHintsConfig.luau`, lendo a tecla do `ScoreboardConfig`.
7. Registrar as regras do Scoreboard em `docs/game-design.md`.

## Plano de testes

No Studio, servidor local com 3 ou mais clients, depois de `stylua`, `selene` e do build do Rojo.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | A elimina B no corpo, na cabeça e com a pá | A: +50, +75 e +50, com 1 kill cada; B: 1 death cada |
| 2 | Assistência | C causa 25 ou mais em B e A elimina; repetir com menos de 25 e com mais de 10 s de intervalo | Só o primeiro caso dá +20 e 1 assist a C |
| 3 | Mortes | Resetar, cair do mapa e trocar de time (acionando `SwitchTeam` pelo console, já que o botão está oculto) | Queda e reset somam death; a troca não |
| 4 | Boneco de teste | Eliminar um boneco no corpo, na cabeça e com a pá | Nada muda no quadro |
| 5 | Troca, saída e volta | Pontuar, trocar de time, sair e entrar de novo | A troca mantém os números; a volta começa em zero |
| 6 | Ordenação e lado | Gerar pontuações diferentes e empates; comparar nos dois times e após a troca | Ordem por pontos e desempate; próprio time sempre à esquerda |
| 7 | `Tab` no PC | Segurar e soltar, com o chat em uso, com o Settings aberto, com Alt+Tab, e atirar com o quadro aberto | Abre só quando deve, não fica preso e não bloqueia ações |
| 8 | Toque em 667x375 | Emular o celular, preencher 15 linhas por time (dados simulados), abrir, tentar atirar, andar e fechar | Cabe sem corte nem rolagem; ações bloqueadas e depois liberadas; o botão continua acessível |
| 9 | Morto e loadout | Abrir e fechar morto, antes do primeiro spawn e na tela de loadout | Aparece acima das telas e do killfeed, sem deixar trava presa nem soltar a do loadout |
| 10 | Atributo alterado no client | Mudar o atributo de pontos pelo console do client | Server e demais clients não mudam |
| 11 | Regressão | Conferir o aviso de assistência, `+50 Coins`, as dicas de teclas e as estatísticas salvas | Iguais a antes, com a dica nova |

## Critérios de aceite

- [ ] O quadro aparece enquanto o `Tab` está segurado no PC e abre e fecha pelo botão no toque.
- [ ] Cada jogador aparece na coluna certa, com os quatro números corretos.
- [ ] Os pontos são 50, 25 e 20, lidos de um único config.
- [ ] A ordem segue pontos, kills, deaths e nome.
- [ ] Trocar de time mantém os números, e sair do servidor os zera.
- [ ] Só o server conta, sem Remote novo e sem mudança no que é salvo.
- [ ] 15 jogadores por coluna cabem em 667x375.
- [ ] Nenhuma ação fica travada depois de fechar o quadro.

## Checklist

### Implementação
- [x] 1. `ScoreConfig` e valores da tela de eliminação
- [x] 2. Observadores no `StatsService`
- [x] 3. `ScoreService` e inicialização
- [x] 4. `ScoreboardConfig` e quadro no client
- [x] 5. `Tab`, botão de toque, bloqueio no toque e exclusão com o Settings
- [x] 6. Dica de tecla
- [x] 7. GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## QA

- 2026-12-27: QA só no código, resultado **incompleto**: nenhum bug na análise; os testes em jogo (Studio) não foram feitos.
- Ajustes pedidos pelo usuário após o code review, incluídos no QA: no toque, o quadro aberto barra o toque na tela de loadout; o desempate termina no `UserId`.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: +50, +25 e +20, mortes, `Tab`, toque em 667x375, trocar de time, zerar na partida nova. Falta: 15 linhas por time, chat em uso e desempate.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: desempate por kills, deaths e nome; sem sessão, o nível fica vazio. Ainda falta: 15 linhas por time e chat em uso.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. Em 667x375 cabem 15 linhas por coluna com nomes de 20 letras; o `Tab` abre e fecha e não age com o chat em uso.

## Pendências e observações

- `docs/refs/ui-guide.md` não existe. O usuário foi avisado e escolheu seguir `docs/refs/ui/Loadout/`.
- A task [estatisticas-do-jogador/001](../estatisticas-do-jogador/001-contagem-de-estatisticas.md), base desta, ainda não foi testada no Studio.
- Quando a task foi criada, havia mudanças não commitadas em arquivos vizinhos (`CombatHudConfig`, `EliminationFeedback`, `TeamConfig`, `game-design.md`): convém fazer o commit antes de implementar.
- 667x375 é apertado para 15 linhas abaixo da barra do topo: as linhas ficam com cerca de 17 px.
- Confirmar no Studio que o `Tab` chega ao jogo com a lista de jogadores do Roblox desativada (ela é desligada em `src/client/KillFeed/KillFeedHud.luau`).
- O teste exige 2 ou mais clients, porque bonecos não pontuam.
