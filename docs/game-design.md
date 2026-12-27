# Game Design: wargame

Documento de design do jogo (GDD). Registre aqui somente decisões confirmadas; o que ainda não foi decidido fica como **A definir**.

## Visão geral

- **Gênero:** FPS bem simples, no estilo Roblox.
- **Plataforma foco:** Mobile.
- **Times:** 2 (azul e red), com 15 jogadores cada.

## Loop principal

1. O jogador conecta no servidor.
2. Seleciona o loadout.
3. Toca em `Deploy` e nasce na base do seu time.
4. Ataca a base inimiga e cumpre o objetivo do modo de jogo.

## Modos de jogo

| Modo            | Condição de vitória                                               |
| --------------- | ----------------------------------------------------------------- |
| Team Deathmatch | O primeiro time a chegar a 100 kills vence. Se o tempo acabar antes, vence quem tiver mais kills; placar igual dá empate.                       |
| Captura Bandeira | O primeiro time a capturar a bandeira e levá-la à própria base 5 vezes vence. |

- **Regras da bandeira (morte do portador, retorno, condição para pontuar):** A definir
- **Duração da partida:** 10 minutos no Team Deathmatch (valor inicial). Na Captura Bandeira: A definir
- **Reinício da partida:** A definir
- **Escolha e balanceamento de times:** automáticos na entrada (ver Times)

## Times

- Dois times, `Blue` (`Bright blue`) e `Red` (`Bright red`), com até 15 jogadores cada.
- **Entrada:** o jogador vai para o time com menos jogadores; empate é sorteado.
- **Amigos:** se houver amigo no servidor, vai para o time dele, desde que haja vaga e o time não fique com mais de 2 jogadores de vantagem (contando quem entra); senão, vai para o outro. Com amigos nos dois, vai para o que tem mais; no empate, o menor.
- Não há rebalanceamento quando alguém sai.
- **Troca (`Switch Team`):** liberada somente se o outro time tiver pelo menos 2 jogadores a menos. Quem troca vivo morre sem contar kill e renasce na base nova após a espera normal; quem está morto já renasce nela. O botão fica oculto por enquanto; layout e confirmação: A definir.
- **Identificação:** cor no chat (com canal de time) e highlight nos aliados (só o contorno, sem preenchimento, em cor forte do time), que não atravessa paredes. Sobre a cabeça de cada aliado vivo há um losango na cor forte do time, visto só pelo próprio time, através de paredes e blocos, de tamanho fixo na tela (não cresce nem encolhe com a distância) e que some a mais de 125 studs da câmera (valores em `src/shared/TeamConfig.luau`). Não há nome nem barra de vida acima dos personagens. Além do losango, só o número de dano aparece sobre eles, visto só por quem causou o dano (ver Controles e interface). O avatar não é pintado: cor de pele, roupa e acessórios ficam como são, exceto chapéus e cabelos, que saem por causa do capacete (ver Arte e áudio).

## Votação do modo de jogo

- Em um servidor novo, o modo da primeira partida é sorteado, sem votação.
- Quando a partida estiver perto de acabar, aparece um menu para votar entre os modos de jogo.
- O menu fica na tela por cerca de 20 segundos.
- Ele some quando o jogador escolhe um modo ou quando o tempo esgota.
- **Momento em que o menu aparece (placar que dispara a votação):** A definir
- **Empate ou ninguém votar:** A definir

## Morte e respawn

- Respawn automático após 5 segundos, com o mesmo loadout.
- Botão `Edit Loadout` durante a morte: quem toca nele não renasce sozinho, só ao tocar em `Deploy`, nunca antes dos 5 segundos contados da morte. A tecla `T` vale como esse botão.
- Queda do mapa e reset contam como morte.
- **Proteção ao nascer:** `ForceField` de 3 segundos. Atirar durante a proteção a cancela.
- **Corpo:** some da tela de todos no momento da morte, inclusive o dos bonecos de teste.
- **Câmera de morte:** fica no local da morte até o respawn e só gira, acompanhando quem eliminou o jogador, que ganha um highlight vermelho visível através das paredes. Sem eliminador (queda, reset, troca de time), fica parada e sem highlight. Quem está na tela de loadout quando o respawn é liberado vê o fundo escurecer por completo, e a câmera para de acompanhar o eliminador e tira o highlight. A mira e os botões Fire e Reload ficam escondidos até o respawn, e também antes do primeiro spawn.

## Vida

- **Regeneração:** substitui a do Roblox, para todos os jogadores. A vida só começa a voltar, a 1 por segundo, após 10 s sem tomar dano, até o máximo; um novo dano reinicia a espera, inclusive durante a regeneração. Golpe barrado pela proteção ao nascer não conta como dano. É decidida no server (valores iniciais, em `src/shared/HealthConfig.luau`). Os bonecos de teste não mudam.
- **Vida na tela:** no canto inferior esquerdo, sem ícone: uma barra fina, no estilo de `docs/refs/ui/Progressbar/`, sem texto. A barra é verde; com 30% da vida ou menos (valor inicial), fica vermelha. No toque fica mais alta, acima do analógico de movimento; com mouse e teclado, em janela estreita, sobe para cima da barra de itens. Visível só com o jogador vivo: some antes do primeiro spawn, com o jogador morto e na tela de loadout. Valores em `src/shared/HealthConfig.luau`.
- **Escudo:** até 50 pontos (valor inicial, em `src/shared/HealthConfig.luau`). O jogador nasce sem escudo, ele não se regenera, e morrer o zera. Os bonecos de teste nascem com o escudo cheio, e o imortal o recupera junto com a vida.
- **O que o escudo absorve:** tiros e pá de inimigos. O dano sai primeiro do escudo, e o que passar dele no mesmo golpe vai para a vida. Queda, reset e troca de time não passam por ele. Golpe barrado pela proteção ao nascer não gasta escudo.
- **Dano no escudo conta como dano:** para o marcador e o som de acerto, o número de dano, a vinheta, o arco de direção e o som de dano, a assistência, a espera da regeneração e a pausa da cura da Caixa médica.
- **Como se ganha:** usando uma Caixa de Shields do próprio time (ver Gadgets). O server é quem concede e gasta o escudo. Cada escudo recebido faz as barrinhas pulsarem, mostra um brilho azul suave nas bordas da tela, com ícones de escudo que surgem na parte de baixo, sobem um pouco e somem, e toca `ReplicatedStorage.Sounds.ShieldEquipSound`, só para quem o recebeu (recomeça do início, sem se sobrepor).
- **Escudo na tela:** acima da barra de vida, uma barra azul da mesma largura, dividida em 3 partes com um pequeno espaço entre elas, que enchem da esquerda para a direita conforme o escudo. Sem escudo, fica vazia.
- **Gadget de escudo:** a Caixa de Shields (ver Gadgets).

## Estatísticas do jogador

- **Salvas por jogador, contadas só pelo server:** kills, mortes, assistências, headshots, melhor sequência de kills, kills por arma, blocos colocados e destruídos e tempo de jogo. A razão K/D não é salva.
- **Bonecos de teste:** não contam para kills, mortes, assistências nem headshots.
- **Mortes e sequência:** queda do mapa e reset contam como morte e zeram a sequência. A troca de time não conta como morte, mas zera a sequência.
- **Headshot:** eliminação cujo tiro final foi na cabeça.
- **Pá:** conta como arma nas kills.
- **Assistência (valores iniciais, em `src/shared/StatsConfig.luau`):** causar pelo menos 25 de dano na vítima nos 10 s antes da morte dela, sem ser quem a eliminou. Só existe quando outro jogador a elimina, e o dano acumulado zera quando ela renasce.
- **Blocos destruídos:** qualquer bloco quebrado pelo jogador, por pá ou tiro, inclusive os colocados.
- **Tempo de jogo:** todo o tempo conectado, inclusive na tela de loadout.

## Câmera

- **3ª pessoa desativada por enquanto:** o jogo fica só em 1ª pessoa, sem o botão `View` e sem a tecla `V`. As regras de 3ª pessoa abaixo valem quando ela for reativada (`IsEnabled` em `src/shared/CameraConfig.luau`).
- **Modos:** 1ª pessoa (padrão ao entrar) e 3ª pessoa, alternados por um botão na tela ou pela tecla `V`. O modo escolhido se mantém após o respawn. Não há zoom por scroll ou pinça nem Shift Lock.
- **Botão:** embaixo, à esquerda do Reload (no celular, acima do `Crouch`); fica oculto com o jogador morto e antes do primeiro spawn. Visual provisório.
- **3ª pessoa:** câmera sobre o ombro direito, a 10 studs (valor inicial), com o mesmo balanço suave da 1ª pessoa. O personagem gira com a câmera, e o tiro e a pá vão para o centro da mira, salvo obstáculo entre a cabeça e o alvo.
- **Pose de mira:** cabeça e braços que seguram item inclinam com a mira (até 60 graus, valor inicial); tronco, pernas e braço livre não inclinam. Os outros jogadores veem a inclinação mesmo de quem está em 1ª pessoa.
- **Item no personagem:** o item equipado (provisório, de blocos) aparece na mão, visível para os outros e, na 3ª pessoa, para o próprio jogador. Rifle, AK47, pistola e pá são segurados com as duas mãos (a pá deitada, com a lâmina à frente); o bloco, só com a mão direita. Sem item na mão, os braços seguem a animação normal; com o estoque de blocos zerado, o braço direito fica abaixado e o esquerdo segue a animação. Uma leve sobreposição entre braço e arma é aceita.
- **Pose só visual:** roda em cada client; o cálculo de acerto no server não considera a posição dos braços. Valores em `src/shared/HeldPoseConfig.luau`.

## Corrida

- **Velocidade (valores iniciais, em `src/shared/MovementConfig.luau`):** correndo 22, normal 16, mirando 12. Não há fôlego (stamina).
- **Sentidos:** só para a frente e nas diagonais da frente. Parado, de lado ou de costas, a velocidade é 16 e o item fica erguido; ao voltar a andar para a frente, a corrida começa. Dá para correr de mãos vazias.
- **Teclado:** corre enquanto o `Shift` (esquerdo ou direito) estiver segurado. Perder o foco da janela solta o `Shift`.
- **Toque:** o botão `Sprint`, acima do `Aim` (no celular, à esquerda dele), liga e desliga. Aparece com qualquer item e de mãos vazias, e some com o jogador morto e antes do primeiro spawn. Parar de andar o desliga, e tocar nele parado não faz nada; andar de lado ou de costas o mantém ligado, a 16. Passar a usar mouse e teclado o desliga.
- **Interrupções:** tiro (quando sai de fato), golpe de pá (inclusive no ar), colocação de bloco (com estoque; segurando, até soltar ou o estoque acabar), uso de gadget e mira. A ação sai na hora; subir o item é só visual. A recarga, pedida ou automática, também interrompe. Troca de item e pulo não interrompem.
- **Retomada:** no teclado, com o `Shift` ainda segurado, a corrida volta 0,3 s (valor inicial) após o fim da ação; no toque, a interrupção desliga o `Sprint`.
- **Mira:** pedir corrida desfaz a mira, inclusive a que aguarda o fim da recarga, e mirar interrompe a corrida. O último comando vence.
- **Recarga e corrida:** recarregar para a corrida. Pedir corrida durante a recarga (apertar `Shift` ou tocar em `Sprint`) cancela a recarga quando a corrida começa, e o pente fica como estava. Um `Shift` que já estava segurado não cancela: a corrida volta após a recarga. Com o pente vazio, apertar o gatilho, o botão de recarga ou sacar a arma de novo recomeça a recarga.
- **Item abaixado:** correndo, o item na mão e os braços que o seguram abaixam suavemente, na 1ª pessoa e no personagem visto pelos outros; a cabeça continua seguindo a mira. Correr não agacha o personagem.
- **Sensação de velocidade (valores iniciais, em `src/shared/SprintEffectConfig.luau`):** correndo, o campo de visão sobe de 70 para 78 e riscos de vento discretos aparecem nas bordas da tela, sem cobrir o centro. Entram e saem suavemente, só na tela de quem corre.
- **Mira na tela:** correndo de fato, os tracinhos e o ponto somem, com qualquer item e de mãos vazias; `Shift` segurado ou `Sprint` ligado sem correr não os esconde. Voltam assim que a corrida para, inclusive por um tiro, já na abertura atual. O marcador de acerto não muda.
- **Morte:** desliga a corrida, e o jogador renasce a 16.

## Pulo

- **Altura:** 4,5 studs (em `default.project.json`). Dá para subir em 1 bloco, mas não em um muro de 2.

## Agachar

- **Deitar:** agachar deita o personagem de barriga para baixo, e andando ele rasteja.
- **Valores iniciais (em `src/shared/CrouchConfig.luau`):** o corpo deitado fica a cerca de 1,6 stud do chão, rasteja a 6 (normal: 16), a transição leva cerca de 0,15 s e sobra 50% do recuo visual.
- **Teclado:** a tecla `C` alterna: um aperto deita, outro levanta.
- **Toque:** o botão `Crouch`, à esquerda do `Aim` (no celular, à esquerda do `Fire`), liga e desliga, com as mesmas regras de visibilidade do `Sprint`. Parar de andar não o desliga; passar a usar mouse e teclado também não.
- **Proteção:** a câmera e a área de acerto descem junto com o corpo, que fica esticado no chão. Dá para se esconder atrás de 1 bloco e passar por um vão de 1 bloco no nível do chão. Deitado, praticamente não se sobe degrau.
- **Ações:** atirar, mirar, recarregar, cavar, colocar bloco e trocar de item funcionam agachado e não levantam. Mirando agachado, a velocidade continua 6. O recuo agachado se multiplica pelo da mira; precisão, dano, cadência e balanço não mudam.
- **Levantar:** só com espaço acima. Desligado sob um teto, o jogador continua agachado e levanta sozinho ao sair. Outros personagens não contam como teto.
- **Pulo:** com espaço livre, levanta, pula e desliga o botão `Crouch`; sem espaço, é bloqueado. Não se agacha no ar: com o comando dado no ar, deita ao pousar.
- **Corrida:** o último comando vence. Agachar interrompe a corrida. O `Shift` levanta, mesmo parado, e desliga o agachar. Levantar pela tecla `C` com o `Shift` segurado volta a correr após 0,3 s. Sob um teto, pedir corrida não levanta nem corre; a corrida começa ao sair.
- **Blocos:** não se coloca bloco no lugar de um deitado, contando tronco, cabeça e pernas; os braços esticados não contam, mas continuam recebendo tiros. A célula acima dele fica livre, e ele só levanta ao sair ou quando o bloco for quebrado.
- **Morte:** morte, reset, queda e troca de time limpam o estado; o renascimento é em pé, a 16.
- **Visão dos outros:** o personagem aparece deitado, rastejando ao andar, com o item apontado para a frente. O server aplica a mesma pose, e o tiro acerta o corpo onde ele aparece. A raiz invisível do personagem deitado não para tiro nem golpe.

## Loadout

A seleção aparece quando o jogador conecta.

- **Deploy:** exigido só na entrada; ninguém nasce pela primeira vez sem tocar nele. A tela não tem limite de tempo.
- **Tecla `T` (PC):** abre a tela com o jogador vivo ou morto, e não age com o chat em uso nem com o menu de Settings aberto. Vivo, a tela mostra acima da janela um aviso grande em amarelo de que o loadout só muda quando renascer, e o botão do rodapé é `Confirm`; `Confirm` ou `T` salvam a escolha e fecham a tela, sem matar o jogador. Com ela aberta, ficam bloqueadas as mesmas ações do menu de Settings. Quem morre com a tela aberta passa para o `Deploy`, como em `Edit Loadout`.
- **Escolha marcada:** já vem marcada; depois, fica marcada a última usada. Vale só para a sessão.
- **Tela:** no estilo da referência `docs/refs/ui/Loadout/`, o mesmo do menu de Settings, pensada primeiro para celular (667x375). O fundo cobre o aparelho inteiro e a janela ocupa 80% da largura, fica no centro da tela e desce o necessário para não ficar sob a barra do Roblox. No topo, o título `Loadout` e o saldo de moedas, fixo em `0` enquanto não há moedas; sem abas e sem botão de fechar. À esquerda, as seções; no centro, um card por item do slot escolhido; à direita, a miniatura parada, o nome, os atributos com barras (no gadget, uma descrição no lugar deles) e o botão `Equip` / `Equipped`. Abaixo da janela, solto dela e sem barra de fundo, o `Deploy`, largo, verde e centralizado, com a mensagem de recusa ao lado.
- **Seções (nesta ordem):** `Primary`, `Secondary`, `Gadgets` e `Throwables`. `Throwables` fica apagada, com `Coming soon`, e não reage enquanto os itens não existem. Não há seção de blocos.
- **Ver e equipar:** a tela abre em `Primary`. Tocar em um card só mostra o item; `Equip` o equipa. O `Deploy` usa os itens equipados. Enquanto o `Deploy` está em andamento (`Deploying...`), o `Equip` fica apagado e não reage; se o server recusar ou o nascimento demorar demais, volta a funcionar.
- **Atributos:** dano (no corpo), cadência, recarga e pente, lidos de `src/shared/WeaponConfig.luau`. Barra mais cheia é melhor (na recarga, menos tempo). Limites das barras e medidas em `src/shared/LoadoutConfig.luau`.
- **Armas bloqueadas:** o card já tem o estado com cadeado e preço, sem uso por enquanto: nenhuma arma é bloqueada.
- **Escolhas:** uma arma primária, uma arma secundária e um gadget. A Caixa médica vem liberada e já marcada. O gadget segue a regra das armas: trocado em vida, vale no próximo nascimento, e a escolha vale só para a sessão. O server recusa gadget inexistente ou bloqueado.
- **Gadgets bloqueados:** card com cadeado e preço; tocar só mostra os detalhes, sem compra. Nenhum aparece por enquanto.
- **Armas primárias (versão inicial):** rifle (marcado por padrão) e AK47.
- **Armas secundárias (versão inicial):** pistola.
- **Ferramentas (versão inicial):** pá, para cavar. O jogador sempre a recebe; ela não aparece na tela de loadout.
- **Kits e outros itens:** A definir

## Combate

- **Armas (valores iniciais):** cada arma tem os próprios valores, editáveis no catálogo (`src/shared/WeaponConfig.luau`).

| Valor             | Rifle        | AK47         | Pistola      |
| ----------------- | ------------ | ------------ | ------------ |
| Slot              | Primária     | Primária     | Secundária   |
| Dano no corpo     | 9,5625       | 12,375       | 14,0625      |
| Dano na cabeça    | 19,125       | 24,75        | 28,125       |
| Dano em bloco     | 15 (5 tiros) | 15 (5 tiros) | 15 (5 tiros) |
| Tiros por segundo | 7            | 6,5          | 4            |
| Pente             | 30           | 30           | 12           |
| Recarga           | 3 s           | 1,7 s        | 1,2 s        |
| Alcance           | 300 studs    | 300 studs    | 300 studs    |
| Saque             | 0,35 s       | 0,35 s       | 0,25 s       |

- **Munição:** reserva sem limite. Cada arma tem o próprio pente, e todos enchem a cada nascimento.
- **Duração da recarga:** nas armas com som, o `<Nome>Reload` é acelerado para o fim audível coincidir com o fim da recarga; ao trocar o áudio, ajustar o `ReloadSoundLength`. A pistola ainda não tem som.
- **Disparo:** segurar o botão atira continuamente, na cadência da arma.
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
- **Pá e bloco:** não têm desvio.
- **Pá (valores iniciais):** quebra o bloco de terra em 1 golpe, 1 golpe a cada 0,25 s e alcance de 12 studs.
- **Pá em inimigo:** 20 de dano por golpe, sem bônus na cabeça, no mesmo alcance e cadência, inclusive em bonecos de teste. Sem fogo amigo. Mostra o marcador de acerto, e a eliminação conta como as das armas (killfeed, câmera de morte e caveiras). Golpear um inimigo cancela a proteção ao nascer de quem golpeia; cavar não cancela.
- **Troca de item:** pela barra própria, embaixo, no centro, no lugar da barra do Roblox. Tem 6 slots fixos: 1 arma primária (rifle ou AK47), 2 pistola, 3 pá, 4 gadget, 5 granada (reservado) e 6 bloco. Toca-se no slot (ou clica-se, com o cursor livre), usam-se as teclas 1 a 5 (slots 1 a 5) e `B` (martelo, slot 6) ou o scroll do mouse; em 1ª pessoa no PC o cursor fica preso no centro, então a troca é pelas teclas ou pelo scroll. Escolher o item equipado pelo slot ou pela tecla o guarda, e os slots reservados não reagem. O scroll para baixo avança e para cima volta, dando a volta nas pontas e pulando os slots reservados e o gadget em recarga; ele não guarda o item. Gadget em recarga não pode ser sacado (ver Gadgets). O jogador nasce com a primária na mão.
- **Barra de itens:** cada item aparece em miniatura 3D, o equipado fica maior e com o nome acima, o slot 6 (martelo) não mostra número (a terra aparece no contador de terra), o slot de cada arma mostra as balas no pente, a arma equipada em recarga mostra um anel e o gadget em recarga mostra o anel mesmo guardado. A barra some antes do primeiro spawn, na tela de loadout e com o jogador morto. No celular, os botões de toque ficam acima dela, em posições próprias que não cobrem a mira.
- **Sem arma na mão:** com a pá, o bloco, o gadget ou as mãos vazias, não há tiro nem recarga, e os botões `Fire` e `Reload` ficam escondidos.
- **Tempo de saque:** o da tabela nas armas e 0,25 s na pá, no bloco e no gadget. Sempre que o item aparece na mão, inclusive no respawn, ainda não se atira, não se cava, não se coloca nem se usa o gadget. A recarga não é bloqueada.
- **Troca durante a recarga:** guardar uma arma cancela a recarga dela e o pente fica como estava. Com o pente vazio, ela recomeça do zero ao sacar de novo.
- **Sensação na primeira pessoa:** recuo só visual (não desloca a mira) e balanço suave da arma e da câmera.
- **Mira pela arma (rifle, AK47 e pistola, só em 1ª pessoa):** o botão direito mira enquanto segurado; no toque, o botão `Aim` liga e desliga. A arma vai suavemente ao centro da tela (na pistola, com alça e massa alinhadas; no rifle, que usa uma mira red dot no lugar da alça, e na AK47, que usa a mira holográfica, com o ponto vermelho no centro), os tracinhos da mira somem (o marcador de acerto continua) e o tiro segue para o centro. A precisão melhora (ver Precisão ao mirar); dano, cadência e alcance não mudam.
- **Mira holográfica (AK47):** no lugar da alça e da massa, a AK47 tem uma mira óptica de janela com retículo vermelho (anel e ponto central); ao mirar, o retículo fica no centro da tela. É fixa, só visual, e não muda precisão, zoom nem dano. Os outros jogadores veem a mira na arma, sem o retículo. Código em `src/shared/Modules/HolographicSightModule.luau`.
- **Efeitos ao mirar (valores iniciais, editáveis em config):** campo de visão de 50 no rifle e na AK47 e 58 na pistola (normal: 70); o jogador anda a 12 (normal: 16); sensibilidade da câmera a do controle `Aim Speed` do menu de Settings (padrão 70%, ou seja, 30% mais lenta); recuo e balanço atenuados. É possível mirar durante o saque.
- **Inclinação lateral (valor inicial: 8 graus):** mirando e andando para a direita, a arma inclina para a direita; para a esquerda, para a esquerda. Parado, ou só para a frente e para trás, fica reta. É só visual: a alça e a massa continuam no centro.
- **O que desfaz a mira:** recarga, troca de item, morte, 3ª pessoa, pedido de corrida e perda de foco da janela. Na recarga, o botão direito ainda segurado volta a mirar no fim dela; o `Aim` fica desligado.

## Efeitos de disparo e impacto

- **Visual:** desenho discreto, feito por código, sem imagens nem texturas. Valores em `src/shared/ShotEffectConfig.luau`.
- **Clarão e rastro:** cada tiro aceito mostra um clarão pequeno e discreto na boca da arma, de pontas retas (nada arredondado) e com rotação sorteada a cada tiro, e um rastro curto e fino (4 studs de comprimento e 0,025 de espessura, valores iniciais) até o ponto atingido, vistos por todos no alcance. Mirando pela arma, o clarão de quem atira é menor e não cobre a alça, a massa nem o centro da tela.
- **Cor do rastro:** a do time de quem atira; sem time, neutra.
- **Impacto:** poeira na terra e nos blocos, faísca nas demais superfícies. Em jogador ou boneco o rastro para no corpo, sem poeira nem som; peça invisível também não tem. Tiro para o céu vai até o alcance da arma.
- **Som do impacto:** `ImpactDirt` (terra e blocos) e `ImpactHard` (o resto), em `ReplicatedStorage.Sounds.Impacts`.
- **Ponto atingido:** quem atira vê e ouve na hora o rastro, o impacto e o quique do bloco, no ponto previsto pelo próprio client; os outros veem o ponto calculado pelo server. O server continua decidindo o tiro e o dano: vida do bloco, vermelho, pop, marcador de acerto e número de dano esperam por ele. Tiro recusado pelo server mantém o efeito já mostrado, sem dano. Com o desvio de precisão ligado não há previsão, e todos veem o ponto do server. O clarão de quem atira sai na hora.
- **Distâncias (valores iniciais, em studs):** clarão 150 (da câmera até a boca da arma), rastro 300 (até o ponto mais próximo do trajeto), impacto 150 (até o ponto atingido) e som do impacto 60.

## Construção

- O jogador constrói com o **martelo** (`Hammer`), no slot 6 da barra de itens, gastando terra.
- O jogador pode derrubar estruturas inimigas, com tiros ou com a pá.

### Blocos

- **Quantidade:** o jogador tem 10 de terra a cada respawn.
- **Máximo carregado:** 60.
- **Coleta:** só a pá repõe blocos, 1 por bloco de terra quebrado (do monte ou colocado) ou por golpe na pilha de terra do próprio time (ver Pilha de terra); tiro não dá bloco. Com o estoque cheio, o bloco quebra e não soma.
- **Como colocar:** com o martelo na mão, há um fantasma visível só para o dono onde a construção é válida. Um toque ou clique constrói, sem tempo de obra nem golpes. Com ele na mão, não se atira.
- **Bloco colocado:** igual ao bloco de terra, com a mesma vida, e também pode ser destruído e coletado.
- **Posicionamento:** em grade, como no Minecraft, respeitando os blocos ao redor: o bloco encaixa na grade, encostado na face de um bloco ou no chão, sem ocupar o lugar de outro.
- **Alcance e intervalo (valores iniciais):** 20 studs e 0,25 s entre colocações.
- **Segurar:** só o bloco se repete enquanto o botão ou o dedo está pressionado; as construções são uma por toque. Pular não impede construir, inclusive embaixo dos próprios pés.
- **Ao colocar:** o martelo dá uma batida e uma fumacinha aparece na célula mirada, vista por todos a até 100 studs (valor inicial).
- **Sem terra suficiente:** o martelo continua na mão, o fantasma continua aparecendo, em vermelho, e o custo no menu fica vermelho. Um aviso em texto vermelho, `You don't have enough dirt`, aparece no centro da tela, um pouco acima da mira, quando o fantasma fica vermelho (ao sacar o martelo, gastar terra ou trocar de construção) e a cada tentativa de construir. Some em 1,8 s (valor inicial, em `src/shared/NotificationConfig.luau`).
- **Onde é permitido colocar:** em todo o mapa, até 500 studs de altura (cabem 166 blocos empilhados) e fora de uma margem de 12 studs em volta de cada spawn. Não se ocupa o lugar de um jogador (inclusive o próprio) nem do cenário; pular e colocar embaixo dos pés é permitido.
- **Teto de blocos colocados no servidor:** 600 existentes ao mesmo tempo, sem contar o monte.
- **Bloco sem apoio:** fica flutuando. As construções também.
- **Proteção ao nascer:** colocar um bloco não a cancela.

### Construções

Catálogo em `src/shared/ConstructionConfig.luau`, com valores iniciais. Tamanhos em blocos da grade (3 studs): largura x altura x profundidade.

| Construção   | Custo | Tamanho   | Vida             |
| ------------ | ----- | --------- | ---------------- |
| `Dirt Block` | 1     | 1 x 1 x 1 | 75 (é terra)     |
| `Metal Wall` | 8     | 2 x 2 x 1 | 450              |
| `Wood Ramp`  | 6     | 2 x 2 x 2 | 300              |

- **Visual:** simples. A parede é uma chapa ondulada enferrujada, com postes e travessa de madeira. A rampa é uma tábua inclinada de madeira, com ripas, vazada por baixo.

- **Menu:** pequeno, só com o martelo na mão: a anterior, o nome e o custo no meio, a próxima, dando a volta nas pontas. No teclado, `Q` e `E`, com o menu sutil; no toque, ele é destacado e as setas são tocáveis. A escolha vale para a sessão.
- **Direção:** a construção fica virada para onde o jogador olha, em uma das quatro direções da grade. A rampa sobe para longe dele. A parede e a rampa, com 2 blocos de largura, ocupam a célula mirada e a da direita; se ali não couber, a mirada e a da esquerda.
- **Apoio:** basta uma parte encostada no chão ou em um bloco, ou uma construção na célula de baixo ao lado. Quebrar a de baixo deixa a de cima flutuando.
- **Parede na linha da grade:** a parede fica entre duas células, na borda da célula mirada do lado de quem constrói, e não ocupa nenhuma: rampas e blocos encostam nela dos dois lados. Não se constrói parede sobre outra, sobre um jogador, sobre o cenário ou com terra dos dois lados.
- **Encaixe:** como no Fortnite. Mirando uma parede com a parede escolhida, a nova vai em cima dela. Mirando uma rampa com a rampa escolhida e olhando no sentido da subida, a nova continua para a frente e para cima; olhando para o vazio em cima de uma rampa, vale a que está sob os pés. A rampa pode nascer onde o próprio construtor está. O limite de altura é o mesmo dos blocos: 500 studs (83 peças empilhadas).
- **Dano:** tiros (o mesmo dano em bloco da arma), pá (75 por golpe) e, no futuro, explosões. Os dois times danificam qualquer construção. A cada tiro ou golpe de pá que não a destrói, a construção dá um tranco curto e firme, bem sutil, sem mudar de tamanho (a textura fica fixa); é só visual e não muda a colisão.
- **Vermelho do dano:** a construção não tem barra de vida. Ela fica avermelhada conforme perde vida, sem chegar a um vermelho forte nem quando está quase destruída, e volta à cor normal conforme regenera. Visto por todos (`MaxTint` em `src/shared/ConstructionConfig.luau`).
- **Regeneração (valores iniciais):** após 10 s sem tomar dano, a construção recupera 3 de vida por segundo, até o máximo; um novo dano reinicia a espera. É decidida no server. O bloco de terra não regenera.
- **Devolução:** se o dano final for do próprio dono, por pá ou tiro, ele recebe 50% do custo em terra, arredondando para baixo. Se for de um inimigo ou aliado, ninguém recebe nada. A pá não coleta terra ao bater em construção.
- **Bloco único:** continua sendo terra, com as regras dos blocos.
- **Limite e estatísticas:** cada construção conta 1 no teto de 600. Construções colocadas e destruídas não entram nas estatísticas.

### Pilha de terra

- **O que é:** um monte de terra em cada base, que nunca acaba, para repor o estoque sem depender da terra do mapa. Visual provisório: montinho de cerca de 6x3x6 studs, em poucas Parts. Valores em `src/shared/DirtPileConfig.luau`.
- **Onde fica:** criada por código sobre um marcador montado no Studio (`Part` ancorada `DirtPileMarker`, com a tag `DirtPileMarker` e o atributo `Team` = `Blue` ou `Red`; o centro da face de baixo é o centro da base da pilha). O centro do marcador fica entre 4 e 6 studs da borda do spawn, dentro da margem sem construção.
- **Sinalização:** um ícone de pá, sem fundo, com o texto `Dig Here` embaixo, flutua sobre a pilha do próprio time, visto só por quem é desse time e escondido por paredes e blocos. Tem tamanho fixo na tela, sem crescer nem encolher com a distância, e some a mais de 100 studs da câmera (valores iniciais, em `src/shared/DirtPileConfig.luau`).
- **Golpe:** só o próprio time cava. Cada golpe de pá aceito dá 1 de terra, no alcance, cadência e saque da pá, até o máximo carregado. A pilha não perde vida nem quebra, e os golpes não contam nas estatísticas. Os tiros param nela, com o impacto de terra, e não dão terra. O server valida time, alcance, visão, cadência e estoque.
- **Efeitos:** a pilha balança com mola só na tela de quem bate, na hora; com o golpe aceito, saem pedacinhos de terra (vistos por todos a até 100 studs da câmera, valor inicial; somem no gráfico `Low`) e toca o som de terra de `ReplicatedStorage.Sounds.Dirt` (ouvido por quem está perto, até 60 studs). Com o estoque cheio, os efeitos são os mesmos, sem `+1`. A pilha inimiga não ganha contorno, não balança, não solta pedacinhos e não dá terra.

## Gadgets

- O jogador leva um gadget, escolhido no loadout. O slot de gadget substitui o antigo slot de construção grande.
- **Moedas:** os gadgets são comprados com moedas. O sistema de moedas será implementado no futuro. A compra e o uso são validados no server.
- **Como funcionam enquanto não há moedas:** a Caixa médica e a Caixa de Shields vêm liberadas; os demais aparecem com cadeado e preço.
- **Uso:** item na mão, no slot 4; um toque ou clique usa, e os outros jogadores veem o item. Usar interrompe a corrida e não cancela a proteção ao nascer. Com ele na mão há só o ponto central, sem tiro nem recarga de arma. O menu de Settings e a tela de loadout bloqueiam o uso e a tecla `4`.
- **Recarga:** só por tempo, própria de cada gadget, sem limite de usos, decidida pelo server. Durante ela o item some da mão, o slot mostra o tempo restante e o gadget, depois de guardado, não pode ser sacado: toque, clique ou tecla `4` mostram o aviso `<nome> is recharging (<tempo>s)`, no mesmo lugar e estilo do aviso de falta de terra, e o scroll pula o slot sem aviso. Continua contando após morte, reset, troca de time ou de loadout e ao sair e voltar ao mesmo servidor; em outro servidor começa zerada. Trocar de gadget não zera nem transfere a recarga. Valores em `src/shared/GadgetConfig.luau`.
- **Caixa médica (primeiro gadget):** como no BF3, o jogador a solta no chão e ela cura aos poucos o dono e os aliados próximos. Valores em `src/shared/MedKitConfig.luau` (iniciais) e a recarga em `src/shared/GadgetConfig.luau`.
- **Soltar:** um toque ou clique solta a caixa logo à frente, a 4 studs, sempre em pé, sem atravessar parede. Sem chão, ela cai até o próximo apoio, inclusive quando cavam embaixo dela; se não houver apoio, some. Não se coloca bloco nem construção no lugar dela. O visual é o de `src/shared/Models/MedKit.model.json`, com `+` branco (nunca uma cruz vermelha, que é um emblema protegido).
- **Limite e duração:** uma caixa por jogador, de qualquer tipo; a nova substitui a anterior, mesmo que seja a Caixa de Shields, e cada gadget mantém a própria recarga. Ela fica no mapa por até 3 minutos (valor inicial): some antes se for destruída ou se o dono soltar outra, trocar de time ou sair do servidor; ao fim do tempo, some sem som. A recarga não muda. A morte do dono, inclusive por queda do mapa, não a remove, e ela continua curando o time. A recarga é de 90 s e não zera quando a caixa some ou é destruída.
- **Tempo na tela:** um anel pequeno em gomos no centro da caixa esvazia até ela sumir e muda de cor por inteiro (verde, amarelo na metade e vermelho no fim), visto pelos dois times só de perto (até 12 studs da câmera, valor inicial) e escondido por paredes e blocos. Vale para as duas caixas; os valores estão em `src/shared/DeployableBoxConfig.luau`.
- **Colisão:** a caixa ocupa o próprio volume e não entra em paredes, rampas, blocos nem cenário; sem espaço à frente, fica mais perto de quem a solta. Numa rampa, assenta em pé no ponto mais alto sob ela.
- **Área de cura:** esfera de raio 17,5 (valor inicial) centrada na base da caixa, que atravessa paredes e andares, em verde bem clarinho, com sinais de `+` subindo suavemente. Só o time do dono, inclusive ele, a vê.
- **Cura:** 3 de vida por segundo para o dono e os aliados dentro da área, até a vida máxima. Começa ao entrar; tomar dano a pausa por 2 s. Substitui a regeneração natural enquanto se está na área, e áreas sobrepostas não somam. A cada cura de fato, o curado vê um brilho verde clarinho na parte inferior da tela.
- **Destruição:** 5 tiros ou golpes de pá de inimigos, somados. O dono e os aliados não causam dano. A caixa para as balas de todos, sem marcador de acerto nem número de dano. Golpear a caixa inimiga com a pá cancela a proteção ao nascer de quem golpeia. Uma barra de vida sobre ela, de tamanho fixo na tela, é vista pelos dois times, escondida por paredes e blocos, e some a mais de 125 studs da câmera.
- **Sons:** soltar a caixa toca `ReplicatedStorage.Sounds.DeployEquipmentSound` no local dela, ouvido só por quem está perto (até 40 studs, valor inicial). Quem é curado ouve o `HealSound`, só ele; o som toca junto com cada cura, recomeçando do início, sem se sobrepor. Quando inimigos destroem a caixa, o `CrackSound` toca no local dela, ouvido só por quem está perto (até 40 studs, valor inicial); substituir a caixa, trocar de time, sair ou cair do mapa não o toca.
- **Caixa de Shields (`Shield Box`, segundo gadget):** segue as regras de soltar, colisão, limite, duração, destruição e sons de soltar e destruir da Caixa médica, sem área e sem cura. Além de quando inimigos a destroem, o `CrackSound` toca quando o estoque zera. A recarga dela é de 90 s (valor inicial). Pode ser solta e usada em qualquer lugar do mapa, não só perto da base. Visual de `src/shared/Models/ShieldBox.model.json`: o mesmo estilo e tamanho, em azul e com um escudo. Valores em `src/shared/ShieldBoxConfig.luau` (iniciais), o que as caixas têm em comum em `src/shared/DeployableBoxConfig.luau` e a recarga em `src/shared/GadgetConfig.luau`.
- **Estoque:** 9. Cada uso aceito gasta 1 e enche uma barrinha do escudo (1/3 do máximo), até o máximo; no 0, a caixa é destruída.
- **Uso da caixa:** só o dono e os aliados veem o prompt e o ícone e conseguem usar. `E` no teclado ou toque, segurando 1 s, a até 8 studs, com o estoque restante no texto; cada aperto vale um uso, o server limita os usos seguidos, valida time, distância, visão e estoque. Com o escudo cheio, o prompt some. Usar não interrompe a corrida nem a mira e não cancela a proteção ao nascer. O menu de Settings e a tela de loadout bloqueiam o prompt.
- **Uso com o martelo:** com o prompt na tela, `E` não troca a construção; ao usar o prompt, o jogador saca a arma primária. Longe da caixa, `E` funciona como sempre.
- **Ícone da caixa:** um escudo pequeno sobre ela, só para o time do dono, escondido por paredes e blocos. Tem tamanho fixo na tela, sem crescer nem encolher com a distância, e some a mais de 125 studs da câmera.
- **Gadgets futuros:** outros serão adicionados depois, como uma torreta.
- **Preço e o que a compra dá (uso único ou posse permanente):** A definir
- **Pontuação (XP) do dono por curar:** A definir, com o sistema de XP
- **Se o inimigo pode destruir os próximos gadgets, com que vida e dano:** A definir
- **Regeneração de vida padrão do Roblox:** desativada (ver Vida)

## Terreno e escavação

- Cavar usa blocos removíveis, apenas em certas partes do mapa.
- A pá e os tiros causam dano em estruturas, terreno e blocos (apenas nas áreas permitidas).
- **Áreas escaváveis:** A definir
- **Blocos (versão inicial):** um único tipo, de terra, de 3x3x3 studs, com 75 de vida. São Parts, sem usar o Roblox Terrain.
- **Como quebrar:** 1 golpe de pá ou 5 tiros (15 por acerto, sem bônus de cabeça). Os dois times quebram qualquer bloco, e acertar um bloco não mostra o marcador de acerto.
- **Reação ao tiro:** a cada tiro que não quebra, o bloco quica para baixo e volta, no estilo desenho animado e infantil, sem mudar de tamanho (a textura fica fixa), e fica mais vermelho conforme perde vida; o vermelho final é moderado. O golpe de pá não tem quique nem vermelho.
- **Quebra (pop):** em toda quebra, por pá ou tiro, o bloco some na hora para o jogo, o visual dele encolhe e pedacinhos de terra voam. Todos veem.
- **Som da pá:** quebrar terra com a pá toca um som no local do bloco, sorteado entre os de `ReplicatedStorage.Sounds.Dirt` (pode repetir em sequência), ouvido só por quem está perto. A quebra por tiro não tem esse som.
- **Som do golpe:** todo golpe de pá toca `ReplicatedStorage.Sounds.ShovelSound`, mesmo sem acertar nada, ouvido só por quem está perto (até 40 studs, valor inicial).
- **Restauração dos blocos:** bloco quebrado só volta no reinício da partida.

## Mapa

- **Layout:** mapa reto, com um grande monte de terra no centro separando os times.
- **Tamanho, altura do monte, coberturas e limites:** A definir
- **Bases:** uma por time, onde ele nasce. Detalhes (outras proteções, o que há nelas): A definir

## Controles e interface

- **Controles no Mobile:** A definir
- **Botões na tela (`Fire`, `Reload`, `Aim`, `Sprint`, `Crouch`, `View`):** aparecem só em quem joga por toque. Com mouse e teclado ficam escondidos (clique, `R`, botão direito, `Shift`, `C` e `V`); a mira continua.
- **Dicas de teclas:** só com mouse e teclado, no canto inferior direito, uma por linha e alinhadas à direita, de cima para baixo do texto mais curto para o mais longo: `[T] Loadout`, `[Y] Settings`, `[Shift] Sprint` e `[Tab] Scoreboard`, em branco com contorno escuro, sem fundo e sem capturar cliques. Nenhuma aparece na tela de loadout (inclusive antes do primeiro spawn) nem com o Settings aberto; `Sprint` some também com o jogador morto. Quando o agachar for reativado, entra `[C] Crouch` no topo, com as mesmas regras do `Sprint`. Valores em `src/shared/KeyHintsConfig.luau`.
- **Mira com as armas (visual provisório):** quatro tracinhos brancos com contorno escuro, sem ponto central, que se afastam conforme o desvio do tiro cresce e fecham quando ele volta. O vão, do centro até cada tracinho, é de 5 px (valor inicial) mais o raio do desvio na tela, para a abertura ser visível também no celular. Somem ao mirar pela arma e correndo. Cada tiro dá ainda um coice nos tracinhos, que abrem cerca de 6 px na hora e voltam; é só visual e não muda a precisão. **Por enquanto o desvio está desligado** (`Spread.IsEnabled`): os tracinhos têm tamanho fixo, sem coice, e todo tiro vai no centro, o que suspende as regras de precisão deste documento.
- **Pente na mira:** só aparece quando as balas estão acabando (40% do pente ou menos, valor inicial: 12 no rifle e na AK47, 4 na pistola) e fica fixo enquanto o pente da arma na mão estiver baixo, atirando ou não. Some durante a recarga, quando o pente enche, ao trocar para um item sem pente baixo, correndo e com o jogador morto. É uma barra de progresso vertical, fina e pequena, à direita da mira, afastada dela, que esvazia de cima para baixo. Amarela, e vermelha com um quinto do pente ou menos. Continua ao mirar pela arma e some correndo. Valores em `src/shared/CombatHudConfig.luau`.
- **Marcador de acerto:** quatro traços diagonais, abertos no centro, com o som do acerto (ver Sons de acerto). Os traços aparecem a 24 px do centro, fecham rápido até 9 px, sem mudar de tamanho durante a animação, e somem em 0,15 s (valores iniciais). É branco no corpo, amarelo-dourado na cabeça e vermelho quando o acerto elimina, inclusive na cabeça. Na cabeça, os traços são maiores e mais grossos, inclusive quando elimina.
- **Número de dano:** sobre o inimigo atingido, só na tela de quem causou o dano, somando apenas o próprio dano. Soma o dano que o server aplicou (no golpe final, só a vida que restava) e é arredondado só na tela. Branco se o último acerto foi no corpo, amarelo e um pouco maior se foi na cabeça, vermelho na eliminação. Enquanto o alvo tem escudo, o número fica azul (na cabeça, continua maior) e tem em cima um ícone de escudo, desenhado por código, que pulsa a cada acerto. No golpe que quebra o escudo, aparece um escudo rachado cujas metades se soltam e caem girando, cada uma para o seu lado, sumindo rápido, e o número, sem zerar o acumulado, volta às cores acima. Se outro jogador quebrar o escudo, o número deixa de ser azul e o ícone some. Valores em `src/shared/CombatFeedbackConfig.luau`. Há um número por alvo, e ele fica escondido quando parede, bloco ou cenário tampam o inimigo (a cabeça e o corpo). Após 2 s sem novo acerto, gira caindo para baixo e some; o acerto seguinte começa do zero. Quando o inimigo morre, inclusive eliminado por outro jogador (o número mantém a cor), ele fica 0,3 s (valor inicial) parado no lugar da morte e então cai. Ao renascer, o inimigo começa zerado. Morrer limpa os próprios números. Valores iniciais em `src/shared/CombatFeedbackConfig.luau`.
- **Ao ser atingido:** vinheta vermelha rápida nas bordas, mais forte com mais dano, sem cobrir o centro, e um arco vermelho em volta da mira apontando o atacante por 1 s, que acompanha o giro da câmera. Há um arco por atacante, e um novo acerto dele renova o arco; a posição do atacante é a do momento do acerto, enviada pelo server. Queda, reset e troca de time não geram nada, e morrer limpa os dois. Valores iniciais em `src/shared/CombatFeedbackConfig.luau`.
- **Ponto:** com a pá, o bloco ou as mãos vazias, há só um ponto pequeno no centro, que some correndo. Com o jogador morto e antes do primeiro spawn, não há tracinhos nem ponto.
- **Mira da pá:** tocar golpeia o bloco sob o ponto. Com a pá equipada, o bloco que o golpe atingiria ganha um contorno, só quando está ao alcance e pode ser destruído pela pá. A pilha de terra do próprio time, ao alcance, ganha o contorno no montinho inteiro.
- **Contador de terra:** sem barra: um cubo de terra e, à direita, a quantidade sobre o máximo carregado (ex.: `30/60`), fica logo acima da vida, com mouse e teclado e no celular por toque, e no canto inferior esquerdo no tablet por toque, sem capturar toques. Ao ganhar terra (de qualquer fonte), um `+1` (ou o total ganho) sobe e o número anima; ao gastar, o número anima e pisca vermelho. O estoque do nascimento não anima. Aparece com o jogador vivo, com qualquer item; some antes do primeiro spawn, com o jogador morto e na tela de loadout. Valores em `src/shared/DirtCounterConfig.luau`.
- **Barra de recarga:** durante a recarga da arma na mão, uma barra bem pequena abaixo da mira enche da esquerda para a direita, no tempo de recarga da arma. Some ao terminar ou quando a recarga é cancelada. Valores em `src/shared/CombatHudConfig.luau`.
- **Caveiras de eliminação:** ao eliminar um jogador ou boneco de teste, uma caveirinha branca com contorno vermelho (`rbxassetid://92250776853682`) aparece abaixo da mira, só na tela de quem eliminou. O server confirma a eliminação. Eliminações seguidas acumulam caveiras lado a lado, até 3; a partir da quarta, elas se juntam, na hora, em uma só com o total ao lado (`x4`, `x5`...). A sequência some após 4 s sem nova eliminação (valor inicial) ou na morte.
- **Moedas na eliminação (só visual, o sistema de moedas ainda não existe):** `+50 Coins` à direita e acima da mira. Na sequência, o mesmo total sobe contando (`+100`, `+150`), sem um `+50` separado. Some e zera junto com as caveiras.
- **Impacto na eliminação:** um anel se abre a partir da mira e as bordas da tela dão um brilho rápido. A câmera não treme, para não mexer na mira. Valores dos três efeitos em `src/shared/CombatHudConfig.luau`.
- **Barra de vida:** a padrão do Roblox fica desativada, e o jogo tem o próprio indicador (ver Vida).
- **HUD (demais elementos):** A definir
- **Killfeed:** no canto superior direito, mostra a todos `matador, ícone da arma, vítima` nas eliminações feitas por um jogador, inclusive de bonecos de teste. Nomes na cor do time, ou brancos sem time. No máximo 5 linhas; cada uma fica 5 s e sai com animação para a direita, assim como a mais antiga quando chega a sexta. Nomes longos são cortados com reticências. A lista de jogadores do Roblox fica desativada, para não cobrir o killfeed. Ele aparece também por cima da tela de loadout.
- **Idioma do jogo:** inglês (UI e mensagens ao jogador).
- **Suporte a outras plataformas:** A definir

## Scoreboard

- **O que mostra:** os jogadores da partida em duas colunas, o próprio time à esquerda e o adversário à direita (sem time, `BLUE` à esquerda), com os títulos `BLUE` e `RED` na cor do time. Cada linha tem o `DisplayName` (nomes longos cortados com reticências), `Score`, `Kills`, `Assists` e `Deaths`, e a do próprio jogador fica destacada. Jogador sem time e bonecos de teste não aparecem.
- **Ordem:** mais pontos; no empate, mais kills, depois menos deaths, depois o nome.
- **Pontos (valores iniciais, em `src/shared/ScoreConfig.luau`):** 50 por kill, mais 25 se o tiro final foi na cabeça, e 20 por assistência. São os mesmos valores mostrados na tela ao eliminar. Kill com a pá conta; bonecos de teste não pontuam, embora a tela de eliminação continue mostrando `+50 Coins` neles. A assistência é a das Estatísticas. Cura e outras ações passam a dar pontos no futuro.
- **Contagem:** feita só pelo server, em memória, separada das estatísticas salvas. Queda do mapa e reset somam death; a troca de time não. Trocar de time mantém os números; quem sai do servidor começa do zero ao voltar. Enquanto não há modos de jogo, a partida dura o tempo do servidor.
- **PC:** aparece enquanto o `Tab` está segurado. Não bloqueia nenhuma ação.
- **Toque:** um botão no topo, ao lado do de Settings, abre e fecha; só aparece para quem joga por toque. Aberto, bloqueia as mesmas ações do menu de Settings, e o personagem continua andando. Na tela de loadout, o toque também não atravessa o quadro.
- **Quando abre:** vivo, morto, antes do primeiro spawn e na tela de loadout. Não abre com o chat em uso (`Tab`) nem com o Settings aberto; abrir o Settings ou perder o foco da janela o fecha.
- **Visual:** o estilo do menu de Settings (`docs/refs/ui/Loadout/`), acima do killfeed. As 15 linhas por coluna cabem em 667x375 sem rolagem. Medidas em `src/shared/ScoreboardConfig.luau`.

## Menu de Settings

- **Abertura:** botão arredondado no topo, à esquerda, ao lado dos botões do Roblox, com um ícone de engrenagem, ou a tecla `Y`, que abre e fecha o menu e não age com o chat em uso. O "Y" no botão aparece só para quem joga com mouse e teclado.
- **Quando abre:** em qualquer momento: vivo, morto, antes do primeiro spawn e na tela de loadout.
- **Enquanto aberto:** ficam bloqueados o tiro, a pá, a colocação de bloco, o scroll de troca de item e as teclas de ação (troca de item, recarga, mira, corrida e as das features desativadas), assim como os botões de toque dessas ações. Abrir solta o tiro segurado, desfaz a mira e para a corrida; fechar não retoma a ação. O personagem continua andando, pulando e vulnerável.
- **Cursor:** livre com o menu aberto; ao fechar, volta ao que a situação pede.
- **Visual:** no estilo da referência `docs/refs/ui/Loadout/`: header escuro com transparência 0,15, fundo preto com 0,4, categorias à esquerda (`Sound`, `Graphics` e `Controls`) e um cartão por ajuste à direita. No toque, fica no alto e à esquerda, mais baixo, longe dos botões de ação e sem cobrir o círculo do analógico de movimento; o que não cabe é alcançado rolando a lista. Fica acima da tela de loadout e abaixo do killfeed. Valores em `src/shared/SettingsConfig.luau`.
- **Para crianças e celular:** textos simples, um ícone (símbolo da fonte) em cada ajuste e categoria, letras grandes e todos os alvos de toque com pelo menos 44 px. O menu cabe em 667x375 sem cobrir os botões de ação, o pulo e o círculo do analógico; pode cobrir a barra de itens.
- **Controles deslizantes:** dá para arrastar ou tocar em `−` e `+`, que andam 10 nos volumes e 5 na sensibilidade (valores iniciais) e param no mínimo e no máximo. Deslizar o dedo na vertical sobre a barra rola a lista sem mudar o valor; um toque simples salta para o ponto ao soltar. Em telas baixas, as categorias também rolam.
- **Reset:** botão no header que volta todos os ajustes ao padrão com um toque, sem confirmação, e salva.
- **Volumes:** `Music` e `Sounds`, separados, de 0 a 100% (padrão 100%, o som sem ajuste), com efeito na hora. `Sounds` cobre tiro, saque, recarga, golpe e quebra da pá, impacto, som de acerto e os sons padrão do personagem. O jogo ainda não tem música; o controle `Music` já vale para as futuras.
- **Gráficos:** `Quality` em `Low` ou `High` (padrão `High`), na categoria `Graphics`, com efeito na hora e sem renascer. O `Low` desliga só enfeites: fumaça ao colocar bloco, poeira e faísca do impacto, pedacinhos de terra na quebra, riscos de vento da corrida, os sinais de `+` da Caixa médica e sombras. Continuam: o brilho azul do escudo recebido, sons, número de dano, vinheta, arco de direção, clarão, rastro, highlights, a reação do bloco ao tiro, o encolhimento do bloco quebrado, o campo de visão maior ao correr e a esfera, a barra de vida da Caixa médica e o brilho de cura dela. A escolha é de cada jogador e não muda o que os outros veem nem dano, acerto ou colisão. Efeitos já em andamento podem terminar.
- **Salvamento:** as settings são salvas por jogador e validadas no server. Se o carregamento falhar, valem os padrões e o que está salvo não é sobrescrito.
- **Sensibilidade:** `Look Speed` (normal) e `Aim Speed` (mira), na categoria `Controls`, de 20% a 300% em passos de 5%, com efeito na hora. Padrões: 100% na normal e 70% na de mira. Os mesmos valores valem no mouse e no toque. Fora da mira vale a normal; mirando pela arma, só a de mira, sem multiplicar pela normal. O valor do controle é o que vale, igual em todas as armas, sem redução automática pelo campo de visão. Gamepad e setas do teclado ficam fora do ajuste.

## Progressão e monetização

- **Ideia:** vender respawn instantâneo (sem a espera de 5 segundos).
- **Ideia futura (não implementada):** vender aumento do limite de blocos carregados por Robux. Formato: A definir
- **Demais itens e progressão:** A definir

## Arte e áudio

- **Estilo visual:** estilo Roblox. Detalhes: A definir
- **Personagens:** todos no modelo R6, inclusive os bonecos de teste. O corpo do jogador é sempre o R6 padrão: as malhas de corpo do avatar (`CharacterMesh`) são removidas ao nascer.
- **Capacete:** todos os personagens usam um capacete militar na cor do time (vermelho nos bonecos de teste), só visual: não protege nem muda a área de acerto, e os tiros o atravessam. Chapéus e cabelos do avatar são removidos; óculos, itens de rosto, de costas e os demais ficam. O próprio jogador não o vê em 1ª pessoa.
- **Braços na 1ª pessoa:** só com a cor de pele do avatar, sem camisa.
- **Sons das armas:** saque, tiro e recarga, ouvidos por quem está perto. Cada arma tem uma pasta em `ReplicatedStorage.Sounds` com o nome dela (ex.: `M4A1`, usada pelo rifle), com `<Nome>Equip`, `<Nome>Shoot` e `<Nome>Reload`. Guardar a arma ou morrer interrompe o som da recarga. Alcance (valores iniciais, em `src/shared/WeaponSoundConfig.luau`): tiro 250 studs, saque e recarga 40 studs.
- **Demais áudios:** A definir

## Ideias futuras

A definir
