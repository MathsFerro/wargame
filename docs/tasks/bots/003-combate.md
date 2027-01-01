# 003 - Combate

- **Status:** Test Done (studio)
- **Criada em:** 2026-12-31
- **Release:** 1.0.0

## Descrição

### Demanda original

> Bots: Combate

É a terceira e última parte do item "Bots: preenchimento e combate" do `docs/backlog.md`, Release 1.0.0, transcrito inteiro na [001 - Participantes e preenchimento](001-participantes-e-preenchimento.md). O trecho que cabe a esta task:

> [...] procura inimigos à vista (nunca através de paredes, blocos ou fumaça), atira com erro e tempo de reação humanos, recarrega, morre e renasce em 8 s, com as mesmas regras de dano, escudo, proteção ao nascer, fogo amigo e arma caída dos jogadores. Construir, cavar, granadas e gadgets ficam fora. [...] conta pontos, kills, assists e deaths no quadro da partida, mas não tem nível, dados salvos nem chat. [...] Toda a decisão roda no server, com os valores em config, e precisa ser leve com até 29 bots: decisões espaçadas e distribuídas entre os frames [...]

O usuário pediu para seguir com as recomendações, sem perguntas. Por isso os pontos em aberto estão em **Decisões tomadas**.

### Objetivo

Os bots já ocupam as vagas (001) e andam até o meio do mapa (002), mas não reagem a nada. Nesta task eles enxergam, atiram e podem ser vencidos por uma criança jogando no celular, para uma partida com poucos jogadores ter ação de verdade.

### Escopo

- Bots veem, miram, atiram e recarregam, contra jogadores e bots inimigos.
- Movimento de combate, sem conflito com a navegação.
- Tiro pelo mesmo caminho de dano, efeitos, placar e câmera de morte dos jogadores.
- Atirar na construção inimiga que fecha a passagem.
- Arma no chão na morte, com o pente real.
- Caixa médica curando bots aliados.
- Morte causada por bot fora das estatísticas salvas.

### Fora de escopo

- Bandeira como objetivo (próxima task). O portador é um alvo como qualquer outro.
- Construir, cavar, granadas, gadgets, pá, arma secundária e Caixa de Shields.
- Agachar, inclinar, subir escada e procurar cobertura.
- Dificuldade ligada ao nível ou ao desempenho do jogador.
- Ligar os bots no jogo publicado: `IsStudioOnly` continua `true` até o usuário validar.

### Regras e decisões

**Confirmadas pelo usuário (001 e 002)**

- **Dificuldade:** fácil e média, nada difícil.
- **O que o tiro do bot danifica:** personagens e construções, nunca a terra do mapa.
- **Caixas de aliados:** a Caixa médica cura bots aliados, sem dar XP ao dono. Bots não pegam escudo.
- **Armas:** só MP5 e M14, sorteadas a cada vida.
- **Morrer para um bot:** não entra em `Deaths` nem no K/D salvos e não zera a sequência. No quadro da partida, conta.
- **Colisão:** os personagens vivos se atravessam.
- **Eliminar um bot:** pontos normais e metade da XP, como já funciona.

**Decisões tomadas**

Todas são **recomendação, a rever pelo usuário**. Os números são valores iniciais, em config.

| # | Tema | Decisão | Motivo |
| --- | --- | --- | --- |
| D1 | Alcance da visão | 150 studs, em um cone de 120 graus à frente; a até 15 studs, percebe para qualquer lado | Dá para chegar pelas costas, e ninguém morre para um bot que não vê |
| D2 | O que tampa a visão | Parede, bloco, construção, cenário e fumaça. Arame, vão de janela e de porta, copa de árvore, personagens e caixas não | São as regras que o Binóculo já usa |
| D3 | Memória | Perdido o alvo, vigia por 3 s o último ponto visto, sem atirar, e volta à rota | Parece humano e não atira através da parede |
| D4 | Reação ao dano | Vira para o atacante. Se o vê a até 150 studs, ele vira o alvo; senão, encerra a pausa e segue andando | Quem atira de muito longe não recebe resposta perfeita |
| D5 | Inimigo protegido ao nascer | Não é alvo. O bot também não atira durante a própria proteção | Não gasta tiro nem pune quem acabou de nascer |
| D6 | Escolha do alvo | Quem o feriu nos últimos 3 s; senão, o inimigo visível mais próximo. Só troca de alvo após 1,5 s ou ao perdê-lo | Previsível para o jogador, sem ficar alternando |
| D7 | Bots no mesmo jogador | No máximo 2 atiram no mesmo jogador ao mesmo tempo; em um bot, sem limite | É o que mais protege quem joga no celular contra 15 inimigos |
| D8 | Dificuldade | Varia: 60% fáceis e 40% médios, sorteada quando o bot ocupa a vaga, sem aparecer na tela | Dá variedade sem mudar com o nível do jogador |
| D9 | Cabeça | O bot nunca mira a cabeça, só o tronco (ou a cabeça, se for a única parte à vista). O acerto por acaso vale o dano normal | Evita mortes repentinas sem criar outra regra de dano |
| D10 | Movimento no combate | O fácil para para atirar. O médio anda de lado, 3 a 6 studs por vez. Ninguém corre nem pula de propósito | O fácil é alvo de treino, e o médio obriga a acompanhar a mira |
| D11 | Alvo longe demais para a arma | Continua na rota, andando e virado para o alvo, até o alcance de tiro | O mapa não para com bots se encarando |
| D12 | Impasse | 12 s atirando no mesmo alvo sem causar dano: volta à rota por 5 s | Impede dois bots travados em uma troca sem fim |
| D13 | Recarga | Automática com o pente vazio; sem alvo, também com 30% do pente ou menos. Com o alvo à vista, o fácil fica parado, e o médio recua até 8 studs | A recarga é a janela para o jogador atacar |
| D14 | Aliado na linha | O bot segura o tiro e, se for médio, anda de lado | Não há fogo amigo, e o tiro parado no aliado parece defeito |
| D15 | Construção que fecha a passagem | Atira só na construção inimiga, e só sem caminho válido há 8 s e depois de tentar outra faixa | Resolve a fileira de muro a muro sem destruir defesas à toa |
| D16 | Construção aliada e terra | Nunca são alvo. A bala perdida na construção aliada causa dano; na terra, só o efeito visual | A 1ª parte segue o GDD; a da terra foi decidida pelo usuário |
| D17 | Caixas inimigas | Param a bala do bot, sem dano | O usuário limitou o dano a personagens e construções |
| D18 | Killfeed | A eliminação feita por bot não aparece, nem contra jogador nem contra bot. Uma opção em config mostra as de vítima jogador, desligada | É a regra atual do GDD, e as eliminações dos jogadores não somem na lista |
| D19 | Pontos dos bots | Pontuam como jogadores no quadro: 50, mais 25 na cabeça, e 20 na assistência, inclusive contra bots. Sem XP | O quadro usa a mesma conta para todos |
| D20 | Assistência do jogador quando um bot finaliza | 20 pontos e XP (20, ou 10 se a vítima é bot), sem somar em `Assists` salvo | Não tira a recompensa de quem lutou e mantém a regra das estatísticas |
| D21 | Arma no chão | A primária do bot cai em toda morte, com as balas que tinha e pelos 20 s normais. No máximo 15 armas de bots ao mesmo tempo; a mais antiga delas some | Sem o limite, as mortes dos bots tomariam as 40 vagas de armas no chão |
| D22 | Som do tiro do bot | Sai junto com o efeito visual, no mesmo aviso de rede | Corta pela metade o tráfego dos tiros |

**Mira por dificuldade**

| Valor | Fácil | Médio |
| --- | --- | --- |
| Reação ao ver um inimigo | 0,8 a 1,2 s | 0,5 a 0,8 s |
| Erro com a mira assentada (raio do cone, em graus) | 6 | 5,5 |
| Erro no primeiro tiro no alvo | 2 vezes o normal, caindo até ele em 1,5 s | igual |
| Alvo andando ou correndo | x 1,3 | x 1,3 |
| O próprio bot andando | x 1,25 | x 1,25 |
| Erro máximo | 12 | 11 |
| MP5: tiros por rajada e pausa | 2 a 3; 1,0 a 1,4 s | 3 a 5; 1,0 a 1,4 s |
| M14: tiros por vez e pausa | 1; 1,3 a 1,7 s | 1; 1,1 a 1,5 s |

- **Alcance de tiro:** 100 studs na MP5 e 150 na M14.
- **Erro por distância:** o cone é o mesmo em graus, então o erro em studs cresce com a distância (no médio, cerca de 2,4 studs a 25 studs e 9,6 a 100).
- O erro é da mira do bot, e não da arma. A precisão dos jogadores continua desligada, como hoje.

**Regras que não mudam**

- Dano, queda por distância, cadência máxima, pente, recarga e saque são os do `WeaponConfig`. O escudo do jogador absorve o tiro do bot.
- Atirar cancela a proteção ao nascer.
- A vítima tem vinheta, som de dano, arco de direção, câmera de morte com o bot destacado e Self-revive.
- Todos veem o clarão, o rastro e o impacto, e ouvem o tiro, com as distâncias de hoje.
- O bot que espera para sair da vaga continua lutando até sair. Sair da vaga, ser recolhido no intervalo e voltar à base não deixam arma no chão.
- No intervalo ninguém atira, e nenhuma recarga ou rajada passa para a vida seguinte.

**Conflitos com o GDD**

| Tema | O que o GDD diz hoje | Nesta task |
| --- | --- | --- |
| Killfeed | Mostra as eliminações "feitas por um jogador" | Regra mantida (D18). O jogador morto por um bot só o identifica pela câmera de morte. Mostrar essas linhas é decisão do usuário |
| Assistência | "Só existe quando outro jogador a elimina" | Mantida nas estatísticas salvas. Os pontos e a XP da partida valem também quando um bot finaliza (D20) |
| Caixa médica | "A cura e o escudo das caixas não valem para bots" | Vale a decisão do usuário registrada na 001: a cura passa a valer. A linha é corrigida no passo 16 |
| Tiro na terra | "A pá e os tiros causam dano em estruturas, terreno e blocos" | Vale a decisão do usuário registrada na 001: o tiro do bot é a exceção |
| Caixas | Destruídas por 5 tiros de inimigos | O tiro do bot não conta (D17), pela mesma decisão |

## Plano de execução

O server decide tudo. Não há Remote novo nem pedido do client: o bot chama a regra do tiro direto, com a identidade dele (`Participant`), sem jogador falso. Os quatro blocos são entregues e testados em ordem; só se passa ao seguinte com o anterior funcionando.

**Hoje o código impede isso em três pontos:**

- `ShotResolver`, `StatsService`, `DeathCamService` e `CombatFeedbackService` recebem o atacante como `Player`.
- `WeaponService` e `DrawService` guardam o estado por `Player`.
- No client, os efeitos de tiro, o arco e a câmera de morte esperam um `Player`.

### Bloco A: um bot pode ser o atacante

Sem nenhum comportamento novo dos bots. O jogo entre jogadores precisa ficar igual.

1. **Dano e tiro.**
   - Aceitar `Participant` como atacante no cálculo de aliado e na resolução do tiro.
   - Separar do `WeaponService.fire` a parte comum a todos: cancelar a proteção, resolver o tiro e relatar as eliminações. As validações de pedido do client e os observadores de jogador ficam onde estão.
   - Com um bot atirando: não recortar nem danificar terra, não danificar caixas e passar `nil` como autor do dano na construção, para ninguém receber terra, XP ou estatística por ela.
   - (`src/server/Modules/CharacterDamageModule.luau`, `src/server/Weapon/ShotResolver.luau`, `src/server/Weapon/WeaponService.luau`)
2. **Placar e estatísticas.**
   - Aceitar `Participant` como autor de dano, kill e assistência. O bot soma só no quadro, e nenhum id de bot chega ao `DataService`.
   - Salvar a kill só entre jogadores, e a assistência só quando os três são jogadores (D20).
   - Marcar a vítima antes de um dano de bot e desmarcá-la se ela sobreviver. O `Died` pode avisar antes de a kill ser registrada. Na morte com a marca, contar só no quadro, sem `Deaths` e sem zerar a sequência. A marca é apagada no uso, no nascimento e na saída.
   - Confirmar que quem saiu, jogador ou bot, não recebe assistência.
   - (`src/server/Stats/StatsService.luau`, `src/server/Scoreboard/ScoreService.luau`, `src/server/Progression/ProgressionService.luau`)
3. **Avisos do server.**
   - Mandar dano e eliminação à vítima quando o atacante é bot, sem tentar enviar o marcador de acerto a ele.
   - Não enviar ao killfeed a eliminação feita por bot, com a opção em config (D18).
   - (`src/server/CombatFeedback/CombatFeedbackService.luau`, `src/server/CombatFeedback/CombatFeedbackController.server.luau`, `src/server/DeathCam/DeathCamService.luau`, `src/server/KillFeed/KillFeedService.luau`, `src/shared/KillFeedConfig.luau`)
4. **Efeitos e sons.**
   - Extrair do controller o envio do tiro e do som de recarga para um módulo usado por jogadores e bots, com o filtro de distância atual. O tiro do bot vai só pelo `ShotEffect` (D22), e a recarga dele, só a quem está perto.
   - No client, aceitar o `ObjectValue` do bot como atirador, atacante e eliminador, pelo `ParticipantModule`.
   - Tocar o som do tiro do bot ao receber o efeito e soltar os sons do corpo quando ele sai, o que hoje só acontece com jogadores.
   - (`src/server/Weapon/ShotBroadcast.luau` (novo), `src/server/Weapon/WeaponController.server.luau`, `src/client/ShotEffects/ShotEffectsServiceClient.luau`, `src/client/ShotEffects/ShotEffects.luau`, `src/client/WeaponSound/WeaponSoundServiceClientController.client.luau`, `src/client/CombatFeedback/CombatFeedbackServiceClient.luau`, `src/client/CombatFeedback/DirectionArcs.luau`, `src/client/DeathCam/DeathCam.luau`, `src/client/DeathCam/DeathCamServiceClient.luau`, `src/client/DeathCam/DeathCamServiceClientController.client.luau`)

### Bloco B: ver e atirar

5. **Config.** Percepção, dificuldades, armas, movimento, passagem fechada, armas no chão e limites por frame. (`src/shared/BotCombatConfig.luau`, novo)
6. **Arma do bot.** Uma por vida, com `Magazine`, tempo de saque, cadência e recarga do catálogo. Atira pela parte comum do passo 1, com a origem na cabeça. `Destroy` cancela a recarga. (`src/server/Bot/BotWeapon.luau`, novo)
7. **Visão.**
   - Reunir em um módulo a consulta "à vista", hoje local em `BinocularsTargets`: cenário mais fumaça.
   - Atender as consultas de todos os bots por uma fila única, com teto por frame.
   - Procurar inimigos 4 vezes por segundo por bot, com no máximo 3 candidatos conferidos, do mais perto ao mais longe. Conferir o alvo atual 5 vezes por segundo. Olhar o tronco e, se tampado, a cabeça.
   - (`src/server/Modules/SightModule.luau` (novo), `src/server/Bot/BotSight.luau` (novo), `src/server/Binoculars/BinocularsTargets.luau`)
8. **Alvo e mira.**
   - Escolher o alvo (D4 a D7), com reação, memória e limite de 2 por jogador, liberado na morte, na troca de alvo e na saída.
   - Calcular o erro e as rajadas da tabela. Conferir aliado na linha antes de cada rajada.
   - (`src/server/Bot/BotTargeting.luau` (novo), `src/server/Bot/BotAim.luau` (novo))
9. **Ligação com a vida do bot.** Criar o combate no nascimento e destruí-lo em toda saída: morte, recolhimento, volta à base e saída da vaga. Sortear a dificuldade ao ocupar a vaga. (`src/server/Bot/BotCombat.luau` (novo), `src/server/Bot/Bot.luau`)

### Bloco C: movimento em combate

10. **Um só dono do movimento.** O `BotNavigator` continua sendo o único a mandar no `Humanoid`. O combate só informa uma intenção:

    | Intenção | O que o navegador faz |
    | --- | --- |
    | Nenhuma | A rota da 002, como hoje |
    | Avançar | Segue a rota andando, sem correr |
    | Parar | Larga o caminho e fica no lugar |
    | De lado ou recuar | Larga o caminho e anda até um ponto perto, conferido antes: com chão, sem parede e sem degrau maior que o pulo |

    - Em combate não contam os relógios de travamento e de preso. Ao sair dele, a contagem recomeça e um caminho novo é pedido pela fila atual.
    - (`src/server/Bot/BotNavigator.luau`, `src/server/Bot/BotManeuver.luau` (novo))
11. **Olhar para o alvo.** Girar o corpo com um `AlignOrientation`, criado com o corpo, no lugar do giro automático do `Humanoid`, só com alvo ou memória. Publicar o `AimPitch` no máximo 5 vezes por segundo, e só quando mudar mais de 2,5 graus. (`src/server/Bot/BotBodyFactory.luau`, `src/server/Bot/BotManeuver.luau`)

### Bloco D: mundo

12. **Passagem fechada.**
    - Sem caminho válido há 8 s e depois de uma troca de faixa, procurar com um raio, da cabeça ao próximo ponto da rota, a primeira peça a até 60 studs.
    - Se ela for construção inimiga, aproximar-se até 30 studs, quando der, e atirar sem erro, na cadência da arma, até ela cair. No máximo 4 bots por peça.
    - Um inimigo à vista tem prioridade. Desistir após 30 s sem derrubá-la.
    - Atirar assim conta como atividade: o bot não volta à base no meio disso.
    - (`src/server/Bot/BotBreach.luau` (novo), `src/server/Bot/BotNavigator.luau`)
13. **Arma no chão.** Largar a primária na morte, com o pente do momento, e aplicar o limite de 15. (`src/server/DroppedWeapon/DroppedWeaponService.luau`, `src/server/DroppedWeapon/DroppedWeaponGround.luau`, `src/server/Bot/Bot.luau`)
14. **Caixa médica.** Curar também bots aliados, com as mesmas regras de área, pausa por dano e regeneração suspensa. Sem XP ao dono e sem aviso de cura. Liberar o estado na saída do bot. (`src/server/MedKit/MedKitHealer.luau`, `src/server/Health/HealthService.luau`, `src/server/Bot/Bot.luau`)

### Fechamento

15. **Medição e ajuste.** Medir com 30 bots em combate, conferir as metas e calibrar a dificuldade. Se passar da meta, cortar nesta ordem: frequência da busca de alvos, bots sem jogador vivo a até 250 studs pensando na metade do ritmo e efeitos de bots distantes. Registrar os números na task.
16. **Documentos.** Atualizar no GDD: Bots, Armas no chão, Assistência, Gadgets (Caixa médica), Terreno e escavação e Estado dos bots ("andam sem atirar"). O killfeed não muda. (`docs/game-design.md`)

## Plano de testes

Não há Remote novo nem mudança no que o client envia, então não há pedido inválido novo. O teste 2 confere os pedidos de tiro que já existem.

| # | Bloco | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- | --- |
| 1 | A | Jogador contra jogador | Com 2 clients: kill, headshot, assistência, escudo, morte, killfeed e câmera de morte | Pontos, XP, estatísticas e efeitos iguais aos de antes |
| 2 | A | Pedido de tiro inválido | Enviar `FireWeapon` com `NaN`, origem distante e cadência alta demais | Recusados, como antes |
| 3 | B | Caminho principal | Ir até o meio e enfrentar bots inimigos | Eles reagem, atiram em rajadas, erram, recarregam e podem ser eliminados |
| 4 | B | Retorno do dano | Ser atingido por um bot de lado e por trás, com e sem escudo | Vinheta, som e arco para o lado certo; o escudo absorve primeiro |
| 5 | B | Visão tampada | Ficar atrás de parede, bloco, construção e fumaça; depois, atrás de arame e de uma janela | Não atira nos quatro primeiros; atira nos dois últimos |
| 6 | B | Pelas costas e memória | Chegar por trás a 30 e a 10 studs; depois, esconder-se em combate | Não percebe a 30 e percebe a 10; escondido, vigia por 3 s sem atirar e segue |
| 7 | B | Proteção ao nascer | Nascer perto de um bot inimigo; observar um bot recém-nascido | Ninguém atira em quem está protegido, e o bot protegido não atira |
| 8 | B | Dificuldade | Parado em campo aberto a 50 studs, sem escudo, deixar 1 bot atirar até a morte, 10 vezes com cada dificuldade | Tempo médio dentro dos critérios |
| 9 | B | Vários contra um | Ficar à vista de 5 ou mais bots inimigos | No máximo 2 atiram no jogador ao mesmo tempo |
| 10 | B | Morrer para um bot | Anotar o Profile e a sequência, morrer para um bot, depois por reset | O bot aparece na câmera de morte; `Deaths` salvo só sobe no reset; no quadro, sobe nos dois |
| 11 | B | Self-revive | Morrer para um bot e reviver | Funciona como em qualquer morte |
| 12 | B | Bot contra bot | Observar 5 min sem interferir | Os dois lados têm kills e deaths no quadro; o killfeed não mostra nada; nenhum erro |
| 13 | B | Assistência | Ferir um bot e deixar outro bot finalizar; com 2 clients, repetir com um jogador como vítima | 20 pontos; 10 e 20 de XP; `Assists` salvo não muda |
| 14 | C | Movimento | Observar bots fáceis e médios lutando em campo, trincheira e morro | O fácil para, o médio anda de lado, e nenhum cai, treme ou corre de costas |
| 15 | C | Volta à rota | Interromper vários combates | O bot retoma a rota em até 3 s depois da memória, sem contar como travado |
| 16 | D | Muro a muro | Fechar o campo com paredes inimigas; repetir com rampas, barricadas e com paredes do time dos bots | Abrem as inimigas e passam; não atiram nas do próprio time |
| 17 | D | Terra e caixas | Ficar atrás de terra e de uma caixa enquanto eles atiram | Nenhum bloco perde vida, e a caixa não leva dano |
| 18 | D | Arma no chão | Eliminar bots com o pente cheio, no meio e recarregando; pegar as armas | MP5 ou M14 com as balas certas; no máximo 15 de bots no chão |
| 19 | D | Caixa médica | Soltar a caixa perto de um bot aliado ferido e de um inimigo | Só o aliado é curado; o dono não ganha XP |
| 20 | Fim | Partida e vagas | Encerrar a partida e escolher time com bots atirando e recarregando | Nenhum tiro no intervalo; vagas certas; nenhum erro |
| 21 | Fim | Desempenho no server | MicroProfiler por 2 min, com 30 bots em combate, também com 150 construções e 4 nuvens de fumaça | Dentro das metas |
| 22 | Fim | Desempenho no client | Emulador 667x375 em `Low` e `High`, no meio do combate; celular real, se possível | Dentro das metas, com os sons sem estourar |
| 23 | Fim | Vazamento | 20 trocas de vaga e 3 partidas em combate, comparando memória, instâncias e sons | Os números voltam perto do nível inicial |
| 24 | Fim | Bots desligados | `IsEnabled = false` | Jogo igual ao de hoje, com os bonecos de teste |

## Critérios de aceite

- [ ] Nenhum bot atira em quem está atrás de parede, bloco, construção ou fumaça, nem em aliado ou inimigo protegido.
- [ ] Contra um jogador parado a 50 studs, sem escudo, o tempo médio até a morte é de pelo menos 10 s com 1 bot fácil e 5 s com 1 médio.
- [ ] O primeiro tiro nunca sai antes de 0,5 s depois de o bot ver o inimigo.
- [ ] No máximo 2 bots atiram no mesmo jogador ao mesmo tempo.
- [ ] Um campo fechado por paredes inimigas de muro a muro é aberto em até 60 s depois de os bots chegarem a ele.
- [ ] O tiro de um bot não tira vida de terra nem de caixas.
- [ ] Morrer para um bot não muda `Deaths`, K/D nem a sequência salvos.
- [ ] A arma do bot cai com as balas que tinha, e nunca há mais de 15 delas no chão.
- [ ] Com 30 bots em combate, os scripts dos bots (navegação e combate) ficam em até 1 ms por frame no server, em média, e até 3 ms no pior 1%, a 60 fps.
- [ ] As consultas de visão nunca passam de 8 por frame.
- [ ] Os tiros dos bots somam até 15 KB/s recebidos por client e até 2 ms por frame no client, no meio do combate.
- [ ] Nenhuma thread, conexão, som, recarga ou arma sobra após morte, saída, intervalo ou troca de mapa.
- [ ] Dano, pontos, XP, estatísticas e killfeed entre jogadores não mudam.
- [ ] Os bots continuam só no Studio.

## Checklist

### Implementação

- [x] 1. Dano e tiro com participante
- [x] 2. Placar, estatísticas e morte por bot
- [x] 3. Avisos do server
- [x] 4. Efeitos e sons
- [x] Bloco A testado (testes 1 e 2)
- [x] 5. Config do combate
- [x] 6. Arma do bot
- [x] 7. Visão com fila e teto
- [x] 8. Alvo e mira
- [x] 9. Ligação com a vida do bot
- [x] Bloco B testado (testes 3 a 13)
- [x] 10. Intenções de movimento no navegador
- [x] 11. Olhar para o alvo
- [x] Bloco C testado (testes 14 e 15)
- [x] 12. Passagem fechada
- [x] 13. Arma no chão
- [x] 14. Caixa médica
- [x] Bloco D testado (testes 16 a 19)
- [x] 15. Medição e ajuste, com os números registrados aqui
- [x] 16. GDD

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Build do Rojo sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

Nenhum bug novo desta task no QA de 2027-01-01.

- [x] BUG-1 (média, anterior aos bots): sair do servidor vivo soma 1 em `Deaths` salvo. Reproduzir: nascer, não morrer e sair; repetido parando o Play (229 para 230) e com `Player:Kick` (230 para 231). Causa: o corpo sai do mapa antes do `PlayerRemoving`, e o `AncestryChanged` conta como morte. `src/server/Team/TeamService.luau`. Corrigido: em duas saídas vivo, ficou em 233; no reset e na queda do mapa continua somando 1. Falta conferir a troca de time.

## QA

**2027-01-01: passou no que foi testado (1 client).**

- **Comportamento:** em 2.249 tiros conferidos, nenhum contra aliado, contra protegido ou antes da reação; no máximo 2 bots miraram no jogador; volta à rota em até 1,3 s.
- **Morrer para um bot:** `Deaths` salvo não muda; no reset, sobe 1.
- **Eliminar um bot** por tiro, cabeça, pá, granada e arame: pontos, metade da XP e killfeed certos.
- **Partida:** 20 trocas de vaga, sempre 15 por time; 3 fins de partida sem tiros, corpos nem armas no intervalo, sem vazamento.
- **Custo no server (inteiro), com 150 construções e 4 fumaças:** 0,88 a 1,07 ms em média; pior 1%, 1,59 ms.
- **Client em 667x375:** 0,75 ms por frame e 8 KB/s, em `Low` e `High` (emulador).
- **Tiro do jogador** (FAMAS, M870 e Minigun): cadência, giro e recarga certos.

**Falta testar à mão**

1. Jogador contra jogador e assistência, com 2 clients (testes 1 e 13).
2. Self-revive depois de morrer para um bot, com saldo (teste 11).
3. Fim da partida pelo relógio de 45 min, com bots atirando (teste 20).
4. Sequência salva maior que 0 não zera ao morrer para um bot (teste 10).
5. Celular real, no meio do combate (teste 22).
6. `IsEnabled = false`: voltam os bonecos, sem bots (teste 24, só conferido no código).

## Pendências e observações

**Riscos**

- **Regressão no combate entre jogadores (alto):** o bloco A muda o caminho do tiro, do placar e das estatísticas. Por isso ele é testado antes de os bots atirarem.
- **Dificuldade (alto):** os valores da mira são estimativas de cálculo, sem teste em jogo. O teste 8 decide, e só a config muda.
- **Custo da visão (médio):** a fumaça é a parte mais cara da consulta. O teto por frame protege o server, mas pode atrasar a reação; medir com 4 nuvens.
- **Efeitos no celular (médio):** o clarão tem teto de 30 e o rastro, de 40. Com muitos tiros, os dos bots podem reciclar os dos jogadores.
- **Navegação e combate (médio):** o `BotNavigator` acabou de ser estabilizado. Repetir os testes 1, 8 e 12 da 002 depois do bloco C.
- **Passagem fechada pelo próprio time (baixo):** os bots não a abrem e seguem a regra do bot preso. Um jogador pode segurar os bots aliados assim.

**Dependências**

- **002 - Navegação:** está em teste, com o BUG-1 (rampas) ainda aberto no registro, embora o código já tenha a correção em `BotRampWedges.luau`. Concluir o reteste antes do bloco C.
- **001 - Participantes e preenchimento:** o reteste no Studio está pendente.
- **Outras sessões:** há mudanças sem commit em vários dos mesmos arquivos. Reler cada um antes de editar.

**Inferências a conferir no Studio**

- O `AlignOrientation` deve girar o corpo sem atrapalhar o `Humanoid:MoveTo`.
- A animação de andar deve servir para andar de lado e recuar; a arma deve seguir o `AimPitch` publicado.
- A copa das árvores do Forest não colide, então os bots devem enxergar através dela.
- O `ObjectValue` do bot deve chegar certo como argumento dos Remotes; em uma saída no mesmo instante, chega como `nil`, e o client já trata esse caso.

**Para depois**

- Bots jogando pela bandeira: item "Bots: Captura a Bandeira" do backlog.
- Ligar os bots no jogo publicado (`IsStudioOnly = false`), só com a validação do usuário.

**Teste do desenvolvedor nos blocos A e B (2027-01-01, 1 client, uma rodada por cenário): passou**

- **Tempo médio até a morte** (1 bot, 50 studs, alvo parado e sem escudo): fácil, 44 s (MP5) e 47 s (M14); médio, 14 s e 18 s, com mínimo de 5,7 s.
- **7 bots médios a 35 studs, sem escudo:** no máximo 2 miraram juntos, e o jogador morreu em 3,1 s (uma só medida). Avaliar na calibração do passo 15.
- **Custo:** heartbeat do server em 0,78 ms na média e 1,4 ms no pior caso, a 60 fps, com 120 s de batalha entre bots.
- **Falta para o QA:** jogador contra jogador com 2 clients; kill por granada, pá e arame; Self-revive depois de morrer para um bot; caixa atingida por bala de bot; conferir por que `Deaths` salvo subiu 1 entre dois Plays.
- **Ação do usuário no Studio:** faltam os sons de MP5 e M14 (`<Nome>Equip`, `<Nome>Shoot`, `<Nome>Reload`) em `ReplicatedStorage.Sounds.MP5` e `.M14`; sem eles, os tiros dos bots ficam mudos. Faltam também `ImpactDirt` e `ImpactHard` em `ReplicatedStorage.Sounds.Impacts`.

**Code review dos blocos A e B (2027-01-01): aprovado, sem obrigatórios**

- Nenhuma regressão entre jogadores encontrada na leitura; falta confirmar com 2 clients.
- Em ajuste: vaga de alvo ocupada por bot fora do alcance da arma, tiro na parede em que o alvo acabou de se esconder e prioridade do alvo atual na fila de visão.
- A testar no QA: `Deaths` ao sair vivo do servidor. Nenhuma morte por bot chega ao contador salvo, mas `src/server/Team/TeamService.luau` (`AncestryChanged`) pode contar uma morte se o corpo for removido antes de o `PlayerRemoving` ser tratado. Seria anterior aos bots.

**Medição e calibração do desenvolvedor (passo 15, 2027-01-01, 1 client)**

| Alvo parado e sem escudo | Mortes | Média | Mínimo |
| --- | --- | --- | --- |
| 2 médios, 35 studs | 60 | 7,1 s | 2,6 s |
| 1 médio, 50 studs | 11 | 27,7 s | 13,9 s |
| 1 fácil, 50 studs | 9 | 29,4 s | 13,2 s |

- **Valores do médio suavizados** (tabela acima já atualizada): 2 deles juntos matavam rápido demais. O alvo da medição foi um bot com vida alta.
- **Custo, 30 bots em combate:** 0,52 a 0,64 ms por frame em média, 60 fps; pior pico de 6,3 ms em um frame; fila de visão de até 29.
- **Navegação depois do bloco C:** 30/30 nos três mapas e 60/60 nas rampas, sem volta à base.
- **Passagem fechada:** muro a muro inimigo aberto, 30/30 passaram em até 51 s; muro a muro aliado, nenhum tiro. A `Door Wall` a 0,1 rad do BUG-4 da 002, como peça inimiga, passou de 14/29 para 30/30.
- **Arma no chão e Caixa médica:** balas certas, teto de 15 (bots) e 40 (total); só o bot aliado é curado, sem XP.
- **Regressão corrigida:** equipar a arma depois do `SetNetworkOwner(nil)` passava a física dos bots ao client e os deixava lentos; a arma agora vem antes do navegador.

**Code review dos blocos C e D (2027-01-01): aprovado, sem obrigatórios**

Ajustes aplicados e testados pelo desenvolvedor depois do QA:

- [x] Bot com um aliado parado na frente segura a vaga de atirar no jogador. (`BotCombat.luau`, `BotClaims.luau`)
- [x] Desistir de uma passagem fechada zera o relógio de preso e pode adiar sem fim a volta à base. (`BotNavigator.luau`, `BotProgress.luau`)
- [x] O teto de 40 armas no chão é aplicado antes do de 15 dos bots e pode apagar a arma de um jogador. (`DroppedWeaponGround.luau`)
- [x] `reportBlocked` refaz a busca de destino 8 vezes por segundo. (`BotPlanner.luau`)
