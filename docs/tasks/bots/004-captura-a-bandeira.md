# 004 - Captura a Bandeira

- **Status:** Test Done (studio)
- **Criada em:** 2026-12-31
- **Release:** 1.0.0

## Descrição

### Demanda original

Item do `docs/backlog.md`, Release 1.0.0:

> **Bots: Captura a Bandeira:** os bots passam a jogar pelo objetivo: parte ataca, indo até a base inimiga, pegando a bandeira e levando-a à própria base, e parte defende, perseguindo o portador inimigo e devolvendo a própria bandeira caída. Valem as mesmas regras dos jogadores (2 s para pegar ou devolver, alcance, queda na morte, retorno em 60 s e captura só com a própria bandeira na base), decididas no server, e o portador bot tem o mesmo marcador. Uma captura feita por bot conta no placar do time e pode decidir a partida. Um bot com a bandeira não é escolhido para dar lugar a um jogador enquanto houver outro no time; se precisar sair, a bandeira cai no local, como na saída de um jogador. Depende do item **Bots: preenchimento e combate**. Divisão entre ataque e defesa, se os bots dão preferência a escoltar um jogador que carrega a bandeira, se há um limite para eles não decidirem a partida sozinhos e se a condição de ter pelo menos 1 jogador em cada time para pegar a bandeira passa a contar bots: a definir. _(Dificuldade: Alta · Custo: M)_

O usuário autorizou seguir com as recomendações, sem perguntas. Por isso os pontos "a definir" estão em **Decisões tomadas**.

### Objetivo

Com a 003, os bots lutam no meio do mapa, mas ignoram a bandeira. Nesta task eles atacam, defendem e ajudam o jogador que a carrega, para a partida ter objetivo mesmo com poucos jogadores, sem tirar deles o papel principal.

### Escopo

- Bots pegam, carregam, capturam e devolvem bandeiras, com as regras dos jogadores.
- Divisão do time entre ataque, defesa e meio do mapa.
- Perseguição ao portador inimigo e escolta do jogador portador.
- Limites para os bots não fecharem a partida cedo demais.
- Portador na cessão de vaga, no travamento, no intervalo e na troca de mapa.
- Pontos no quadro, sem XP nem dados salvos para bots.

### Fora de escopo

- Mudar tempo de toque, alcance, retorno, zona de captura ou limite de 5 capturas.
- Avisos novos na tela (bandeira pega, captura) e pedidos do jogador aos bots.
- Construir, cavar, granadas e gadgets.
- Mudar a mira, a visão ou a dificuldade da 003.
- Ligar os bots no jogo publicado: `IsStudioOnly` continua `true` até o usuário validar.

### Regras e decisões

**Confirmadas pelo usuário (backlog e GDD)**

- **Regras iguais às dos jogadores:** 2 s para pegar ou devolver, até 8 studs e com visão; queda na morte; retorno em 60 s; captura só com a própria bandeira na base. Tomar dano não cancela o toque, e pegar cancela a proteção ao nascer.
- **Captura de bot:** conta no placar do time e pode decidir a partida.
- **Marcador:** o portador bot tem o mesmo do jogador, visto pelos dois times através de paredes.
- **Vaga:** o portador não é escolhido para sair enquanto houver outro bot no time. Se precisar sair, a bandeira cai no local.

**Decisões tomadas**

Todas são **recomendação, a rever pelo usuário**. Os números são valores iniciais, em config.

| # | Tema | Decisão | Motivo |
| --- | --- | --- | --- |
| D1 | Divisão do time | 40% ataca, 25% defende e o resto luta no meio (com 15 bots: 6, 4 e 5). Há sempre pelo menos 1 no ataque e, com 2 bots ou mais, 1 na defesa | O meio continua sendo o lugar da ação, e as duas bases têm movimento |
| D2 | Quando o papel muda | É escolhido a cada nascimento, pelo que falta no time | Dispensa trocar papéis no meio da vida quando um jogador entra ou sai |
| D3 | Condição para pegar | "Pelo menos 1 em cada time" passa a contar bots, para jogadores e bots. Uma opção em config volta à regra atual | Sem isso, quem joga sozinho contra bots nunca poderia pegar a bandeira |
| D4 | Servidor sem jogador em nenhum time | Os bots não pegam a bandeira inimiga | A partida não anda sem ninguém jogando |
| D5 | Limite para os bots | Bots só pegam a bandeira **na base** após 3 min de partida e após 5 min da última captura feita por um bot do próprio time. Jogadores não têm limite | Respeita o "pode decidir a partida", mas 5 capturas só de bots levam perto de 30 min |
| D6 | Bandeira inimiga caída | Os 2 bots mais próximos tentam pegá-la de volta, sem o limite da D5 | Continua o ataque que um jogador começou |
| D7 | Vez do jogador | Com um jogador aliado vivo a até 20 studs da bandeira inimiga, o bot espera até 5 s antes de pegá-la | O jogador tem preferência para fazer a jogada |
| D8 | Escolta | Sim, só para jogador portador: os 3 bots mais próximos, a até 150 studs, o acompanham a cerca de 10 studs. O portador bot não tem escolta | Ajuda quem joga, sem esvaziar o resto do mapa |
| D9 | Quem persegue o portador inimigo | Os 4 bots mais próximos dele, de qualquer papel | Resposta clara, sem levar o time inteiro |
| D10 | Como sabem onde ele está | Usam a posição real do portador, atualizada a cada 3 s, só para andar até ele. Para atirar, precisam vê-lo, como na 003 | O marcador já mostra o portador a todos; nenhum bot ganha mira através da parede |
| D11 | Portador como alvo | À vista, é o primeiro na escolha de alvo. O máximo de 2 bots atirando no mesmo jogador continua | Os bots jogam pelo objetivo sem punir mais quem joga no celular |
| D12 | Própria bandeira caída | Os 2 bots mais próximos vão devolvê-la, sem esperar jogador | Devolver rápido ajuda o time todo |
| D13 | Portador sem a própria bandeira na base | Vai para a zona de captura, espera nela e atira em quem vê, sem sair. Pontua quando a bandeira volta | É a regra do GDD para quem espera na zona |
| D14 | Impasse com as duas bandeiras roubadas | Depois de 60 s com a própria bandeira fora da base, os perseguidores passam de 4 para 8 | Evita dois portadores parados até o fim da partida |
| D15 | Portador em combate | Nunca para nem recua: segue para a base, andando com inimigo a até 60 studs e correndo no resto, e atira no caminho | Carregar vale mais que lutar, e andar dá ao jogador a chance de alcançá-lo |
| D16 | Durante o toque de 2 s | O bot fica parado e não atira | Dá ao jogador uma janela clara para impedi-lo |
| D17 | Portador preso | Vale a regra da 002: só volta à base sem jogador a até 60 studs e sem dano há 10 s. A bandeira **cai no local**, nunca vai com ele | Voltar com ela seria um teletransporte até a captura |
| D18 | Espera na zona | Não conta como travamento nem como preso | Senão ele largaria a bandeira depois de 20 s parado |
| D19 | Vaga | O bot que está saindo não pega nem devolve. Se já carrega, segue até sair, e a bandeira cai no local | Evita uma bandeira pega e largada em seguida |
| D20 | Pontos dos bots | Como os dos jogadores no quadro: 100 na captura e 25 na devolução. Sem XP | Mantém a decisão D19 da 003 |
| D21 | XP do jogador contra um time só de bots | Captura e devolução dão metade da XP (50 e 12). Pontos do quadro normais. Com pelo menos 1 jogador no time inimigo, XP inteira | Segue a metade da XP por eliminar bots e reduz a vantagem de jogar sozinho para subir de nível |
| D22 | Dados salvos | `Flags Captured`, vitórias e XP do fim da partida do jogador contam normalmente. Nada do bot é salvo | São ações do jogador e da partida, que os bots não mudam |
| D23 | Atacante no meio do caminho | Em cada luta para no máximo cerca de 4 s e volta a avançar pela rota, andando e atirando em quem vê, sem recuar. Os demais papéis lutam como na 003 | No teste do bloco B, todos paravam para lutar no meio, e nenhuma bandeira foi tocada em 390 s |

**O que cada bot faz, em ordem de prioridade**

Cada bot tem uma só função por vez. Ele fica com ela até acabar, morrer ou sair.

| Ordem | Função | Bots por time | Destino |
| --- | --- | --- | --- |
| 1 | Portador | 1 | Zona da própria bandeira |
| 2 | Devolver a própria bandeira caída | 2 | A bandeira |
| 3 | Perseguir o portador inimigo | 4 (8 no impasse) | Posição do portador |
| 4 | Retomar a bandeira inimiga caída | 2 | A bandeira |
| 5 | Escoltar o jogador portador | 3 | Cerca de 10 studs dele |
| 6 | Papel do nascimento: ataque | 40% | Bandeira inimiga na base; sem poder pegá-la, o meio |
| 6 | Papel do nascimento: defesa | 25% | Pontos de 12 a 30 studs da própria bandeira, com pausas de 5 a 10 s |
| 6 | Papel do nascimento: meio | O resto | A circulação da 002 |

**Combate junto com a função**

- O combate da 003 continua valendo e, acabado o confronto, o bot retoma a função.
- O portador segue a D15. Quem vai pegar ou devolver, a até 30 studs da bandeira, também não para para lutar.
- O bot precisa chegar a 6 studs da bandeira para começar o toque. Ele não usa a tolerância de distância criada para o atraso dos jogadores.

**Intervalo e troca de mapa**

- No fim da partida, as bandeiras voltam à base antes de os corpos serem recolhidos, como hoje. Toques, funções e papéis são apagados.
- Na partida nova, os tempos da D5 recomeçam, e as posições vêm das bandeiras do mapa carregado. Nenhum bot guarda posição de bandeira entre vidas.

**Conflitos com o GDD**

| Tema | O que o GDD diz hoje | Nesta task |
| --- | --- | --- |
| Condição para pegar | "Pelo menos 1 jogador em cada time", e a seção Bots diz que ela conta "só jogadores" | Passa a contar bots (D3). A 001 deixou a regra valendo só até esta task, e o backlog a traz como "a definir". **É a única regra do GDD que muda para os jogadores: confirmar com o usuário na validação** |
| Destino dos bots | "Segue da base até o meio do mapa" | Só para o papel do meio |
| Quem sai da vaga | Um morto ou o mais longe dos jogadores | Igual, mas o portador fica por último (já decidido no backlog) |
| XP da captura | 100 pontos, 1 XP por ponto | Metade da XP sem jogador no time inimigo (D21) |

## Plano de execução

O server decide tudo, sem Remote novo: o bot usa a mesma regra dos toques (`FlagHolds`) com a identidade dele (`Participant`). Os quatro blocos são entregues e testados em ordem.

**Hoje o código impede isso em quatro pontos:**

- `FlagService`, `FlagHolds` e `FlagCarrier` recebem `Player` e usam `Team`, `Character` e `CharacterRemoving`.
- `FlagRulesModule` conta só `Team:GetPlayers()`.
- No client, `FlagView` acha o portador com `Players:GetPlayerByUserId`.
- `BotRoutes` só conhece o caminho da própria base até o meio.

### Bloco A: um bot pode carregar a bandeira

Sem comportamento novo dos bots. O jogo entre jogadores precisa ficar igual.

1. **Regra da bandeira com participante.**
   - Aceitar `Participant` em pegar, devolver, carregar, capturar e nos avisos, com o `ParticipantModule`.
   - No portador bot, acompanhar a troca do corpo pela identidade (`ObjectValue`), no lugar de `CharacterRemoving` e `Team`.
   - Criar uma função que derruba a bandeira de um participante no último lugar dele. Usá-la na saída do jogador e no fim da vida do bot, antes de o corpo sumir.
   - Expor, só para leitura, estado, posição, base e portador de cada bandeira.
   - (`src/server/Flag/FlagService.luau`, `src/server/Flag/FlagHolds.luau`, `src/server/Flag/FlagCarrier.luau`, `src/server/Bot/Bot.luau`)
2. **Condição para pegar.** Contar bots conforme a opção em config, igual no server e no client. Conferir antes os jogadores, porque o client faz a consulta a cada frame. (`src/shared/Modules/FlagRulesModule.luau`, `src/shared/FlagConfig.luau`)
3. **Marcador no client.** Achar o portador pelo id, jogador ou bot, por uma função nova do `ParticipantModule`. (`src/shared/Modules/ParticipantModule.luau`, `src/client/Flag/FlagView.luau`)
4. **Pontos, XP e dados.** Dar os pontos a qualquer participante, a XP só a jogadores, com a metade da D21, e salvar a captura só de jogadores. (`src/server/Match/MatchService.luau`, `src/server/Scoreboard/ScoreService.luau`)

### Bloco B: um bot captura

5. **Config.** Papéis, quantidades, tempos, distâncias e limites. (`src/shared/BotFlagConfig.luau`, novo)
6. **Rotas até qualquer ponto.**
   - Percorrer as paradas da faixa nos dois sentidos: base, meio, lado inimigo e volta. As distâncias valem dos dois lados, porque os mapas são simétricos.
   - Passar a preferência por não pular da parada para o **trecho entre duas paradas**. Hoje ela só está certa indo para o meio: no Trenches, sair do monte exige o contrário do que a parada seguinte pede.
   - Aceitar um destino final, fixo ou que se move. O destino que se move só pede outro caminho se andou mais de 15 studs, e no máximo a cada 3 s.
   - (`src/server/Bot/BotRoutes.luau`, `src/server/Bot/BotPlanner.luau`, `src/server/Bot/BotNavigator.luau`, `src/shared/BotNavigationConfig.luau`)
7. **Ações com a bandeira.** Chegar, parar, tocar por 2 s, levar e esperar na zona (D13, D15, D16 e D18). Esquecer o toque no fim da vida. (`src/server/Bot/BotFlagAction.luau` (novo), `src/server/Bot/Bot.luau`)

### Bloco C: o time joga junto

8. **Coordenação.** Um coordenador por time, uma vez por segundo, distribui as funções da tabela e escolhe o papel de quem nasce. Ele só informa a função: o `BotNavigator` continua sendo o único a mandar no `Humanoid`. (`src/server/Bot/BotObjective.luau` (novo), `src/server/Bot/BotService.luau`)
9. **Limites.** Aplicar o servidor sem jogadores, os tempos da D5 e a vez do jogador, conferidos de novo no fim do toque. (`src/server/Bot/BotObjective.luau`, `src/server/Bot/BotFlagAction.luau`)
10. **Combate pelo objetivo.** Dar prioridade ao portador inimigo à vista e manter em movimento quem carrega, pega ou devolve. (`src/server/Bot/BotTargeting.luau`, `src/server/Bot/BotCombat.luau`, criados na 003)

### Bloco D: saídas e partida

11. **Vaga e bot preso.** Deixar o portador por último na escolha de quem sai, impedir que quem está saindo toque na bandeira e derrubá-la na volta à base. (`src/server/Bot/BotService.luau`, `src/server/Bot/Bot.luau`)
12. **Intervalo e mapa novo.** Limpar funções, papéis e tempos no fim da partida e recomeçá-los na seguinte, depois de as bandeiras do mapa novo existirem. (`src/server/Bot/BotService.luau`, `src/server/Bot/BotObjective.luau`)

### Fechamento

13. **Medição e ajuste.** Medir tempo de captura, caminhos por segundo e custo por frame com 30 bots, e calibrar papéis e limites. Registrar os números aqui.
14. **Documentos.** Atualizar no GDD: Bots (destino, quem sai, condição da bandeira), Captura a Bandeira (condição para pegar) e XP da captura. (`docs/game-design.md`)

## Plano de testes

Não há Remote novo. O teste 2 confere o pedido que já existe (`SetFlagHeld`). Para os testes de limite, reduzir os tempos na config e voltar aos valores iniciais depois.

| # | Bloco | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- | --- |
| 1 | A | Jogadores como antes | Com 2 clients, um em cada time: pegar, morrer carregando, devolver, retomar, capturar, resetar, cair do mapa e sair do servidor carregando | Igual ao de antes, com pontos, XP e `Flags Captured` |
| 2 | A | Pedido inválido | Enviar `SetFlagHeld` com tipos errados, de longe, atrás de parede, morto e sem parar | Recusados, como antes |
| 3 | A | Sozinho no servidor | Entrar com 1 client e ir até a bandeira inimiga; repetir com a opção desligada | O prompt aparece e funciona; desligada, não aparece |
| 4 | A | Bots desligados | `IsEnabled = false`, com 1 e com 2 clients | Com 1, ninguém pega; com 2 em times opostos, funciona |
| 5 | B | Caminho principal | Observar um bot atacante sem oposição nos três mapas | Vai à base inimiga, toca por 2 s, volta e captura; o placar soma 1, e a bandeira volta |
| 6 | B | Marcador | Ver um bot portador de longe, atrás de parede e por dois clients de times opostos | O marcador segue a cabeça dele e some na queda ou na captura |
| 7 | B | Interromper o toque | Eliminar um bot no meio dos 2 s; repetir só ferindo | Morto, não pega; ferido, continua |
| 8 | B | Eliminar o portador | Eliminar um bot portador em campo, no alto do morro e na água | A bandeira cai no local, assenta e volta em 60 s se ninguém a tocar |
| 9 | B | Rotas no Trenches | Seguir 10 idas e 10 voltas | Passam pelas passagens das trincheiras nos dois sentidos, sem travar |
| 10 | C | Papéis | Contar os papéis com 15, 14, 2 e 1 bot no time | Conforme a D1 |
| 11 | C | Perseguição | Pegar a bandeira inimiga e fugir, também escondido atrás de parede | 4 bots vêm atrás; nenhum atira sem ver; no máximo 2 atiram ao mesmo tempo |
| 12 | C | Escolta | Pegar a bandeira com bots aliados perto e voltar à base; parar no caminho | Até 3 acompanham, não atrapalham e param junto |
| 13 | C | Devolução | Eliminar o portador inimigo e não tocar na bandeira | Até 2 bots vão devolvê-la; o que devolve ganha 25 pontos no quadro |
| 14 | C | Vez do jogador | Ficar a 15 studs da bandeira inimiga com um bot aliado chegando; repetir sem tocar por 5 s | O bot espera; depois de 5 s, pega |
| 15 | C | Limites | Com os valores iniciais, observar 15 min; repetir com todos os jogadores sem time | Nenhuma pega na base antes de 3 min nem a menos de 5 min da captura anterior do mesmo time; sem jogadores, nenhuma |
| 16 | C | Impasse | Deixar as duas bandeiras com portadores por mais de 60 s | Os portadores esperam na zona, os perseguidores viram 8 e o impasse acaba |
| 17 | C | Pontos e XP | Capturar e devolver contra um time só de bots; repetir com um jogador no outro time | 50 e 12 de XP; depois, 100 e 25. Pontos sempre 100 e 25. Nenhum erro com a captura de um bot |
| 18 | D | Vaga | Escolher o time de um bot portador com outros bots nele; repetir com ele como único bot | Outro bot sai; no segundo caso, ele sai em até 5 s, e a bandeira cai no local |
| 19 | D | Portador preso | Cercar um bot portador e ir para longe; repetir perto dele | Longe, ele volta à base e a bandeira fica caída no local; perto, continua preso com ela |
| 20 | D | Fim de partida | Encerrar com bots carregando, tocando e perseguindo; repetir com a 5ª captura feita por um bot | Bandeiras na base, nenhum erro, resultado certo e nada guardado para a partida seguinte |
| 21 | D | Troca de mapa | Jogar os três mapas em sequência | Os bots vão às bandeiras do mapa atual |
| 22 | Fim | Partida longa | Uma partida inteira com 1 jogador parado na base | As 5 capturas de um time só de bots levam pelo menos 25 min; nenhum bot parado por mais de 30 s fora das esperas previstas |
| 23 | Fim | Desempenho | MicroProfiler com 30 bots, as duas bandeiras carregadas e 150 construções | Dentro das metas |
| 24 | Fim | Vazamento | 3 partidas com capturas e 20 trocas de vaga, comparando memória e instâncias | Os números voltam perto do nível inicial |

## Critérios de aceite

- [ ] Um bot sem oposição leva a bandeira da base inimiga à própria em até 120 s, nos três mapas, em pelo menos 9 de 10 tentativas.
- [ ] Nenhum bot pega ou devolve em menos de 2 s, a mais de 8 studs ou sem visão da bandeira.
- [ ] Com 15 bots, o time nasce com 6 no ataque, 4 na defesa e 5 no meio.
- [ ] No máximo 4 bots perseguem o portador (8 após 60 s), 3 escoltam e 2 vão a cada bandeira caída.
- [ ] Um time só de bots não chega a 5 capturas antes de 25 min de partida.
- [ ] Sem jogador em nenhum time, nenhuma bandeira é pega.
- [ ] Nenhum bot atira no portador sem vê-lo, e no máximo 2 atiram no mesmo jogador.
- [ ] Morte, saída da vaga e volta à base do portador derrubam a bandeira a até 5 studs de onde ele estava, salvo sem apoio embaixo. Ela nunca se move com o corpo novo.
- [ ] O portador bot só sai da vaga se for o único bot do time.
- [ ] O marcador do portador bot aparece para os dois times a qualquer distância.
- [ ] Nada de bot chega ao `DataService`, e nenhum bot ganha XP.
- [ ] A XP da captura e da devolução cai à metade só sem jogador no time inimigo.
- [ ] Com 30 bots, os scripts dos bots (navegação, combate e objetivo) ficam em até 1 ms por frame no server, em média, e os caminhos em até 10 por segundo.
- [ ] Nenhum toque, função, conexão ou thread sobra após morte, saída, intervalo ou troca de mapa.
- [ ] Entre jogadores, as regras da bandeira não mudam, e os bots continuam só no Studio.

## Checklist

### Implementação

- [x] 1. Regra da bandeira com participante
- [x] 2. Condição para pegar
- [x] 3. Marcador no client
- [x] 4. Pontos, XP e dados
- [x] Bloco A testado (testes 1 a 4)
- [x] 5. Config do objetivo
- [x] 6. Rotas até qualquer ponto
- [x] 7. Ações com a bandeira
- [x] Bloco B testado (testes 5 a 9)
- [x] 8. Coordenação do time
- [x] 9. Limites
- [x] 10. Combate pelo objetivo
- [x] Bloco C testado (testes 10 a 17)
- [x] 11. Vaga e bot preso
- [x] 12. Intervalo e mapa novo
- [x] Bloco D testado (testes 18 a 21)
- [x] 13. Medição e ajuste, com os números registrados aqui
- [x] 14. GDD

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Build do Rojo sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- [x] BUG-1 (baixa): com 40 armas de jogadores no chão e nenhuma de bot, a morte de um bot apaga a arma mais antiga de um jogador. `src/server/DroppedWeapon/DroppedWeaponGround.luau`. Corrigido: nesse caso, a arma do bot não cai (retestado: as 40 ficam).

**Anterior aos bots, decisão do usuário:** em pé e encostado, dá para pular por cima de um muro de 6 studs (o jogador passou uma `Metal Wall` em 2,6 s), contra o GDD ("não em um muro de 2"). Já registrado na 002.

## QA

**2027-01-01: passou no que foi testado (1 client), com o BUG-1 acima.**

- **Jogador com a bandeira, em combate:** pegar, escolta, morte, queda, devolução (+25 pontos, +12 XP) e captura (+100 pontos, +50 XP) certos; no máximo 2 bots atiraram nele em 255 s.
- **Bots no Forest, 587 s:** 104 kills, 2 pegadas e 1 captura; nenhum voltou à base por ficar preso.
- **Custo do server inteiro:** 0,93 a 1,01 ms por frame em média; pior 1%, 1,60 ms.
- **Partida:** 3 fins pela 5ª captura e 2 trocas de mapa sem erro, tiro ou bandeira presa; 30 trocas de vaga em 3 s terminaram em 15/15; sem vazamento de instâncias.
- **Regressão da 003:** sair vivo não soma em `Deaths`; reset e queda somam 1; a vez de atirar é cedida; bot cercado volta à base em até 45 s.
- **Limites conhecidos:** um teto largo a 3,5 studs sobre a bandeira caída impede os bots de devolvê-la (volta pelos 60 s).

**Falta testar à mão**

1. Com 2 clients: marcador, `STEAL` e pisca vistos pelo outro time; os dois segurando o prompt juntos; `Switch Team` sem somar em `Deaths`; captura contra um time com jogador (100 e 25 de XP).
2. `STEAL` na bandeira inimiga caída, a mais de 60 studs.
3. Fim da partida pelo relógio, com uma bandeira carregada.
4. Bot portador como único do time cedendo a vaga (exige 15 jogadores).
5. Celular real: prompt por toque, FPS e leitura dos marcadores.

## Pendências e observações

**Riscos**

- **Navegação no dobro do percurso (alto):** os testes da 002 só cobriram da base ao meio. O lado inimigo e a volta nunca foram percorridos, e os BUG-2 a BUG-5 dela ainda estão abertos.
- **Regressão na bandeira entre jogadores (alto):** o bloco A muda a regra da bandeira inteira. Por isso é testado antes de os bots a tocarem.
- **Fila de caminhos (médio):** perseguir e escoltar pedem caminhos repetidos, e o limite é de 10 por segundo para todos. Se a fila atrasar, reduzir primeiro a escolta e depois os perseguidores.
- **Equilíbrio (médio):** papéis e limites são estimativas, sem teste em jogo. Só a config muda no ajuste.
- **Ganho fácil de XP (médio):** sozinho contra bots, o jogador pode capturar e vencer. A D21 só reduz a captura: a XP de vitória e `Flags Captured` contam inteiras.
- **Base fechada pelo próprio time (baixo):** paredes aliadas em volta da bandeira deixam o bot portador de fora. Ele não atira nelas (003) e, preso, larga a bandeira.

**Dependências**

- **003 - Combate:** está em Pending. Os blocos C e D dependem dela; o bloco A também altera o `ScoreService`, que a 003 muda antes.
- **002 - Navegação:** está em correção (BUG-2 a BUG-5). Concluir antes do bloco B, que altera os mesmos arquivos.
- **`src/server/Bot`:** estava sendo editado quando esta task foi escrita. Reler cada arquivo antes de começar.

**Inferências a conferir no Studio**

- O tempo de ida e volta foi estimado pelos 40 s da base ao meio medidos no Trenches.
- A 5ª captura encerra a partida dentro da própria atualização das bandeiras, e isso recolhe o bot que a fez. Conferir que nenhuma thread cancela a si mesma.
- O corpo do bot é `Persistent`, então o marcador deve aparecer a qualquer distância.

**Para depois**

- Avisos na tela de bandeira pega e de captura.
- Ligar os bots no jogo publicado (`IsStudioOnly = false`), só com a validação do usuário.

**Teste do desenvolvedor nos blocos A e B (2027-01-01, 1 client, uma rodada por cenário): passou**

- **Jogador:** pegar em 2,05 s, queda, retorno, captura (+100), devolução (+25) e estatística como antes; XP de 50 e 12 contra um time só de bots.
- **Bot sem oposição** (27 bots, ida e volta, mediana / máximo): Trenches 122 / 137 s; Canyon 77 / 81 s; Forest 90 / 97 s. Nenhum travou nem voltou à base.
- **Com combate, no Trenches:** em 390 s, nenhuma bandeira foi tocada, porque todos lutavam no meio. Daí a D23.
- **Custo:** 0,40 ms por frame em média, 1,45 ms no p99, com 29 bots.
- **Sem explicação:** em uma rodada no Trenches, um bot pegou a bandeira aos 100 s e não capturou até os 150 s. Não se repetiu.

**Code review dos blocos A e B (2027-01-01): aprovado, sem obrigatórios**

- Em ajuste: XP inteira quando o time inimigo está vazio e sem bots; destino sob teto ou em túnel; vaga de tiro presa por bot que não atira.
- **Critério ainda não atendido:** no Trenches, a ida e volta leva 122 s (mediana) e até 137 s, contra a meta de 120 s. O número era estimativa nossa; aceitar ou não é decisão do usuário.

**Teste e calibração do desenvolvedor, blocos C e D e passo 13 (2027-01-01, 1 client)**

- **Papéis, limites, perseguição, escolta, vaga e portador preso:** conforme as decisões. As duas bandeiras roubadas ao mesmo tempo se resolveram em 39 s.
- **5ª captura por bot:** encerra a partida sem erro, e o mapa novo começa limpo (Trenches para Forest e Forest para Trenches).
- **Sessões de 10 min, com combate e um jogador parado:**

| | Trenches | Canyon |
| --- | --- | --- |
| Toques na bandeira (azul / red) | 4 / 14 | 5 / 10 |
| Capturas | 1 | 1 |
| Caminhos por segundo | 4,3 | 4,4 |
| Custo por frame | 0,39 ms | não medido |

- **Poucas capturas:** a maioria dos portadores morre de 1 a 3 s depois de pegar. Se os bots parecerem fracos no objetivo, ajustar `Roles.Defend` ou `Press.MaxStop`.
- **5 capturas antes de 25 min:** estimado entre 26 e 30 min; não medido.
- **Tempo entre tentativas:** chega a 7 min depois de uma captura, pelo limite da D5.
- **Escolta:** fica de 54 a 117 studs para trás de quem anda sem parar e chega em cerca de 6 s quando ele para.

**Code review dos blocos C e D (2027-01-01): aprovado, sem obrigatórios**

Ajustes aplicados depois do QA:

- [x] Perseguidor e escolta param no ponto antigo se o portador anda menos de 15 studs e para. (`BotRoutes.luau`)
- [x] A espera de 5 s pelo jogador pode não valer na segunda visita do bot à bandeira na mesma vida. (`BotFlagAction.luau`) Corrigido, sem teste em jogo.

**Ajustes finais (2027-01-01), testados pelo desenvolvedor no Canyon e no Forest, uma rodada**

- **Escolta:** segue a regra da D23. Em combate, fica de 34 a 68 studs atrás de quem anda e chega em cerca de 5 s quando ele para; a maior parada longe dele foi de 5,4 s (antes, mais de 50 s).
- **Bots parados lutando:** depois de 12 s no mesmo lugar, seguem a rota por 5 s, atirando. O pior trecho no Forest caiu de 121 para 27 s. Canyon e Trenches não foram medidos de novo.
- **Laguinhos do Forest:** o fundo agora conta como chão; some o aviso das faixas, e a bandeira caída na água é devolvida (cerca de 12 s).
- **Custo do server inteiro:** 1,01 ms por frame em média.
- As sessões de 10 min da calibração não foram repetidas depois destes ajustes.
