# Game Design: wargame

Documento de design do jogo (GDD). Registre aqui somente decisões confirmadas; o que ainda não foi decidido fica como **A definir**.

## Visão geral

- **Gênero:** FPS bem simples, no estilo Roblox.
- **Plataforma foco:** Mobile.
- **Times:** 2 (azul e red), com 12 participantes cada: jogadores e, nas vagas livres, bots (ver Bots).
- **Servidor:** até 24 jogadores, o que enche os dois times (valor inicial, definido nas configurações do place).

## Loop principal

1. O jogador conecta no servidor.
2. Escolhe o time.
3. Seleciona o loadout.
4. Toca em `Deploy` e nasce na base do seu time.
5. Ataca a base inimiga e cumpre o objetivo do modo de jogo.

## Modo de jogo

Há um só modo, **Captura a Bandeira**, sem escolha nem votação.

- **Vitória:** o primeiro time a capturar 5 vezes a bandeira inimiga vence. No fim do tempo, vence quem tiver mais capturas; placar igual dá empate.
- **Duração da partida:** 45 minutos. A primeira começa junto com o servidor.
- **Reinício da partida:** automático, após o intervalo (ver Partida e intervalo).
- **Times:** cada jogador escolhe o seu na entrada e de novo a cada partida (ver Times)

## Partida e intervalo

Valores iniciais, em `src/shared/MatchConfig.luau` e `src/shared/MapConfig.luau`. Estado, tempo, vencedor, votos e mapa são decididos no server.

- **Resultado:** `VICTORY`, `DEFEAT` ou `DRAW`, com o placar final de capturas (o próprio time à esquerda), fica os 15 s do intervalo na tela, por cima do jogo e da tela de loadout, junto com a votação. Vale o time em que o jogador está; sem time, não aparece.
- **XP da partida:** quem está em um time no fim dela recebe 200 XP na vitória e 50 na derrota ou no empate; quem saiu antes não recebe. A tela de resultado mostra `+200 XP` (ou `+50 XP`) abaixo do placar, só para quem tem os dados carregados (ver XP e nível). Com o 2x XP valendo no fim (boost pessoal ou Ração), são 400 e 100, no crédito e na tela (ver XP em dobro e Ração).
- **Contagem:** `Next match starts in N`, até o fim do intervalo (o loading vem depois).
- **Votação do próximo mapa:** três cartões com a foto do mapa ao fundo, o nome e a contagem de votos, ao vivo. Um voto por jogador, que pode ser trocado até o fim do intervalo. O mais votado é carregado; empate ou nenhum voto é sorteado. O mapa recém-jogado pode ser uma das opções (com até 3 mapas, aparecem todos; com mais, 3 sorteados). Voto de quem sai do servidor é descartado. O server valida intervalo, opção e um limite de pedidos.
- **Loading:** depois do intervalo, uma tela cobre o jogo com a foto do mapa ao fundo, `LOADING MAP`, o nome do mapa e uma barra de progresso, por pelo menos 3 s (valor inicial), também quando o mapa se repete. A barra avança com o tempo do loading, para em 90% enquanto a terra do mapa novo não chegou ao aparelho e chega a 100% 0,3 s antes do fim (valores iniciais). O server troca o mapa no mesmo servidor, e os jogadores só podem nascer depois.
- **Primeira partida:** o mapa é sorteado quando o servidor inicia.
- **Fotos dos mapas:** o ID da imagem de cada um fica em `src/shared/MapConfig.luau`. Sem ID, o cartão e o loading ficam com fundo liso.
- **Intervalo:** os personagens são recolhidos, sem contar morte nem deixar arma no chão, e as bandeiras voltam à base. `Deploy`, `Switch Team` e a bandeira ficam bloqueados.
- **Partida seguinte:** ninguém nasce sozinho: depois do loading, todos ficam sem time e a tela `Choose a Team` abre; escolhido o time, abre a tela de loadout, com o último loadout marcado, e o jogador nasce ao tocar em `Deploy`, também quando o mapa se repete. Os bots são a exceção: nascem sozinhos e ocupam todas as vagas até os jogadores escolherem (ver Bots).
- **Direção do nascimento:** em todo nascimento, menos no Self-revive (ver Self-revive), o jogador olha para o centro do mapa (ver `SpawnDirection` em `src/shared/TeamConfig.luau`).
- **Zeram:** bandeiras, placar, cronômetro, Scoreboard e sequência de kills. **Ficam:** XP, nível, estatísticas salvas e escolha de loadout.
- **Limpeza do mapa:** no começo do intervalo, o mapa volta ao estado do início do servidor. Saem construções, obras (sem devolver a terra), arames, caixas de gadget, armas no chão, granadas no ar (sem explodir), nuvens de fumaça e marcas do Binóculo; o monte escavado volta inteiro, e as recargas dos gadgets zeram, inclusive as de quem saiu do servidor. A limpeza não tem efeito de quebra nem som e não dá dano, pontos, XP, estatísticas nem terra.

## Captura a Bandeira

Valores iniciais, em `src/shared/FlagConfig.luau`.

- **Bandeira:** uma por base, na cor do time, criada por código sobre um marcador montado no Studio (`Part` ancorada em `Workspace.Map`, com a tag `FlagMarker` e o atributo `Team` = `Blue` ou `Red`; o centro da face de baixo é o chão da bandeira). Não colide nem para tiros. Visual provisório e pequeno, com cerca de metade da altura do boneco (mastro de 2,6 studs).
- **Interação:** um prompt segurado por 2 s, a até 8 studs. Na bandeira inimiga, na base ou caída, pega; na própria bandeira caída, devolve à base. Na própria bandeira na base não há prompt. Soltar, morrer ou sair do alcance cancela; tomar dano não cancela. Vale o primeiro toque que se completar.
- **Condição para pegar:** pelo menos 1 participante em cada time, contando os bots (com eles desligados, 1 jogador; `CountsBots` em `src/shared/FlagConfig.luau`). Pegar cancela a proteção ao nascer.
- **Prompt:** `E` no teclado, toque no celular. Tem prioridade sobre os de arma no chão e de Caixa de Shields. Vale a regra dos prompts de `E` com o martelo (ver Gadgets), e o menu de Settings, a tela de loadout e o Scoreboard aberto no toque o bloqueiam.
- **Portador:** sem limitações de velocidade, armas, gadgets ou construção.
- **Queda:** morte, reset, saída do servidor e troca de time derrubam a bandeira no local. Queda do mapa, ou um local sem apoio embaixo, a devolve à base na hora. Caída, ela assenta no apoio abaixo; se o apoio for quebrado, cai até o próximo, sem reiniciar o tempo.
- **Retorno:** caída, volta sozinha após 60 s; cada nova queda reinicia o tempo. Nos últimos 5 s, pisca só na tela dos inimigos do time dono.
- **Captura:** o portador entra na zona de 12 x 12 studs centrada na própria bandeira, com ela na base, com os pés a até 12 studs acima do chão do marcador. A captura soma 1 ao time, e a bandeira roubada volta à base. Quem espera na zona pontua assim que a própria bandeira volta.
- **Marcador:** um ícone de bandeira na cor da bandeira sobre a cabeça do portador e sobre a bandeira caída, visto pelos dois times através de paredes, blocos e fumaça, de tamanho fixo na tela e em qualquer distância. Só some com a câmera dentro da fumaça.
- **Chamada para roubar:** sobre a bandeira inimiga, na base ou caída, o texto `STEAL` em cima de um círculo com uma bandeirinha, na cor do time dono, visto só pelos inimigos dele, através das paredes, com tamanho fixo na tela. Na bandeira caída, substitui o marcador pequeno. Some com a câmera a menos de 60 studs dele (valor inicial), mirando pela arma (inclusive na luneta e no zoom da Minigun), com o prompt na tela e enquanto a bandeira é carregada (perto ou mirando, a bandeira caída volta a ter o marcador pequeno), e pisca junto com ela antes do retorno.
- **Área protegida:** nenhuma construção passa sobre a área de 3 x 3 studs da bandeira na base, em qualquer altura nem ângulo; o `FlagMarker` fica no centro dela. As peças podem encostar na borda.
- **Placar:** no topo, no centro, com uma folga pequena até a borda de cima: a caixa do próprio time com as capturas à esquerda, o cronômetro com o tempo restante no meio, a caixa do adversário à direita (sem time, a azul fica à esquerda) e, embaixo, a legenda `Capture the Flag · First to 5 Wins`. A caixa do próprio time tem um contorno branco. Fica escondido na tela de loadout e enquanto o aviso `LEVEL UP!` está na tela. Valores em `src/shared/FlagConfig.luau`.
- **Segurança:** o tempo do toque, o alcance, a visão, a posse, a queda, o retorno e a captura são decididos e validados no server.

## Times

- Dois times, `Blue` (`Bright blue`) e `Red` (`Bright red`), com até 12 jogadores cada.
- **Escolha:** quem entra não tem time e vê a tela `Choose a Team`, com um quadrado grande por time (`Blue` e `Red`) sobre a partida em andamento, vista por uma câmera aérea que gira devagar em torno do mapa. A mesma câmera continua enquanto o jogador não tem personagem (loadout da entrada e de uma partida nova). Tocar em um entra no time e abre a tela de loadout; não há como voltar à escolha. Não há tempo limite nem escolha automática, e não há regra de amigos.
- **Equilíbrio:** um time não aceita a escolha se ficasse com mais de 2 jogadores de vantagem (contando quem entra) ou se já tiver 12; o quadrado dele fica apagado, com `FULL`. Bots não entram nessa conta (ver Bots). A regra é conferida no server.
- Não há rebalanceamento quando alguém sai.
- **Colisão entre personagens:** não há. Jogadores, bots e bonecos de teste, aliados e inimigos, passam uns pelos outros; tiros e golpes continuam acertando.
- **Nova partida:** os times são desfeitos, e todos escolhem de novo. No intervalo, quem acabou de entrar vê a tela, mas a escolha é recusada com `Wait for the next match`.
- **Sem time:** o jogador não nasce, não vê a tela de loadout e não aparece no Scoreboard. Menus de Settings e Scoreboard continuam abrindo; a loja, que é uma aba da tela de loadout, não. Valores em `src/shared/TeamConfig.luau`.
- **Troca (`Switch Team`):** liberada somente se o outro time tiver pelo menos 2 jogadores a menos. Quem troca vivo morre sem contar kill e renasce na base nova após a espera normal; quem está morto já renasce nela. O botão fica oculto por enquanto; layout e confirmação: A definir.
- **Identificação:** cor no chat (com canal de time) e highlight nos aliados (só o contorno, sem preenchimento, em cor forte do time), que atravessa paredes e blocos e só aparece nos aliados a até 300 studs da câmera (valor inicial). Sobre a cabeça de cada aliado vivo há um losango na cor forte do time, visto só pelo próprio time, através de paredes e blocos, de tamanho fixo na tela (não cresce nem encolhe com a distância) e que some a mais de 125 studs da câmera (valores em `src/shared/TeamConfig.luau`). Não há nome nem barra de vida acima dos personagens. Além do losango, sobre os personagens só aparecem o número de dano, visto só por quem causou o dano (ver Controles e interface), e o losango de inimigo marcado pelo Binóculo, visto pelo time de quem marcou (ver Gadgets), e o marcador do portador da bandeira (ver Captura a Bandeira). O avatar não é pintado: a cor de pele e o rosto ficam, e a roupa e os acessórios dão lugar à skin de soldado, com o capacete, a mochila e as faixas na cor do time (ver Arte e áudio).

## Bots

Valores iniciais, em `src/shared/`: `BotConfig.luau`, `BotNavigationConfig.luau` (movimento), `BotCombatConfig.luau` (combate) e `BotFlagConfig.luau` (bandeira). Existem no Studio e no jogo publicado (`IsStudioOnly = true` os deixa só no Studio).

- **Preenchimento:** cada time tem sempre 12 participantes, e as vagas sem jogador são de bots. Quando um jogador escolhe o time, um bot dele sai; quando o jogador sai do servidor ou fica sem time, um bot entra.
- **Não ocupam lugar de ninguém:** o limite de 12 e a vantagem de 2 contam só jogadores.
- **Quem sai:** um bot morto ou, sem nenhum, o mais longe dos jogadores; quem carrega a bandeira é o último a ser escolhido e, se sair, ela cai no local. Sai na hora se estiver morto ou sem jogador vivo a até 60 studs; senão, espera até 5 s, já fora do Scoreboard, e fica se o jogador desistir da vaga. Sair não conta como morte nem deixa arma no chão.
- **Nascimento:** em um dos spawns da base, a pelo menos 4 studs de qualquer personagem vivo sempre que houver lugar, olhando para o centro do mapa, com a skin de soldado do time, uma MP5 ou M14 sorteada a cada vida, vida cheia, sem escudo e com a proteção ao nascer de 3 s. Renasce sozinho em 8 s.
- **Papéis:** 40% do time ataca, 25% defende e o resto luta no meio (5, 3 e 4, com 12 bots), escolhidos a cada nascimento.
- **Destino:** cada bot segue por uma faixa sorteada a cada vida, com as faixas próprias de cada mapa. Quem luta no meio circula entre pontos dele com pausas de 2 a 5 s; quem defende ronda a própria bandeira, a uns 12 a 30 studs dela; quem ataca vai até a bandeira inimiga. Começa a andar ao nascer, sem perder a proteção. No intervalo nada anda.
- **Movimento:** corre a 22 até perto do meio (`Z` = 90) e ali anda a 16. Pula 4,5 studs, como os jogadores, e não sobe escada, não agacha nem inclina. Contorna obstáculos e procura outro caminho quando a terra ou as construções mudam. Evita água e arame inimigo quando há opção; os dois param a corrida.
- **Bot preso:** depois de cerca de 20 s sem conseguir sair do lugar, volta na hora à base, como em um nascimento e sem contar morte, mas só sem jogador vivo a até 60 studs e sem ter tomado dano nos últimos 10 s. Senão, continua tentando sair a cada 5 s.
- **Visão:** até 150 studs, em um cone de 120 graus à frente, e para qualquer lado a até 15 studs. Parede, bloco, construção, cenário e fumaça tampam; arame, vãos de porta e janela, copas, personagens e caixas não. Perdido o inimigo, vigia por 3 s o último ponto em que o viu, sem atirar, e segue a rota.
- **Alvo:** primeiro, quem carrega a bandeira do time dele, se estiver à vista; depois, quem o feriu há até 3 s e, senão, o inimigo à vista mais próximo. Não atira em quem está com a proteção ao nascer, nem durante a própria. No máximo 2 bots atiram no mesmo jogador ao mesmo tempo; em outro bot, não há limite.
- **Dificuldade:** 60% fáceis e 40% médios, sorteada quando o bot ocupa a vaga e sem aparecer na tela. O fácil reage em 0,8 a 1,2 s e para para atirar; o médio reage em 0,5 a 0,8 s, dá rajadas maiores, anda de lado e recua para recarregar. Os dois erram mais no primeiro tiro, com o alvo andando e de longe, e miram o tronco, nunca a cabeça de propósito. Contra um jogador parado e sem escudo, 2 médios a 35 studs levam cerca de 6 s, em média (estimativa), para eliminá-lo.
- **Impasse:** depois de 12 s atirando sem causar dano ou lutando no mesmo lugar, segue a rota por 5 s, ainda atirando.
- **Tiro do bot:** a até 100 studs com a MP5 e 150 com a M14, com o dano, o pente e a recarga da arma. Danifica personagens e construções, nunca a terra nem as caixas. Com um aliado ou uma parede na linha, não atira.
- **Passagem fechada:** sem caminho há cerca de 11 s, mesmo depois de trocar de faixa, atira na construção inimiga que fecha a passagem até ela cair (no máximo 4 bots por peça). Nunca atira de propósito em construção aliada.
- **Arma no chão:** a primária do bot cai em toda morte, com as balas que tinha. No máximo 15 armas de bots ao mesmo tempo; a mais antiga delas some. Com o chão cheio só de armas de jogadores, a do bot não cai.
- **Avanço pela bandeira:** quem ataca, escolta, persegue o portador ou vai devolver ou retomar uma bandeira para no máximo uns 4 s em cada luta e volta a avançar, atirando enquanto anda.
- **Limite na bandeira:** os bots só pegam a bandeira na base depois de 3 min de partida e de 5 min da última captura feita por um bot do próprio time; antes disso, lutam no meio. Sem jogador em nenhum time, não a pegam. Com um jogador aliado a até 20 studs dela, esperam até 5 s para ele a pegar.
- **Bandeira em jogo:** os 2 bots mais perto devolvem a própria caída, 2 retomam a inimiga caída, 4 perseguem quem leva a própria (8 depois de 60 s com ela fora da base) e 3, a até 150 studs, escoltam o jogador que carrega a inimiga. Sabem onde está o portador para ir até ele, mas só atiram se o virem.
- **Bot portador:** valem as regras da bandeira dos jogadores. Não para nem recua: corre sem inimigo por perto e, com um a até 60 studs, anda e atira. Sem a própria bandeira na base, espera na zona de captura. Durante o toque de 2 s, fica parado e não atira. Se voltar à base por estar preso, a bandeira cai no local.
- **Pontos dos bots:** contam no Scoreboard como os dos jogadores, inclusive na captura e na devolução, sem XP.
- **Regras dos jogadores:** valem dano, regeneração, água, arame farpado e fogo amigo. A Caixa médica cura bots aliados, sem dar XP ao dono; o escudo da Caixa de Shields não vale para bots.
- **Nome:** próprio, em inglês, de uma lista fixa, sem repetir entre os bots da partida. A marca `BOT` aparece no Scoreboard, no lugar do nível, e ao lado do nome no killfeed. Bots não têm nível, dados salvos nem chat. O tom de pele varia entre os bots, e cada um mantém o seu enquanto ocupa a vaga. O aliado tem o contorno e o losango dos jogadores.
- **Eliminar um bot:** dá os pontos normais (50, mais 25 na cabeça; 20 na assistência) e metade da XP, arredondada para baixo em cada ação (25, 37 e 10). Não conta nas estatísticas salvas, na sequência nem na XP de arma.
- **Morrer para um bot:** não entra em `Deaths` nem no K/D salvos e não zera a sequência. No Scoreboard, conta. Não aparece no killfeed; o bot é destacado pela câmera de morte.
- **Partida:** no intervalo os corpos são recolhidos, sem contar morte, e nenhum nasce. A partida nova começa com 12 bots em cada time.
- **Bonecos de teste:** só existem no Studio e ficam desligados enquanto os bots estiverem ligados.

## Morte e respawn

- Respawn automático após 8 segundos (valor inicial, em `src/shared/TeamConfig.luau`), com o mesmo loadout. Só o Self-revive faz voltar antes disso.
- **Contagem na tela de morte:** quem morreu vê `Respawn in N` junto dos botões da tela (em cima deles; no toque, embaixo), até o tempo acabar. Na tela de loadout, a contagem é a do botão `DEPLOY`.
- Quem morre deixa a arma primária no chão (ver Armas no chão).
- Botão `Edit Loadout` durante a morte: quem toca nele não renasce sozinho, só ao tocar em `Deploy`, nunca antes dos 8 segundos contados da morte. A tecla `T` vale como esse botão. Quem o usa desiste do Self-revive naquela morte.
- Queda do mapa e reset contam como morte. Na queda, a tela de morte é a mesma, com o `Edit Loadout`, a tecla `T` e a câmera parada, mas sem o `Revive`.
- **Proteção ao nascer:** `ForceField` de 3 segundos. Atirar durante a proteção a cancela.
- **Corpo:** some da tela de todos no momento da morte, inclusive o dos bonecos de teste.
- **Câmera de morte:** fica no local da morte até o respawn e só gira, acompanhando quem eliminou o jogador, que ganha um highlight vermelho visível através das paredes. Sem eliminador (queda, reset, troca de time), fica parada e sem highlight. Quem está na tela de loadout quando o respawn é liberado vê o fundo escurecer por completo, e a câmera para de acompanhar o eliminador e tira o highlight. A mira e os botões Fire e Reload ficam escondidos até o respawn, e também antes do primeiro spawn.

### Self-revive

Consumível comprado só com Robux. Valores iniciais, em `src/shared/ReviveConfig.luau`.

- **O que faz:** o jogador morto volta na hora ao local da morte, em pé, com a vida cheia, sem escudo, olhando para onde olhava antes de morrer e com a proteção ao nascer de 3 segundos. Não há limite de usos.
- **Itens:** volta com os daquela vida: primária (inclusive a pega do chão), secundária, pentes, terra, arremessáveis restantes e gadget, cuja recarga não muda. O loadout trocado em vida só vale na morte seguinte.
- **Arma caída:** sai do chão, se ainda for a dele. Se outro jogador já a pegou ou se ela expirou, quem revive volta com a mesma arma e as balas que tinha, e o outro fica com a dele.
- **Quando vale:** em toda morte, inclusive reset, menos queda do mapa e troca de time (também a de quem já estava morto). Só durante a espera do respawn, com a partida em andamento. `Edit Loadout`, a tecla `T`, o botão do loadout e morrer com a tela de loadout aberta desistem dele.
- **O que não muda:** kill, morte, pontos, XP, sequência e a queda da bandeira continuam como em qualquer morte.
- **Local:** o ponto da morte ou, sem apoio, o próximo abaixo. Ocupado ou sem espaço para ficar em pé, o ponto livre mais próximo, a até 10 studs e à vista do local da morte, para nunca atravessar paredes. Sem ponto livre, o pedido é recusado e nada é gasto.
- **Botão:** à esquerda do `Edit Loadout`, verde. Um toque usa, sem confirmação, mas os toques nos primeiros 0,5 s depois que ele aparece são ignorados. No toque, os dois ficam no terço de cima da tela, longe do analógico e dos botões de ação. O `Edit Loadout` não muda de lugar com ou sem ele. Com saldo, mostra a quantidade (`REVIVE x2`); sem saldo, o preço do x1 lido do Roblox, e o toque abre a compra. Sem saldo e sem preço, ou sem dados carregados, não aparece.
- **Compra na tela de morte:** o respawn espera até 30 s com a janela aberta e, se ela fechar com a compra feita, até mais 10 s pelo recibo. Confirmada, o jogador revive sozinho. Cancelada, renasce no tempo que falta ou, se já passou, na hora. A compra que não chega a tempo, ou cujo revive é recusado, fica no saldo, e só quem comprou vê uma vez o aviso `Self-Revive saved for later`, em branco, um pouco abaixo da mira, até na tela de loadout. O recibo que passa de 2 min só soma ao saldo, sem aviso. A compra da loja não o mostra. Sem ponto livre, a compra nem abre.
- **Saldo e segurança:** o saldo é salvo por jogador, e sem dados carregados não há compra nem uso. Cada compra é creditada uma só vez. O Starter Pack soma 2 ao saldo, sem reviver sozinho nem mostrar o aviso, mesmo comprado com o jogador morto (ver Monetização). Morte, partida, saldo, local e gasto são decididos no server, e o item só é gasto depois de o jogador voltar: falha, saída do servidor ou fim da partida durante o nascimento não gastam nada.

## Vida

- **Regeneração:** substitui a do Roblox, para todos os jogadores e bots. A vida só começa a voltar, a 1 por segundo, após 10 s sem tomar dano, até o máximo; um novo dano reinicia a espera, inclusive durante a regeneração. Golpe barrado pela proteção ao nascer não conta como dano. É decidida no server (valores iniciais, em `src/shared/HealthConfig.luau`). Os bonecos de teste não mudam.
- **Vida na tela:** no canto inferior esquerdo, sem ícone: uma barra fina e reta, nos mesmos blocos do placar e do widget de XP, sem texto. A barra é verde; com 30% da vida ou menos (valor inicial), fica vermelha. Fica sempre no canto, em qualquer tela e entrada, sem capturar toques, no toque mesmo por cima do analógico de movimento. Em tela de celular (menor lado até 500), com qualquer entrada, vida, escudo e terra têm 70% do tamanho (valor inicial), além do fator da interface. Quando não cabem ao lado da barra de itens, encolhem mais (até 45%, valor inicial) em vez de mudar de lugar. Visível só com o jogador vivo: some antes do primeiro spawn, com o jogador morto e na tela de loadout. Valores em `src/shared/HealthConfig.luau`.
- **Escudo:** até 50 pontos (valor inicial, em `src/shared/HealthConfig.luau`). O jogador nasce sem escudo, ele não se regenera, e morrer o zera. Os bonecos de teste nascem com o escudo cheio, e o imortal o recupera junto com a vida.
- **O que o escudo absorve:** tiros e pá de inimigos, e a explosão da granada, inclusive a própria. O dano sai primeiro do escudo, e o que passar dele no mesmo golpe vai para a vida. Queda, reset e troca de time não passam por ele. Golpe barrado pela proteção ao nascer não gasta escudo.
- **Dano no escudo conta como dano:** para o marcador e o som de acerto, o número de dano, a vinheta, o arco de direção e o som de dano, a assistência, a espera da regeneração e a pausa da cura da Caixa médica.
- **Como se ganha:** usando uma Caixa de Shields do próprio time (ver Gadgets). O server é quem concede e gasta o escudo. Cada escudo recebido faz as barrinhas pulsarem, mostra um brilho azul suave nas bordas da tela, com ícones de escudo que surgem na parte de baixo, sobem um pouco e somem, e toca `ReplicatedStorage.Sounds.ShieldEquipSound`, só para quem o recebeu (recomeça do início, sem se sobrepor).
- **Escudo na tela:** acima da barra de vida, uma barra azul da mesma largura, dividida em 3 blocos com um pequeno espaço entre eles, que enchem da esquerda para a direita conforme o escudo. Sem escudo, fica vazia.
- **Gadget de escudo:** a Caixa de Shields (ver Gadgets).

## Estatísticas do jogador

- **Salvas por jogador, contadas só pelo server:** kills, mortes, assistências, headshots, melhor sequência de kills, kills por arma, estruturas construídas, blocos destruídos, vitórias, derrotas, empates, bandeiras capturadas e tempo de jogo. A razão K/D não é salva.
- **Bonecos de teste e bots:** não contam para kills, mortes, assistências, headshots nem sequência.
- **Mortes e sequência:** queda do mapa e reset contam como morte e zeram a sequência. A troca de time não conta como morte, mas zera a sequência.
- **Headshot:** eliminação cujo tiro final foi na cabeça.
- **Pá:** conta como arma nas kills.
- **Assistência (valores iniciais, em `src/shared/StatsConfig.luau`):** causar pelo menos 25 de dano na vítima nos 10 s antes da morte dela, sem ser quem a eliminou. Só existe quando outro jogador a elimina, e o dano acumulado zera quando ela renasce. Quando é um bot que a elimina, valem só os pontos e a XP da assistência.
- **Blocos destruídos:** qualquer bloco de terra quebrado pelo jogador, por pá, tiro ou granada.
- **Estruturas construídas:** cada peça construída com o martelo conta 1, quando a obra fica pronta (ver Obra). Continua o número já salvo de blocos colocados, que só contava o bloco de terra.
- **Tempo de jogo:** todo o tempo conectado, inclusive na tela de loadout.
- **Resultado da partida:** vitória, derrota ou empate conta para quem está em um time no fim dela; quem saiu não recebe.
- **Bandeiras capturadas:** contam para quem capturou.

## Câmera

- **3ª pessoa desativada por enquanto:** o jogo fica só em 1ª pessoa, sem o botão `View` e sem a tecla `V`. As regras de 3ª pessoa abaixo valem quando ela for reativada (`IsEnabled` em `src/shared/CameraConfig.luau`).
- **Modos:** 1ª pessoa (padrão ao entrar) e 3ª pessoa, alternados por um botão na tela ou pela tecla `V`. O modo escolhido se mantém após o respawn. Não há zoom por scroll ou pinça nem Shift Lock.
- **Botão:** embaixo, à esquerda do Reload (no celular, acima do `Aim`); fica oculto com o jogador morto e antes do primeiro spawn. Visual provisório.
- **3ª pessoa:** câmera sobre o ombro direito, a 10 studs (valor inicial), com o mesmo balanço suave da 1ª pessoa. O personagem gira com a câmera, e o tiro e a pá vão para o centro da mira, salvo obstáculo entre a cabeça e o alvo.
- **Pose de mira:** cabeça e braços que seguram item inclinam com a mira (até 60 graus, valor inicial); tronco, pernas e braço livre não inclinam. Os outros jogadores veem a inclinação mesmo de quem está em 1ª pessoa.
- **Item no personagem:** o item equipado aparece na mão, visível para os outros e, na 3ª pessoa, para o próprio jogador. As armas e a pá são seguradas com as duas mãos (a pá deitada, com a lâmina à frente); o martelo, só com a mão direita. Sem item na mão, os braços seguem a animação normal; com o martelo, o braço esquerdo segue a animação, com ou sem terra. Uma leve sobreposição entre braço e arma é aceita.
- **Pose só visual:** roda em cada client; o cálculo de acerto no server não considera a posição dos braços. Valores em `src/shared/HeldPoseConfig.luau`.

## Corrida

- **Velocidade (valores iniciais, em `src/shared/MovementConfig.luau`):** correndo 22, normal 16, mirando 12. Não há fôlego (stamina).
- **Sentidos:** só para a frente e nas diagonais da frente. Parado, de lado ou de costas, a velocidade é 16 e o item fica erguido; ao voltar a andar para a frente, a corrida começa. Dá para correr de mãos vazias.
- **Teclado:** corre enquanto o `Shift` (esquerdo ou direito) estiver segurado. Perder o foco da janela solta o `Shift`.
- **Toque:** não há botão. Corre-se empurrando o analógico de movimento até o fim, para a frente ou nas diagonais da frente, com qualquer item e de mãos vazias. A corrida liga a 95% do curso e desliga abaixo de 80% (valores iniciais, em `src/shared/TouchButtonConfig.luau`). O analógico é o dinâmico para todos (em `default.project.json`), sem o "toque para andar".
- **O analógico não desfaz nada:** por ele só se corre em pé, sem mirar (o zoom do Binóculo conta como mirar), sem inclinar e sem recarregar. Empurrá-lo não levanta o personagem, não endireita a inclinação, não tira a mira nem o zoom e não cancela a recarga.
- **Interrupções:** tiro (quando sai de fato), golpe de pá (inclusive no ar), construção (toque com terra bastante para a peça e enquanto se bate em uma obra), uso de gadget, segurar o botão do Binóculo e mira. A ação sai na hora; subir o item é só visual. A recarga, pedida ou automática, também interrompe. Troca de item e pulo não interrompem. Na escada não se corre (ver Escada vertical).
- **Retomada:** com o `Shift` ainda segurado, ou o analógico ainda no máximo, a corrida volta 0,3 s (valor inicial) após o fim da ação. No toque, enquanto o `Fire` (da arma ou do Binóculo) ou o dedo da pá ou do martelo estiver segurado não se corre, mesmo entre um tiro ou golpe e outro. O tiro automático conta como `Fire` segurado enquanto o inimigo está na mira: o primeiro tiro para a corrida, e ela não volta entre os tiros. Batendo em uma obra também não: a corrida volta 0,3 s depois de parar de bater, inclusive com o `Shift`. Depois de um menu que bloqueia ações, é preciso recuar o analógico (abaixo de 80%) e empurrar de novo.
- **Mira:** pedir corrida com o `Shift` desfaz a mira, inclusive a que aguarda o fim da recarga, e mirar interrompe a corrida. O último comando vence.
- **Minigun:** com ela na mão não se corre (ver Combate). O `Shift` e o analógico no máximo não fazem nada: não tiram o zoom, não levantam quem está deitado e não desfazem a inclinação. Sacá-la ou pegá-la do chão correndo para a corrida, que volta 0,3 s depois de guardá-la, com o comando ainda segurado.
- **Recarga e corrida:** recarregar para a corrida. Apertar o `Shift` durante a recarga cancela a recarga quando a corrida começa, e o pente fica como estava. Um `Shift` que já estava segurado não cancela: a corrida volta após a recarga. Com o pente vazio, apertar o gatilho, o botão de recarga ou sacar a arma de novo recomeça a recarga.
- **Item abaixado:** correndo, o item na mão e os braços que o seguram abaixam suavemente, na 1ª pessoa e no personagem visto pelos outros; a cabeça continua seguindo a mira. Correr não agacha o personagem.
- **Sensação de velocidade (valores iniciais, em `src/shared/SprintEffectConfig.luau`):** correndo, o campo de visão sobe de 70 para 78 e riscos de vento discretos aparecem nas bordas da tela, sem cobrir o centro. Entram e saem suavemente, só na tela de quem corre.
- **Mira na tela:** correndo de fato, os tracinhos e o ponto somem, com qualquer item e de mãos vazias; `Shift` segurado ou analógico no máximo sem correr não os esconde. Voltam assim que a corrida para, inclusive por um tiro, já na abertura atual. O marcador de acerto não muda.
- **Morte:** desliga a corrida, e o jogador renasce a 16.

## Pulo

- **Altura:** 4,5 studs (em `default.project.json`). Dá para subir em 1 bloco, mas não em um muro de 2.

## Agachar

- **Deitar:** agachar deita o personagem de barriga para baixo, e andando ele rasteja.
- **Valores iniciais (em `src/shared/CrouchConfig.luau`):** o corpo deitado fica a cerca de 1,6 stud do chão, rasteja a 6 (normal: 16), a transição leva cerca de 0,15 s e sobra 50% do recuo visual.
- **Teclado:** a tecla `C` alterna: um aperto deita, outro levanta.
- **Toque:** o botão `Crouch`, à esquerda do `Aim` (no celular, acima e à esquerda do `Fire`), liga e desliga, só com o jogador vivo (some também antes do primeiro spawn). Parar de andar não o desliga; passar a usar mouse e teclado também não.
- **Proteção:** a câmera e a área de acerto descem junto com o corpo, que fica esticado no chão. Dá para se esconder atrás de 1 bloco e passar por um vão de 1 bloco no nível do chão. Deitado, praticamente não se sobe degrau.
- **Item em 1ª pessoa:** deitado, o item e os braços ficam um pouco mais altos na tela, com a ponta levemente para cima, para não entrar no chão. Mirando pela arma, o ajuste some, menos na Minigun (valores iniciais, em `src/shared/CrouchConfig.luau`).
- **Ações:** atirar, mirar, recarregar, cavar, construir e trocar de item funcionam agachado e não levantam. Mirando agachado, a velocidade continua 6. O recuo agachado se multiplica pelo da mira; precisão, dano, cadência e balanço não mudam.
- **Levantar:** só com espaço acima. Desligado sob um teto, o jogador continua agachado e levanta sozinho ao sair. Outros personagens não contam como teto.
- **Pulo:** com espaço livre, levanta, pula e desliga o botão `Crouch`; sem espaço, é bloqueado. Não se agacha no ar: com o comando dado no ar, deita ao pousar. Na escada não se deita (ver Escada vertical).
- **Corrida:** o último comando vence. Agachar interrompe a corrida. O `Shift` levanta, mesmo parado, e desliga o agachar; o analógico não levanta, e a corrida por ele começa 0,3 s depois de o personagem levantar. Levantar pela tecla `C` com o `Shift` segurado volta a correr após 0,3 s. Sob um teto, pedir corrida não levanta nem corre; a corrida começa ao sair.
- **Construções:** não se constrói no lugar de um deitado, contando tronco, cabeça e pernas; os braços esticados não contam, mas continuam recebendo tiros. Dá para construir por cima dele, e ele só levanta ao sair ou quando a peça for destruída.
- **Morte:** morte, reset, queda e troca de time limpam o estado; o renascimento é em pé, a 16.
- **Visão dos outros:** o personagem aparece deitado, rastejando ao andar, com o item apontado para a frente. O server aplica a mesma pose, e o tiro acerta o corpo onde ele aparece. A raiz invisível do personagem deitado não para tiro nem golpe.

## Inclinar (Lean)

Valores iniciais, em `src/shared/LeanConfig.luau`: o corpo inclina 20 graus, a cabeça e a câmera vão 1,5 stud para o lado (a câmera nunca passa da cabeça), a câmera gira 8 graus e o jogador anda a 12 (normal: 16). A precisão não muda.

- **Começo:** só com arma primária ou secundária na mão. A inclinação ativa continua ao pular, recarregar, trocar de item, ficar sem item e mirar (inclusive com a luneta). Subir em uma escada a desliga (ver Escada vertical).
- **Teclado:** inclina enquanto `Q` (esquerda) ou `E` (direita) estiver segurado. Com as duas, vale a última apertada; ao soltá-la, volta a outra. Com um prompt de `E` na tela, o `E` é do prompt (um `E` já segurado continua inclinando). Com o martelo na mão, `Q` e `E` trocam a construção.
- **Toque:** dois botões à direita (no celular, no alto, acima do `Crouch`), um por lado, ligam e desligam; o do lado oposto leva direto ao outro, mesmo sem arma. Aparecem só ao mirar pela arma (o zoom do Binóculo não conta) ou com a inclinação ou o botão ligados, e nunca deitado.
- **Troca de lado:** entre inclinar para um lado e para o outro há pelo menos 0,3 s, mesmo endireitando no meio. A tecla segurada ou o botão ligado aplica o outro lado assim que o tempo passa. Endireitar e voltar ao mesmo lado não esperam.
- **Corrida:** o último comando vence. Inclinar interrompe a corrida; o `Shift` cancela a inclinação (o analógico não), e só um novo aperto de `Q` ou `E` volta a inclinar. Com o `Shift` já segurado, inclinar e soltar retoma a corrida após 0,3 s.
- **Deitado:** deitar desliga a inclinação já no comando, e pedir lean deitado é ignorado, sem levantar. Levantar com `Q` ou `E` segurado volta a inclinar; os botões de toque voltam desligados.
- **Paredes:** sem espaço, inclina só o que cabe e completa quando abrir espaço. A câmera, o corpo e o tiro não atravessam paredes; os braços não contam.
- **Fim:** morte, reset, queda, troca de time e abrir um menu que bloqueia ações desligam. Fechar o menu não retoma.
- **Visão dos outros:** o personagem aparece inclinado, e tiro e golpe acertam o corpo onde ele aparece. A raiz invisível, no centro, não para tiro nem golpe.
- **Segurança:** o client envia só o lado; o server valida vida, arma ao começar, deitado e intervalo entre pedidos, mede o espaço e aplica a pose e a velocidade. O pedido de desligar nunca é descartado.

## Loadout

A seleção aparece depois de o jogador escolher o time (ver Times).

- **Deploy:** exigido na entrada e no começo de cada partida; ninguém nasce nesses momentos sem tocar nele. A tela não tem limite de tempo.
- **Tecla `T` (PC):** abre a tela com o jogador vivo ou morto, e não age com o chat em uso nem com o menu de Settings aberto. Vivo, a tela mostra acima da janela um aviso grande em amarelo de que o loadout só muda quando renascer (no toque, na barra do topo, à direita dos botões, para não ficar coberto por eles), e o botão do rodapé é `Confirm`; `Confirm` ou `T` salvam a escolha e fecham a tela, sem matar o jogador. Com ela aberta, ficam bloqueadas as mesmas ações do menu de Settings. Quem morre com a tela aberta passa para o `Deploy`, como em `Edit Loadout`.
- **Botão (toque):** junto do de Settings (ver Botões de menu), com um ícone de mochila desenhado por código; só aparece para quem joga por toque e já tem time. Com o jogador vivo, abre a tela e, tocado de novo, faz o mesmo que `Confirm`. Com o jogador morto, vale como `Edit Loadout`, e com a tela aberta só o `Deploy` a fecha. Abrir por ele fecha o Settings e o Scoreboard; com o Settings aberto por cima da tela, ele fica escondido. No intervalo e no loading ele não abre a tela; quem já está com ela aberta continua nela.
- **Escolha marcada:** já vem marcada; depois, fica marcada a última usada. Vale só para a sessão.
- **Tela:** no estilo da referência `docs/refs/ui/Loadout/`, no padrão de UI (`docs/refs/ui-guide.md`), pensada primeiro para celular (667x375). O fundo cobre o aparelho inteiro e a janela ocupa 90% da largura e fica no centro da tela. As miniaturas ficam sobre fundo claro (seções e painel da direita), para os itens escuros aparecerem. No topo, as abas `Loadout`, `Shop` (ver Loja) e `Profile` (ver Profile), nesta ordem, sem saldo de moedas e sem botão de fechar. Na aba `Loadout`, à esquerda, as seções; no centro, um card por item do slot escolhido; à direita, a miniatura parada, o nome, os atributos com barras (no gadget, uma descrição no lugar deles) e o botão `Equip` / `Equipped`. O `Equip` disponível é o destaque do painel: amarelo, com contorno branco e pulsando de leve; `Equipped` fica calmo, com contorno verde. Abaixo da janela, solto dela e sem barra de fundo, o `Deploy`, largo, verde e centralizado, com a mensagem de recusa ao lado.
- **Chat:** o do Roblox (janela e campo de texto) fica escondido enquanto a tela está aberta, para não cobrir as abas e os cards, e volta quando ela fecha.
- **Entrada:** ao abrir a tela ou voltar à aba `Loadout`, as seções, os cards e o painel do item surgem um depois do outro, crescendo, como os blocos da loja (valores em `src/shared/UiConfig.luau`). Trocar de seção não repete a entrada.
- **Profile:** aba em que o jogador vê os próprios dados salvos, só para leitura. A tela sempre abre em `Loadout`. `Deploy` (ou `Confirm`) continua em todas as abas, usando os itens equipados; `T`, a contagem do respawn e o escurecimento do fundo funcionam igual em todas, e quem morre com a tela aberta fica na aba atual. O aviso amarelo de troca no respawn só aparece na aba `Loadout`. Abre como a tela de loadout (`T` ou o botão do loadout). Não há perfil de outros jogadores.
- **Conteúdo do Profile:** à esquerda, o cartão do jogador: a foto do próprio avatar, o `DisplayName` (cortado com reticências), `LEVEL N`, a barra de XP e o texto `1,234 / 2,000 XP`. À direita, em três blocos com título: `Combat`, em grade de 3 por 2 (`Kills`, `Deaths`, `K/D`, `Headshots`, `Assists`, `Best Streak`), e, abaixo, lado a lado, as listas `Match` (`Wins`, `Flags Captured`, `Play Time`) e `Build` (`Structures Built`, `Blocks Destroyed`, `Best Weapon`). Sem rolagem, na mesma altura das colunas da aba `Loadout`. Textos, medidas e limite de pedidos em `src/shared/ProfileConfig.luau`.
- **Contagem no Profile:** os valores são os do momento em que a aba foi aberta (reabrir atualiza; com a mensagem de indisponível na tela, tocar de novo em `Profile` repete o pedido) e vêm do server, que só envia os dados de quem pediu. `K/D` tem 2 casas e, sem mortes, é igual ao número de kills. `Best Weapon` é a com mais kills, inclusive pá (`Shovel`), granada e arame farpado; no empate vale a ordem primárias, secundárias, pá, granada e arame; sem kills, `-`. `Play Time` é em horas e minutos (`2h 05m`), ou só minutos abaixo de 1 hora (`12m`). Enquanto carrega, `Loading...`; se o pedido falhar ou não houver sessão de dados, uma mensagem de indisponível, nunca zeros.
- **Seções (nesta ordem):** `Primary`, `Secondary`, `Gadgets` e `Throwables`. Não há seção de blocos.
- **Ordem dos itens:** em cada seção, pelo nível que libera o item, do menor para o maior (em `Gadgets`: Caixa de Terra, Binóculo, Caixa médica e Caixa de Shields). Item liberado com Robux continua na posição do nível dele. A Vector, que nenhum nível libera, é a última de `Primary`.
- **Ver e equipar:** a tela abre na aba `Loadout`, em `Primary`. Tocar em um card só mostra o item; `Equip` o equipa. O `Deploy` usa os itens equipados (exceção temporária: a arma pega do chão vale até a morte, ver Armas no chão). Enquanto o `Deploy` está em andamento (`Deploying...`), o `Equip` fica apagado e não reage; se o server recusar ou o nascimento demorar demais, volta a funcionar.
- **Atributos:** dano (no corpo), cadência, recarga e pente, lidos de `src/shared/WeaponConfig.luau`. Barra mais cheia é melhor (na recarga, menos tempo). Limites das barras e medidas em `src/shared/LoadoutConfig.luau`.
- **Desbloqueio por nível:** alguns itens começam bloqueados e são liberados de graça pelo nível (ver XP e nível), pela tabela abaixo, em `src/shared/UnlockConfig.luau` (item sem nível é livre, menos a Vector). Moedas não liberam itens. A pá é sempre entregue.

| Item | Libera no nível |
| --- | --- |
| MP5, M14, Pistola, Granada, Caixa de Terra | 1 |
| Binóculo, M4A1 | 2 |
| Glock 18, Kar98k | 3 |
| M870, P90 | 4 |
| Caixa médica, Fumaça | 5 |
| M1911 | 6 |
| AK47 | 7 |
| Caixa de Shields | 8 |
| Mauser C96, FAMAS | 9 |
| M249 | 10 |
| MK23 | 11 |
| Revólver .357 | 12 |
| AWM | 13 |
| Escopeta de cano serrado, AA-12 | 14 |
| Desert Eagle | 15 |
| VSS | 16 |
| Minigun | 20 |

- **Vector, só no Starter Pack:** nenhum nível a libera, e ela não aparece em `UNLOCKED`. Só a posse do passe do pacote permite equipá-la, desde o nível 1; quem não o tem a usa apenas ao pegá-la do chão, até morrer. Enquanto o passe não é cadastrado, fica sem ID: ninguém a equipa, e não há `BUY` nem na loja. O card mostra `STARTER PACK` na faixa, no lugar de `LEVEL N`, e o painel, `In Starter Pack` no botão inativo.
- **Itens bloqueados na tela:** o card fica escurecido, atravessado por uma faixa vermelha acima do nome, com um cadeado e `LEVEL N` em destaque; tocar nele só mostra os detalhes, com o botão `Reach level N` inativo. Ao subir de nível com a tela aberta, o card destrava na hora, sem equipar nada.
- **Liberação com Robux:** cada item bloqueado por nível (Binóculo, todas as primárias a partir do nível 2, as sete secundárias da tabela, Caixa médica, Fumaça e Caixa de Shields) pode ser liberado antes do nível, de forma permanente e em qualquer nível, com um Game Pass próprio. As armas são vendidas sem mudar de força. Os IDs ficam em `src/shared/UnlockConfig.luau` (0 enquanto o passe não existe). Moedas não liberam itens.
- **Compra na tela:** no painel da direita, ao lado de `Reach level N`, um botão verde `BUY` com o preço em Robux lido do Roblox (o preço não aparece no card). Sem ID, com o passe fora de venda ou se a leitura do preço falhar, o botão não aparece. A janela de compra só abre pelo toque no botão. Comprado, o item destrava e já fica marcado, valendo no `Deploy` ou no `Confirm` como qualquer escolha; se a compra terminar com a tela fechada, ele aparece liberado na próxima abertura. Cancelar não muda nada.
- **Posse:** consultada no Roblox e conferida só no server, sem ser salva no DataStore. Só o passe comprado conta: teste grátis não libera. Depois de uma compra, o server repete a consulta por cerca de 2 minutos até a posse aparecer. Sem dados carregados, os itens comprados continuam liberados. Uma consulta que falha não libera o item: na entrada, o server repete a consulta algumas vezes com espera (valores em `src/shared/UnlockConfig.luau`), e também consulta de novo em um próximo pedido ou quando a janela de compra fecha. Os passes ficam com o teste grátis desligado.
- **Validação:** o server confere o nível ou a posse do passe no `Deploy` e no `Confirm`, nos quatro slots, e recusa o pedido inteiro com `Item is locked`, mantendo a escolha anterior. Sem dados carregados (carregando, falha ou sessão perdida), valem só os itens livres e os comprados. A escolha já aceita continua valendo nos renascimentos, e um item já aceito no slot continua valendo em um novo pedido, sem nova checagem de nível.
- **Escolhas:** uma arma primária, uma arma secundária, um gadget e um arremessável (ver Arremessáveis). A granada vem já marcada. A Caixa de Terra vem já equipada, inclusive sem os dados carregados. Trocar de gadget exige tocar em `Equip`, inclusive ao desbloquear outro. Como não há card para desequipar, não dá para voltar a ficar sem gadget (o server ainda aceita o valor vazio). No celular, a lista rola. O gadget segue a regra das armas: trocado em vida, vale no próximo nascimento, e a escolha vale só para a sessão. O server recusa gadget inexistente ou bloqueado.
- **Armas primárias:** MP5 (marcada por padrão), M14, M4A1, Kar98k, M870, P90, AK47, FAMAS, M249, AWM, AA-12, VSS, Minigun e Vector. A M4A1 é o rifle: onde este documento diz "rifle", vale a M4A1.
- **Barras de atributo:** dano de 0 a 100, cadência de 0 a 10 tiros por segundo, recarga de 6 a 0 s e pente de 0 a 100. A Vector e a Minigun passam do limite da cadência, com a barra cheia; a Minigun passa também dos dois últimos, com a barra da recarga vazia e a do pente cheia. Na M870, na AA-12 e na escopeta de cano serrado, o painel mostra o dano somado dos projéteis; na M870, na Kar98k e no revólver, o tempo da recarga completa; na FAMAS, a cadência média com as pausas (6,6 tiros por segundo).
- **Armas secundárias:** pistola (marcada por padrão), Glock 18, M1911, Mauser C96, MK23, revólver .357 (`Revolver`), escopeta de cano serrado (`Sawed-Off`) e Desert Eagle. Nenhuma cai no chão na morte.
- **Ferramentas (versão inicial):** pá, para cavar. O jogador sempre a recebe; ela não aparece na tela de loadout.
- **Kits e outros itens:** A definir

## Combate

- **Armas (valores iniciais):** cada arma tem os próprios valores, editáveis no catálogo (`src/shared/WeaponConfig.luau`).

| Valor             | M4A1         | AK47         | Pistola      |
| ----------------- | ------------ | ------------ | ------------ |
| Slot              | Primária     | Primária     | Secundária   |
| Dano no corpo     | 11,475       | 14,85        | 13,359375    |
| Dano na cabeça    | 22,95        | 29,7         | 26,71875     |
| Dano em bloco     | 15 (5 tiros) | 15 (5 tiros) | 15 (5 tiros) |
| Tiros por segundo | 7            | 6,5          | 4            |
| Pente             | 30           | 30           | 12           |
| Recarga           | 1,8 s         | 1,7 s        | 1,2 s        |
| Alcance           | 1800 studs   | 1800 studs   | 1800 studs   |
| Saque             | 0,35 s       | 0,35 s       | 0,25 s       |

| Valor               | MP5    | M249   | M870                 | AWM    | Kar98k |
| ------------------- | ------ | ------ | -------------------- | ------ | ------ |
| Slot                | Primária | Primária | Primária           | Primária | Primária |
| Dano no corpo       | 8,55   | 10     | 8 x 11 (88)          | 75     | 55 |
| Dano na cabeça      | 17,1   | 20     | 8 x 16,5 (132)       | 150    | 110 |
| Dano em bloco       | 10     | 15     | 8 x 5 (40)           | 40     | 40 |
| Tiros por segundo   | 8,5    | 8      | 0,9                  | 0,6    | 0,8 |
| Pente               | 30     | 100    | 6                    | 5      | 5 |
| Recarga             | 1,6 s  | 5 s    | 0,5 s por cartucho   | 2,8 s  | 0,6 s por bala |
| Alcance (studs)     | 1800   | 1800   | 100                  | 1800   | 1800 |
| Saque               | 0,3 s  | 0,6 s  | 0,4 s                | 0,6 s  | 0,5 s |
| Velocidade mirando  | 12     | 9      | 12                   | 8      | 10 |
| Campo de visão mirando | 55  | 50     | 60                   | 12     | 45 |

| Valor | M14 | P90 | FAMAS | AA-12 | VSS | Minigun | Vector |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Slot | Primária | Primária | Primária | Primária | Primária | Primária | Primária |
| Dano no corpo | 24 | 7,5 | 13 | 8 x 5,5 (44) | 18 | 9 | 6 |
| Dano na cabeça | 48 | 15 | 26 | 8 x 8,25 (66) | 36 | 18 | 12 |
| Dano em bloco | 20 | 8 | 15 | 8 x 4 (32) | 15 | 15 | 6 |
| Tiros por segundo | 3 | 10 | 12 na rajada de 3; 2,2 rajadas/s | 2,5 | 5 | 12 | 12 |
| Pente | 15 | 50 | 30 | 8 | 15 | 200 | 30 |
| Recarga | 1,9 s | 2,2 s | 1,9 s | 2,4 s | 2 s | 7 s | 1,5 s |
| Alcance (studs) | 1800 | 1800 | 1800 | 120 | 1800 | 1800 | 1800 |
| Saque | 0,4 s | 0,3 s | 0,35 s | 0,45 s | 0,4 s | 0,8 s | 0,3 s |
| Velocidade mirando | 11 | 12 | 12 | 11 | 10 | 10, sempre | 12 |
| Campo de visão mirando | 48 | 55 | 50 | 60 | 30 | 60 | 55 |

Armas secundárias, além da pistola. Todas andam a 12 mirando:

| Valor | Glock 18 | M1911 | Mauser C96 | MK23 | Revólver .357 | Cano serrado | Desert Eagle |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Dano no corpo | 6,5 | 18 | 15 | 12 | 45 | 8 x 6 (48) | 34 |
| Dano na cabeça | 13 | 36 | 30 | 24 | 90 | 8 x 9 (72) | 68 |
| Dano em bloco | 6 | 15 | 15 | 15 | 30 | 8 x 5 (40) | 25 |
| Tiros por segundo | 10 | 3 | 3,5 | 4,5 | 1,1 | 1,5 | 1,7 |
| Pente | 20 | 7 | 10 | 12 | 6 | 2 | 7 |
| Recarga | 1,5 s | 1,3 s | 1,8 s | 1,4 s | 0,45 s por bala | 1,8 s | 1,7 s |
| Alcance (studs) | 1800 | 1800 | 1800 | 1800 | 1800 | 60 | 1800 |
| Saque | 0,25 s | 0,25 s | 0,35 s | 0,3 s | 0,35 s | 0,35 s | 0,35 s |
| Campo de visão mirando | 58 | 58 | 50 | 58 | 55 | 60 | 55 |

- **Queda de dano por distância:** só nas armas abaixo. É linear, vale só para personagens (não para blocos, construções nem caixas) e é calculada no server.

| Arma | 100% do dano até (studs) | Dano mínimo | A partir de (studs) |
| --- | --- | --- | --- |
| MP5 | 60 | 50% | 150 |
| M870 | 20 | 25% | 60 |
| P90 | 40 | 50% | 100 |
| AA-12 | 25 | 25% | 70 |
| VSS | 120 | 60% | 250 |
| Minigun | 80 | 60% | 200 |
| Vector | 25 | 40% | 70 |
| Glock 18 | 30 | 50% | 80 |
| Revólver .357 | 80 | 60% | 200 |
| Cano serrado | 12 | 20% | 35 |
| Desert Eagle | 60 | 60% | 150 |

- **M249:** fica mais lenta só ao mirar.
- **M870 (escopeta):** cada tiro lança 8 projéteis em padrão fixo, 1 no centro e 7 em anel a 4 graus, resolvidos no server. O número de dano soma os projéteis em cada alvo, há um marcador e um som por tiro, e o tiro conta como 1 golpe na caixa. Conta como headshot quando metade ou mais do dano daquele tiro no alvo foi na cabeça.
- **Recarga da M870:** cartucho por cartucho. Apertar o gatilho com 1 cartucho ou mais interrompe a recarga e atira; interromper mantém os cartuchos já inseridos. A bomba se move na 1ª pessoa.
- **Kar98k (rifle de ferrolho):** elimina com 1 tiro na cabeça ou 2 no corpo quem está sem escudo, e com 2 na cabeça ou 3 no corpo quem está com o escudo cheio. Sem queda de dano. A mira é a de ferro, com aro redondo em volta da massa e entalhe em V na alça, sem luneta.
- **Recarga da Kar98k:** bala por bala, com as mesmas regras de interrupção da M870. Sem clipe nem baioneta.
- **Ferrolho (Kar98k):** depois de cada tiro, só na 1ª pessoa, a mão direita vai até a alavanca, levanta, puxa, empurra e abaixa, sem mudar a cadência. Continua com a mira, a recarga e a corrida; trocar de item ou morrer descarta a animação. Quem assiste não vê o movimento. O som do ferrolho vem no `Kar98kShoot` (valores iniciais, em `src/shared/ViewModelConfig.luau`).
- **MK23:** furtiva, com silenciador fixo. O tiro só é ouvido até 60 studs, e só quem atira vê o clarão e o rastro. O impacto e o som dele, o arco de direção do dano, o killfeed e a câmera de morte não mudam.
- **Revólver .357:** sem escudo, elimina com 2 tiros na cabeça ou 3 no corpo; com o escudo cheio, com 2 ou 4. A recarga é bala por bala, com as regras de interrupção da Kar98k.
- **Desert Eagle:** sem escudo, elimina com 2 tiros na cabeça ou 3 no corpo; com o escudo cheio, com 3 ou 5. O recuo visual é 1,5 vez o das outras armas.
- **Escopeta de cano serrado:** cada tiro lança 8 projéteis em padrão fixo, 1 no centro e 7 em anel a 6 graus, com as regras de dano somado, de headshot e de golpe na caixa da M870. Os 2 tiros no corpo não eliminam sozinhos quem está com a vida cheia. Os 2 cartuchos entram juntos, no fim da recarga.
- **Peças móveis das secundárias (só na 1ª pessoa, sem mudar a cadência nem desalinhar a mira; valores iniciais, em `src/shared/ViewModelConfig.luau`):** o ferrolho recua e volta a cada tiro na Glock 18, na M1911, na Mauser C96, na MK23 e na Desert Eagle. O tambor do revólver gira um sexto de volta a cada tiro e fica aberto para o lado durante a recarga. Os canos da escopeta de cano serrado dobram para baixo na recarga. Na Mauser C96, a mão esquerda traz um clipe de balas, que entra por cima. Recarga cancelada ou interrompida, troca de item e morte devolvem tudo ao repouso. A pistola não tem peça móvel.
- **Mira da MP5:** de ferro, com um poste dentro de um aro redondo na frente e dois postes baixos atrás, sem luneta.
- **AWM (sniper):** um tiro na cabeça elimina, mesmo com o escudo cheio; um no corpo não elimina quem está com a vida cheia. Ao mirar, abre uma tela de luneta com zoom (botão direito ou `Aim`), que surge e some suavemente e continua aberta entre os tiros. Na luneta, o zoom é ajustável: scroll no PC (que então não troca de item) e pinça com dois dedos no toque, entre os campos de visão 6 e 24, começando em 12; a sensibilidade acompanha o zoom. O zoom escolhido vale até guardar a arma ou morrer (valores iniciais, em `src/shared/ViewModelConfig.luau`). Sem a luneta, o tiro também vai no centro. O inimigo não é avisado de que há alguém mirando.
- **M14:** rifle de média distância, sem luneta. Segurar o botão repete o tiro na cadência dela.
- **AA-12 (escopeta automática):** cada tiro lança 8 projéteis em padrão fixo, 1 no centro e 7 em anel a 5 graus, com as regras de dano somado, de headshot e de golpe na caixa da M870. O pente é trocado de uma vez.
- **FAMAS (rajada):** cada toque solta 3 tiros, e segurar o botão repete a rajada, com uma pausa entre elas. Soltar no meio termina os 3 tiros; morte, troca de item, recarga, menu e perda de foco encerram a rajada. Com 1 ou 2 balas, atira as que tem e recarrega. Um toque solto antes do fim da pausa não atira. A cadência e a pausa são validadas no server.
- **VSS (furtiva):** como na MK23, o tiro só é ouvido até 60 studs, e só quem atira vê o clarão e o rastro; o resto não muda. Ao mirar, abre a própria tela de luneta, com zoom fixo: o scroll e a pinça não o mudam, e no PC o scroll troca de item. O retículo tem uma seta vermelha com a ponta no centro exato e, em preto, três setas abaixo, a escala lateral e o telêmetro, só de enfeite: a bala não cai (medidas em `src/shared/CombatHudConfig.luau`).
- **Vector:** submetralhadora de curtíssima distância, com a força próxima à da MP5 e nunca maior: em nenhuma distância elimina antes dela quem está com a vida cheia, com ou sem o escudo cheio. O recuo visual por tiro é 0,7 do das outras armas (valor inicial), pela cadência alta.
- **Minigun, peso:** com ela na mão, anda-se a 10, mirando ou não, e não se corre (ver Corrida). Vale a velocidade mais lenta: agachado continua 6. A lentidão acaba ao guardá-la ou morrer.
- **Minigun, giro:** os canos giram por 0,8 s antes do primeiro tiro e param em 1,2 s ao soltar; apertar antes disso retoma do ponto em que estavam. O zoom também os mantém girando, sem atirar, e então o tiro sai na hora. O saque conta junto com o giro, e o tiro exige os dois completos. A recarga, pedida ou automática, para o giro e tira o zoom; no fim dela, o botão ainda segurado volta a girar. Deitar e inclinar não o param. Guardar, morrer, menu e perda de foco o param; a arma sacada, pega do chão ou devolvida pelo Self-revive começa com os canos parados. Girar não cancela a proteção ao nascer.
- **Minigun, quem assiste:** os outros veem os canos girarem (até 100 studs da câmera) e ouvem um som de giro em loop (até 60 studs; valores iniciais). O server decide o giro: o client só avisa que quer girar, e o tiro antes do giro completo é recusado, sem gastar bala.
- **Munição:** reserva sem limite. Cada arma tem o próprio pente, e todos enchem a cada nascimento. Só no nascimento: a arma pega do chão vem com as balas que tinha.
- **Duração da recarga:** nas armas com som, o `<Nome>Reload` é acelerado para o fim audível coincidir com o fim da recarga; ao trocar o áudio, ajustar o `ReloadSoundLength`. A pistola ainda não tem som.
- **Disparo:** segurar o botão atira continuamente, na cadência da arma. A FAMAS atira em rajadas de 3, e a Minigun só depois de os canos girarem.
- **Fogo amigo:** não há.
- **Sons de acerto:** cada tiro ou golpe de pá que causa dano em um inimigo (ou boneco de teste) toca um só som de `ReplicatedStorage.Sounds`, ouvido só por quem atacou, nesta prioridade: `EliminationSound`, `ShieldBrokenSound`, `ShieldHitSound`, `HeadshotSound`, `HitmarkerSound`. `ShieldBrokenSound` toca no golpe que quebra o escudo do alvo, e `ShieldHitSound` em cada golpe em um alvo que continua com escudo, inclusive na cabeça; vale para tiros e pá, em jogadores e bonecos de teste. A eliminação na cabeça toca só o `EliminationSound`, e a pá não tem acerto na cabeça. Ele sai logo depois do som do tiro, 0,08 s (valor inicial) após o disparo, ou assim que o server confirma, se demorar mais. Bloco, aliado e inimigo sob proteção ao nascer não tocam.
- **Som de dano:** quem é atingido ouve o `ReplicatedStorage.Sounds.DamageSound`, só ele. Queda, reset e troca de time não tocam.
- **Precisão (rifle, AK47 e pistola; valores iniciais, em `src/shared/WeaponConfig.luau`):** o desvio é o raio, em graus, de um cone em volta do centro da mira, calculado e sorteado no server.

| Desvio (graus)              | Rifle | AK47 | Pistola |
| --------------------------- | ----- | ---- | ------- |
| Andando                     | 1,0   | 1,2  | 0,8     |
| No ar                       | 2,0   | 2,4  | 1,6     |
| Soma por tiro em rajada     | 0,15  | 0,25 | 0,3     |
| Máximo da rajada            | 1,5   | 2,0  | 1,2     |

- **Primeiro tiro:** parado, no chão e com a precisão recuperada, sai exatamente no centro.
- **Rajada:** cada tiro usa o desvio acumulado até ali e só depois soma o seu, até o máximo da arma.
- **Movimento:** o desvio de andar ou de estar no ar se soma ao da rajada. O do ar substitui o de andar. Andar é ligado ou desligado, sem variar com a velocidade, e vale também correndo e agachado; o primeiro tiro saindo da corrida leva o desvio de andar.
- **Precisão ao mirar:** o desvio de andar fica em 15% e o da rajada em 50%; no ar, a mira reduz o desvio do ar pela metade.
- **Limite:** o desvio total nunca passa de 3 graus.
- **Recuperação:** começa 0,05 s depois do intervalo entre tiros da arma e vai do máximo da rajada a zero em 0,4 s. Morrer, renascer e trocar de item zeram a rajada.
- **Desvio das demais primárias e das secundárias, menos a pistola:** A definir (o desvio está desligado por enquanto).
- **Pá e martelo:** não têm desvio.
- **Pá (valores iniciais):** quebra o bloco de terra em 1 golpe, 1 golpe a cada 0,3 s e alcance de 12 studs. Segurando o botão ou o dedo, o golpe se repete nessa cadência; soltar, guardar a pá, morrer, abrir um menu ou perder o foco da janela param. No toque, o dedo conta como segurado depois de 0,2 s parado fora dos botões e da área do analógico (valores iniciais, em `src/shared/TouchButtonConfig.luau`); arrastar antes disso é girar a câmera e não cava, e depois de começado o dedo pode arrastar.
- **Pá em inimigo:** 20 de dano por golpe, sem bônus na cabeça, no mesmo alcance e cadência, inclusive em bonecos de teste. Sem fogo amigo. Mostra o marcador de acerto, e a eliminação conta como as das armas (killfeed, câmera de morte e caveiras). Golpear um inimigo cancela a proteção ao nascer de quem golpeia; cavar não cancela.
- **Troca de item:** pela barra própria, embaixo, no centro, no lugar da barra do Roblox. Tem 6 slots fixos: 1 arma primária, 2 arma secundária, 3 pá, 4 gadget, 5 arremessável (granada ou fumaça) e 6 martelo. Toca-se no slot (ou clica-se, com o cursor livre), usam-se as teclas 1 a 5 (slots 1 a 5) e `B` (martelo, slot 6) ou o scroll do mouse; em 1ª pessoa no PC o cursor fica preso no centro, então a troca é pelas teclas ou pelo scroll. Escolher o item equipado pelo slot ou pela tecla o guarda, e o scroll para baixo avança e para cima volta, dando a volta nas pontas e pulando o gadget em recarga e o arremessável sem unidades; ele não guarda o item. Gadget em recarga não pode ser sacado (ver Gadgets). Na escada não se troca de item (ver Escada vertical). O jogador nasce com a primária na mão.
- **Barra de itens:** em tela de celular (menor lado até 500), com qualquer entrada, a barra inteira tem 83% do tamanho (valor inicial, em `src/shared/InventoryConfig.luau`), no lugar do fator da interface; a área de toque de cada slot continua com pelo menos 44 px, e os números e o nome não ficam com menos de 11 px. Cada item aparece em miniatura 3D, o equipado fica maior e com o nome acima, o slot 6 (martelo) não mostra número (a terra aparece no contador de terra), o slot de cada arma mostra as balas no pente, a arma equipada em recarga mostra um anel e o gadget em recarga mostra o anel mesmo guardado. A barra some antes do primeiro spawn, na tela de loadout e com o jogador morto. No celular, os botões de toque ficam acima dela, em posições próprias que não cobrem a mira.
- **Sem arma na mão:** com a pá, o martelo, o gadget, a granada ou as mãos vazias, não há tiro nem recarga, e os botões `Fire` e `Reload` ficam escondidos. A exceção é o Binóculo, que tem o próprio `Fire`, no mesmo lugar.
- **Tempo de saque:** o da tabela nas armas e 0,25 s na pá, no martelo, no gadget e na granada. Sempre que o item aparece na mão, inclusive no respawn, ainda não se atira, não se cava, não se constrói nem se usa o gadget. A recarga não é bloqueada.
- **Troca durante a recarga:** guardar uma arma cancela a recarga dela e o pente fica como estava. Com o pente vazio, ela recomeça do zero ao sacar de novo.
- **Sensação na primeira pessoa:** recuo só visual (não desloca a mira) e balanço suave da arma e da câmera.
- **Mira pela arma (todas as armas, só em 1ª pessoa; a AWM e a VSS usam a luneta, e a Minigun só dá zoom):** o botão direito mira enquanto segurado; no toque, o botão `Aim` liga e desliga. A arma vai suavemente ao centro da tela (nas secundárias, com alça e massa alinhadas; no rifle, que usa uma mira red dot no lugar da alça, e na AK47, que usa a mira holográfica, com o ponto vermelho no centro), os tracinhos da mira somem (o marcador de acerto continua) e o tiro segue para o centro. A precisão melhora (ver Precisão ao mirar); dano, cadência e alcance não mudam.
- **Miras das primárias mais novas:** seguem a arma real. M14: massa entre duas abas, dentro de um aro perto do olho. FAMAS: massa e abertura no alto da alça de transporte. AA-12: alça e massa altas, de ferro. P90: janela baixa integrada, com anel e ponto vermelhos, vistos só por quem mira. Vector: janela pequena sobre a caixa, só com um ponto vermelho, também visto só por quem mira.
- **Zoom da Minigun:** ela não tem mira. O botão direito ou o `Aim` só fecha o campo de visão para 60, com a sensibilidade de `Aim Speed`: a arma não vai ao centro, os tracinhos continuam na tela, e os canos giram.
- **Mira holográfica (AK47):** no lugar da alça e da massa, a AK47 tem uma mira óptica de janela com retículo vermelho (anel e ponto central); ao mirar, o retículo fica no centro da tela. É fixa, só visual, e não muda precisão, zoom nem dano. Os outros jogadores veem a mira na arma, sem o retículo. Código em `src/shared/Modules/HolographicSightModule.luau`.
- **Efeitos ao mirar (valores iniciais, editáveis em config):** campo de visão de 50 no rifle e na AK47 e 58 na pistola (normal: 70); o jogador anda a 12 (normal: 16; os valores das demais armas estão nas tabelas de armas); sensibilidade da câmera a do controle `Aim Speed` do menu de Settings (padrão 70%, ou seja, 30% mais lenta); recuo e balanço atenuados. É possível mirar durante o saque.
- **Inclinação lateral (valor inicial: 8 graus):** mirando e andando para a direita, a arma inclina para a direita; para a esquerda, para a esquerda. Parado, ou só para a frente e para trás, fica reta. É só visual: a alça e a massa continuam no centro.
- **O que desfaz a mira:** recarga, troca de item, morte, 3ª pessoa, pedido de corrida e perda de foco da janela. Na recarga, o botão direito ainda segurado volta a mirar no fim dela; o `Aim` fica desligado.

### Ajudas de mira no toque

Valores iniciais, em `src/shared/AimAssistConfig.luau`.

- **Quando valem:** só no toque, com o jogador vivo, arma de fogo na mão e nenhum menu aberto, também agachado, inclinado e no ar. Pá, martelo, gadgets, Binóculo e arremessáveis ficam sem ajuda.
- **Alvo:** inimigo vivo e visível, sem proteção ao nascer, inclusive bonecos de teste. Aliado, cenário, bloco, construção e fumaça bloqueiam; o arame farpado não.
- **Aim assist:** com um inimigo a até 4 graus do centro (menos com zoom) e até 250 studs, a câmera gira a 60% da velocidade e acompanha 35% do movimento dele; mirando pela arma, 50% e 45%. Só age com o dedo girando a câmera (tolerância de 0,1 s), nunca a move sozinho e não puxa para a cabeça.
- **Tiro automático:** atira após 0,15 s com o inimigo no centro da mira, na cadência da arma, e para quando ele sai. Trocar de alvo recomeça a espera. Vale para todas as armas; as de luneta, só com ela toda aberta, e nas de vários projéteis conta o do centro.
- **Tiro automático na FAMAS e na Minigun:** a FAMAS solta rajadas completas, mesmo que o inimigo saia da mira. A Minigun começa a girar os canos 0,15 s depois de o inimigo entrar na mira e só atira com o giro completo.
- **Distância do tiro automático:** até 250 studs, ou menos quando a queda de dano ou o alcance da arma termina antes. O `Fire` mantém o alcance normal e tem prioridade.
- **O que ele não faz:** não atira nem gira os canos durante a própria proteção ao nascer ou enquanto o jogador digita no chat (o `Fire` continua atirando), não interrompe a recarga e não recomeça a que foi cancelada com o pente vazio.
- **Segurança:** as duas ajudas rodam no client, e o server valida o tiro como qualquer outro.

## Armas no chão

Valores iniciais, em `src/shared/DroppedWeaponConfig.luau`.

- **Quando cai:** toda morte deixa a arma primária no local, uma vez por vida: tiro, pá, arame farpado, reset, queda e troca de time. Cai a primária carregada naquela vida (a do nascimento ou a pega do chão), mesmo guardada, e não a escolha atual do loadout. Morrer recarregando deixa o pente como estava. Morte antes da entrega dos itens, troca de time já morto e saída do servidor não deixam arma; as que o jogador já tinha no chão continuam até expirar.
- **Bonecos de teste:** deixam uma das 14 primárias, sorteada, com pente sorteado de 0 ao máximo, sem mostrar arma na mão.
- **Bots:** deixam a MP5 ou a M14 que usavam, com o pente do momento; no máximo 15 armas de bots no chão (ver Bots).
- **No chão:** assenta no local da morte; no ar, cai até o apoio abaixo. Se o apoio for quebrado, cai até o próximo, sem reiniciar o tempo; sem apoio (queda do mapa), some. Não colide, não para tiro nem golpe, não atrapalha a construção nem a queda das caixas e não toma dano. É vista pelos dois times.
- **Queda:** toda arma largada surge 1 stud acima do apoio e cai em linha reta, já deitada e sem girar, em 0,12 s. Quando o apoio é quebrado, ela cai de onde estava. A queda também aparece no gráfico `Low`. Para deitada, virada para um lado sorteado pelo server, igual para todos, que não muda se cair de novo. A animação é só visual: o prompt, o tempo e a validação valem no ponto de apoio. Quem chega depois vê a arma já parada.
- **Tempo:** 20 s. Nos últimos 5 s pisca de leve pela transparência, também no gráfico `Low`. No máximo 40 armas no chão; ao passar, a mais antiga some.
- **Pegar:** qualquer jogador vivo, dos dois times; só um consegue, o primeiro pedido aceito pelo server. `E` no teclado ou toque, segurando 0,4 s, a até 5 studs, num prompt próprio pequeno (símbolo de trocar sobre a miniatura da arma, e a tecla), com o nome da arma logo abaixo. Com mouse e teclado, o prompt responde só ao `E`, e o clique sobre ele atira normalmente. Indisponível com o jogador morto, antes do primeiro spawn e com o menu de Settings ou a tela de loadout abertos (e com o Scoreboard aberto no toque).
- **Troca:** a primária atual cai no lugar da que foi pega, com 20 s novos e o próprio pente. Vale para armas iguais (os pentes se trocam). A pega é sacada na hora, com o tempo de saque normal; com o pente vazio, a recarga começa no saque. Pegar não interrompe a corrida (menos a Minigun, com que não se corre) nem cancela a proteção ao nascer; a recarga em andamento é cancelada e a mira se desfaz.
- **Até quando vale:** até a morte (o Self-revive a devolve, ver Self-revive); o renascimento volta ao loadout escolhido, com o pente cheio, e a escolha não muda. Kills contam para a arma usada. Dá para pegar uma arma ainda não desbloqueada (ver Desbloqueio por nível) e usá-la até morrer.
- **Segurança:** queda, posse, pente, distância, visão e tempo são decididos e validados no server.

## Efeitos de disparo e impacto

- **Visual:** desenho discreto, feito por código, sem imagens nem texturas. Valores em `src/shared/ShotEffectConfig.luau`.
- **Clarão e rastro:** cada tiro aceito mostra um clarão pequeno e discreto na boca da arma, de pontas retas (nada arredondado) e com rotação sorteada a cada tiro, e um rastro curto e fino (4 studs de comprimento e 0,025 de espessura, valores iniciais) até o ponto atingido, vistos por todos no alcance. Mirando pela arma, o clarão de quem atira é menor e não cobre a alça, a massa nem o centro da tela; no zoom da Minigun, continua do tamanho normal. Na luneta, quem atira não vê o próprio clarão; os outros continuam vendo o da AWM. Na MK23 e na VSS, só quem atira vê o clarão e o rastro.
- **Cor do rastro:** a do time de quem atira; sem time, neutra.
- **Impacto:** poeira na terra, na grama e nos blocos, faísca nas demais superfícies. Em jogador ou boneco o rastro para no corpo, sem poeira nem som; peça invisível também não tem. Tiro para o céu vai até o alcance da arma ou para no teto invisível do mapa, sem impacto.
- **Som do impacto:** `ImpactDirt` (terra e blocos) e `ImpactHard` (o resto), em `ReplicatedStorage.Sounds.Impacts`.
- **Ponto atingido:** quem atira vê e ouve na hora o rastro, o impacto e o quique do bloco, no ponto previsto pelo próprio client; os outros veem o ponto calculado pelo server. O server continua decidindo o tiro e o dano: vida do bloco, vermelho, pop, marcador de acerto e número de dano esperam por ele. Tiro recusado pelo server mantém o efeito já mostrado, sem dano. Com o desvio de precisão ligado não há previsão, e todos veem o ponto do server. O clarão de quem atira sai na hora.
- **Distâncias (valores iniciais, em studs):** clarão 150 (da câmera até a boca da arma), rastro 300 (até o ponto mais próximo do trajeto), impacto 150 (até o ponto atingido) e som do impacto 60.

## Construção

- O jogador constrói com o **martelo** (`Hammer`), no slot 6 da barra de itens, gastando terra. O martelo faz só as oito construções abaixo: os jogadores não colocam terra.
- O jogador pode derrubar estruturas inimigas, com tiros ou com a pá.
- Sem o bloco de terra, não dá para tapar túneis e buracos nem fazer degrau de 1 bloco: para subir, só com rampa ou escada. A terra serve apenas para construir.

### Terra

- **Quantidade:** o jogador nasce com 50 de terra a cada respawn, inclusive quem comprou capacidade (com passe, nasce abaixo do máximo, como `50/100`). No Self-revive, volta com a terra que tinha, mesmo acima de 50.
- **Máximo carregado:** 50, mais 50 por passe de capacidade de terra, até 200 (ver Mais capacidade de terra, em Monetização). Valores em `src/shared/BlockPlacementConfig.luau`.
- **Coleta:** só a pá repõe terra, 1 por bloco de terra do mapa quebrado ou por golpe na Caixa de Terra do próprio time (ver Gadgets); tiro não dá terra. Com o estoque cheio, o bloco quebra e não soma. Com o passe de terra em dobro, o bloco e o golpe na caixa dão 2 (ver Pá com terra em dobro, em Monetização); o que passar do máximo se perde.

### Como construir

Valores iniciais, em `src/shared/BlockPlacementConfig.luau`.

- **Fantasma:** com o martelo na mão, há sempre um fantasma, visível só para o dono: na cor normal quando dá para construir e vermelho quando não dá (lugar inválido por qualquer motivo, sem ver o ponto, sem terra ou com o teto de construções cheio). Vermelho, ele mostra o que a mira indica (o encaixe na peça mirada ou o ponto, preso no alcance), e tocar não constrói. Um toque ou clique posiciona uma obra (ver Obra), gastando a terra; segurar não repete. Enquanto se bate em uma obra ou se repara uma peça, o fantasma some e o toque não posiciona outra peça. Com o martelo na mão, não se atira.
- **Ângulo livre:** sem nada por perto, a peça vai para o ponto mirado, virada para o olhar horizontal de quem constrói, em qualquer ângulo, sem botão de girar. A rampa sobe para longe dele.
- **Alcance:** até 10 studs, da cabeça até o ponto. Mirando mais longe, no horizonte ou no céu, o fantasma fica preso no alcance, assentado no chão abaixo. Sem chão ali, fica no ar, na direção da mira. Mirando de lado em uma parede ou face, a peça fica no chão, encostada nela.
- **Intervalo:** 0,25 s entre um toque e outro.
- **Pular** não impede construir.
- **Ao construir:** o martelo dá uma batida no toque e em cada hit. Quando a peça fica pronta, uma fumacinha aparece no pé dela, vista por todos a até 100 studs (valor inicial).
- **Sem terra suficiente:** o martelo continua na mão, o fantasma fica vermelho, e o custo no menu fica vermelho. Um aviso em texto vermelho, `Not enough dirt! Dig dirt blocks with your shovel`, aparece no centro da tela, um pouco acima da mira, quando falta terra (ao sacar o martelo, gastar terra ou trocar de construção) e a cada tentativa de construir. Some em 1,8 s (valor inicial, em `src/shared/NotificationConfig.luau`).
- **Encaixe:** automático. A prioridade é a peça mirada, depois ao lado de uma peça e, sem nenhum dos dois, solta no ponto. Um encaixe já mostrado demora um pouco mais a soltar, para o fantasma não oscilar. Só se encaixa em peça pronta: rampas em sequência, pontes e escadas empilhadas esperam a anterior.
  - **Mirar uma peça igual (parede ou barricada; a `Metal Wall`, a `Window Wall` e a `Door Wall` contam como iguais):** perto de uma ponta (a até 1,5 stud dela, e nunca mais que um quarto da largura em cada ponta), a nova encaixa ao lado dessa ponta, se o olhar estiver a até 30 graus do ângulo da peça; com mais de 30 graus, o ângulo é livre. Mirando o meio ou o topo, a nova vai em cima, com o mesmo ângulo.
  - **Subida:** mirando uma rampa, ou em pé sobre ela olhando para o vazio, com o olhar no sentido da subida (até 30 graus), a nova rampa continua para a frente e para cima.
  - **Ao lado:** com o olhar a até 30 graus do ângulo da peça vizinha, a nova gruda na ponta dela, em linha reta e na mesma base, quando falta até 2 studs para encostar (mirando a ponta de uma peça igual, vale a regra acima). As três paredes, a barricada e o arame se encaixam entre si, mesmo vistos pelo lado contrário; rampa só com rampa virada para o mesmo lado; chão só com chão, em qualquer das quatro bordas e na mesma altura. Com mais de 30 graus, o ângulo é livre, o que permite fechar cantos.
  - **Chão (`Wood Floor`):** o topo fica rente ao topo da peça de onde ele sai, sem degrau. Mirando a face de uma parede, sai no topo dela, para o lado de quem mira; mirando o topo, ou em pé nele, na direção do olhar. Mirando uma rampa, ou em pé nela olhando para o vazio, sai logo depois da borda de cima. Mirando outro chão, ou em pé nele olhando para o vazio, continua na borda da direção do olhar. A borda encaixada em uma parede vai até o eixo dela, e dois chãos se encontram ali.
  - **Parede na borda do chão:** mirando o topo ou a lateral de um chão (não por baixo), ou em pé nele olhando para o vazio, as três paredes se alinham à borda, com o ponto a até 1,5 stud dela e o olhar a até 30 graus do ângulo do chão. O olhar escolhe o ângulo, e o ponto, qual das duas bordas. A parede fica centrada, com o eixo na linha da borda e a base no topo do chão. Barricada e arame não se alinham.
  - **Escada (`Wood Ladder`):** só em uma face vertical, com o ângulo dela, e não o do olhar (ver Escada vertical).
  - **Chão mirado com o lugar ocupado:** o fantasma fica vermelho no encaixe, em vez de ir para um lugar solto logo atrás.
- **Apoio:** basta encostar no chão, na terra, no cenário ou em outra construção pronta (menos o arame). Se o apoio sair, a peça fica flutuando.
- **Terreno irregular:** a peça desce até o ponto mais baixo sob ela e entra até 2 studs no chão, na terra ou na encosta (o arame, até 1). Mais que isso é recusado. A `Door Wall` entra no máximo 0,5 stud: se precisasse de mais para não sobrar no ar, o fantasma fica vermelho.
- **Sobreposição:** a ponta de uma peça entra até 1 stud em outra, inclusive de tipo diferente, o que fecha cantos e encontros em T. Uma peça não atravessa o meio da outra. O arame não se sobrepõe a nada.
- **Onde é permitido construir:** em todo o mapa, até 189 studs de altura e fora de uma margem de 12 studs em volta de cada spawn. Não se ocupa o lugar de um jogador (a rampa pode nascer onde o próprio construtor está, e o chão, com os pés dele até 1 stud abaixo do topo), de uma caixa solta nem do cenário. Não se constrói sobre a bandeira de uma base (ver Captura a Bandeira). Armas no chão não atrapalham.
- **Visão:** quem constrói precisa ver o ponto ou o alto da peça, o que permite construir do outro lado de uma cobertura baixa.
- **Teto no servidor:** 600 construções existentes ao mesmo tempo, contando as obras.
- **Proteção ao nascer:** posicionar e bater não a cancelam.
- **Segurança:** o client envia só a intenção (peça, ponto, ângulo e, se houver, a peça em que quer encaixar). O server calcula a posição final e valida alcance, visão, apoio, ocupação, encaixe, saque, intervalo, terra e teto. Como ele vê quem anda com atraso, no alcance, na visão e na ocupação pelo próprio construtor ele considera o quanto o personagem andou nos últimos 0,3 s, medido por ele, até 6,6 studs (valores iniciais).

### Obra

Valores iniciais, em `src/shared/ConstructionSiteConfig.luau`. Vale para todas as construções.

- **Hits:** a peça posicionada vira uma obra, que fica pronta com 5 hits do martelo, um a cada 0,35 s (cerca de 1,75 s por peça). Os hits são automáticos, sem segurar botão: basta o martelo na mão, a mira na obra e estar perto dela: do ponto mais próximo da obra até a cabeça, até 6 studs na horizontal e 10 na vertical, o que permite concluir peças empilhadas sem subir. Posicionar alcança 10 studs, então de mais longe é preciso se aproximar para bater. Para bater, basta ver a obra ou o ponto mirado ao posicionar. Desviar a mira, afastar-se ou guardar o martelo para os hits, e os já dados continuam contando.
- **Recém-posicionada:** recebe os hits de quem a posicionou, mesmo sem a mira em cima dela, enquanto o olhar ficar a até 15 graus da direção do toque.
- **Quem bate:** o dono e os aliados, e os hits somam. A peça é sempre de quem a posicionou. O ritmo é de cada jogador, o mesmo do reparo, e não acelera ao trocar de obra nem ao alternar com uma peça danificada. Com as duas ao alcance, a obra mirada ou recém-posicionada recebe os hits primeiro (ver Reparo). O inimigo vê a obra, mas não bate nela, não a danifica nem a remove.
- **Até ficar pronta:** é só um desenho transparente. Jogadores, tiros, golpes e granadas passam por ela, e ela não serve de cobertura, apoio nem encaixe, mas o lugar fica reservado: nenhuma outra peça a atravessa. Pronta, vira a construção normal, com a vida cheia, mesmo que o apoio tenha sido cavado (fica flutuando).
- **Progresso:** a cada hit, a obra balança e fica mais opaca, nas cores da peça, para todos. Sobre ela há uma barra sem texto, com um martelo e 5 gomos que enchem a cada hit (vermelhos com o lugar ocupado), indicando que faltam hits. A barra é vista só pelo time que pode bater, tem tamanho fixo na tela, é escondida por paredes e blocos e some a mais de 40 studs da câmera.
- **Lugar ocupado:** com um jogador ou uma caixa solta dentro na hora do quinto hit, ele não conta e a obra fica avermelhada até o lugar liberar, com o martelo tentando de novo. Na rampa e no chão, quem dá o hit pode estar no lugar, como ao posicionar.
- **Prazo:** 20 s sem hit aceito e a obra some, piscando nos últimos 5 s. Toda a terra volta ao dono, mesmo morto; o que passar do máximo carregado se perde, e quem saiu do servidor não recebe.
- **Limite:** não há limite de obras por jogador; vale só o teto de 600 construções do servidor, que conta as obras.
- **Dono que troca de time ou sai:** a obra fica no time original, que pode concluí-la.
- **O que para os hits:** menu de Settings, tela de loadout, escada, saque e morte.
- **Sons:** `HammerHitSound` a cada hit e `ConstructionCompleteSound` na conclusão, em `ReplicatedStorage.Sounds`, no local da obra, ouvidos até 40 studs.
- **Segurança:** o client avisa só em qual obra bate e quando para. O server conta o intervalo e valida martelo, saque, vida, time, alcance, visão e ocupação. Ele não confere se a mira está na obra.

### Reparo

Valores iniciais, em `src/shared/RepairConfig.luau`; o intervalo, o alcance e os sons são os da obra. Vale para todas as construções prontas, inclusive o arame farpado.

- **Hits:** com o martelo na mão, a mira em uma peça danificada do próprio time e perto dela (o alcance é o da obra), o martelo bate sozinho, sem segurar botão. Cada hit, um a cada 0,35 s por jogador, devolve 2% da vida máxima, até o máximo. No arame e na escada vale mirar em qualquer ponto, inclusive nos vãos entre os degraus: enquanto danificada, a escada tem prioridade sobre a peça de trás. Na parede com porta ou janela, mirar pelo vão não conta. Não gasta terra, funciona sem terra, e os hits de vários jogadores somam.
- **Quem repara:** o time gravado na peça. Quem trocou de time não repara as antigas, nem as que construiu.
- **Fantasma e toque:** durante o reparo, o fantasma some e o toque não constrói, como na obra. Voltam quando o reparo para: peça cheia, mira desviada, corrida ou pausa após dano.
- **Pausa após dano:** o reparo de uma peça só volta 2 s depois do último dano nela, de qualquer origem ou time, e para todos. As vizinhas não são afetadas. Na pausa não há hit, martelada nem som, e nada se acumula; com a mira ainda na peça, ele volta sozinho.
- **Corrida:** correndo não se repara. O reparo começa quando a corrida para, e nunca a interrompe nem a impede.
- **O que para o reparo:** menu de Settings, tela de loadout, escada, saque, troca de item e morte. Reparar não cancela a proteção ao nascer.
- **Barra de vida:** contínua, com o martelo ao lado, sobre as peças danificadas, vista só pelo time delas e com o martelo na mão, a até 40 studs da câmera (no máximo as 12 mais próximas). Tem tamanho fixo na tela e é escondida por paredes e blocos. Fica cinza durante a pausa. Continua visível correndo e no gráfico `Low`.
- **Som e animação:** cada hit toca o `HammerHitSound` e dá um tranco leve na peça, para todos os que estão perto. O arame farpado não tem esse tranco no reparo, só no dano. O hit que enche a vida toca o `ConstructionCompleteSound`; a regeneração não toca nada.
- **Recompensa:** nenhuma (sem XP, pontos nem estatísticas), mas conta como atividade para a XP por tempo jogado.
- **Segurança:** o client avisa só qual peça repara e quando para. O server conta o intervalo, valida martelo, saque, vida, time, alcance, visão, pausa e corrida, e decide a cura. Ele não confere se a mira está na peça.

### Construções

Catálogo em `src/shared/ConstructionConfig.luau`, com valores iniciais. Tamanhos em studs: largura x altura x profundidade.

| Construção    | Custo | Tamanho     | Vida          |
| ------------- | ----- | ----------- | ------------- |
| `Metal Wall`  | 5     | 6 x 6 x 0,9 | 450           |
| `Window Wall` | 8     | 6 x 6 x 0,9 | 450           |
| `Door Wall`   | 5     | 6 x 6 x 0,9 | 450           |
| `Wood Ramp`   | 3     | 6 x 6 x 6   | 300           |
| `Wood Floor`  | 2     | 6 x 0,5 x 6 | 300           |
| `Wood Ladder` | 2     | 2 x 6 x 0,5 | 150           |
| `Sandbags`    | 6     | 6 x 3 x 1,5 | 1200          |
| `Barbed Wire` | 3     | 6 x 2 x 3   | 225 (só a pá) |

- **Visual:** simples. A parede é uma chapa ondulada enferrujada, com postes e travessa de madeira; a com janela é igual, com uma moldura de madeira em volta do vão, e a com porta também, com a moldura só nos lados e no alto. A escada é de madeira, reta e fina, com dois trilhos e um degrau por stud. A rampa é uma tábua inclinada de madeira, com ripas, vazada por baixo. O chão é uma tábua lisa, com vigas nas bordas e ripas por baixo. A barricada são saquinhos de areia arredondados, em quatro fiadas desencontradas, apertados uns nos outros, sem fresta e sem nada atrás deles (15 peças; a malha do saco é `ReplicatedStorage.Models.Sandbag`, importada de `assets/models/Sandbag.obj`); o arame farpado é um rolo de anéis redondos no chão, preso em três estacas de madeira, com dois fios esticados entre elas (81 `Part`s, das quais 16 são farpas).

- **Menu:** pequeno, só com o martelo na mão: a anterior, o nome e o custo no meio, a próxima, dando a volta nas pontas. Usa os blocos do placar e do widget de XP (as setas no amarelo escurecido do bloco de nível) e fica logo acima do nome do item equipado, na barra de itens. No teclado, `Q` e `E` (com um prompt de `E` na tela, o `E` é do prompt), com o menu sutil; no toque, ele é destacado e as setas são tocáveis. A escolha vale para a sessão. Começa em `Metal Wall`, na ordem da tabela. No toque, em tela estreita, sai do centro para a esquerda o bastante para não ficar sob o `Crouch`.
- **Dano:** tiros (o mesmo dano em bloco da arma), pá (75 por golpe) e granada (150 por explosão; 600 na barricada). Os dois times danificam qualquer construção. A exceção é o arame farpado, que não leva dano de tiro (ver Arame farpado). A cada tiro ou golpe de pá que não a destrói, a construção dá um tranco curto e firme, bem sutil, sem mudar de tamanho (a textura fica fixa); é só visual e não muda a colisão.
- **Vermelho do dano:** a construção fica avermelhada conforme perde vida, sem chegar a um vermelho forte nem quando está quase destruída, e volta à cor normal conforme é reparada ou regenera. Visto por todos; a barra de vida só aparece para o próprio time, com o martelo na mão (ver Reparo) (`MaxTint` em `src/shared/ConstructionConfig.luau`).
- **Regeneração (valores iniciais):** após 60 s sem tomar dano, a construção recupera 1 de vida por segundo, até o máximo; um novo dano reinicia a espera, e reparar não. Pode somar com o reparo (ver Reparo). É decidida no server. O bloco de terra não regenera.
- **Devolução:** se o dano final for do próprio dono, por pá, tiro ou granada, ele recebe 50% do custo em terra, arredondando para baixo. Se for de um inimigo ou aliado, ninguém recebe nada. A pá não coleta terra ao bater em construção.
- **Parede com janela (`Window Wall`):** o vão tem 1,8 stud de largura por 2 de altura, de 3,5 a 5,5 studs do pé, centrado (valores iniciais). Passam por ele tiros, granadas, fumaça, a visão do Binóculo e as ajudas de mira; jogadores, não. A peça tem uma vida só: qualquer parte atingida conta nela, uma vez por golpe, tiro ou explosão.
- **Parede com porta (`Door Wall`):** o vão tem 3 studs de largura por 5,5 de altura, centrado e aberto até o pé, sem porta nem soleira (valores iniciais). Passam por ele jogadores dos dois times, em pé, tiros, granadas, fumaça, a visão do Binóculo e as ajudas de mira. A peça tem uma vida só, como a parede com janela. Nada é construído dentro do vão.
- **Barricada (`Sandbags`):** cobertura baixa de 6 studs de comprimento, 3 de altura e 1,5 de espessura. Empilha mirando uma barricada com a barricada escolhida (duas dão 6 studs). Leva 80 tiros, 16 golpes de pá ou 2 granadas (600 por explosão; a regeneração começa após 60 s sem dano, então um intervalo maior, ou um reparo entre as duas, exige uma terceira).
- **Limite e estatísticas:** cada construção conta 1 no teto de 600, desde a obra, e 1 em `Structures Built` quando fica pronta, para o dono, se ele ainda estiver no servidor. Construções destruídas não entram nas estatísticas.

### Escada vertical

Valores iniciais, em `src/shared/LadderConfig.luau` e `src/shared/ConstructionConfig.luau`.

- **Onde fica:** encostada em uma face vertical de parede, barricada, borda do chão de madeira, terra ou cenário. Não aceita rampa, arame, pontas das paredes nem os muros do limite do mapa. Sem face válida na mira, o fantasma fica vermelho.
- **Posição:** em parede e barricada, na mesma base delas; na borda do chão, com o topo rente ao dele; em terra e cenário, com o pé no chão, se ele estiver até 6 studs abaixo do ponto, ou na altura mirada. Mirando outra escada, vai em cima dela; mirando a face atrás ou acima de uma, continua dela, sem vão. Em parede com porta ou janela, fica na lateral, sem fechar a passagem.
- **Subir:** só na escada pronta (ver Obra). Jogadores dos dois times sobem andando contra ela e descem andando para trás, com o teclado ou o analógico, a cerca de 8 studs por segundo. No alto, continuar andando leva para cima da estrutura; para descer por ela, anda-se para trás na borda, de frente para a escada. Parado, fica no lugar. Pular solta, e por 0,35 s não se agarra de novo.
- **Item na mão:** na escada, o item (arma, pá, martelo, gadget, arremessável ou nenhum) continua na mão e visível, na 1ª pessoa e no personagem visto pelos outros, sem novo saque ao sair. Não se atira, mira, dá zoom, gira os canos, recarrega, cava, constrói, usa gadget, arremessa, troca de item nem pega arma do chão: os botões `Fire`, `Reload`, `Aim` e os do Binóculo, o fantasma e o menu do martelo, o contorno da pá, a linha do arremessável e as ajudas de mira somem, e o que estava em andamento (gatilho, golpe segurado, obra, mira, zoom e recarga) para. A recarga de pente vazio recomeça ao sair, e a última unidade de um arremessável, jogada já na escada, dá lugar à primária. Os prompts da bandeira e da Caixa de Shields funcionam, e o portador da bandeira sobe normalmente. O bloqueio vale assim que o server reconhece a subida (junto à escada, sem apoio nos pés e quase sem subir nem cair por mais de 0,15 s, valor inicial).
- **Movimento:** na escada não se corre, inclina nem deita, e quem está deitado não sobe.
- **Combate:** quem sobe continua vulnerável. Os tiros passam entre os degraus: só trilhos e degraus param a bala. Se a escada for destruída, quem está nela cai.
- **Segurança:** o server encontra a face e calcula a posição por conta própria, e decide quem está na escada e o bloqueio das ações.

### Arame farpado

Valores iniciais, em `src/shared/BarbedWireConfig.luau` e `src/shared/ConstructionConfig.luau`.

- **Peça:** rolo de 6 studs de comprimento, 2 de altura e 3 de espessura, com estacas de madeira que passam um pouco dele. Segue as regras de construir, com qualquer ângulo, e se encaixa pela ponta. Não colide. Pode ser colocado em qualquer apoio válido (chão, terra, cenário ou construção); nada é construído no volume dele, ele não se sobrepõe a nada, não serve de apoio e fica flutuando se o apoio sair.
- **Destruição:** a pá, em 3 golpes, dos dois times, ou uma granada inimiga, de uma vez (a do próprio time não o afeta). Danificado, o time dele o repara com o martelo, mirando em qualquer ponto do rolo (ver Reparo). A bala atravessa o arame, sem dano, impacto, som, tranco nem vermelho, e acerta o que estiver atrás.
- **Pá:** a área de acerto é o volume do rolo, e um golpe que alcança o arame antes do corpo acerta o arame. O arame não faz o server recusar um golpe no corpo de um inimigo que está dentro dele.
- **Efeito:** só depois de pronto (ver Obra). Vale para os inimigos do time em que o arame foi construído; o dono e o time dele passam sem dano e sem lentidão. Com qualquer parte do corpo dentro do rolo, o inimigo toma 8 de dano a cada 0,5 s e anda a 8, inclusive parado (vale a velocidade mais lenta: agachado continua 6), e a corrida para e não recomeça. Ao sair, volta ao normal. Pular por cima sem encostar não causa nada, e o pulo não é bloqueado. Arames sobrepostos não somam, e sair e entrar de novo não acelera o dano.
- **Dano:** o escudo absorve primeiro, e o dano conta para a regeneração de vida e a pausa da Caixa médica. A proteção ao nascer barra o dano, mas não a lentidão. Bonecos de teste inimigos também tomam dano, sem contar estatísticas.
- **Retorno:** a vítima tem a vinheta e o som de dano, sem arco de direção. O dono não vê marcador de acerto nem número de dano.
- **Morte:** conta para o dono, com `Barbed Wire` no killfeed, kill, +50 pontos, `+50` na tela e caveira, sem som de eliminação, e a câmera de morte fica parada, sem destacar ninguém. A assistência segue a regra normal, e o dano do arame conta como dano do dono.
- **Dono que troca de time ou sai:** o arame fica no mapa, no time original, e passa a valer contra o ex-dono. Se o dono saiu do servidor, ou se trocou de time e a vítima é ele mesmo ou um colega atual dele, ninguém ganha a kill; só a morte conta.
- **Segurança:** contato, dano, lentidão e kill são decididos só no server.

## Gadgets

- O jogador leva no máximo um gadget, escolhido no loadout. Os gadgets são liberados pelo nível, sem compra com moedas: a Caixa de Terra no 1, o Binóculo no 2, a Caixa médica no 5 e a Caixa de Shields no 8 (ver Desbloqueio por nível, em Loadout). O slot de gadget substitui o antigo slot de construção grande.
- **Uso:** item na mão, no slot 4; um toque ou clique usa (o Binóculo é segurado, ver abaixo), e os outros jogadores veem o item. Usar interrompe a corrida e não cancela a proteção ao nascer. Com ele na mão há só o ponto central, sem tiro nem recarga de arma. O menu de Settings e a tela de loadout bloqueiam o uso e a tecla `4`.
- **Recarga:** nas caixas (o Binóculo não tem recarga e não some da mão), só por tempo, própria de cada gadget, sem limite de usos, decidida pelo server. Durante ela o item some da mão, o slot mostra o tempo restante e o gadget, depois de guardado, não pode ser sacado: toque, clique ou tecla `4` mostram o aviso `<nome> is recharging (<tempo>s)`, no mesmo lugar e estilo do aviso de falta de terra, e o scroll pula o slot sem aviso. Continua contando após morte, reset, troca de time ou de loadout e ao sair e voltar ao mesmo servidor; em outro servidor começa zerada. A recarga também zera no fim da partida, inclusive a de quem saiu do servidor (ver Partida e intervalo). Trocar de gadget não zera nem transfere a recarga. Valores em `src/shared/GadgetConfig.luau`.
- **Binóculo (`Binoculars`):** gadget para marcar inimigos para o time. Não é usado com um toque, não tem recarga e é segurado com as duas mãos. Valores iniciais em `src/shared/BinocularsConfig.luau`.
- **Zoom do Binóculo:** o item é sacado sem zoom. O botão direito (no toque, o botão `Zoom`, no lugar do `Aim`) liga e desliga, com uma animação curta de aproximação: campo de visão 20, moldura de binóculo, a sensibilidade de `Aim Speed` e a velocidade de andar normal. Correr com o `Shift` é permitido e tira o zoom até a corrida parar; o analógico não corre com o zoom. Guardar o item ou morrer o desliga. Abrir um menu que bloqueia ações o tira enquanto estiver aberto; fechado o menu, com o item na mão, ele volta. Sem zoom não se marca.
- **Segurar para marcar:** só com o zoom. Segurar o `Fire` (toque) ou o botão esquerdo (mouse) enche em 1 s uma barra branca de 80x8 px, 30 px abaixo do centro, que só aparece com progresso. Ela enche enquanto o botão é segurado, com ou sem inimigo na mira, e mover a câmera ou trocar de alvo não a zera. Cheia, marca quem estiver na mira naquele momento (ninguém, se não houver), zera e, com o botão ainda pressionado, volta a encher. Soltar, tirar o zoom, correr, guardar, morrer ou abrir um menu esvazia a barra depressa (0,15 s, só visual) e o aperto seguinte começa do zero. Não enche durante o saque. Segurar interrompe a corrida e não cancela a proteção ao nascer.
- **Alvo:** ao encher a barra, até 2 inimigos vivos e à vista mais perto do centro (valor inicial), com até 6 graus de folga em volta do corpo, a até 900 studs (o mapa inteiro). Parede, bloco, construção, cenário e fumaça tampam; personagens, caixas e arame farpado não. Nunca um aliado. Os ainda não marcados têm prioridade sobre os já marcados. Inimigo sob proteção ao nascer e bonecos de teste inimigos podem ser marcados. Cada marcado dá a recompensa abaixo.
- **Marca:** losango sobre a cabeça, na cor forte do time do inimigo, um pouco maior que o dos aliados e de tamanho fixo na tela, visto pelo time de quem marcou através de paredes e fumaça, até 900 studs, por 5 s. Cada time tem uma marca por inimigo, e marcar de novo renova o tempo. Some se o alvo morrer ou trocar de time; continua se quem marcou morrer, trocar de time ou sair. O marcado não percebe.
- **Recompensa da marca:** 15 pontos no Scoreboard e 15 de XP. A mesma dupla só pontua de novo 1 minuto depois da última vez que pontuou, mesmo após morte, troca de time ou reconexão no mesmo servidor; a marca acontece normalmente. Não conta como assistência nem nas estatísticas. Boneco de teste dá só XP, com a mesma espera. Um bot dá os 15 pontos e 7 de XP, também com a mesma espera (ver Bots).
- **Validação da marca:** o server mede o tempo, escolhe os alvos a partir da cabeça do personagem e decide a marca; o client só envia o aperto e a direção da mira. Ao soltar, até 0,1 s antes de completar ainda vale. O zoom é visual e só o client o exige.
- **Caixa médica (primeiro gadget):** como no BF3, o jogador a solta no chão e ela cura aos poucos o dono e os aliados próximos. Valores em `src/shared/MedKitConfig.luau` (iniciais) e a recarga em `src/shared/GadgetConfig.luau`.
- **Soltar:** um toque ou clique solta a caixa logo à frente, a 4 studs, sempre em pé, sem atravessar parede. Sem chão, ela cai até o próximo apoio, inclusive quando cavam embaixo dela; se não houver apoio, some. Não se constrói no lugar dela. O visual é o de `src/shared/Models/MedKit.model.json`, com `+` branco (nunca uma cruz vermelha, que é um emblema protegido).
- **Limite e duração:** uma caixa por jogador, de qualquer tipo; a nova substitui a anterior, mesmo que seja a Caixa de Shields, e cada gadget mantém a própria recarga. Ela fica no mapa por até 3 minutos (valor inicial): some antes se for destruída ou se o dono soltar outra, trocar de time ou sair do servidor; ao fim do tempo, some sem som. A recarga não muda. A morte do dono, inclusive por queda do mapa, não a remove, e ela continua curando o time. A recarga é de 90 s e não zera quando a caixa some ou é destruída.
- **Tempo na tela:** um anel pequeno em gomos no centro da caixa esvazia até ela sumir e muda de cor por inteiro (verde, amarelo na metade e vermelho no fim), visto pelos dois times só de perto (até 12 studs da câmera, valor inicial) e escondido por paredes e blocos. Vale para todas as caixas; os valores estão em `src/shared/DeployableBoxConfig.luau`.
- **Colisão:** a caixa ocupa o próprio volume e não entra em paredes, rampas, blocos nem cenário; sem espaço à frente, fica mais perto de quem a solta. Numa rampa, assenta em pé no ponto mais alto sob ela.
- **Área de cura:** esfera de raio 17,5 (valor inicial) centrada na base da caixa, que atravessa paredes e andares, em verde bem clarinho, com sinais de `+` subindo suavemente. Só o time do dono, inclusive ele, a vê.
- **Cura:** 3 de vida por segundo para o dono e os aliados dentro da área, inclusive bots, até a vida máxima. Começa ao entrar; tomar dano a pausa por 2 s. Substitui a regeneração natural enquanto se está na área, e áreas sobrepostas não somam. A cada cura de fato, o curado vê um brilho verde clarinho na parte inferior da tela.
- **Destruição:** 5 tiros ou golpes de pá de inimigos, somados, ou uma explosão de granada inimiga sem cobertura, de uma vez. O dono e os aliados não causam dano. A caixa para as balas de todos, sem marcador de acerto nem número de dano. Golpear a caixa inimiga com a pá cancela a proteção ao nascer de quem golpeia. Uma barra de vida sobre ela, de tamanho fixo na tela, é vista pelos dois times, escondida por paredes e blocos, e some a mais de 125 studs da câmera.
- **Sons:** soltar a caixa toca `ReplicatedStorage.Sounds.DeployEquipmentSound` no local dela, ouvido só por quem está perto (até 40 studs, valor inicial). Quem é curado ouve o `HealSound`, só ele; o som toca junto com cada cura, recomeçando do início, sem se sobrepor. Quando inimigos destroem a caixa, o `CrackSound` toca no local dela, ouvido só por quem está perto (até 40 studs, valor inicial); substituir a caixa, trocar de time, sair ou cair do mapa não o toca.
- **Caixa de Shields (`Shield Box`, segundo gadget):** segue as regras de soltar, colisão, limite, duração, destruição e sons de soltar e destruir da Caixa médica, sem área e sem cura. Além de quando inimigos a destroem, o `CrackSound` toca quando o estoque zera. A recarga dela é de 90 s (valor inicial). Pode ser solta e usada em qualquer lugar do mapa, não só perto da base. Visual de `src/shared/Models/ShieldBox.model.json`: o mesmo estilo e tamanho, em azul e com um escudo. Valores em `src/shared/ShieldBoxConfig.luau` (iniciais), o que as caixas têm em comum em `src/shared/DeployableBoxConfig.luau` e a recarga em `src/shared/GadgetConfig.luau`.
- **Estoque:** 9. Cada uso aceito gasta 1 e enche uma barrinha do escudo (1/3 do máximo), até o máximo; no 0, a caixa é destruída.
- **Uso da caixa:** só o dono e os aliados veem o prompt e o ícone e conseguem usar. `E` no teclado ou toque, segurando 1 s, a até 8 studs, com o estoque restante no texto; cada aperto vale um uso, o server limita os usos seguidos, valida time, distância, visão e estoque. Com o escudo cheio, o prompt some. Usar não interrompe a corrida nem a mira e não cancela a proteção ao nascer. O menu de Settings e a tela de loadout bloqueiam o prompt.
- **Uso com o martelo:** com o prompt na tela, `E` não troca a construção; ao usar o prompt, o jogador saca a arma primária. Longe da caixa, `E` funciona como sempre. A regra vale para todo prompt de `E`, inclusive o de arma no chão e o da bandeira, e `Q` continua trocando.
- **Caixa e arma no chão:** com as duas ao alcance, aparece só o prompt da mais próxima. O prompt da bandeira tem prioridade sobre os dois.
- **Ícone da caixa:** um escudo pequeno sobre ela, só para o time do dono, escondido por paredes e blocos. Tem tamanho fixo na tela, sem crescer nem encolher com a distância, e some a mais de 125 studs da câmera.
- **Caixa de Terra (`Dirt Box`, terceiro gadget):** terra portátil, para o time reabastecer. Segue as regras de soltar, colisão, limite, duração, destruição, remoção e sons de soltar e destruir das outras caixas; a recarga é de 120 s. Visual de `src/shared/Models/DirtBox.model.json`: do mesmo tamanho, marrom, com terra no topo. Valores em `src/shared/DirtBoxConfig.luau` (iniciais).
- **Terra da caixa:** estoque de 200, da caixa e não do jogador (os aliados dividem; cada caixa nova começa cheia). Cada golpe de pá aceito do dono ou de um aliado dá 1 de terra (2 com o passe de terra em dobro), até o máximo carregado, e gasta 1 do estoque; no 0, a caixa é destruída, com o `CrackSound`. Com o jogador cheio, os efeitos são os mesmos e a caixa não gasta. O golpe segue o alcance, a cadência, o saque e a interrupção de corrida da pá, não conta nas estatísticas e não cancela a proteção ao nascer. Tiros do dono e dos aliados param na caixa, sem dano e sem terra. O golpe de inimigo causa dano, como nas outras caixas, e não dá terra. O server valida time, alcance, visão, cadência e estoque. O estoque restante aparece sobre a caixa (ex.: `200/200`), junto do cubo, só para o time do dono.
- **Efeitos da Caixa de Terra:** a caixa balança com mola só na tela de quem bate, na hora; com o golpe aceito, mesmo com o jogador cheio, saem pedacinhos de terra (vistos por todos a até 100 studs da câmera, valor inicial; somem no gráfico `Low`) e toca o som de terra de `ReplicatedStorage.Sounds.Dirt` (ouvido por quem está perto, até 60 studs). A caixa inimiga não ganha contorno, não balança e não dá terra. Com a pá ao alcance, a caixa ganha contorno, só para o time do dono. Um cubo de terra pequeno flutua sobre ela, só para o time do dono, de tamanho fixo na tela, escondido por paredes e blocos. O cubo, o estoque e a barra de vida da Caixa de Terra somem a mais de 50 studs da câmera (a barra, para os dois times).
- **Gadgets futuros:** outros serão adicionados depois, como uma torreta.
- **XP de apoio ao dono:** +1 de XP a cada cura que devolve vida a um aliado e +5 de XP a cada escudo que um aliado pega (ver XP e nível)
- **Se o inimigo pode destruir os próximos gadgets, com que vida e dano:** A definir
- **Regeneração de vida padrão do Roblox:** desativada (ver Vida)

## Arremessáveis

O jogador leva um só tipo de arremessável, escolhido no loadout, no slot 5. Existem a granada (`Grenade`), liberada desde o início e já marcada, e a fumaça (`Smoke`), liberada no nível 5 (ver Desbloqueio por nível). A incendiária fica para depois. Valores iniciais, em `src/shared/ThrowableConfig.luau`. As unidades, o arremesso, o voo, a linha e o dono valem para as duas; dano, mundo, eliminação, retorno e efeitos abaixo são só da granada (a fumaça está em Fumaça).

- **Unidades:** 2 por nascimento, repostas só ao renascer. Sem unidades, o slot fica apagado com `0`, o scroll o pula e tocar nele ou na tecla `5` mostra `You're out of grenades`.
- **Arremesso:** toque ou clique, com saque de 0,25 s e 1 s entre arremessos. Depois de arremessar, volta ao item anterior. Interrompe a corrida e a mira e cancela a própria proteção ao nascer. Os menus que bloqueiam o gadget bloqueiam a granada.
- **Voo:** em arco, com quique, alcance de cerca de 60 studs; explode 1,5 s após o arremesso. Quica em cenário, blocos, construções e caixas e atravessa personagens e arame farpado.
- **Linha:** pontilhada, sempre que a granada está na mão, até o primeiro impacto. Só o dono a vê.
- **Dano em personagens:** 100 até 5,5 studs do centro, caindo em linha reta até 30 aos 19,3 studs. Cobertura que tape o corpo todo (bloco, construção ou cenário) anula o dano; caixas, personagens e arame não protegem. Aliados não sofrem dano; o dono sofre dano total. O escudo absorve primeiro e a proteção ao nascer barra o dano.
- **Mundo:** blocos de terra com o centro a até 8,3 studs quebram, sem dar terra. Construções dos dois times levam 150 nos 19,3 studs (a barricada, 600), mesmo atrás de cobertura, e destruir a própria devolve 50% do custo. Caixas inimigas sem cobertura e arame inimigo são destruídos de uma vez; os do próprio time ficam intactos.
- **Eliminação:** `Grenade` no killfeed, +50 pontos, assistência normal, sem headshot, conta nas estatísticas por arma, e a câmera de morte destaca quem arremessou. Morrer pela própria granada conta só a morte.
- **Retorno:** número de dano por alvo, um só marcador e som de acerto por explosão, e o arco de dano aponta para a explosão.
- **Dono:** se morrer com a granada no ar, ela explode e a kill conta; se trocar de time, ela segue valendo pelo time do arremesso (quem virou aliado dele não dá kill); se sair do servidor, ela some.
- **Efeitos:** explosão em blocos, vista por todos, com o som `ReplicatedStorage.Sounds.ExplosionSound`, sem tremor de câmera. No gráfico `Low` saem a fumaça e os pedacinhos; o clarão e a linha continuam.

### Fumaça

Valores iniciais, em `src/shared/SmokeConfig.luau`.

- **Abertura:** mesmo arremesso da granada; abre 1,5 s depois, sem explosão nem som, no ponto decidido pelo server, para todos.
- **Nuvem:** irregular, com cerca de 17,9 studs de raio, na cor do time de quem arremessou, por 30 s. No máximo 12 no servidor; ao passar, a mais antiga sai. Balas, pá e jogadores a atravessam, ela não causa dano e não é recortada por paredes.
- **Visual:** fumaça volumosa e macia, como uma nuvem real, sem partículas (o Roblox as reduz nos gráficos baixos): gomos opacos cobertos por texturas de fumaça, na cor do time, mais escura embaixo e mais clara no alto, com fiapos na borda, revolvendo devagar. Abre se expandindo e, nos últimos 2,5 s, os gomos sobem, encolhem e se esvaem. A cobertura é a mesma no `Low`, no `High` e em qualquer aparelho.
- **Câmera dentro:** a tela fica quase toda coberta na cor do time, só com o HUD por cima, inclusive na câmera de morte. Some tudo do mundo, inclusive o losango dos aliados e o highlight do eliminador.
- **Câmera fora, olhando através:** somem o número de dano, o contorno dos aliados e os ícones, a barra e o anel das caixas; o losango dos aliados e o highlight do eliminador continuam. Marcador e som de acerto não mudam.
- **Dono:** depois de aberta, a nuvem continua se ele morrer, trocar de time ou sair, com a cor do time do arremesso. Se morrer ou trocar de time com a fumaça no ar, ela abre; se sair do servidor, ela some.

## Terreno e escavação

- Cavar usa blocos removíveis, apenas na terra do mapa.
- A pá e os tiros causam dano em estruturas, terreno e blocos (apenas nas áreas permitidas). O tiro dos bots não danifica a terra.
- **Áreas escaváveis:** no Trenches, o monte central inteiro, inclusive por túneis, e as paredes das trincheiras; no Canyon, as duas encostas; no Forest, os três morros. O chão não é cavável, então os túneis vão no máximo até `Y = 0`.
- **Terra do mapa:** para o jogador, se comporta como blocos de 3 studs: pá, tiro e granada afetam só os blocos atingidos, e o contorno da pá marca só o bloco mirado. O que ainda não foi atingido conta como terra para apoio e construção. Bloco sem apoio continua flutuando, e a pá dá 1 de terra por bloco (2 com o passe de terra em dobro).
- **Blocos (versão inicial):** um único tipo, de terra, de 3x3x3 studs, com 75 de vida. São Parts, sem usar o Roblox Terrain. A terra não projeta sombra, para o jogo ficar mais leve.
- **Como quebrar:** 1 golpe de pá ou 5 tiros (15 por acerto, sem bônus de cabeça). Os dois times quebram qualquer bloco, e acertar um bloco não mostra o marcador de acerto.
- **Reação ao tiro:** a cada tiro que não quebra, o bloco quica para baixo e volta, no estilo desenho animado e infantil, sem mudar de tamanho (a textura fica fixa), e fica mais vermelho conforme perde vida; o vermelho final é moderado. O golpe de pá não tem quique nem vermelho.
- **Quebra (pop):** em toda quebra, por pá ou tiro, o bloco some na hora para o jogo, o visual dele encolhe e pedacinhos de terra voam. Todos veem. Na explosão de uma granada, todos os blocos atingidos somem na hora, mas só 12 encolhem e 6 soltam pedacinhos (valores iniciais, em `src/shared/BlockConfig.luau`).
- **Som da pá:** quebrar terra com a pá toca um som no local do bloco, sorteado entre os de `ReplicatedStorage.Sounds.Dirt` (pode repetir em sequência), ouvido só por quem está perto. A quebra por tiro não tem esse som.
- **Som do golpe:** todo golpe de pá toca `ReplicatedStorage.Sounds.ShovelSound`, mesmo sem acertar nada, ouvido só por quem está perto (até 40 studs, valor inicial).
- **Restauração dos blocos:** bloco quebrado da terra do mapa só volta no fim da partida, quando ela volta inteira, ou quando o servidor reinicia. Não há restauração periódica durante a partida. As construções são removidas (ver Partida e intervalo).

## Mapa

Há três mapas, **Trenches**, **Canyon** (Desfiladeiro) e **Forest** (Floresta), escolhidos como em Partida e intervalo. Área jogável, limites, chão, bases, bandeiras, blocos e regras são os mesmos em todos; mudam a terra cavável, a cobertura fixa (o Canyon não tem), a decoração e os laguinhos, que só o Forest tem. Os dois lados de cada mapa são iguais, girados 180 graus.

### Comum aos mapas

- **Tamanho:** área jogável de 300 studs de largura (X) por 798 de comprimento (Z), centrada na origem, com chão plano de grama em `Y = 0`. Uma linha no chão marca o limite, e a grama continua além dele.
- **Limites:** um muro de terra escura de 200 studs (a altura máxima do jogo), liso, no mesmo material dos blocos de terra, com pilares e acabamento em tons de marrom mais fechados, nos quatro lados, sem projetar sombra, e um teto invisível a 200. O muro não é cavável. O tiro no muro mostra poeira e som de terra; no teto, para sem impacto nem som. Os dois fazem a granada e a fumaça quicarem. A construção para em 189, para ninguém pular por cima.
- **Chão:** não é cavável. Dá para construir nele inteiro, fora da margem dos spawns, inclusive sobre os pisos das bases, as linhas e a decoração rasteira.
- **Bases:** uma por time (azul em -Z, red em +Z). No fundo, a área de spawn: uma faixa de chão de terra, não cavável, com 20 studs de comprimento e os 300 de largura, coberta por dez spawns invisíveis virados para o centro (o jogador nasce olhando para ele). À frente, a 67,5 studs de cada ponta, a bandeira sobre um pedestal pequeno (2,8 studs de lado e 1,2 de altura, com um friso na cor do time) (ver Captura a Bandeira). Não há piso na cor do time.
- **Cores dos times no cenário:** quatro estandartes no muro do fundo e, no Trenches, a faixa da torre quebrada. Não há mastros nem bandeirolas pelo mapa, para não confundir com a bandeira do modo.
- **Outras proteções das bases e da área da bandeira:** A definir

### Trenches

- **Layout:** mapa de trincheiras, com um monte baixo de terra no centro separando os times.
- **Relevo:** morrinhos suaves de grama, de até cerca de 2 studs, espalhados pelos campos, que se sobem andando e não são cavados. Não há buracos abaixo de `Y = 0`, e dá para construir sobre eles, com a peça um pouco enterrada.
- **Caminhos:** trilhas com textura de terra, só visuais e não cavadas, ligam as bases ao monte e passam pelas passagens das trincheiras e pelas laterais.
- **Monte central:** terra cavável em degraus de 1 bloco (dá para subir pulando), com 48 studs de altura, cerca de 246 de largura por 156 de comprimento, bordas irregulares e um vale no meio. Não tem túnel pronto. Sobram cerca de 27 studs livres de cada lado, para passar por fora.
- **Trincheiras:** três linhas de cada lado, a 84, 171 e 252 studs do centro, de um muro ao outro, feitas de terra cavável. A parede voltada para o centro tem 6 studs, com vãos de 3 studs para atirar por cima; a de trás tem 3 studs e dá para pular. Entre as duas há um corredor de 9 studs. Cada parede tem passagens de 12 studs, desencontradas.
- **Cobertura fixa (indestrutível):** pilhas de sacos de areia e ruínas de tijolo nos campos entre as linhas, e uma torre quebrada de cada lado, com faixa na cor do time, como ponto de referência.

### Canyon (Desfiladeiro)

- **Encostas:** duas, de terra cavável, uma junto a cada muro lateral, com 45 studs de altura. A face voltada para o campo é um paredão reto, sem degraus; só as pontas voltadas para as bases descem em degraus de 1 bloco (dá para subir pulando). Sem túnel pronto. Como valores iniciais: de 99 a 108 studs de largura (borda irregular), topo plano e comprimento até `Z = ±321` na base.
- **Campo central:** aberto, com cerca de 85 a 100 studs de largura, sem cobertura fixa nem estruturas entre as bases: só os jogadores constroem. Há apenas tufos e flores, só visuais.

### Forest (Floresta)

Valores iniciais.

- **Morros:** três, de terra cavável, em degraus de 1 bloco (dá para subir pulando) e sem túnel pronto: um no centro, com 42 studs de altura e 138 de largura por 192 de comprimento, e um de cada lado, com 33 de altura e 126 por 144, encostados para laterais opostas. Entre eles ficam corredores de floresta.
- **Árvores:** 44, carvalhos e pinheiros, fora dos morros, dos laguinhos e da área da bandeira. O tronco é cobertura indestrutível: para tiros e bloqueia a passagem. Jogadores, tiros e granadas atravessam a copa, que fica acima da cabeça.
- **Laguinhos:** quatro, pequenos e com 1,2 stud de profundidade, com margem inclinada de areia. Com os pés na água, o jogador anda a 10 e a corrida para e não recomeça, sem dano (vale a velocidade mais lenta: agachado continua 6). Pular não escapa da lentidão: ela vale também no ar sobre a água e só acaba ao sair do laguinho ou ficar em cima de algo acima dela. Quem está na margem ou sobre uma construção não é afetado. Tiros atravessam a água, e dá para construir dentro dela. É decidido no server (valores em `src/shared/WaterConfig.luau`).

### Montagem no place

- **Onde fica:** o Trenches está direto no `Workspace`; os demais em `ServerStorage.Maps.<Id>`. Cada mapa tem um `Folder` `Map` e um `Model` `DirtMound`.
- **`DirtMound`:** `ModelStreamingMode = Persistent`, só com faixas (`Part` ancorada, sem rotação, de 1 bloco de altura, alinhada à grade de 3 studs, tag `DirtMoundStrip`), até 48 studs de altura (volume em `src/shared/BlockConfig.luau`). O server divide em blocos onde são atingidas.
- **`Map`:** chão, limites, muros e teto, os `SpawnLocation` dos dois times, um `FlagMarker` por time (tag de mesmo nome, atributo `Team` = `Blue` ou `Red`), cobertura (`Cover`, que pode ficar vazio), estandartes e pedestais (`TeamDecor`), decoração e, se houver, água (`Part` sem colisão e sem rotação inclinada, com a tag `Water`; o topo dela é a superfície). `Cover`, `TeamDecor`, muros e teto em modelos `Persistent`.
- **Mapa novo:** montar em `ServerStorage.Maps.<Id>` e acrescentar `Id` e `Name` em `src/shared/MapConfig.luau` e as faixas dos bots em `src/shared/BotNavigationConfig.luau` (sem elas, eles ficam parados na base, com aviso no console). Um mapa incompleto é ignorado, com aviso no console. A área jogável e o volume de terra máximo são os mesmos para todos.

## Controles e interface

- **Barra do Roblox:** todas as telas do jogo usam a tela inteira, inclusive a faixa da barra do topo, e respeitam só o recorte do aparelho (notch). Os botões de Settings, do loadout e do Scoreboard ficam acima das janelas (ver Botões de menu).
- **Botões de menu (Settings, loadout e Scoreboard):** no toque, celular ou tablet, ficam pequenos e discretos em uma coluna no meio da borda esquerda, dentro do recorte do aparelho: desenho de 36 px no fator 1 (acompanha o fator da interface), área de toque de pelo menos 44 px, fundo preto a 0,65 de transparência e sem borda. Tocar neles não move o personagem. Com a tela de loadout ou o Scoreboard abertos, vão para a barra do topo, no visual de janela; com o Settings aberto, inclusive por cima da tela de loadout, fica apenas o botão dele, no topo. Fora do toque, o que aparece fica na barra do topo. Valores iniciais em `src/shared/UiConfig.luau`.
- **Escala da interface:** em telas acima de 1280x720 (valor inicial, em `src/shared/ScreenScaleConfig.luau`), o HUD e os botões de toque crescem com a tela, pelo fator `max(1, min(largura / 1280, altura / 720))`, sem teto. No celular por toque (menor lado até 500), o fator é `altura / 500`, entre 0,7 e 1 (valores iniciais), e o HUD e os botões de toque encolhem; nenhum alvo de toque (botões, slots da barra, setas do martelo e botões da tela de morte) fica abaixo de 44 px. Nos demais casos, o tamanho não muda. As medidas em pixels deste documento valem com o fator 1. O placar e o `LEVEL UP!` usam o maior entre a escala própria e esse fator, menos no celular por toque, em que seguem o fator. O analógico e o pulo do Roblox não mudam de tamanho; os botões não os cobrem, e no celular a distância até o pulo se mantém. A barra de itens tem fator próprio em tela de celular (ver Barra de itens). Com o fator acima de 1, os botões de toque se deslocam juntos para a esquerda do pulo, porque maiores não cabem embaixo dele. Janelas, telas e ícones no mundo não seguem o fator.
- **Controles no Mobile:** A definir
- **Botões na tela (`Fire`, `Reload`, `Aim`, `Crouch`, `View`, `Lean`):** aparecem só em quem joga por toque. Com mouse e teclado ficam escondidos (clique, `R`, botão direito, `Shift`, `C`, `V`, `Q` e `E`); a mira continua.
- **Ajudas de mira:** no toque, há aim assist e tiro automático (ver Ajudas de mira no toque, em Combate).
- **Visual dos botões de toque:** ícones desenhados por código no lugar do texto: `Fire`, uma bala; `Aim`, uma mira circular; `Reload`, uma seta em círculo; `Crouch`, um boneco agachado; `Lean`, um boneco inclinado, um para cada lado; `Zoom`, uma lupa. `View` mostra texto. Ligado, o botão inverte as cores. Tamanhos (px, no fator 1): `Fire` 80; `Aim`, `Zoom` e `View` 60; `Reload`, `Crouch` e `Lean` 50; no celular eles encolhem pelo fator da interface, sem passar de 44 px. Valores iniciais em `src/shared/TouchButtonConfig.luau`.
- **Dicas de teclas:** só com mouse e teclado, no canto inferior direito, uma por linha e alinhadas à direita, de cima para baixo do texto mais curto para o mais longo: `[T] Loadout`, `[Y] Settings`, `[Shift] Sprint` e `[Tab] Scoreboard`, em branco com contorno escuro, sem fundo e sem capturar cliques. Nenhuma aparece na tela de loadout (inclusive antes do primeiro spawn) nem com o Settings aberto; `Sprint` some também com o jogador morto. No topo da lista ficam `[C] Crouch` e `[Q/E] Lean`, com as mesmas regras do `Sprint`. Valores em `src/shared/KeyHintsConfig.luau`.
- **Mira com as armas (visual provisório):** quatro tracinhos brancos com contorno escuro, sem ponto central, que se afastam conforme o desvio do tiro cresce e fecham quando ele volta. O vão, do centro até cada tracinho, é de 5 px (valor inicial) mais o raio do desvio na tela, para a abertura ser visível também no celular. Somem ao mirar pela arma (menos no zoom da Minigun) e correndo. Cada tiro dá ainda um coice nos tracinhos, que abrem cerca de 6 px na hora e voltam; é só visual e não muda a precisão. **Por enquanto o desvio está desligado** (`Spread.IsEnabled`): os tracinhos têm tamanho fixo, sem coice, e todo tiro vai no centro, o que suspende as regras de precisão deste documento.
- **Pente na mira:** só aparece quando as balas estão acabando (40% do pente ou menos, valor inicial: 12 no rifle e na AK47, 4 na pistola) e fica fixo enquanto o pente da arma na mão estiver baixo, atirando ou não. Some durante a recarga, quando o pente enche, ao trocar para um item sem pente baixo, correndo e com o jogador morto. É uma barra de progresso vertical, fina e pequena, à direita da mira, afastada dela, que esvazia de cima para baixo. Amarela, e vermelha com um quinto do pente ou menos. Continua ao mirar pela arma e some correndo. Valores em `src/shared/CombatHudConfig.luau`.
- **Marcador de acerto:** quatro traços diagonais, abertos no centro, com o som do acerto (ver Sons de acerto). Os traços aparecem a 24 px do centro, fecham rápido até 9 px, sem mudar de tamanho durante a animação, e somem em 0,15 s (valores iniciais). É branco no corpo, amarelo-dourado na cabeça, azul (o mesmo do ícone de escudo) quando o acerto pega no escudo, inclusive na cabeça e no golpe que o quebra, e vermelho quando o acerto elimina, inclusive na cabeça e no escudo. Na cabeça, os traços são maiores e mais grossos, inclusive quando elimina.
- **Número de dano:** sobre o inimigo atingido, só na tela de quem causou o dano, somando apenas o próprio dano. Soma o dano que o server aplicou (no golpe final, só a vida que restava) e é arredondado só na tela. Branco se o último acerto foi no corpo, amarelo e um pouco maior se foi na cabeça, vermelho na eliminação. Enquanto o alvo tem escudo, o número fica azul (na cabeça, continua maior) e tem em cima um ícone de escudo, desenhado por código, que pulsa a cada acerto. No golpe que quebra o escudo, aparece um escudo rachado cujas metades se soltam e caem girando, cada uma para o seu lado, sumindo rápido, e o número, sem zerar o acumulado, volta às cores acima. Se outro jogador quebrar o escudo, o número deixa de ser azul e o ícone some. Valores em `src/shared/CombatFeedbackConfig.luau`. Há um número por alvo, e ele fica escondido quando parede, bloco ou cenário tampam o inimigo (a cabeça e o corpo). Após 2 s sem novo acerto, gira caindo para baixo e some; o acerto seguinte começa do zero. Quando o inimigo morre, inclusive eliminado por outro jogador (o número mantém a cor), ele fica 0,3 s (valor inicial) parado no lugar da morte e então cai. Ao renascer, o inimigo começa zerado. Morrer limpa os próprios números. Valores iniciais em `src/shared/CombatFeedbackConfig.luau`.
- **Ao ser atingido:** vinheta vermelha rápida nas bordas, mais forte com mais dano, sem cobrir o centro, e um arco vermelho em volta da mira apontando o atacante por 1 s, que acompanha o giro da câmera. Há um arco por atacante, e um novo acerto dele renova o arco; a posição do atacante é a do momento do acerto, enviada pelo server. Queda, reset e troca de time não geram nada, e morrer limpa os dois. Valores iniciais em `src/shared/CombatFeedbackConfig.luau`.
- **Ponto:** com a pá, o martelo ou as mãos vazias, há só um ponto pequeno no centro, que some correndo. Com o jogador morto e antes do primeiro spawn, não há tracinhos nem ponto.
- **Mira da pá:** tocar golpeia o bloco sob o ponto. Com a pá equipada, o bloco que o golpe atingiria ganha um contorno, só quando está ao alcance e pode ser destruído pela pá. A Caixa de Terra do próprio time, ao alcance, ganha o contorno na caixa inteira.
- **Contador de terra:** sem barra: um cubo de terra e, à direita, a quantidade sobre o máximo carregado (ex.: `30/50`, ou `50/200` com os três passes), fica logo acima da vida, no canto inferior esquerdo em qualquer tela e entrada, no mesmo tamanho relativo dela (ver Vida na tela), sem capturar toques. Ao ganhar terra (de qualquer fonte), um `+1` (ou o total ganho) sobe e o número anima; ao gastar, o número anima e pisca vermelho. O estoque do nascimento não anima. Aparece com o jogador vivo, com qualquer item; some antes do primeiro spawn, com o jogador morto e na tela de loadout. Valores em `src/shared/DirtCounterConfig.luau`.
- **Anúncio da Ração:** `{name} gave your team 2x XP!`, com o `DisplayName` do comprador (cortado se passar de 9 letras), ao lado do ícone, por 5 s, no lugar da explicação automática, visto só pelo time que recebe. Sai uma vez por compra, quando ela começa a valer; se entrar na fila ou somar tempo à que já vale, sai na hora, com `+15 min`. Compra feita antes de o comprador nascer na partida só é anunciada no nascimento dele. O aliado morto ou na tela de loadout o vê ao nascer, se aquela Ração ainda estiver em uso ou na fila, um anúncio por vez. Reentrada e partida nova não anunciam de novo. Quem entra no time depois de o anúncio sair não o vê, inclusive em compra no intervalo: quem escolher o time depois de o comprador nascer na partida fica só com o ícone.
- **Ícone de 2x XP:** logo acima da terra, no mesmo tamanho relativo e aparecendo e sumindo com ela, enquanto o tempo do boost corre (com uma Ração valendo, todo o time a vê, com o tempo da que está em uso, e não a soma da fila): um selo amarelo `2x XP`, desenhado por código, e o tempo restante (`19:59`; a partir de 100 minutos, em horas e minutos, como `1h40`) ao lado. Não é clicável nem captura toques. A explicação (`Double XP! Time only runs while you play.`) aparece ao lado por 5 s quando o boost começa, e não a cada retomada, e, com mouse, ao passar o cursor no ícone; na Ração, o cursor mostra `Team double XP from {name}!`. Com ele na tela, o `+N` da terra sai à direita da quantidade. Valores em `src/shared/XpBoostConfig.luau`.
- **Barra de recarga:** durante a recarga da arma na mão, uma barra bem pequena abaixo da mira enche da esquerda para a direita, no tempo de recarga da arma. Some ao terminar ou quando a recarga é cancelada. Valores em `src/shared/CombatHudConfig.luau`.
- **Caveiras de eliminação:** ao eliminar um jogador ou boneco de teste, uma caveirinha branca de soldado, com capacete de aço cinza, em pixels, no estilo da fonte do jogo, com contorno vermelho, desenhada por código, aparece abaixo da mira, só na tela de quem eliminou. O server confirma a eliminação. Eliminações seguidas acumulam caveiras lado a lado, até 3; a partir da quarta, elas se juntam, na hora, em uma só com o total ao lado (`x4`, `x5`...). A sequência some após 4 s sem nova eliminação (valor inicial) ou na morte.
- **Pontos na eliminação:** `+50` à direita e acima da mira. Na sequência, o mesmo total sobe contando (`+100`, `+150`), sem um segundo `+50` separado. Some e zera junto com as caveiras.
- **Impacto na eliminação:** um anel se abre a partir da mira e as bordas da tela dão um brilho rápido. A câmera não treme, para não mexer na mira. Valores dos três efeitos em `src/shared/CombatHudConfig.luau`.
- **Barra de vida:** a padrão do Roblox fica desativada, e o jogo tem o próprio indicador (ver Vida).
- **HUD (demais elementos):** A definir
- **Killfeed:** no canto superior direito, mostra a todos `matador, ícone da arma, vítima` nas eliminações feitas por um jogador, inclusive de bonecos de teste e de bots, que levam a marca `BOT` ao lado do nome. Nomes na cor do time, ou brancos sem time. No máximo 5 linhas; cada uma fica 5 s e sai com animação para a direita, assim como a mais antiga quando chega a sexta. Nomes longos são cortados com reticências. A lista fica cerca de 38 px abaixo do canto, sempre, para o widget de XP caber acima (ver XP e nível). A lista de jogadores do Roblox fica desativada, para não cobrir o killfeed. Ele aparece também por cima da tela de loadout.
- **Idioma do jogo:** inglês (UI e mensagens ao jogador).
- **Fonte:** todos os textos do jogo usam a Press Start 2P (em `src/shared/UiConfig.luau`).
- **Suporte a outras plataformas:** A definir

## Scoreboard

- **O que mostra:** os jogadores da partida em duas colunas, o próprio time à esquerda e o adversário à direita (sem time, `BLUE` à esquerda), com os títulos `BLUE` e `RED` em branco sobre uma faixa na cor do time. Cada linha tem o `DisplayName` (nomes longos cortados com reticências), `LVL` (ver XP e nível), `Score`, `Kills`, `Assists` e `Deaths`, e a do próprio jogador fica destacada, mais clara e com uma barra amarela à esquerda. O nome de quem é VIP é dourado, com uma coroa antes dele, sem pintar a linha. Os bots aparecem com `BOT` na coluna `LVL`. Jogador sem time e bonecos de teste não aparecem.
- **Ordem:** mais pontos; no empate, mais kills, depois menos deaths, depois o nome.
- **Pontos (valores iniciais, em `src/shared/ScoreConfig.luau`):** 50 por kill, mais 25 se o tiro final foi na cabeça, e 20 por assistência; capturar a bandeira dá 100 e devolvê-la dá 25 (pegar não dá nada, e o retorno automático não dá pontos). São os mesmos valores mostrados na tela ao eliminar. Marcar um inimigo com o Binóculo dá 15, sem aviso na tela. Kill com a pá conta; bonecos de teste não pontuam, embora a tela de eliminação continue mostrando `+50` neles. A assistência é a das Estatísticas. Cura e outras ações passam a dar pontos no futuro.
- **Contagem:** feita só pelo server, em memória, separada das estatísticas salvas. Queda do mapa e reset somam death; a troca de time não. Trocar de time mantém os números; quem sai do servidor começa do zero ao voltar. Os números zeram no começo de cada partida.
- **PC:** aparece enquanto o `Tab` está segurado. Não bloqueia nenhuma ação.
- **Toque:** um botão junto do do loadout (ver Botões de menu) abre e fecha; só aparece para quem joga por toque. Aberto, bloqueia as mesmas ações do menu de Settings, e o personagem continua andando. Na tela de loadout, o toque também não atravessa o quadro.
- **Quando abre:** vivo, morto, antes do primeiro spawn e na tela de loadout. Não abre com o chat em uso (`Tab`) nem com o Settings aberto; abrir o Settings, abrir a tela de loadout pelo botão dela ou perder o foco da janela o fecha.
- **Visual:** o padrão de UI (`docs/refs/ui-guide.md`), com o corpo opaco, acima do killfeed. As 12 linhas por coluna cabem em 667x375 sem rolagem. Medidas em `src/shared/ScoreboardConfig.luau`.

## Menu de Settings

- **Abertura:** a tecla `Y`, que abre e fecha o menu e não age com o chat em uso, ou, para quem não joga com mouse e teclado, um botão com um ícone de engrenagem (ver Botões de menu). Com mouse e teclado o botão fica escondido.
- **Quando abre:** em qualquer momento: vivo, morto, antes do primeiro spawn e na tela de loadout.
- **Enquanto aberto:** ficam bloqueados o tiro, a pá, a construção, o scroll de troca de item e as teclas de ação (troca de item, recarga, mira, corrida e as das features desativadas), assim como os botões de toque dessas ações. Abrir solta o tiro segurado, desfaz a mira e para a corrida; fechar não retoma a ação. O personagem continua andando, pulando e vulnerável.
- **Cursor:** livre com o menu aberto; ao fechar, volta ao que a situação pede.
- **Visual:** o padrão de UI (`docs/refs/ui-guide.md`): janela opaca em azul-acinzentado com borda escura, título `SETTINGS` no header, categorias à esquerda (`Sound`, `Graphics` e `Controls`) e um cartão por ajuste à direita. No toque, fica no alto e à esquerda, mais baixo, longe dos botões de ação e sem cobrir o círculo do analógico de movimento; o que não cabe é alcançado rolando a lista. Fica acima da tela de loadout e abaixo do killfeed. Valores em `src/shared/SettingsConfig.luau`.
- **Para crianças e celular:** textos simples, um ícone (símbolo da fonte) em cada ajuste e categoria, letras grandes e todos os alvos de toque com pelo menos 44 px. O menu cabe em 667x375 sem cobrir os botões de ação, o pulo e o círculo do analógico; pode cobrir a barra de itens.
- **Controles deslizantes:** dá para arrastar ou tocar em `−` e `+`, que andam 10 nos volumes e 5 na sensibilidade (valores iniciais) e param no mínimo e no máximo. Deslizar o dedo na vertical sobre a barra rola a lista sem mudar o valor; um toque simples salta para o ponto ao soltar. Em telas baixas, as categorias também rolam.
- **Reset:** botão no header que volta todos os ajustes ao padrão com um toque, sem confirmação, e salva.
- **Volumes:** `Music` e `Sounds`, separados, de 0 a 100% (padrão 100%, o som sem ajuste), com efeito na hora. `Sounds` cobre tiro, saque, recarga, golpe e quebra da pá, impacto, som de acerto e os sons padrão do personagem. O jogo ainda não tem música; o controle `Music` já vale para as futuras.
- **Gráficos:** `Quality` em `Low` ou `High` (padrão `High`), na categoria `Graphics`, com efeito na hora e sem renascer. O `Low` desliga só enfeites: fumaça ao construir, poeira e faísca do impacto, pedacinhos de terra na quebra, riscos de vento da corrida, os sinais de `+` da Caixa médica e sombras. Continuam: o brilho azul do escudo recebido, sons, número de dano, vinheta, arco de direção, clarão, rastro, highlights, a reação do bloco ao tiro, o encolhimento do bloco quebrado, o campo de visão maior ao correr e a esfera, a barra de vida da Caixa médica, o brilho de cura dela, a opacidade, o vermelho e o pisca das obras e a nuvem e a cobertura de tela da fumaça. A escolha é de cada jogador e não muda o que os outros veem nem dano, acerto ou colisão. Efeitos já em andamento podem terminar.
- **Salvamento:** as settings são salvas por jogador e validadas no server. Se o carregamento falhar, valem os padrões e o que está salvo não é sobrescrito.
- **Sensibilidade:** `Look Speed` (normal) e `Aim Speed` (mira), na categoria `Controls`, de 20% a 300% em passos de 5%, com efeito na hora. Padrões: 100% na normal e 70% na de mira. Os mesmos valores valem no mouse e no toque. Fora da mira vale a normal; mirando pela arma ou com o zoom do Binóculo, só a de mira, sem multiplicar pela normal. O valor do controle é o que vale em todas as armas, sem redução automática pelo campo de visão. As exceções são as armas de luneta: mirando, a AWM usa 30% da `Aim Speed`, e a VSS, 60% (valores iniciais, `SensitivityScale` em `src/shared/ViewModelConfig.luau`), para a luneta ficar mais pesada. Gamepad e setas do teclado ficam fora do ajuste.
- **Ajudas de mira:** `Aim Assist` (padrão `On`) e `Auto Fire` (padrão `Off`), com as opções `Off` e `On`, na categoria `Controls`, abaixo da sensibilidade. Aparecem só no toque, com efeito na hora (ver Ajudas de mira no toque, em Combate).

## Loja

Valores em `src/shared/ShopConfig.luau`. A loja vende o passe VIP, a capacidade de terra, a terra em dobro, o 2x XP pessoal, o 2x XP do time (a Ração), o Self-revive e o Starter Pack.

- **Onde fica:** na aba `Shop` da tela de loadout, sem janela própria, botão de fechar nem tecla. A abertura, o fechamento e os bloqueios são os da tela de loadout (ver Loadout), e o `Deploy` (ou `Confirm`) continua no rodapé. Quem não tem time não tem loja.
- **Conteúdo:** cinco linhas de cards com o ícone, o título, a explicação e, embaixo, o botão na largura do card. No topo, na largura toda e em destaque, o card `VIP` (ver abaixo); em seguida, na largura toda, `STARTER PACK`, azul, com `Vector + 2 Self-Revives + 2x XP 20 min`. Depois, lado a lado, o card `2x DIRT` e o de mais terra (ver abaixo); em seguida, lado a lado, para a diferença ficar clara, `MY 2x XP` (roxo, ícone de uma pessoa, `Only YOU get it. Lasts 15 minutes`) e `TEAM 2x XP` (a Ração: verde, ícone de três pessoas, `Your WHOLE TEAM gets it. 15 minutes`). Embaixo, `REVIVE x1` (`Get back up where you fell`) e `REVIVE x3` (`Three comebacks`). O botão de compra é amarelo no VIP, nos dois de 2x XP e no Starter Pack e verde nos do Self-revive, no de mais terra e no `2x DIRT`. Não há títulos de seção. O card `REVIVE x3` tem um selo amarelo `SAVE N%` sobre a borda de cima, à direita, com a economia sobre três `REVIVE x1`, calculada pelos preços lidos do Roblox (22% com os preços iniciais); sem um dos preços ou sem economia, não aparece. Ícones desenhados por código, sem `ODDS` nem sorteio.
- **Card de mais terra:** ícone de cubos de terra. Oferece o primeiro passe, na ordem, que o jogador não tem; `n` é a quantidade de passes que ele tem mais 1. Título `MORE DIRT n/3` e linha `Carry 50 → 100. Forever!` (depois `100 → 150` e `150 → 200`), com o botão do preço. Com os três, `MORE DIRT 3/3`, `You carry 200` e `✔ OWNED`. Passe a oferecer sem ID, fora de venda ou sem preço: `COMING SOON`.
- **Card 2x DIRT:** à esquerda do de mais terra, com um ícone de pá e cubos de terra desenhado por código. Título `2x DIRT` e linha `Every dig gives 2 dirt. Forever!`. O botão mostra o preço lido do Roblox; sem ID, fora de venda ou sem preço, `COMING SOON`; comprado, `✔ OWNED`. A janela de compra só abre pelo botão.
- **Card VIP:** o maior e mais chamativo: na largura toda, com degradê dourado, contorno dourado grosso que pulsa, um brilho que o atravessa e uma coroa grande desenhada por código. Título `VIP` grande e dourado e uma linha com estrela por vantagem, com as palavras principais em destaque: `[VIP] chat tag`, `Gold name + crown`, `+20% XP FOREVER` (em verde), `Gold helmet & backpack` e `Elite uniform`. O botão mostra o preço lido do Roblox; sem ID, fora de venda ou sem preço, `COMING SOON`; comprado, `✔ OWNED`.
- **Selos dos destaques:** vermelhos, no canto de cima à direita, pulsando (parados no `Low`). O VIP tem `PAY ONCE, KEEP FOREVER`. O Starter Pack tem `SAVE N%`, a economia sobre 2 `REVIVE x1` e um 2x XP pessoal comprados separados, pelos preços lidos do Roblox (69% com os preços iniciais); sem um dos preços ou sem economia, não aparece. Comprados, os selos somem. Não há preço riscado, desconto nem prazo de oferta que não sejam reais.
- **Compra:** os cards do 2x XP (pessoal e do time), do Self-revive e do Starter Pack têm um botão com o preço lido do Roblox, e a janela só abre pelo toque nele. As de 2x XP podem ser repetidas à vontade, somando 15 minutos a cada compra, inclusive com uma já ativa e durante o intervalo, sem confirmação extra. A compra do Self-revive só soma ao saldo; não revive. A do Starter Pack já deixa a Vector marcada no loadout, e o card passa a mostrar `✔ OWNED`, com contorno verde.
- **Sem compra:** no Starter Pack sem ID, fora de venda ou sem preço, e no 2x XP e em pacote de Self-revive nos mesmos casos ou sem dados carregados, há `COMING SOON`, cinza e parado, no lugar do botão. Tocar no destaque ou em um card só os faz reagir.
- **Animações:** ao abrir a aba, os blocos entram um depois do outro; os cards reagem ao toque; um brilho passa pelos cards do VIP e do 2x XP do time, o contorno do VIP pulsa e os ícones flutuam. No gráfico `Low` saem o brilho, o pulso e os ícones flutuando. Nada roda com a aba ou a tela fechada.
- **Tamanho:** a grade enche a área da aba. Em 667x375, o conteúdo (cerca de 766 px) tem mais de três vezes a altura visível (206 px): a aba rola, e o card VIP ocupa a maior parte da primeira vista.

## Progressão e monetização

### XP e nível

Valores iniciais, em `src/shared/ProgressionConfig.luau`.

- **XP:** os pontos da partida (kill, bônus de headshot, assistência e os que surgirem) viram XP na hora, 1 XP por ponto; os feitos contra um bot valem metade (`BotXpScale`, ver Bots). Capturar ou devolver a bandeira também dá metade (50 e 12) quando o time inimigo só tem bots. Eliminar um boneco de teste dá a mesma XP de uma kill (com o bônus de headshot), sem pontos no Scoreboard nem estatísticas; a assistência em boneco não existe. Marcar um boneco com o Binóculo dá 15 de XP (liga e desliga em `src/shared/ProgressionConfig.luau`). A XP não zera quando a partida reinicia.
- **XP do fim da partida:** 200 na vitória e 50 na derrota ou no empate (ver Partida e intervalo). Não são pontos do Scoreboard.
- **XP por tempo jogado:** +10 de XP a cada 2 minutos de partida. O tempo conta de quem já deu `Deploy`, vivo ou esperando o respawn, e não na tela de loadout nem no intervalo. O intervalo só paga se nele o jogador atirou, acertou algo com a pá, posicionou ou bateu em uma obra, reparou uma construção, usou um gadget, arremessou, curou ou deu escudo a um aliado, ou andou pelo menos 40 studs; senão, é perdido. Aparece como `+10 Time Played` na mesma lista das recompensas de eliminação, e entra no mesmo total. Não são pontos do Scoreboard. Valores em `src/shared/ProgressionConfig.luau`, decididos no server.
- **XP por construção:** +5 de XP a quem destrói uma construção do time inimigo (parede, rampa, chão, escada, barricada ou arame), com tiro, pá ou granada. Bloco de terra, construção aliada e a própria, mesmo depois de trocar de time, não contam. Não são pontos do Scoreboard.
- **XP de apoio:** o dono de uma Caixa médica ganha 1 de XP a cada cura que devolve vida a um aliado, e o de uma Caixa de Shields, 5 de XP a cada escudo que um aliado pega. Curar-se ou pegar escudo na própria caixa não dá nada. Não são pontos do Scoreboard. Com áreas médicas sobrepostas, a XP vai para o dono da caixa mais próxima do curado. Só o dono vê, na mesma lista e no mesmo padrão das recompensas de eliminação, à direita e abaixo da mira: uma linha para `Heal` e outra para `Shield`, cada uma somando só o próprio tipo (`+3 Heal`, `+15 Shield`), sem a palavra XP. O valor entra no mesmo total das eliminações e assistências, que sobe contando, e reinicia o tempo dele; as caveiras continuam contando só pelas eliminações e assistências. As linhas de eliminação, headshot e assistência ficam sempre acima das de `Heal` e `Shield`. A linha some após 4 s sem ganho daquele tipo (valor inicial, o mesmo da sequência). Com o dono morto, não aparece. Valores em `src/shared/ProgressionConfig.luau` e textos em `src/shared/CombatHudConfig.luau`.
- **XP em dobro (2x XP):** vem do boost pessoal (o comprado, de 15 minutos por compra, ou o do Starter Pack, de 20 minutos, somados no mesmo tempo) ou da Ração do time. Dobra toda a XP do jogador, de qualquer fonte, depois do arredondamento, e os dois não se acumulam. A única exceção ao teto de 2x é o bônus do VIP, que se soma a ele (2,2x). Não muda os pontos do Scoreboard, o `+50` da eliminação nem a XP por arma; cura, escudo, tempo jogado e resultado da partida mostram o valor dobrado.
- **Relógio do boost pessoal:** o comprado corre na hora para quem está jogando (vivo ou esperando o respawn) e, para os demais, no próximo nascimento. O do Starter Pack começa no primeiro nascimento depois da entrega, por `Deploy`, respawn automático ou Self-revive. Corre com o jogador vivo ou esperando o respawn, inclusive com um menu aberto. Para na tela de loadout sem personagem, na escolha de time, no intervalo, no loading e fora do servidor. Parado, o boost pessoal não dobra a XP. Também para enquanto uma Ração vale para o time do jogador, e volta do mesmo tempo quando ela para. O tempo restante é salvo, e sem dados carregados não há boost. Tempo e multiplicador são decididos no server. Valores em `src/shared/XpBoostConfig.luau`.
- **Ração:** 15 minutos de 2x XP para o time inteiro de quem comprou (valor inicial, em `src/shared/ProductConfig.luau`). Recebe o 2x quem deu `Deploy`, vivo ou esperando o respawn, inclusive quem entra depois, assim que nasce. O tempo é do comprador e é salvo com os dados dele.
- **Relógio da Ração:** começa quando o comprador nasce na partida ou, se já nasceu nela, na hora da compra (mesmo morto, sem acionar o revive). Depois corre até o intervalo ou a saída dele, ainda que ele fique no loadout ou parado; ele próprio só recebe 2x enquanto joga. Para no intervalo, no loading, antes de ele nascer na partida seguinte e sem ele no servidor ou sem a sessão de dados. Vale sempre para o time em que o comprador está.
- **Fila do time:** outra compra soma 15 minutos, sem virar 4x. Com Rações de mais de um jogador no mesmo time, gasta-se uma por vez, da ativada antes para a mais nova, e a que está em uso não é interrompida. Quem sai do servidor ou troca de time vai para o fim da fila; comprar de novo não muda o lugar. A ordem se mantém no intervalo. Tempo, fila e multiplicador são decididos no server.
- **Nível:** todos começam no nível 1, com 0 XP, sem cálculo retroativo sobre as estatísticas já salvas. Do 1 para o 2 são 500 XP, e cada nível seguinte pede 250 a mais (3.500 no total até o 5, 13.500 até o 10 e 52.250 até o 20). Não há nível máximo.
- **XP por arma:** só é salva, sem nada na tela, para o futuro nível de arma. Cada jogador eliminado dá à arma de fogo do tiro final, inclusive a pega do chão, os pontos da kill (50, mais 25 na cabeça), 1 XP por ponto (valor inicial). Pá, granada, arame farpado, assistências, bots e bonecos de teste não contam. Todas as armas começam em 0, sem converter as kills já salvas, e a XP e o nível do jogador não mudam.
- **Salvamento:** da XP do jogador, só o total é salvo, e o nível é derivado dele (mudar a curva muda o nível de quem já joga). A XP ganha enquanto os dados carregam é somada ao registro quando ele chega. Só o server conta e valida, e um registro que falhou ao carregar não é sobrescrito. Sem sessão de dados, não há barra, o `LVL` do Scoreboard mostra `-` e o chat não tem prefixo.
- **Widget:** aparece só ao ganhar XP, no canto superior direito, acima do killfeed, nos mesmos blocos do placar, alinhado ao topo dele: um bloco com a barra amarela e, dentro dela, a XP dentro do nível (`1,234 / 2,000 XP`), e ao lado um bloco amarelo escurecido com o nível. É estreito, para caber ao lado do placar em 667x375 (220x30, com a barra de 22 px; valores iniciais). Fica 7 s, e um novo ganho reinicia o tempo. A cada ganho, uma prévia transparente da barra mostra na hora, sem animação, até onde ela vai avançar e, 0,6 s depois (valor inicial), a barra amarela avança suavemente até lá. Aparece também com o jogador morto ou na tela de loadout, fica abaixo do Scoreboard e não captura toques. Carregar os dados não o mostra.
- **Subida de nível:** a barra enche até o fim e só então o nível muda e a barra recomeça do zero. Então um aviso um pouco acima do centro da tela mostra `LEVEL UP!` com o número do nível por 3,5 s (valor inicial), sem capturar toques, o widget brilha (também no gráfico `Low`) e toca `ReplicatedStorage.Sounds.LevelUpSound`, só para o próprio jogador. O aviso aparece também com o jogador morto ou na tela de loadout. Se fosse cobrir os botões da tela de morte, fica logo abaixo deles enquanto estiverem na tela. Com o resultado da partida na tela, vai para a faixa livre abaixo da janela de resultado e votação, em um painel de uma linha só, com os itens liberados ao lado do texto e no tamanho que couber, sem cobrir nada dela.
- **Itens liberados:** se a subida liberou algo, o aviso do centro mostra abaixo do `LEVEL UP!` o texto `UNLOCKED` e um cartão por item, com a miniatura 3D e o nome, lado a lado. Se vários níveis subirem de uma vez, ou outro subir com o aviso na tela, ele junta todos os itens. O widget continua mostrando só a XP, a barra e o nível.
- **XP do VIP:** +20% permanente sobre toda a XP do jogador (pontos, inclusive contra bots, apoio, tempo jogado, fim da partida, construção inimiga e boneco): 1,2x sem 2x e 2,2x com o boost pessoal ou a Ração. Não vale para a XP por arma nem muda os pontos do Scoreboard ou o `+50`. A XP creditada e salva é sempre inteira, e a sobra se acumula para os ganhos seguintes enquanto o servidor durar (5 curas dão 6 XP; a kill no corpo, 60; a vitória, 240). A tela de resultado, o widget e as linhas de `Heal`, `Shield` e `Time Played` mostram o valor creditado. Vale assim que o server confirma a posse (valores em `src/shared/VipConfig.luau`).
- **Nível dos outros:** na coluna `LVL` do Scoreboard e no prefixo do nome no chat (`[12] Nome:`), sem mudar cor, canal de time nem balões. O VIP ganha antes dele a tag dourada `[VIP]` (`[VIP] [12] Nome:`; sem dados carregados, `[VIP] Nome:`).

### Monetização

- **Passe VIP:** Game Pass de compra única e permanente, com preço inicial de 149 Robux, definido no Creator Hub, com o teste grátis desligado. Não muda o combate. Dá a tag no chat, o nome dourado com coroa no Scoreboard, +20% de XP e o visual de soldado com dourado (ver Arte e áudio). Comprado com o personagem vivo, a tag, a coroa e a XP valem na hora, e o uniforme, o capacete e a mochila, no nascimento seguinte, inclusive o do Self-revive. A posse é consultada no Roblox, conferida no server e nunca salva; uma consulta que falha conta como "não tem" até a próxima (na entrada ela é repetida e, sem a posse confirmada, o server consulta de novo a cada nascimento, sem atrasá-lo), e dados não carregados não tiram o VIP. Bots e bonecos de teste nunca o têm. O ID fica em `src/shared/UnlockConfig.luau` (0 enquanto o passe não existe).
- **Itens do loadout:** um Game Pass por item bloqueado por nível, para liberá-lo antes (ver Liberação com Robux, em Loadout). A Vector é exclusiva do Starter Pack. O preço é definido no Creator Hub.
- **Starter Pack:** um Game Pass de compra única, com preço inicial de 15 Robux, definido no Creator Hub. Dá a Vector enquanto o jogador tiver o passe, 2 Self-revive e 20 minutos de 2x XP só para ele. É vendido na loja e no painel da Vector. Os Self-revive e o boost são entregues uma única vez por jogador, quando há a posse e os dados carregados, inclusive em compra feita fora do jogo. A entrega é salva junto com o saldo e o boost. Quem reembolsa perde a Vector, e comprar de novo não repete o bônus. Conteúdo em `src/shared/StarterPackConfig.luau`; o ID é o da Vector, em `src/shared/UnlockConfig.luau` (0 enquanto o passe não existe).
- **2x XP pessoal:** Developer Product repetível de 15 minutos só para o comprador, com preço inicial de 19 Robux, definido no Creator Hub. O ID fica em `src/shared/ProductConfig.luau` (0 enquanto o produto não existe). Cada compra é creditada uma só vez, e sem dados carregados o recibo fica pendente.
- **Ração:** Developer Product repetível, com preço inicial de 89 Robux, definido no Creator Hub (ver Ração, em XP e nível). O ID fica em `src/shared/ProductConfig.luau` (0 enquanto o produto não existe). Cada compra é creditada uma só vez, e sem dados carregados o recibo fica pendente.
- **Self-revive:** Developer Products de 1 e de 3 unidades, com preços iniciais de 15 e 35 Robux, definidos no Creator Hub (ver Self-revive, em Morte e respawn). Os IDs ficam em `src/shared/ProductConfig.luau` (0 enquanto o produto não existe).
- **Mais capacidade de terra:** três Game Passes permanentes, oferecidos em ordem, com preços iniciais de 49, 89 e 149 Robux, definidos no Creator Hub. Cada um soma 50 ao máximo de terra carregada (100, 150 e 200); comprados fora de ordem pela página do Roblox, também somam 50 cada. A terra extra só se enche cavando. A posse segue a regra dos demais passes (conferida no server, sem DataStore, sem teste grátis), e comprar vivo aumenta o máximo na hora, sem encher a terra. A Caixa de Terra continua com 200 de estoque. Os IDs ficam em `src/shared/UnlockConfig.luau` (`DirtCapacity1` a `DirtCapacity3`, 0 enquanto os passes não existem).
- **Pá com terra em dobro:** Game Pass de compra única e permanente, com preço inicial de 79 Robux, definido no Creator Hub. Cada golpe de pá aceito do comprador que daria 1 de terra dá 2, no bloco de terra quebrado e na Caixa de Terra, que continua gastando 1 do estoque por golpe. Não dobram a devolução da própria construção, a obra expirada, o Self-revive nem o estoque do nascimento. O máximo carregado não muda, inclusive com passes de capacidade. A posse segue a regra dos demais passes (conferida no server, sem DataStore, sem teste grátis), e comprar vivo vale sem renascer, a partir do primeiro golpe depois que o server a confirma. A compra feita pelo site do Roblox durante a partida, fora da loja do jogo, vale a partir do próximo nascimento. O ID fica em `src/shared/UnlockConfig.luau` (`DoubleDirt`, 0 enquanto o passe não existe).
- **Demais itens e progressão:** A definir

## Arte e áudio

- **Estilo visual:** estilo Roblox. Detalhes: A definir
- **Personagens:** todos no modelo R6, inclusive os bonecos de teste. O corpo do jogador é sempre o R6 padrão: as malhas de corpo do avatar (`CharacterMesh`) são removidas ao nascer.
- **Skin de soldado:** todos os personagens, inclusive os bonecos de teste, nascem como soldados. A camisa, a calça e a T-shirt do avatar dão lugar a um `Shirt` e um `Pants` clássicos do jogo: uniforme liso em tom neutro (cáqui ou cinza), com cinto, botas, bolsos e as alças da mochila, e as mãos na cor da pele. As imagens ficam em `assets/images/uniform/` e os IDs em `src/shared/UniformConfig.luau`; sem o ID de uma peça, a roupa correspondente do avatar fica. O VIP usa o uniforme grafite com cinto, alças e punhos dourados (`shirt_vip.png` e `pants_vip.png`); sem o ID dessas imagens, usa o comum.
- **Capacete, mochila e faixas:** um capacete militar, uma mochila pequena e uma faixa em cada braço, na cor do time (vermelho nos bonecos de teste sem time). São só visuais: não protegem nem mudam a área de acerto, e os tiros os atravessam. O próprio jogador não os vê no personagem em 1ª pessoa. No VIP, a borda e as fivelas do capacete e uma fivela e duas tiras na mochila são douradas; a cor do time continua no casco, na mochila e nas faixas.
- **Acessórios do avatar:** ficam só os de rosto, incluindo óculos. Os de chapéu, cabelo, pescoço, ombros, frente, costas, cintura e as roupas 3D são removidos.
- **Braços na 1ª pessoa:** a manga do uniforme cobre o braço até antes da mão, que fica na cor de pele do avatar, com a faixa na cor do time. Sem o ID da camisa, não há manga. No VIP, com a camisa VIP cadastrada, a manga é grafite e termina em um punho dourado.
- **Sons das armas:** saque, tiro e recarga, ouvidos por quem está perto. Cada arma tem uma pasta em `ReplicatedStorage.Sounds` com o nome dela (ex.: `M4A1`, usada pelo rifle; as novas são `MP5`, `M249`, `M870`, `AWM`, `Kar98k`, `Glock18`, `M1911`, `MauserC96`, `MK23`, `Revolver`, `SawedOff`, `DesertEagle`, `M14`, `P90`, `FAMAS`, `AA12`, `VSS`, `Minigun` e `Vector`), com `<Nome>Equip`, `<Nome>Shoot` e `<Nome>Reload`. A Minigun tem ainda o `MinigunSpin`, o giro dos canos, que toca em loop. Na M870, na Kar98k e no revólver, o `Reload` é o som de um cartucho ou de uma bala. Guardar a arma ou morrer interrompe o som da recarga. Alcance (valores iniciais, em `src/shared/WeaponSoundConfig.luau`): tiro 250 studs (60 na MK23 e na VSS, em `src/shared/WeaponConfig.luau`), giro 60 studs, saque e recarga 40 studs.
- **Sons da construção:** `HammerHitSound` e `ConstructionCompleteSound` (ver Obra, em Construção).
- **Som de morte:** o som de morte padrão do Roblox fica desativado, para todos os personagens dos jogadores.
- **Demais áudios:** A definir

## Ideias futuras

A definir
