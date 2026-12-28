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
- Quem morre deixa a arma primária no chão (ver Armas no chão).
- Botão `Edit Loadout` durante a morte: quem toca nele não renasce sozinho, só ao tocar em `Deploy`, nunca antes dos 5 segundos contados da morte. A tecla `T` vale como esse botão.
- Queda do mapa e reset contam como morte.
- **Proteção ao nascer:** `ForceField` de 3 segundos. Atirar durante a proteção a cancela.
- **Corpo:** some da tela de todos no momento da morte, inclusive o dos bonecos de teste.
- **Câmera de morte:** fica no local da morte até o respawn e só gira, acompanhando quem eliminou o jogador, que ganha um highlight vermelho visível através das paredes. Sem eliminador (queda, reset, troca de time), fica parada e sem highlight. Quem está na tela de loadout quando o respawn é liberado vê o fundo escurecer por completo, e a câmera para de acompanhar o eliminador e tira o highlight. A mira e os botões Fire e Reload ficam escondidos até o respawn, e também antes do primeiro spawn.

## Vida

- **Regeneração:** substitui a do Roblox, para todos os jogadores. A vida só começa a voltar, a 1 por segundo, após 10 s sem tomar dano, até o máximo; um novo dano reinicia a espera, inclusive durante a regeneração. Golpe barrado pela proteção ao nascer não conta como dano. É decidida no server (valores iniciais, em `src/shared/HealthConfig.luau`). Os bonecos de teste não mudam.
- **Vida na tela:** no canto inferior esquerdo, sem ícone: uma barra fina, no estilo de `docs/refs/ui/Progressbar/`, sem texto. A barra é verde; com 30% da vida ou menos (valor inicial), fica vermelha. No toque fica mais alta, acima do analógico de movimento; com mouse e teclado, em janela estreita, sobe para cima da barra de itens. Visível só com o jogador vivo: some antes do primeiro spawn, com o jogador morto e na tela de loadout. Valores em `src/shared/HealthConfig.luau`.
- **Escudo:** até 50 pontos (valor inicial, em `src/shared/HealthConfig.luau`). O jogador nasce sem escudo, ele não se regenera, e morrer o zera. Os bonecos de teste nascem com o escudo cheio, e o imortal o recupera junto com a vida.
- **O que o escudo absorve:** tiros e pá de inimigos, e a explosão da granada, inclusive a própria. O dano sai primeiro do escudo, e o que passar dele no mesmo golpe vai para a vida. Queda, reset e troca de time não passam por ele. Golpe barrado pela proteção ao nascer não gasta escudo.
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
- **Blocos destruídos:** qualquer bloco quebrado pelo jogador, por pá, tiro ou granada, inclusive os colocados.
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
- **Seções (nesta ordem):** `Primary`, `Secondary`, `Gadgets` e `Throwables`. Não há seção de blocos.
- **Ver e equipar:** a tela abre em `Primary`. Tocar em um card só mostra o item; `Equip` o equipa. O `Deploy` usa os itens equipados (exceção temporária: a arma pega do chão vale até a morte, ver Armas no chão). Enquanto o `Deploy` está em andamento (`Deploying...`), o `Equip` fica apagado e não reage; se o server recusar ou o nascimento demorar demais, volta a funcionar.
- **Atributos:** dano (no corpo), cadência, recarga e pente, lidos de `src/shared/WeaponConfig.luau`. Barra mais cheia é melhor (na recarga, menos tempo). Limites das barras e medidas em `src/shared/LoadoutConfig.luau`.
- **Armas bloqueadas:** o card já tem o estado com cadeado e preço, sem uso por enquanto: nenhuma arma é bloqueada.
- **Escolhas:** uma arma primária, uma arma secundária, um gadget e um arremessável (ver Arremessáveis). A Caixa médica e a granada vêm liberadas e já marcadas; a fumaça vem liberada, sem estar marcada. O gadget segue a regra das armas: trocado em vida, vale no próximo nascimento, e a escolha vale só para a sessão. O server recusa gadget inexistente ou bloqueado.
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
| Recarga           | 1,8 s         | 1,7 s        | 1,2 s        |
| Alcance           | 300 studs    | 300 studs    | 300 studs    |
| Saque             | 0,35 s       | 0,35 s       | 0,25 s       |

- **Munição:** reserva sem limite. Cada arma tem o próprio pente, e todos enchem a cada nascimento. Só no nascimento: a arma pega do chão vem com as balas que tinha.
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
- **Troca de item:** pela barra própria, embaixo, no centro, no lugar da barra do Roblox. Tem 6 slots fixos: 1 arma primária (rifle ou AK47), 2 pistola, 3 pá, 4 gadget, 5 arremessável (granada ou fumaça) e 6 bloco. Toca-se no slot (ou clica-se, com o cursor livre), usam-se as teclas 1 a 5 (slots 1 a 5) e `B` (martelo, slot 6) ou o scroll do mouse; em 1ª pessoa no PC o cursor fica preso no centro, então a troca é pelas teclas ou pelo scroll. Escolher o item equipado pelo slot ou pela tecla o guarda, e o scroll para baixo avança e para cima volta, dando a volta nas pontas e pulando o gadget em recarga e o arremessável sem unidades; ele não guarda o item. Gadget em recarga não pode ser sacado (ver Gadgets). O jogador nasce com a primária na mão.
- **Barra de itens:** cada item aparece em miniatura 3D, o equipado fica maior e com o nome acima, o slot 6 (martelo) não mostra número (a terra aparece no contador de terra), o slot de cada arma mostra as balas no pente, a arma equipada em recarga mostra um anel e o gadget em recarga mostra o anel mesmo guardado. A barra some antes do primeiro spawn, na tela de loadout e com o jogador morto. No celular, os botões de toque ficam acima dela, em posições próprias que não cobrem a mira.
- **Sem arma na mão:** com a pá, o bloco, o gadget, a granada ou as mãos vazias, não há tiro nem recarga, e os botões `Fire` e `Reload` ficam escondidos.
- **Tempo de saque:** o da tabela nas armas e 0,25 s na pá, no bloco, no gadget e na granada. Sempre que o item aparece na mão, inclusive no respawn, ainda não se atira, não se cava, não se coloca nem se usa o gadget. A recarga não é bloqueada.
- **Troca durante a recarga:** guardar uma arma cancela a recarga dela e o pente fica como estava. Com o pente vazio, ela recomeça do zero ao sacar de novo.
- **Sensação na primeira pessoa:** recuo só visual (não desloca a mira) e balanço suave da arma e da câmera.
- **Mira pela arma (rifle, AK47 e pistola, só em 1ª pessoa):** o botão direito mira enquanto segurado; no toque, o botão `Aim` liga e desliga. A arma vai suavemente ao centro da tela (na pistola, com alça e massa alinhadas; no rifle, que usa uma mira red dot no lugar da alça, e na AK47, que usa a mira holográfica, com o ponto vermelho no centro), os tracinhos da mira somem (o marcador de acerto continua) e o tiro segue para o centro. A precisão melhora (ver Precisão ao mirar); dano, cadência e alcance não mudam.
- **Mira holográfica (AK47):** no lugar da alça e da massa, a AK47 tem uma mira óptica de janela com retículo vermelho (anel e ponto central); ao mirar, o retículo fica no centro da tela. É fixa, só visual, e não muda precisão, zoom nem dano. Os outros jogadores veem a mira na arma, sem o retículo. Código em `src/shared/Modules/HolographicSightModule.luau`.
- **Efeitos ao mirar (valores iniciais, editáveis em config):** campo de visão de 50 no rifle e na AK47 e 58 na pistola (normal: 70); o jogador anda a 12 (normal: 16); sensibilidade da câmera a do controle `Aim Speed` do menu de Settings (padrão 70%, ou seja, 30% mais lenta); recuo e balanço atenuados. É possível mirar durante o saque.
- **Inclinação lateral (valor inicial: 8 graus):** mirando e andando para a direita, a arma inclina para a direita; para a esquerda, para a esquerda. Parado, ou só para a frente e para trás, fica reta. É só visual: a alça e a massa continuam no centro.
- **O que desfaz a mira:** recarga, troca de item, morte, 3ª pessoa, pedido de corrida e perda de foco da janela. Na recarga, o botão direito ainda segurado volta a mirar no fim dela; o `Aim` fica desligado.

## Armas no chão

Valores iniciais, em `src/shared/DroppedWeaponConfig.luau`.

- **Quando cai:** toda morte deixa a arma primária no local, uma vez por vida: tiro, pá, arame farpado, reset, queda e troca de time. Cai a primária carregada naquela vida (a do nascimento ou a pega do chão), mesmo guardada, e não a escolha atual do loadout. Morrer recarregando deixa o pente como estava. Morte antes da entrega dos itens, troca de time já morto e saída do servidor não deixam arma; as que o jogador já tinha no chão continuam até expirar.
- **Bonecos de teste:** deixam rifle ou AK47, sorteado, com pente sorteado de 0 ao máximo, sem mostrar arma na mão.
- **No chão:** assenta no local da morte; no ar, cai até o apoio abaixo. Se o apoio for quebrado, cai até o próximo, sem reiniciar o tempo; sem apoio (queda do mapa), some. Não colide, não para tiro nem golpe, não atrapalha a construção nem a queda das caixas e não toma dano. É vista pelos dois times.
- **Queda:** toda arma largada sai da altura do tronco ou da mão e cai em linha reta, já deitada e sem girar, até o apoio, em 0,25 s. Quando o apoio é quebrado, ela cai de onde estava. A queda também aparece no gráfico `Low`. Para deitada, virada para um lado sorteado pelo server, igual para todos, que não muda se cair de novo. A animação é só visual: o prompt, o tempo e a validação valem no ponto de apoio. Quem chega depois vê a arma já parada.
- **Tempo:** 20 s. Nos últimos 5 s pisca de leve pela transparência, também no gráfico `Low`. No máximo 40 armas no chão; ao passar, a mais antiga some.
- **Pegar:** qualquer jogador vivo, dos dois times; só um consegue, o primeiro pedido aceito pelo server. `E` no teclado ou toque, segurando 0,4 s, a até 5 studs, num prompt próprio pequeno (símbolo de trocar sobre a miniatura da arma, e a tecla). Com mouse e teclado, o prompt responde só ao `E`, e o clique sobre ele atira normalmente. Indisponível com o jogador morto, antes do primeiro spawn e com o menu de Settings ou a tela de loadout abertos (e com o Scoreboard aberto no toque).
- **Troca:** a primária atual cai no lugar da que foi pega, com 20 s novos e o próprio pente. Vale para armas iguais (os pentes se trocam). A pega é sacada na hora, com o tempo de saque normal; com o pente vazio, a recarga começa no saque. Pegar não interrompe a corrida nem cancela a proteção ao nascer; a recarga em andamento é cancelada e a mira se desfaz.
- **Até quando vale:** até a morte; o renascimento volta ao loadout escolhido, com o pente cheio, e a escolha não muda. Kills contam para a arma usada. Quando o desbloqueio por nível existir, dá para pegar uma arma ainda não desbloqueada e usá-la até morrer.
- **Segurança:** queda, posse, pente, distância, visão e tempo são decididos e validados no server.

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
| `Sandbags`   | 4     | 2 x 1 x 1 | 1200             |
| `Barbed Wire` | 3    | 2 x 1 x 1 | 225 (só a pá)    |

- **Visual:** simples. A parede é uma chapa ondulada enferrujada, com postes e travessa de madeira. A rampa é uma tábua inclinada de madeira, com ripas, vazada por baixo. A barricada são saquinhos de areia arredondados, em quatro fiadas desencontradas (16 peças; a malha do saco é `ReplicatedStorage.Models.Sandbag`, importada de `assets/models/Sandbag.obj`); o arame farpado é um rolo de anéis redondos no chão, preso em três estacas de madeira, com dois fios esticados entre elas (81 `Part`s, das quais 16 são farpas).

- **Menu:** pequeno, só com o martelo na mão: a anterior, o nome e o custo no meio, a próxima, dando a volta nas pontas. No teclado, `Q` e `E` (com um prompt de `E` na tela, o `E` é do prompt), com o menu sutil; no toque, ele é destacado e as setas são tocáveis. A escolha vale para a sessão.
- **Direção:** a construção fica virada para onde o jogador olha, em uma das quatro direções da grade. A rampa sobe para longe dele. A parede e a rampa, com 2 blocos de largura, ocupam a célula mirada e a da direita; se ali não couber, a mirada e a da esquerda.
- **Apoio:** basta uma parte encostada no chão ou em um bloco, ou uma construção na célula de baixo ao lado. Quebrar a de baixo deixa a de cima flutuando.
- **Parede na linha da grade:** a parede fica entre duas células, na borda da célula mirada do lado de quem constrói, e não ocupa nenhuma: rampas e blocos encostam nela dos dois lados. Não se constrói parede sobre outra, sobre um jogador, sobre o cenário ou com terra dos dois lados.
- **Encaixe:** como no Fortnite. Mirando uma parede com a parede escolhida, a nova vai em cima dela. Mirando uma rampa com a rampa escolhida e olhando no sentido da subida, a nova continua para a frente e para cima; olhando para o vazio em cima de uma rampa, vale a que está sob os pés. A rampa pode nascer onde o próprio construtor está. O limite de altura é o mesmo dos blocos: 500 studs (83 peças empilhadas).
- **Dano:** tiros (o mesmo dano em bloco da arma), pá (75 por golpe) e granada (150 por explosão; 600 na barricada). Os dois times danificam qualquer construção. A exceção é o arame farpado, que não leva dano de tiro (ver Arame farpado). A cada tiro ou golpe de pá que não a destrói, a construção dá um tranco curto e firme, bem sutil, sem mudar de tamanho (a textura fica fixa); é só visual e não muda a colisão.
- **Vermelho do dano:** a construção não tem barra de vida. Ela fica avermelhada conforme perde vida, sem chegar a um vermelho forte nem quando está quase destruída, e volta à cor normal conforme regenera. Visto por todos (`MaxTint` em `src/shared/ConstructionConfig.luau`).
- **Regeneração (valores iniciais):** após 10 s sem tomar dano, a construção recupera 3 de vida por segundo, até o máximo; um novo dano reinicia a espera. É decidida no server. O bloco de terra não regenera.
- **Devolução:** se o dano final for do próprio dono, por pá, tiro ou granada, ele recebe 50% do custo em terra, arredondando para baixo. Se for de um inimigo ou aliado, ninguém recebe nada. A pá não coleta terra ao bater em construção.
- **Barricada (`Sandbags`):** cobertura baixa de 6 studs de comprimento, 3 de altura e 1,5 de espessura. Fica na linha da grade, como a parede, com as mesmas regras de apoio e ocupação, e empilha mirando uma barricada com a barricada escolhida (duas dão 6 studs). Leva 80 tiros, 16 golpes de pá ou 2 granadas (600 por explosão; a regeneração começa após 10 s sem dano, então um intervalo maior exige uma terceira).
- **Bloco único:** continua sendo terra, com as regras dos blocos.
- **Limite e estatísticas:** cada construção conta 1 no teto de 600. Construções colocadas e destruídas não entram nas estatísticas.

### Arame farpado

Valores iniciais, em `src/shared/BarbedWireConfig.luau` e `src/shared/ConstructionConfig.luau`.

- **Peça:** rolo de 6 studs de comprimento, 2 de altura e 3 de espessura, com estacas de madeira que passam um pouco dele. Ocupa as duas células em que é colocado, e não a linha da grade. Não colide. Pode ser colocado em qualquer apoio válido (chão, bloco ou construção); nada é construído na célula dele, ele não serve de apoio para blocos nem construções e fica flutuando se o apoio sair.
- **Destruição:** a pá, em 3 golpes, dos dois times, ou uma granada inimiga, de uma vez (a do próprio time não o afeta). A bala atravessa o arame, sem dano, impacto, som, tranco nem vermelho, e acerta o que estiver atrás.
- **Pá:** a área de acerto é o volume do rolo, e um golpe que alcança o arame antes do corpo acerta o arame. O arame não faz o server recusar um golpe no corpo de um inimigo que está dentro dele.
- **Efeito:** vale para os inimigos do time em que o arame foi construído; o dono e o time dele passam sem dano e sem lentidão. Com qualquer parte do corpo dentro do rolo, o inimigo toma 8 de dano a cada 0,5 s e anda a 8, inclusive parado (vale a velocidade mais lenta: agachado continua 6), e a corrida para e não recomeça. Ao sair, volta ao normal. Pular por cima sem encostar não causa nada, e o pulo não é bloqueado. Arames sobrepostos não somam, e sair e entrar de novo não acelera o dano.
- **Dano:** o escudo absorve primeiro, e o dano conta para a regeneração de vida e a pausa da Caixa médica. A proteção ao nascer barra o dano, mas não a lentidão. Bonecos de teste inimigos também tomam dano, sem contar estatísticas.
- **Retorno:** a vítima tem a vinheta e o som de dano, sem arco de direção. O dono não vê marcador de acerto nem número de dano.
- **Morte:** conta para o dono, com `Barbed Wire` no killfeed, kill, +50 pontos, `+50` na tela e caveira, sem som de eliminação, e a câmera de morte fica parada, sem destacar ninguém. A assistência segue a regra normal, e o dano do arame conta como dano do dono.
- **Dono que troca de time ou sai:** o arame fica no mapa, no time original, e passa a valer contra o ex-dono. Se o dono saiu do servidor, ou se trocou de time e a vítima é ele mesmo ou um colega atual dele, ninguém ganha a kill; só a morte conta.
- **Segurança:** contato, dano, lentidão e kill são decididos só no server.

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
- **Destruição:** 5 tiros ou golpes de pá de inimigos, somados, ou uma explosão de granada inimiga sem cobertura, de uma vez. O dono e os aliados não causam dano. A caixa para as balas de todos, sem marcador de acerto nem número de dano. Golpear a caixa inimiga com a pá cancela a proteção ao nascer de quem golpeia. Uma barra de vida sobre ela, de tamanho fixo na tela, é vista pelos dois times, escondida por paredes e blocos, e some a mais de 125 studs da câmera.
- **Sons:** soltar a caixa toca `ReplicatedStorage.Sounds.DeployEquipmentSound` no local dela, ouvido só por quem está perto (até 40 studs, valor inicial). Quem é curado ouve o `HealSound`, só ele; o som toca junto com cada cura, recomeçando do início, sem se sobrepor. Quando inimigos destroem a caixa, o `CrackSound` toca no local dela, ouvido só por quem está perto (até 40 studs, valor inicial); substituir a caixa, trocar de time, sair ou cair do mapa não o toca.
- **Caixa de Shields (`Shield Box`, segundo gadget):** segue as regras de soltar, colisão, limite, duração, destruição e sons de soltar e destruir da Caixa médica, sem área e sem cura. Além de quando inimigos a destroem, o `CrackSound` toca quando o estoque zera. A recarga dela é de 90 s (valor inicial). Pode ser solta e usada em qualquer lugar do mapa, não só perto da base. Visual de `src/shared/Models/ShieldBox.model.json`: o mesmo estilo e tamanho, em azul e com um escudo. Valores em `src/shared/ShieldBoxConfig.luau` (iniciais), o que as caixas têm em comum em `src/shared/DeployableBoxConfig.luau` e a recarga em `src/shared/GadgetConfig.luau`.
- **Estoque:** 9. Cada uso aceito gasta 1 e enche uma barrinha do escudo (1/3 do máximo), até o máximo; no 0, a caixa é destruída.
- **Uso da caixa:** só o dono e os aliados veem o prompt e o ícone e conseguem usar. `E` no teclado ou toque, segurando 1 s, a até 8 studs, com o estoque restante no texto; cada aperto vale um uso, o server limita os usos seguidos, valida time, distância, visão e estoque. Com o escudo cheio, o prompt some. Usar não interrompe a corrida nem a mira e não cancela a proteção ao nascer. O menu de Settings e a tela de loadout bloqueiam o prompt.
- **Uso com o martelo:** com o prompt na tela, `E` não troca a construção; ao usar o prompt, o jogador saca a arma primária. Longe da caixa, `E` funciona como sempre. A regra vale para todo prompt de `E`, inclusive o de arma no chão, e `Q` continua trocando.
- **Caixa e arma no chão:** com as duas ao alcance, aparece só o prompt da mais próxima.
- **Ícone da caixa:** um escudo pequeno sobre ela, só para o time do dono, escondido por paredes e blocos. Tem tamanho fixo na tela, sem crescer nem encolher com a distância, e some a mais de 125 studs da câmera.
- **Gadgets futuros:** outros serão adicionados depois, como uma torreta.
- **Preço e o que a compra dá (uso único ou posse permanente):** A definir
- **Pontuação (XP) do dono por curar:** A definir, com o sistema de XP
- **Se o inimigo pode destruir os próximos gadgets, com que vida e dano:** A definir
- **Regeneração de vida padrão do Roblox:** desativada (ver Vida)

## Arremessáveis

O jogador leva um só tipo de arremessável, escolhido no loadout, no slot 5. Existem a granada (`Grenade`), liberada e já marcada, e a fumaça (`Smoke`), liberada; preços: A definir, com o sistema de moedas. A incendiária fica para depois. Valores iniciais, em `src/shared/ThrowableConfig.luau`. As unidades, o arremesso, o voo, a linha e o dono valem para as duas; dano, mundo, eliminação, retorno e efeitos abaixo são só da granada (a fumaça está em Fumaça).

- **Unidades:** 2 por nascimento, repostas só ao renascer. Sem unidades, o slot fica apagado com `0`, o scroll o pula e tocar nele ou na tecla `5` mostra `You're out of grenades`.
- **Arremesso:** toque ou clique, com saque de 0,25 s e 1 s entre arremessos. Depois de arremessar, volta ao item anterior. Interrompe a corrida e a mira e cancela a própria proteção ao nascer. Os menus que bloqueiam o gadget bloqueiam a granada.
- **Voo:** em arco, com quique, alcance de cerca de 60 studs; explode 2,5 s após o arremesso. Quica em cenário, blocos, construções e caixas e atravessa personagens e arame farpado.
- **Linha:** pontilhada, sempre que a granada está na mão, até o primeiro impacto. Só o dono a vê.
- **Dano em personagens:** 100 até 4 studs do centro, caindo em linha reta até 30 aos 14 studs. Cobertura que tape o corpo todo (bloco, construção ou cenário) anula o dano; caixas, personagens e arame não protegem. Aliados não sofrem dano; o dono sofre dano total. O escudo absorve primeiro e a proteção ao nascer barra o dano.
- **Mundo:** blocos de terra com o centro a até 6 studs quebram, sem dar terra. Construções dos dois times levam 150 nos 14 studs (a barricada, 600), mesmo atrás de cobertura, e destruir a própria devolve 50% do custo. Caixas inimigas sem cobertura e arame inimigo são destruídos de uma vez; os do próprio time ficam intactos. A pilha de terra é indestrutível.
- **Eliminação:** `Grenade` no killfeed, +50 pontos, assistência normal, sem headshot, conta nas estatísticas por arma, e a câmera de morte destaca quem arremessou. Morrer pela própria granada conta só a morte.
- **Retorno:** número de dano por alvo, um só marcador e som de acerto por explosão, e o arco de dano aponta para a explosão.
- **Dono:** se morrer com a granada no ar, ela explode e a kill conta; se trocar de time, ela segue valendo pelo time do arremesso (quem virou aliado dele não dá kill); se sair do servidor, ela some.
- **Efeitos:** explosão em blocos, vista por todos, com o som `ReplicatedStorage.Sounds.ExplosionSound`, sem tremor de câmera. No gráfico `Low` saem a fumaça e os pedacinhos; o clarão e a linha continuam.

### Fumaça

Valores iniciais, em `src/shared/SmokeConfig.luau`.

- **Abertura:** mesmo arremesso da granada; abre 2,5 s depois, sem explosão nem som, no ponto decidido pelo server, para todos.
- **Nuvem:** irregular, com cerca de 9 studs de raio, na cor do time de quem arremessou, por 12 s. No máximo 12 no servidor; ao passar, a mais antiga sai. Balas, pá e jogadores a atravessam, ela não causa dano e não é recortada por paredes.
- **Visual:** fumaça estilizada, sem partículas: um miolo e gomos opacos de tamanhos variados, em 3 tons da cor do time puxados para o cinza, com fiapos semitransparentes na borda, revolvendo devagar. Abre se expandindo e, nos últimos 2,5 s, os gomos sobem, encolhem e se esvaem. Só as peças opacas tampam a visão, com a mesma cobertura no `Low`, no `High` e em qualquer aparelho.
- **Câmera dentro:** a tela fica quase toda coberta na cor do time, só com o HUD por cima, inclusive na câmera de morte. Some tudo do mundo, inclusive o losango dos aliados e o highlight do eliminador.
- **Câmera fora, olhando através:** somem o número de dano, o contorno dos aliados e os ícones, a barra e o anel das caixas e da pilha de terra; o losango dos aliados e o highlight do eliminador continuam. Marcador e som de acerto não mudam.
- **Dono:** depois de aberta, a nuvem continua se ele morrer, trocar de time ou sair, com a cor do time do arremesso. Se morrer ou trocar de time com a fumaça no ar, ela abre; se sair do servidor, ela some.

## Terreno e escavação

- Cavar usa blocos removíveis, apenas em certas partes do mapa.
- A pá e os tiros causam dano em estruturas, terreno e blocos (apenas nas áreas permitidas).
- **Áreas escaváveis:** A definir
- **Blocos (versão inicial):** um único tipo, de terra, de 3x3x3 studs, com 75 de vida. São Parts, sem usar o Roblox Terrain.
- **Como quebrar:** 1 golpe de pá ou 5 tiros (15 por acerto, sem bônus de cabeça). Os dois times quebram qualquer bloco, e acertar um bloco não mostra o marcador de acerto.
- **Reação ao tiro:** a cada tiro que não quebra, o bloco quica para baixo e volta, no estilo desenho animado e infantil, sem mudar de tamanho (a textura fica fixa), e fica mais vermelho conforme perde vida; o vermelho final é moderado. O golpe de pá não tem quique nem vermelho.
- **Quebra (pop):** em toda quebra, por pá ou tiro, o bloco some na hora para o jogo, o visual dele encolhe e pedacinhos de terra voam. Todos veem. Na explosão de uma granada, todos os blocos atingidos somem na hora, mas só 12 encolhem e 6 soltam pedacinhos (valores iniciais, em `src/shared/BlockConfig.luau`).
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
- **Pontos na eliminação:** `+50` à direita e acima da mira. Na sequência, o mesmo total sobe contando (`+100`, `+150`), sem um segundo `+50` separado. Some e zera junto com as caveiras.
- **Impacto na eliminação:** um anel se abre a partir da mira e as bordas da tela dão um brilho rápido. A câmera não treme, para não mexer na mira. Valores dos três efeitos em `src/shared/CombatHudConfig.luau`.
- **Barra de vida:** a padrão do Roblox fica desativada, e o jogo tem o próprio indicador (ver Vida).
- **HUD (demais elementos):** A definir
- **Killfeed:** no canto superior direito, mostra a todos `matador, ícone da arma, vítima` nas eliminações feitas por um jogador, inclusive de bonecos de teste. Nomes na cor do time, ou brancos sem time. No máximo 5 linhas; cada uma fica 5 s e sai com animação para a direita, assim como a mais antiga quando chega a sexta. Nomes longos são cortados com reticências. A lista fica cerca de 32 px abaixo do canto, sempre, para o widget de XP caber acima (ver XP e nível). A lista de jogadores do Roblox fica desativada, para não cobrir o killfeed. Ele aparece também por cima da tela de loadout.
- **Idioma do jogo:** inglês (UI e mensagens ao jogador).
- **Suporte a outras plataformas:** A definir

## Scoreboard

- **O que mostra:** os jogadores da partida em duas colunas, o próprio time à esquerda e o adversário à direita (sem time, `BLUE` à esquerda), com os títulos `BLUE` e `RED` na cor do time. Cada linha tem o `DisplayName` (nomes longos cortados com reticências), `LVL` (ver XP e nível), `Score`, `Kills`, `Assists` e `Deaths`, e a do próprio jogador fica destacada. Jogador sem time e bonecos de teste não aparecem.
- **Ordem:** mais pontos; no empate, mais kills, depois menos deaths, depois o nome.
- **Pontos (valores iniciais, em `src/shared/ScoreConfig.luau`):** 50 por kill, mais 25 se o tiro final foi na cabeça, e 20 por assistência. São os mesmos valores mostrados na tela ao eliminar. Kill com a pá conta; bonecos de teste não pontuam, embora a tela de eliminação continue mostrando `+50` neles. A assistência é a das Estatísticas. Cura e outras ações passam a dar pontos no futuro.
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
- **Gráficos:** `Quality` em `Low` ou `High` (padrão `High`), na categoria `Graphics`, com efeito na hora e sem renascer. O `Low` desliga só enfeites: fumaça ao colocar bloco, poeira e faísca do impacto, pedacinhos de terra na quebra, riscos de vento da corrida, os sinais de `+` da Caixa médica e sombras. Continuam: o brilho azul do escudo recebido, sons, número de dano, vinheta, arco de direção, clarão, rastro, highlights, a reação do bloco ao tiro, o encolhimento do bloco quebrado, o campo de visão maior ao correr e a esfera, a barra de vida da Caixa médica, o brilho de cura dela e a nuvem e a cobertura de tela da fumaça. A escolha é de cada jogador e não muda o que os outros veem nem dano, acerto ou colisão. Efeitos já em andamento podem terminar.
- **Salvamento:** as settings são salvas por jogador e validadas no server. Se o carregamento falhar, valem os padrões e o que está salvo não é sobrescrito.
- **Sensibilidade:** `Look Speed` (normal) e `Aim Speed` (mira), na categoria `Controls`, de 20% a 300% em passos de 5%, com efeito na hora. Padrões: 100% na normal e 70% na de mira. Os mesmos valores valem no mouse e no toque. Fora da mira vale a normal; mirando pela arma, só a de mira, sem multiplicar pela normal. O valor do controle é o que vale, igual em todas as armas, sem redução automática pelo campo de visão. Gamepad e setas do teclado ficam fora do ajuste.

## Progressão e monetização

### XP e nível

Valores iniciais, em `src/shared/ProgressionConfig.luau`.

- **XP:** os pontos da partida (kill, bônus de headshot, assistência e os que surgirem) viram XP na hora, 1 XP por ponto. Eliminar um boneco de teste dá a mesma XP de uma kill (com o bônus de headshot), sem pontos no Scoreboard nem estatísticas; a assistência em boneco não existe (liga e desliga em `src/shared/ProgressionConfig.luau`). A XP não zera quando a partida reinicia.
- **Nível:** todos começam no nível 1, com 0 XP, sem cálculo retroativo sobre as estatísticas já salvas. Do 1 para o 2 são 500 XP, e cada nível seguinte pede 250 a mais (3.500 no total até o 5, 13.500 até o 10 e 52.250 até o 20). Não há nível máximo.
- **Salvamento:** só a XP total é salva, e o nível é derivado dela (mudar a curva muda o nível de quem já joga). A XP ganha enquanto os dados carregam é somada ao registro quando ele chega. Só o server conta e valida, e um registro que falhou ao carregar não é sobrescrito. Sem sessão de dados, não há barra, o `LVL` do Scoreboard mostra `-` e o chat não tem prefixo.
- **Widget:** aparece só ao ganhar XP, no canto superior direito, acima do killfeed, no estilo de `docs/refs/ui/Level/`: a XP dentro do nível (`1,234 / 2,000 XP`), a barra amarela e um losango com o nível. Fica 4 s, e um novo ganho reinicia o tempo. Aparece também com o jogador morto ou na tela de loadout, fica abaixo do Scoreboard e não captura toques. Carregar os dados não o mostra.
- **Subida de nível:** `Level Up!` com o número do nível ocupa o lugar do texto de XP por 2 s, o widget brilha (também no gráfico `Low`) e toca `ReplicatedStorage.Sounds.LevelUpSound`, só para o próprio jogador.
- **Nível dos outros:** na coluna `LVL` do Scoreboard e no prefixo do nome no chat (`[12] Nome:`), sem mudar cor, canal de time nem balões.

### Monetização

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
