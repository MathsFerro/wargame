# 001 - Participantes e preenchimento

- **Status:** Test Done (studio)
- **Criada em:** 2026-12-31

## Descrição

### Demanda original

Item do `docs/backlog.md`, Release 1.0.0:

> **Bots: preenchimento e combate:** o servidor fica sempre com 30 participantes, 15 por time, e as vagas sem jogador são ocupadas por bots, para ninguém entrar em uma partida vazia. Quando um jogador escolhe o time, um bot desse time sai e dá lugar a ele; quando o jogador sai do servidor ou fica sem time, um bot entra na vaga. A saída prefere um bot morto ou longe da ação, para ele não sumir no meio de um tiroteio, e libera tudo o que era dele: personagem, conexões, threads, estado nos services e armas na memória, sem vazar ao longo de várias partidas. Bots nunca impedem um jogador de entrar em um time: o limite de 2 de vantagem e as 15 vagas contam só jogadores reais. O bot nasce na base com uma arma primária e a skin de soldado do time, anda até a ação, desvia de obstáculos, encontra saída quando a terra e as construções mudam o caminho, procura inimigos à vista (nunca através de paredes, blocos ou fumaça), atira com erro e tempo de reação humanos, recarrega, morre e renasce em 8 s, com as mesmas regras de dano, escudo, proteção ao nascer, fogo amigo e arma caída dos jogadores. Construir, cavar, granadas e gadgets ficam fora. O bot tem nome próprio e a marca `BOT` no Scoreboard e no killfeed, e conta pontos, kills, assists e deaths no quadro da partida, mas não tem nível, dados salvos nem chat. Eliminar um bot dá os pontos normais no Scoreboard e 50% da XP (valor inicial, em config), sem contar nas kills, no K/D, nos headshots, na sequência nem na XP de arma salvos. Toda a decisão roda no server, com os valores em config, e precisa ser leve com até 29 bots: decisões espaçadas e distribuídas entre os frames e cálculo de caminho limitado. Hoje tiro, pente, placar, killfeed e respawn dependem de `Player`, e o item inclui passar essas regras a aceitar também um bot, sem mudar o que acontece com os jogadores. Dificuldade dos bots (e se varia entre eles ou com o nível dos jogadores), armas que usam, lista de nomes, velocidade e corrida, o que acontece com a morte causada por um bot nas estatísticas salvas, a XP por assistência e por marcar um bot com o Binóculo, os bots sem nenhum jogador no servidor, os bots no intervalo, quanto tempo a saída pode esperar e se os bonecos de teste continuam: a definir. _(Dificuldade: Alta · Custo: G)_

O item foi dividido em três tasks:

| Task | Entrega |
| --- | --- |
| **001 - Participantes e preenchimento (esta)** | Os bots ocupam as vagas, morrem, renascem e aparecem no quadro e no killfeed, parados na base |
| **002 - Navegação** | Os bots andam até a ação nos três mapas, desviam, pulam e saem de travamentos |
| **003 - Combate** | Os bots enxergam, miram, atiram e recarregam; câmera de morte, arco de direção e arma no chão |

### Objetivo

Quem entra em um servidor vazio não tem com quem jogar. Os bots completam os dois times, e esta task entrega a base disso: a identidade do bot, a entrada e a saída conforme os jogadores, e a contagem certa de pontos e XP.

### Escopo

- 15 participantes por time, com bots nas vagas sem jogador.
- Ciclo de vida do bot: nascer, morrer, renascer, ser recolhido no intervalo e sair do servidor.
- Pontos, XP, Scoreboard, killfeed, Binóculo e identificação de aliados com bots.
- Limpeza completa do que era do bot que saiu.

### Fora de escopo

- Andar (002) e atirar, arma no chão, câmera de morte e arco de direção (003).
- Bandeira: é o item "Bots: Captura a Bandeira" do backlog. Até lá, a condição para pegar a bandeira continua contando só jogadores reais.
- Construir, cavar, granadas e gadgets.
- Cura e escudo de caixas para bots.

### Regras e decisões

**Confirmadas pelo usuário**

- Os bots ficam desligados no jogo publicado até a task 003 ser validada.
- Eliminar um bot dá os pontos normais no quadro e 50% da XP, sem contar nas estatísticas salvas nem na XP de arma.
- Morrer para um bot não entra em `Deaths` nem no K/D salvos e não zera a sequência; aparece só no quadro. O efeito real vem na 003, quando os bots atiram.
- Armas dos bots: só MP5 e M14, sorteadas a cada nascimento.
- Marca `BOT` no Scoreboard e no killfeed.

**Vagas (plano aprovado)**

- Quando um jogador escolhe o time, um bot desse time sai. Quando o jogador sai do servidor ou fica sem time, um bot entra. Quem está na tela de loadout, já com time, ocupa a vaga.
- O limite de 15 e a vantagem de 2 contam só jogadores reais.
- Sai primeiro um bot morto; senão, o mais longe de jogadores. A saída espera até 5 s por um bom momento e acontece mesmo assim, sem deixar arma. Pode haver 31 participantes por instantes.
- Sai na hora o bot morto ou sem jogador vivo a até 60 studs (valor inicial). Se o jogador desistir da vaga durante a espera, a saída é cancelada.
- Um bot que está saindo some do Scoreboard imediatamente, para o time nunca passar das 15 linhas do quadro.
- Um bot novo começa com o placar zerado.

**Vida do bot**

- Nasce na base, com skin de soldado, capacete, mochila, faixas e arma na mão, com a vida cheia e sem escudo, olhando para o centro do mapa, com 3 s de proteção.
- Morre com as regras normais de dano, sem fogo amigo, e renasce em 8 s, usando os mesmos valores do `TeamConfig`.
- Regeneração, água e arame farpado valem para ele.
- Nesta task fica parado, com a raiz ancorada; a 002 a solta.
- Não deixa arma no chão até a 003.

**Pontos e XP contra bots**

| Ação | Pontos | XP |
| --- | --- | --- |
| Eliminar | 50 | 25 |
| Eliminar com tiro final na cabeça | 75 | 37 |
| Assistência | 20 | 10 |
| Marcar com o Binóculo | 15 | 7 |

- A XP é 50% dos pontos, arredondada para baixo a cada ação.
- Kill e assistência somam no quadro da partida, mas nada vai para `Kills`, `Headshots`, `Assists`, kills por arma, melhor sequência nem XP de arma.
- A espera de 1 minuto da marca vale por bot e continua valendo se ele andar ou renascer. O id é fixo por vaga, então o bot que entrar no lugar dele herda a espera.

**Partida**

- No intervalo, os bots são recolhidos sem contar morte e nenhum nasce. A partida nova começa com 15 x 15 bots, que saem conforme os jogadores escolhem o time.

**Exibição**

- Nome próprio em inglês, de uma lista fixa, sem repetir no servidor.
- `BOT` na coluna `LVL` e ao lado do nome no killfeed, em um rótulo separado, para não ser cortado junto com nomes longos.
- Contorno e losango para os aliados do bot, como nos jogadores.

**Bonecos de teste**

- Continuam só no Studio e ficam desligados quando os bots estão ligados.

## Plano de execução

Um participante é um `Player` ou uma instância replicada do bot, com nome, time, id negativo e placar em atributos e referência ao personagem atual. Só as fronteiras do combate mudam: loadout, gadgets, corrida e Self-revive continuam só para `Player`.

1. **Config.** Criar a config dos bots: `IsEnabled`, restrição ao Studio, vagas por time, nomes, armas (`MP5` e `M14`), espera máxima e distância da saída, tag e atributos. Acrescentar a escala de 50% da XP. (`src/shared/BotConfig.luau` (novo), `src/shared/ProgressionConfig.luau`)
2. **Identidade.** Criar o módulo com time, nome, id, personagem, "é bot" e lista de participantes, igual no server e no client. Declarar a pasta replicada que guarda os bots. Em `CharacterLookupModule`, incluir os bots em `findAll` e `getTeamName`, o que os torna alvo de tiro, pá, granada, arame, Binóculo e ajudas de mira. (`src/shared/Modules/ParticipantModule.luau` (novo), `src/shared/Modules/CharacterLookupModule.luau`, `default.project.json`)
3. **Bot e vagas no server.**
   - Criar a classe `Bot` (nascer, morrer, renascer, recolher e `Destroy`), no modelo do `TestDummyService`: skin por `AppearanceService.dress`, equipamento por `GearService.equip` e `recover`, arma por `WeaponToolFactory`, `ForceField` próprio e um `SpawnLocation` do time no mapa atual, o menos ocupado. O personagem é `Persistent`.
   - Criar o `BotService`, que acompanha a entrada, a saída e o `Team` de cada jogador, ajusta as vagas e escolhe quem sai.
   - Conferir as vagas depois de cada espera que pausa a thread (criar o modelo, aguardar a saída), para dois pedidos seguidos não criarem nem tirarem bots a mais.
   - Iniciar depois do `TeamService` e somar os bots ao aquecimento do pool de equipamento.
   - (`src/server/Bot/Bot.luau` (novo), `src/server/Bot/BotService.luau` (novo), `src/server/init.server.luau`, `src/server/Gear/GearService.luau`)
4. **Regras do mundo.** Aceitar bots na regeneração, inclusive a espera reiniciada pelo dano no escudo, e na água. Os observadores que recebem `Player` não são chamados com bot. (`src/server/Health/HealthService.luau`, `src/server/Modules/CharacterDamageModule.luau`, `src/server/Water/WaterService.luau`)
5. **Pontos e XP.** Abrir o caminho "vítima bot": o dano recebido por um bot é guardado para a assistência e zera quando ele renasce; a kill, a assistência e a morte contam só no quadro. O aviso de pontos passa a levar a escala de XP. O caminho dos jogadores e o dos bonecos não mudam, e o `DataService` não é chamado para bot. A confirmação de assistência na tela usa o nome do participante. (`src/server/Stats/StatsService.luau`, `src/server/Scoreboard/ScoreService.luau`, `src/server/Progression/ProgressionService.luau`, `src/server/CombatFeedback/CombatFeedbackController.server.luau`)
6. **Killfeed e Binóculo no server.** Enviar nome, cor do time e indicação de bot na entrada do killfeed, sem Remote novo. Trocar a chave da marca, hoje por nome e posição, pelo id do bot, e pagar pontos com 50% da XP. (`src/server/KillFeed/KillFeedService.luau`, `src/shared/KillFeedConfig.luau`, `src/server/Binoculars/BinocularsService.luau`)
7. **Partida.** Recolher os bots em `endMatch`, junto com os jogadores e antes da limpeza do mapa, e devolvê-los em `startMatch`, com o placar zerado e o mapa novo já carregado. (`src/server/Match/MatchService.luau`)
8. **Client.** Mostrar os bots no quadro com `BOT` no lugar do nível, o rótulo no killfeed, o contorno e o losango dos aliados e a pose de segurar a arma. (`src/client/Scoreboard/ScoreboardRoster.luau`, `src/client/Scoreboard/ScoreboardRow.luau`, `src/client/KillFeed/KillFeedEntry.luau`, `src/client/Team/AllyHighlights.luau`, `src/client/Aim/AimServiceClientController.client.luau`)
9. **Bonecos de teste.** Não criá-los, nem contá-los no pool, quando os bots estiverem ligados. (`src/server/TestDummy/TestDummyService.luau`)
10. **Documentos.** Criar a seção **Bots** no GDD e ajustar Visão geral, Times, Partida e intervalo, Vida, Estatísticas do jogador, Scoreboard, XP e nível, Killfeed, Binóculo e Armas no chão. Acrescentar uma nota curta sobre participante no `architecture.md`. (`docs/game-design.md`, `docs/architecture.md`)

## Plano de testes

Esta task não cria Remote e não muda o que o client envia, então não há pedido inválido novo a testar. Se a implementação precisar de um, entra aqui o teste do pedido inválido.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Entrar sozinho e escolher um time | 14 bots no próprio time e 15 no outro, com nomes diferentes, skin, equipamento do time e MP5 ou M14 na mão |
| 2 | Entrada e saída | Com 2 a 4 clients, escolher time, sair e voltar | Cada time volta a 15 participantes; nenhuma escolha é recusada por causa de bots |
| 3 | Entradas simultâneas | Dois clients escolhem o mesmo time quase juntos | Saem exatamente 2 bots |
| 4 | Limite de times | Com 2 jogadores reais em um time e nenhum no outro, um terceiro tenta entrar no mesmo time | Recusa igual à de hoje (`FULL`), pela vantagem de jogadores reais |
| 5 | Saída de um bot | Escolher um time com um bot dele morto; repetir com todos vivos e um jogador perto deles | O morto sai primeiro; com todos vivos, um sai em até 5 s, sem arma no chão; o quadro nunca passa de 15 linhas |
| 6 | Eliminar um bot | Eliminar um com tiro no corpo e outro com tiro na cabeça; abrir o Profile | 50 e 75 pontos; 25 e 37 de XP; kills no quadro sobem; Profile sem mudança |
| 7 | Outras armas | Eliminar bots com pá, granada e arame farpado | Pontos, 50% da XP e killfeed certos em cada uma |
| 8 | Assistência | Um jogador causa 25 ou mais de dano, e outro elimina o bot em até 10 s | 20 pontos e 10 de XP; aviso com o nome do bot; `Assists` do Profile não muda |
| 9 | Binóculo | Marcar o mesmo bot 2 vezes em 1 minuto, movendo-o pelo Studio entre uma e outra | As duas marcas aparecem; só a primeira dá 15 pontos e 7 de XP |
| 10 | Morte e respawn | Eliminar um bot e esperar; atirar nele assim que renascer; atirar em um bot aliado | Renasce em 8 s; não toma dano por 3 s; o aliado nunca toma dano |
| 11 | Regras do mundo | Ferir um bot e esperar; colocá-lo na água e no arame inimigo pelo Studio | A vida volta após 10 s; a lentidão é aplicada; o arame causa dano |
| 12 | Fim de partida | Encerrar a partida nos três mapas, com um bot morto esperando o respawn | Todos somem sem contar morte, ninguém nasce no intervalo e a nova partida começa com 15 x 15 no mapa novo |
| 13 | Jogador contra jogador | Repetir kill, headshot, assistência, marca e morte entre dois clients | Pontos, XP, XP de arma, estatísticas e killfeed iguais aos de hoje |
| 14 | Tela de celular | Abrir o quadro e gerar kills em 667x375, com nomes longos | Quadro e killfeed sem cortar o `BOT` |
| 15 | Vazamento | 20 entradas e saídas e 3 partidas, comparando instâncias e memória no Developer Console | Os números voltam perto do nível inicial, sem personagem, instância ou equipamento de bot sobrando |
| 16 | Bots desligados | `IsEnabled = false` | Nenhum bot; bonecos de teste de volta; jogo igual ao de hoje |

## Critérios de aceite

- [ ] Cada time tem 15 participantes, salvo durante uma troca (até 5 s) e no intervalo.
- [ ] Nenhum jogador é recusado por causa de bots.
- [ ] O bot nasce vestido, armado com MP5 ou M14 e olhando para o centro do mapa.
- [ ] O bot renasce em 8 s, com 3 s de proteção, e não sofre fogo amigo.
- [ ] Agir contra bots dá os pontos normais e 50% da XP, e nada é salvo nas estatísticas nem na XP de arma.
- [ ] `BOT` aparece no Scoreboard e no killfeed, sem ser cortado em 667x375.
- [ ] No intervalo não há bots, e a partida nova começa com 15 x 15.
- [ ] Não há erro no console nem resto de bot após a saída dele.
- [ ] Pontos, XP e estatísticas entre jogadores não mudam.
- [ ] Os bots não aparecem no jogo publicado e, com `IsEnabled = false`, o jogo é igual ao de hoje.

## Checklist

### Implementação

- [x] 1. Config dos bots e escala de XP
- [x] 2. Identidade do participante e busca de personagens
- [x] 3. Classe do bot, vagas por time e inicialização
- [x] 4. Regeneração e água
- [x] 5. Pontos, XP, assistência e morte no quadro
- [x] 6. Killfeed e Binóculo no server
- [x] 7. Intervalo e início da partida
- [x] 8. Scoreboard, killfeed, aliados e pose no client
- [x] 9. Bonecos de teste desligados com os bots
- [x] 10. GDD e `architecture.md`

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Build do Rojo sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

31/12/2026, agente `qa`, com teste no Studio (1 client). **Resultado: erro**, com 2 bugs de gravidade baixa. Relatório parcial: o Studio foi cedido a outra sessão.

- **Passaram no Studio:** 1, 5, 6, 7, 9, 10 e 11 (o 5 por aproximação, mudando `Player.Team` no server).
- **Passaram em parte:** 12 (fim de partida antecipado no server; falta o Canyon), 14 (falta um nome longo de jogador) e 15 (sem sobras no server; falta uma medição longa de memória, e no client há o BUG-1).
- **Só por código, sem teste em jogo:** 3, 4, 8, 13 e 16.
- **Não testado:** 2 (exige 2 a 4 clients).
- **Falta também:** reler o console e o Profile depois dos fins de partida e conferir a olho o losango dos aliados.
- **Bots nos spawns:** em 4 de 5 nascimentos completos, um par ficou a menos de 4 studs (o menor, 1,31).

**2027-01-01, coberto pelos QAs da 002 à 004:** 30 trocas de vaga em 3 s, sempre 15 por time; fim de partida e troca nos três mapas, com 15 x 15 na partida nova; memória e instâncias estáveis entre partidas; `Deaths` salvo não muda ao morrer para um bot.

**Falta testar à mão:** 2 a 4 clients (teste 2); nome longo de jogador no Scoreboard; visual da pele e do losango; `IsEnabled = false`.

- **2027-01-01, código e Studio:** **passou, sem bugs**. Com 3 jogadores e 27 bots: a vaga de quem sai é ocupada por um bot, e kill, headshot, assistência, marca, morte, XP, XP de arma e killfeed entre jogadores continuam como antes. Com `IsEnabled = false`, não há bots, e os bonecos voltam. Pele variada, rosto e capacete conferidos no visual. O diff que afeta jogadores foi lido, sem problema. Não testado: nome de jogador muito longo no Scoreboard com os bots. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- [x] BUG-1 (baixa): ao escolher o time, o client pode ficar com uma thread presa esperando a cabeça do bot que saiu, com o aviso `Infinite yield possible on '<bot>:WaitForChild("Head")'`. Reproduzir: entrar, escolher um time, esperar alguns segundos e abrir o console do client. `src/client/Team/AllyMarker.luau:57`, chamado por `src/client/Team/AllyHighlights.luau`. Corrigido (o marcador passou a esperar as peças do corpo por evento, sem prender a thread). Retestado em 2026-12-31: não reapareceu em 5 escolhas de time.
- [x] BUG-2 (baixa): os bots têm a pele preta e o rosto não aparece. Reproduzir: olhar um bot de perto. `src/server/Bot/BotBodyFactory.luau:21`. Corrigido (cada bot tem um dos seis tons de pele de `BotConfig.SkinTones`). Retestado em 2026-12-31 pelos dados do client (os seis tons aparecem); visual conferido em 2027-01-01.

Junto com os bugs, a pedido do usuário: distância mínima de 4 studs entre os bots ao nascer e lista de spawns guardada por mapa. Falta testar no Studio.

## Pendências e observações

**Decidido pelo usuário para as próximas tasks**

- **Dificuldade dos bots (003):** fácil e média, nada difícil.
- **O que o tiro dos bots danifica (003, com efeito na navegação da 002):** personagens e construções, nunca a terra do mapa.
- **Caixas de aliados (003):** a Caixa médica passa a curar bots aliados, sem dar XP ao dono. Bots não pegam escudo.

**Inferências a conferir no Studio**

- São dez spawns por time para até 15 bots, então eles podem se sobrepor. Se acontecer, distribuí-los na faixa de spawn.
- Bots parados e ancorados podem atrapalhar o nascimento dos jogadores na mesma faixa.
- `BOT` precisa caber nos 28 px da coluna `LVL`.
- A pose da arma feita para jogadores deve servir ao bot, que tem o mesmo corpo R6.

**Riscos**

- Regressão em pontos, XP e estatísticas dos jogadores: coberta pelo teste 13.
- Escolher o time e sair logo depois várias vezes cria e remove personagens. As conferências do passo 3 e o teste 15 cobrem isso.
