# 002 - Navegação

- **Status:** Test Done (studio)
- **Criada em:** 2026-12-31
- **Release:** 1.0.0

## Descrição

### Demanda original

Pedido do usuário:

> Bots: Navegação

É a segunda das três partes do item do `docs/backlog.md`, Release 1.0.0, dividido na [001 - Participantes e preenchimento](001-participantes-e-preenchimento.md):

> **Bots: preenchimento e combate:** o servidor fica sempre com 30 participantes, 15 por time, e as vagas sem jogador são ocupadas por bots, para ninguém entrar em uma partida vazia. Quando um jogador escolhe o time, um bot desse time sai e dá lugar a ele; quando o jogador sai do servidor ou fica sem time, um bot entra na vaga. A saída prefere um bot morto ou longe da ação, para ele não sumir no meio de um tiroteio, e libera tudo o que era dele: personagem, conexões, threads, estado nos services e armas na memória, sem vazar ao longo de várias partidas. Bots nunca impedem um jogador de entrar em um time: o limite de 2 de vantagem e as 15 vagas contam só jogadores reais. O bot nasce na base com uma arma primária e a skin de soldado do time, anda até a ação, desvia de obstáculos, encontra saída quando a terra e as construções mudam o caminho, procura inimigos à vista (nunca através de paredes, blocos ou fumaça), atira com erro e tempo de reação humanos, recarrega, morre e renasce em 8 s, com as mesmas regras de dano, escudo, proteção ao nascer, fogo amigo e arma caída dos jogadores. Construir, cavar, granadas e gadgets ficam fora. O bot tem nome próprio e a marca `BOT` no Scoreboard e no killfeed, e conta pontos, kills, assists e deaths no quadro da partida, mas não tem nível, dados salvos nem chat. Eliminar um bot dá os pontos normais no Scoreboard e 50% da XP (valor inicial, em config), sem contar nas kills, no K/D, nos headshots, na sequência nem na XP de arma salvos. Toda a decisão roda no server, com os valores em config, e precisa ser leve com até 29 bots: decisões espaçadas e distribuídas entre os frames e cálculo de caminho limitado. Hoje tiro, pente, placar, killfeed e respawn dependem de `Player`, e o item inclui passar essas regras a aceitar também um bot, sem mudar o que acontece com os jogadores. Dificuldade dos bots (e se varia entre eles ou com o nível dos jogadores), armas que usam, lista de nomes, velocidade e corrida, o que acontece com a morte causada por um bot nas estatísticas salvas, a XP por assistência e por marcar um bot com o Binóculo, os bots sem nenhum jogador no servidor, os bots no intervalo, quanto tempo a saída pode esperar e se os bonecos de teste continuam: a definir. _(Dificuldade: Alta · Custo: G)_

### Objetivo

A 001 entregou bots que ocupam as vagas, morrem e renascem, mas ficam parados na base. Nesta task, eles vão até o meio do mapa e se movem por ele, para o mapa parecer vivo e o combate (003) acontecer lá.

### Escopo

- Andar, correr e pular nos três mapas, com desvio de obstáculos.
- Caminho recalculado quando a terra ou as construções mudam.
- Detecção e saída de travamento, com volta à base do bot preso.
- Animação de andar, pular e cair.
- Cálculo de caminho limitado e limpeza completa na morte, no intervalo e na saída.

### Fora de escopo

- Enxergar, mirar, atirar e quebrar construções (003).
- Bandeira (item "Bots: Captura a Bandeira" do backlog).
- Construir, cavar, granadas e gadgets.
- Subir escada, agachar e inclinar.
- Mudar a colisão entre personagens.
- Ligar os bots no jogo publicado, que continua dependendo da validação da 003.

### Regras e decisões

**Confirmadas pelo usuário**

- **Destino:** o meio do mapa, circulando entre pontos dele com pausas curtas.
- **Bot preso:** após cerca de 20 s, volta à base sem contar morte, só se:
  - não houver jogador vivo, de nenhum dos dois times, a até 60 studs; e
  - ele não tiver tomado dano nos últimos 10 s, para um bot ferido de longe não sumir, recuperar a vida e apagar a assistência de quem o feriu.
- Sem as duas condições, ele continua preso e tentando sair.
- **Corrida:** corre a 22 até perto do meio e anda a 16 ali.
- **Colisão:** todos os personagens vivos se atravessam (jogadores, bots e bonecos de teste), como o `src/server/Body/BodyService.luau` já faz. Esta task não altera esse arquivo.

**Movimento (plano aprovado)**

- O bot começa a andar ao nascer. Andar não cancela a proteção de 3 s.
- Quem está saindo da vaga segue andando até sair, com as regras da 001 (na hora sem jogador a até 60 studs; senão, em até 5 s).
- Água e arame inimigo são evitados quando há opção, mas não proibidos, e param a corrida. O arame do próprio time não pesa no caminho.
- Rampa, chão de madeira e `Door Wall` são usados se estiverem no caminho.
- No intervalo nada anda. A partida nova usa as rotas do mapa carregado.

**Volta à base**

- É imediata, sem os 8 s do respawn: o corpo some e outro nasce na base, por `spawnAfter(0)`, sem passar pela morte.
- Vida cheia, sem escudo, 3 s de proteção e arma sorteada de novo entre MP5 e M14.
- Placar, nome, tom de pele e vaga não mudam.
- O dano guardado para assistência é apagado, como em todo nascimento.
- A marca do Binóculo não passa para o corpo novo. A espera de 1 minuto para pontuar de novo continua, porque é da vaga.

**Rotas**

Cada mapa tem faixas, que são posições em X. O bot sorteia uma por vida e segue pontos em `|Z|` = 300, 211, 128 e 55.

| Mapa | Faixas em X (studs) | Observação |
| --- | --- | --- |
| Trenches | -136, -60, 0, 60, 136 | As das pontas contornam o monte; as outras sobem nele |
| Canyon | -30, -10, 10, 30 | Só pelo campo central, sem subir as encostas |
| Forest | -125, -70, 0, 70, 125 | O teste do mapa atravessou `X` = 12, ±70 e ±125 sem travar |

- **Meio:** `Z` de -60 a 60, em todos os mapas.
- **Circulação:** entre os pontos `Z` = -55, 0 e 55 da própria faixa ou da vizinha, sempre a até 100 studs do atual.

**Valores iniciais, em config**

| Grupo | Valor |
| --- | --- |
| Desvio lateral sorteado na faixa | Até 6 studs (4 nas pontas do Trenches) |
| Trecho calculado de cada vez | Até 100 studs |
| Distância que conta como chegada a um ponto | 4 studs |
| Pausa no meio | 2 a 5 s, sorteada |
| Corrida | 22 até `\|Z\|` = 90; recomeça só acima de 100, para não oscilar |
| Andar | 16 |
| Decisões | 8 por segundo por bot, distribuídas entre os frames |
| Caminhos | 10 por segundo no total, até 4 ao mesmo tempo |
| Novo cálculo do mesmo bot | No mínimo 1 s depois do anterior |
| Agente do `PathfindingService` | Raio 1,3 e altura 5 |
| Custo no caminho | Água 3 e arame inimigo 20 (o normal é 1) |
| Pulo | 4,5 studs, o dos jogadores |
| 1,5 s sem avançar 2 studs | Pula e desvia |
| 3 s sem avançar | Recalcula o caminho |
| 8 s sem avançar | Troca de faixa |
| 20 s sem sair do lugar | Conta como preso |
| Tentativas do bot preso que não pode voltar | A cada 5 s |

- Conta como preso quem passa 20 s sem chegar a nenhum ponto e sem caminho válido ou sem sair de uma área de 12 studs.
- As pausas no meio não contam como travamento.

## Plano de execução

O `PathfindingService` calcula só até o próximo ponto da faixa, por uma fila única com limite global. As faixas ficam em config, sem montar nada no Studio. Não há Remote novo nem dado salvo.

1. **Prova técnica, sem entregar código.** Com um bot nos três mapas, medir o pulo planejado pelo cálculo, o tempo de cada caminho, a passagem na `Door Wall` e a atualização depois de cavar. Ajustar faixas e agente com o resultado. Se o cálculo planejar pulos acima de 4,5 studs, recusar os trechos com subida maior.
2. **Config.** Faixas por mapa, corrida, pausas, travamento, limites e agente. (`src/shared/BotNavigationConfig.luau`, novo)
3. **Corpo.** Soltar a raiz, definir o pulo de 4,5 e desligar a subida em escada. Com o corpo já no mundo, deixar a física no server com `SetNetworkOwner(nil)`, para o Roblox não a passar ao client mais próximo. (`src/server/Bot/BotBodyFactory.luau`, `src/server/Bot/Bot.luau`)
4. **Rotas.** Entregar o próximo ponto da faixa do mapa atual, com a altura do chão achada por raycast e um ponto alternativo quando o lugar está ocupado. (`src/server/Bot/BotRoutes.luau`, novo)
5. **Fila de caminhos.** Aplicar o limite global, a espera por bot e o cancelamento. `ComputeAsync` pausa a thread: ao voltar, conferir se a vida, o mapa e o pedido ainda são os mesmos antes de usar o resultado. (`src/server/Bot/BotPathQueue.luau`, novo)
6. **Navegador.** Criar um por vida, com `Destroy` chamado no fim dela.
   - Seguir os pontos, pular, fazer as pausas e replanejar quando `Path.Blocked` atingir um ponto à frente.
   - Pedir a corrida ao `WalkSpeedService` e liberá-la quando parar e no fim da vida, porque ele guarda o pedido até ser liberado.
   - Publicar `IsSprinting` no personagem, que a pose da arma no client já lê.
   - (`src/server/Bot/BotNavigator.luau`, novo; `src/server/Bot/Bot.luau`)
7. **Custos do terreno.** Pôr `PathfindingModifier` na água, a cada mapa carregado, e nos arames prontos, com um rótulo por time de quem construiu. (`src/server/Bot/BotTerrainCosts.luau`, novo)
8. **Travamento e volta à base.**
   - Seguir as etapas de travamento da tabela.
   - Mover a distância até os jogadores do `BotService` para um módulo próprio, para o `Bot` usá-la sem dependência circular.
   - Fazer `HealthService.getLastDamageTime` aceitar bot.
   - Voltar por `spawnAfter(0)`, que roda em outra thread: o navegador é destruído pelo nascimento e não pode cancelar a própria thread.
   - (`src/server/Bot/BotNavigator.luau`, `src/server/Bot/Bot.luau`, `src/server/Bot/BotService.luau`, `src/server/Bot/BotProximity.luau` (novo), `src/server/Health/HealthService.luau`)
9. **Animação no client.** Andar, correr, pular e cair conforme a velocidade do corpo, sem mexer nos braços que seguram a arma e com limpeza quando o corpo sai. (`src/client/Bot/`, novo)
10. **Documentos.** Atualizar a seção Bots, que hoje diz que eles ficam parados, e, se ainda faltar, registrar que os personagens vivos se atravessam. (`docs/game-design.md`)

## Plano de testes

Não há Remote novo, então não há pedido inválido do client a testar. Se a implementação precisar de um, o teste dele entra aqui.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Observar 5 min de partida em cada um dos três mapas | Os dois times chegam ao meio por faixas diferentes e circulam nele com pausas curtas |
| 2 | Relevo e obstáculos | Acompanhar bots nas trincheiras, nos morros e entre os troncos | Passam ou contornam, sem ficar presos |
| 3 | Corrida | Acompanhar um bot da base ao meio | Corre a 22 com a arma abaixada e passa a 16 perto do meio, sem alternar |
| 4 | Passagem fechada | Fechar uma passagem com paredes e depois quebrá-las | Acham outro caminho e voltam a usar a passagem |
| 5 | Terra cavada | Cavar um túnel e um buraco no caminho deles | Recalculam e não ficam batendo na terra |
| 6 | Construções | Pôr rampa, chão, `Door Wall`, barricada e escada no caminho | Usam ou contornam as quatro primeiras e não sobem a escada |
| 7 | Água e arame | Observar um laguinho, um arame inimigo e um do próprio time | Evitam os dois primeiros se houver opção; se entram, ficam lentos e param de correr; o do próprio time não os desvia |
| 8 | Bot preso e distância | Cercar um bot e ficar a 50 studs; depois, a 70 | A 50, continua preso e tentando; a 70, volta à base após cerca de 20 s, com vida cheia e 3 s de proteção, sem somar morte |
| 9 | Bot preso e ferido | Ferir de longe um bot preso | Só volta à base 10 s depois do último dano |
| 10 | Bot preso e marcado | Marcar um bot preso com o Binóculo e esperar a volta | O corpo novo não tem a marca, e marcá-lo de novo em menos de 1 min não pontua |
| 11 | Cruzamento na porta | Fazer dois bots, e um bot e um jogador, se cruzarem na `Door Wall` | Um atravessa o outro, sem travar |
| 12 | Morte andando | Eliminar bots em movimento, inclusive durante um cálculo de caminho | Nenhum erro; renascem em 8 s e voltam a andar |
| 13 | Vagas | Escolher time e sair com bots no meio do mapa | As vagas continuam certas, e a saída leva até 5 s com jogador perto |
| 14 | Fim de partida | Encerrar a partida e trocar de mapa com todos andando | Ninguém anda no intervalo, e as rotas são as do mapa novo |
| 15 | Rede | Com 2 clients, seguir e atirar em bots andando e correndo | Movimento fluido, e o tiro acerta o corpo onde ele aparece |
| 16 | Desempenho | Comparar no MicroProfiler 0 e 30 bots, também com muitas construções | Medidas registradas na task e dentro da meta |
| 17 | Vazamento | 20 entradas e saídas e 3 partidas, comparando memória e instâncias | Os números voltam perto do nível inicial |
| 18 | Bots desligados | `IsEnabled = false` em `BotConfig` | Jogo igual ao de hoje |

## Critérios de aceite

- [ ] Nos três mapas, pelo menos 90% dos bots que não morrem chegam ao meio em até 90 s.
- [ ] Nenhum bot fica mais de 30 s sem progresso, salvo nas pausas e quando está preso com jogador perto ou dano recente.
- [ ] O bot preso só volta à base sem jogador vivo a até 60 studs e sem dano nos últimos 10 s, e a volta não conta como morte.
- [ ] Os bots não atravessam paredes nem sobem mais do que um jogador.
- [ ] Todos aparecem andando com animação.
- [ ] O limite de caminhos nunca é ultrapassado, e os scripts dos bots ficam em até 2 ms por frame no server, em média.
- [ ] Nenhuma thread, conexão ou caminho sobra após morte, saída ou troca de mapa.
- [ ] As regras da 001 e o movimento dos jogadores não mudam.

## Checklist

### Implementação

- [x] 1. Prova técnica nos três mapas, com o resultado registrado aqui
- [x] 2. Config da navegação
- [x] 3. Corpo solto, pulo, física no server e escada desligada
- [x] 4. Rotas por mapa
- [x] 5. Fila de caminhos
- [x] 6. Navegador, corrida e pausas
- [x] 7. Custos da água e do arame
- [x] 8. Travamento e volta à base
- [x] 9. Animação no client
- [x] 10. GDD

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Build do Rojo sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- [x] BUG-1 (alta): bots que chegam pelo lado alto de uma `Wood Ramp` entram embaixo dela e travam na ponta baixa. Com 3 rampas lado a lado, 3 de 33 vidas travaram; com uma fileira inteira, os 15 bots do Red; com uma rampa solta por faixa, nenhuma. Com jogador perto, não voltam à base (dois ficaram cerca de 60 s presos). Causa provável: o cálculo de caminho não reconhece a rampa, vazada por baixo, como subida andando (sem pulo, dá `NoPath`); com uma cunha embaixo, o caminho saiu certo. Corrigido e confirmado em jogo: cunha invisível só para o cálculo de caminho, em um grupo de colisão isolado (`src/server/Bot/BotRampWedges.luau`); o desvio de recuperação não conta mais como avanço (`BotProgress.luau`); e o seguidor confere o apoio real por raio (`BotPathFollower.luau`).
- [x] BUG-2 (média): bot demora muito mais para vencer uma parede, desde a correção do BUG-1. Com uma parede a 15 studs de um bot andando: antes, 12/12 passavam em até 8,8 s; depois, 8/12 em até 18,4 s. Trincheiras fechadas com paredes de 6: último bot de 44 a 52 s para 60 a 71 s. Causa: o desvio lateral, que se repetia a cada 1,5 s, passou a sair uma vez por ciclo de 8 s. `src/server/Bot/BotProgress.luau`. Corrigido: o desvio sai em 1,5, 4,5 e 6 s, e o bot volta a tentar o pulo. Medido pelo desenvolvedor: 0 falhas em 93, 90% em até 4,7 s, pior caso de 14,8 s.
- [x] BUG-3 (média): com o bot encostado em uma peça, o caminho calculado começa em cima dela (pontos em `Y` = 6 com o bot no chão); ele empurra a peça, e o novo cálculo sai do mesmo lugar, em ciclos de até 22 s. É a raiz do BUG-2. Vale também para a face alta da rampa. `src/server/Bot/BotPathCheck.luau`, `BotPathFollower.luau`. Corrigido: o bot recua até o começo do caminho, a até 2 studs da peça (`BotClearance.luau`). Medido junto com o BUG-2.
- [x] BUG-4 (média): a `Door Wall` em ângulo, como única passagem, prende bots. Reproduzir: fechar o campo do Canyon com paredes de 12 de altura e uma `Door Wall`, com a linha girada. Com giro de 0,1 rad chegam 9, 6 e 11 de 15; com 0,35, 8 e 12; com -0,2, 11. Causa: o ponto do vão conta como alcançado ainda do lado de fora, e o bot bate no batente. `src/server/Bot/BotPathFollower.luau`. Corrigido em parte: raio do agente 1, ponto só alcançado com a linha livre até o seguinte e postes invisíveis nas paredes que o cálculo não vê (`BotPathSeals.luau`). Nos giros acima, 15/15 por time. Ainda falha em algumas posições: com a porta em `X` = -11,6, chegaram 25 de 30 (-0,2 rad) e 14 de 30 (0,1 rad). Corrigido e confirmado em jogo, sem alargar o vão. Eram duas causas: (1) o Roblox não vê o vão em parte das portas, e cada porta pronta ganha uma ligação invisível entre os dois lados, só para o cálculo de caminho (`BotDoorLinks.luau`); (2) ele também não vê parte das paredes empilhadas, e o caminho pulava por cima da de baixo, atravessando a de cima: agora a de cima também ganha postes (`BotPathSeals.luau`).
- [x] BUG-5 (baixa): o aviso de caminho bloqueado é ignorado quando o trecho bloqueado é o que o bot está percorrendo (`Blocked 17` com o próximo ponto em 18). `src/server/Bot/BotPathFollower.luau`. Corrigido; conferido só no código.

## QA

**2026-12-31: 16 de 18 testes passaram, 1 falhou em parte (6, rampas) e 1 não foi testado (15).** O teste 18 passou só por análise de código. O visual não foi conferido (a captura saiu preta); animação e pele foram medidas por código no client.

| Mapa | No meio em 90 s | Mais lento | Maior parada | Voltas à base |
| --- | --- | --- | --- | --- |
| Trenches | 30/30 | 40 s | 2,9 s | 0 |
| Canyon | 30/30 | 23 s | 2,7 s | 0 |
| Forest | 30/30 | 28 s | 2,9 s | 0 |

- **Construções:** `Door Wall` como única passagem, 15/15; barricada, 14/14; ninguém subiu a escada. Rampa: BUG-1.
- **Preso:** a 50 studs, não voltou em 45 s; a 70, voltou em 20 s. Ferido, voltou 10 s depois do dano.
- **Desempenho:** scripts dos bots em cerca de 0,2 a 0,3 ms por frame (meta: 2); física, 2 a 2,8 ms; 60 fps, também com 150 construções.
- **Vazamento (server):** 75.347 instâncias no início, 75.347 após 20 trocas de vaga e 75.427 após 13 partidas; memória estável.
- **Falta testar à mão:** teste 15 (2 clients); visual de pele, animação e arma abaixada; teste 18 com `IsEnabled = false`; celular real.

**2026-12-31, reteste das rampas: BUG-1 corrigido; BUG-2 a BUG-5 encontrados.**

- **Rampas:** 3 lado a lado, 30/30 pelos dois lados e 0 voltas à base; em ângulo livre, 15/15; em sequência ou com chão no topo, como única passagem, 15/15. Uma fileira de muro a muro barra pelo lado alto, como esperado.
- **Cunha no resto do jogo:** nenhuma diferença em 4.305 tiros, 605 granadas, 6.480 construções, prompts, revive e movimento do jogador.
- **Limpeza:** 0 cunhas sobrando após destruir, trocar de mapa e 20 ciclos de 150 rampas.
- **Mapas:** 30/30 nos três; mais lento em 23 s (Canyon), 29 s (Forest) e 40 s (Trenches).
- **Custo:** até 0,46 ms por frame e 60 fps com 600 rampas.

**2027-01-01, medição do desenvolvedor após os BUG-2 a BUG-5 (uma rodada por cenário):** rampas, barricada e porta reta ou girada, todos chegam em até 24 s; trincheiras fechadas, último bot em 59 s (Blue) e 43 s (Red); mapas, 30/30 em 24 s (Canyon), 28 s (Forest) e 38 s (Trenches). Houve um pico isolado de 31 ms, sem causa identificada. Falta medir os postes novos com 600 construções e ao longo de várias partidas.

**2027-01-01, QA final: passou.** Bot encostado em duas paredes em L, 10/10 saíram; caminho bloqueado em percurso (BUG-5), 10/10 passaram; nenhuma volta à base nos três mapas em combate. Com até 1.349 construções, o server ficou em 1,27 ms por frame, e 0 peças invisíveis sobraram após a limpeza. O pico de 31 ms parece vir do próprio Studio, sem prova. Fica aberto só o resto do BUG-4.

**2027-01-01, correção do BUG-4: passou.** Canyon fechado com paredes de 12 de altura e uma `Door Wall`, 50 s por cenário, uma rodada cada. Contam os bots que chegam perto da porta (9 por time; os outros 3 defendem).

| Giro (rad) | `X` da porta | Red | Blue | Travessia mais lenta |
| --- | --- | --- | --- | --- |
| 0,1 | -11,6 | 9/9 | 9/9 | 2,3 s |
| -0,2 | -11,6 | 9/9 | 9/9 | 5,4 s |
| 0,35 | 2,7 | 9/9 | 9/9 | 3,4 s |
| 0 | -11,6 | 9/9 | 9/9 | 2,4 s |
| 0,6 | 8,3 | 9/9 | 9/9 | 5,0 s |
| 0,1 | 4,4 | 9/9 | 9/9 | 2,6 s |
| -0,35 | -5,2 | 9/9 | 9/9 | 3,3 s |
| 0,8 | -14,1 | 9/9 | 9/9 | 5,8 s |

- **Antes, a 0,1 rad e `X` = -11,6:** 3/9 e 4/9; só com a ligação, 5/9 e 7/9.
- **Sem a ligação, só com os postes:** a 0,8 rad, 0/9 e 0/6; a 0,6 rad, 0/7 e 9/9. As duas partes são necessárias.
- **Barricada de ponta a ponta:** 9/9 e 9/9 nos dois giros testados; os pulos válidos continuam.
- **Limpeza:** 0 postes e 0 ligações sobrando depois de destruir tudo. Nenhum erro dos bots no console.
- **Não refeito nesta rodada:** Trenches, Forest e 600 construções (ver abaixo).

**2027-01-01, paredes sobre terra e barricada, e reteste nos três mapas: passou.** Uma rodada por cenário. Uma porta é a única passagem no nível do chão.

| Mapa | Cenário | Passaram | Travessia mais lenta |
| --- | --- | --- | --- |
| Canyon | 6 combinações de porta em ângulo (uma repetida) | 9/9 por time em todas | 5,4 s |
| Trenches | paredes sobre o muro da trincheira, passagens abertas (0 e 0,15 rad) | 18/18 | 6,6 s |
| Trenches | o mesmo, com uma só porta (0, 0,1 e 0,15 rad) | 18/18 | 15,5 s |
| Forest | paredes sobre um muro de 3 studs que imita a terra (0, 0,1 e 0,15 rad) | 18/18 | 32,9 s a 0,15 rad; 8,5 s nos outros |
| Forest | paredes sobre barricadas (0 e 0,15 rad) | 18/18 | 6,6 s |

- **No Trenches, nenhum poste foi criado:** os bots tentam antes o caminho sem pulo. A regra nova agiu no muro do Forest (12 a 20 postes), onde a maioria passou por cima da parede, e não pela porta.
- **Mapas limpos:** 18 de 24 no meio em 28 s (Trenches) e 55 s (Forest); os outros 6 defendem.
- **600 construções, 200 delas portas:** heartbeat do server de 1,09 para 1,25 ms em média (pior de 19,2 ms); tempo por caminho igual (mediana de 94 ms).
- **Limpeza:** 0 postes e 0 ligações sobrando. Nenhum erro dos bots no console.

## Pendências e observações

**Prova técnica (passo 1): medida em jogo no QA**

- **Raio do agente:** 1,3 é aceito, mas se comporta como 2. A `Door Wall` funciona porque o bot alterna caminhos com e sem pulo.
- **Pulo planejado:** até 6 studs (7 dá `NoPath`); sem pulo, sobe 2. Os cortes antes de subidas maiores que 4,5 estão corretos.
- **Tempo por caminho:** mediana de 66 a 80 ms, máximo de 274 ms, com 30 bots.
- **Mudanças no mapa:** parede refletida em 0,1 s e terra cavada em 0,2 s.
- **Fila:** pico de 10 inícios por segundo e 2 simultâneos, sem falhas em 2.234 cálculos.

**Fora desta task**

- O jogador (e o bot) consegue passar por cima da `Metal Wall` de 6 studs pulando (7 de 10 tentativas), o que contraria o GDD ("não em um muro de 2"). É anterior a esta task; decisão do usuário.

**Sugestões do code review, a decidir depois do teste no Studio**

- Um bot que passe 20 s só em caminhos cortados conta como preso e pode voltar à base mesmo andando. Só mexer se aparecer no teste. (`BotNavigator.luau`)
- Um corte interrompido no começo pode deixar o bot até cerca de 8 s parado. (`BotRoutes.luau`)
- `BotRecovery.new` tem 4 parâmetros; o guia pede uma tabela a partir de 4.

**Inferências a conferir no Studio**

- **Altura do pulo no cálculo:** os parâmetros documentados do `PathfindingService` não a incluem. O caminho pode planejar saltos maiores que 4,5 studs.
- **Animação:** o bot não deve ter animação de andar hoje, porque a dos jogadores depende de um script do próprio personagem.
- **Escada:** o `Humanoid` pode tentar subir sozinho nos degraus da `Wood Ladder`; por isso a subida é desligada.
- **Terra e construções:** não se sabe quanto tempo o Roblox leva para atualizar os caminhos depois de uma mudança.
- **Raio do agente:** 1,3 deve bastar para o vão de 3 studs da `Door Wall`.
- **Faixas:** a posição exata das passagens das trincheiras e dos morros laterais do Forest não está nos documentos.

**Riscos**

- **Pulo planejado acima do real (alto):** o bot insistiria em um muro que não alcança. Por isso o passo 1 vem antes dos outros.
- **Custo no server com 30 corpos com física (alto):** medir, e reduzir a frequência das decisões antes de reduzir bots.
- **Mapas fora do git (médio):** mudar um mapa pode invalidar uma faixa. O bot troca de faixa, e o console avisa.
- **Bots e construções (médio):** um bot parado ocupa o lugar de uma peça e impede o terceiro hit de uma obra. As pausas curtas limitam isso.

**Dependências**

- **Task 001:** ainda não foi validada, e esta altera os mesmos arquivos. É recomendado retestá-la antes de implementar.
- **`BodyService`:** a regra de os personagens vivos se atravessarem estava sem commit quando a task foi criada. Conferir se ela continua no código antes de começar.

**Code review dos BUG-2 a BUG-5 (2027-01-01): aprovado, sem obrigatórios**

- Aplicados: os postes não tapam mais as laterais da `Door Wall`, e o recuo confere o apoio. Com a porta em `X` = -11,6, a -0,2 rad passou de 25/30 para 28/29; a 0,1 rad continua em 14/29, sem causa confirmada (BUG-4).
- A testar no QA: bot encostado em duas paredes em L (`BotClearance.luau`); postes com 600 construções e ao longo de várias partidas; origem do pico de 31 ms.

**Code review do BUG-4 (2027-01-01): aprovado, sem obrigatórios**

- Dúvida levantada e medida no Edit: a ligação da porta não cria passagem falsa com degrau de 3, 4 ou 6 studs entre os lados, nem com a porta sobre uma barricada (`NoPath` nos dois sentidos, com e sem pulo). Com degrau de até 2, há caminho.
- Sugestão aceita pelo usuário e aplicada (`BotPathSeals.luau`, `findBarrier`): em um pulo, a parede em pé sobre uma barricada ou sobre a terra também é conferida. No Edit, com a parede sobre terra, o cálculo a atravessava em 48 de 48 caminhos; a regra antiga não via nenhum, e a nova vê 30. Essa mudança não passou por nova revisão.
- Limite conhecido: o raio pode passar na emenda entre duas paredes e não as ver. Nenhum bot ficou preso por isso nos testes.
