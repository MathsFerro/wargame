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
- **Identificação:** cor no chat (com canal de time) e highlight nos aliados (contorno e leve preenchimento, em cor forte do time), que não atravessa paredes. Não há nome nem barra de vida acima dos personagens. O avatar não é pintado: cor de pele, roupa e acessórios ficam como são.

## Votação do modo de jogo

- Em um servidor novo, o modo da primeira partida é sorteado, sem votação.
- Quando a partida estiver perto de acabar, aparece um menu para votar entre os modos de jogo.
- O menu fica na tela por cerca de 20 segundos.
- Ele some quando o jogador escolhe um modo ou quando o tempo esgota.
- **Momento em que o menu aparece (placar que dispara a votação):** A definir
- **Empate ou ninguém votar:** A definir

## Morte e respawn

- Respawn automático após 5 segundos, com o mesmo loadout.
- Botão `Edit Loadout` durante a morte: quem toca nele não renasce sozinho, só ao tocar em `Deploy`, nunca antes dos 5 segundos contados da morte.
- Queda do mapa e reset contam como morte.
- **Proteção ao nascer:** `ForceField` de 3 segundos. Atirar durante a proteção a cancela.
- **Corpo:** some da tela de todos no momento da morte, inclusive o dos bonecos de teste.
- **Câmera de morte:** fica no local da morte até o respawn e só gira, acompanhando quem eliminou o jogador, que ganha um highlight vermelho visível através das paredes. Sem eliminador (queda, reset, troca de time), fica parada e sem highlight. A mira e os botões Fire e Reload ficam escondidos até o respawn, e também antes do primeiro spawn.

## Câmera

- **3ª pessoa desativada por enquanto:** o jogo fica só em 1ª pessoa, sem o botão `View` e sem a tecla `V`. As regras de 3ª pessoa abaixo valem quando ela for reativada (`IsEnabled` em `src/shared/CameraConfig.luau`).
- **Modos:** 1ª pessoa (padrão ao entrar) e 3ª pessoa, alternados por um botão na tela ou pela tecla `V`. O modo escolhido se mantém após o respawn. Não há zoom por scroll ou pinça nem Shift Lock.
- **Botão:** embaixo, à esquerda do Reload; fica oculto com o jogador morto e antes do primeiro spawn. Visual provisório.
- **3ª pessoa:** câmera sobre o ombro direito, a 10 studs (valor inicial), com o mesmo balanço suave da 1ª pessoa. O personagem gira com a câmera, e o tiro e a pá vão para o centro da mira, salvo obstáculo entre a cabeça e o alvo.
- **Pose de mira:** cabeça e braços que seguram item inclinam com a mira (até 60 graus, valor inicial); tronco, pernas e braço livre não inclinam. Os outros jogadores veem a inclinação mesmo de quem está em 1ª pessoa.
- **Item no personagem:** o item equipado (provisório, de blocos) aparece na mão, visível para os outros e, na 3ª pessoa, para o próprio jogador. Rifle, AK47, pistola e pá são segurados com as duas mãos (a pá deitada, com a lâmina à frente); o bloco, só com a mão direita. Sem item na mão, os braços seguem a animação normal; com o estoque de blocos zerado, o braço direito fica abaixado e o esquerdo segue a animação. Uma leve sobreposição entre braço e arma é aceita.
- **Pose só visual:** roda em cada client; o cálculo de acerto no server não considera a posição dos braços. Valores em `src/shared/HeldPoseConfig.luau`.

## Loadout

A seleção aparece quando o jogador conecta.

- **Deploy:** exigido só na entrada; ninguém nasce pela primeira vez sem tocar nele. A tela não tem limite de tempo.
- **Escolha marcada:** já vem marcada; depois, fica marcada a última usada. Vale só para a sessão.
- **Slot de construção:** visível e bloqueado, com `Coming soon`.
- **Tela:** provisória e simples.
- **Escolhas:** uma arma primária, uma arma secundária e uma construção grande.
- **Armas primárias (versão inicial):** rifle (marcado por padrão) e AK47.
- **Armas secundárias (versão inicial):** pistola.
- **Ferramentas (versão inicial):** pá, para cavar.
- **Kits e outros itens:** A definir

## Combate

- **Armas (valores iniciais):** cada arma tem os próprios valores, editáveis no catálogo (`src/shared/WeaponConfig.luau`).

| Valor             | Rifle        | AK47         | Pistola      |
| ----------------- | ------------ | ------------ | ------------ |
| Slot              | Primária     | Primária     | Secundária   |
| Dano no corpo     | 12,75        | 16,5         | 18,75        |
| Dano na cabeça    | 25,5         | 33           | 37,5         |
| Dano em bloco     | 25 (3 tiros) | 25 (3 tiros) | 25 (3 tiros) |
| Tiros por segundo | 7            | 5,5          | 4            |
| Pente             | 30           | 30           | 12           |
| Recarga           | 2 s          | 2,4 s        | 1,5 s        |
| Alcance           | 300 studs    | 300 studs    | 300 studs    |
| Saque             | 0,35 s       | 0,35 s       | 0,25 s       |

- **Munição:** reserva sem limite. Cada arma tem o próprio pente, e todos enchem a cada nascimento.
- **Disparo:** segurar o botão atira continuamente, na cadência da arma.
- **Fogo amigo:** não há.
- **Pá (valores iniciais):** quebra o bloco de terra em 1 golpe, 1 golpe a cada 0,25 s e alcance de 12 studs.
- **Troca de item:** pela barra de itens do Roblox, na ordem arma primária (rifle ou AK47), pistola, pá e bloco. O jogador nasce com a primária na mão.
- **Sem arma na mão:** com a pá, o bloco ou as mãos vazias, não há tiro nem recarga, e o contador de munição e os botões `Fire` e `Reload` ficam escondidos.
- **Tempo de saque:** o da tabela nas armas e 0,25 s na pá e no bloco. Sempre que o item aparece na mão, inclusive no respawn, ainda não se atira, não se cava nem se coloca. A recarga não é bloqueada.
- **Troca durante a recarga:** guardar uma arma cancela a recarga dela e o pente fica como estava. Com o pente vazio, ela recomeça do zero ao sacar de novo.
- **Sensação na primeira pessoa:** recuo só visual (não desloca a mira) e balanço suave da arma e da câmera.
- **Mira pela arma (rifle, AK47 e pistola, só em 1ª pessoa):** o botão direito mira enquanto segurado; no toque, o botão `Aim` liga e desliga. A arma vai suavemente ao centro da tela, com alça e massa alinhadas, o ponto de mira some (o marcador de acerto continua) e o tiro segue para o centro. Dano, precisão, cadência e alcance não mudam.
- **Efeitos ao mirar (valores iniciais, editáveis em config):** campo de visão de 50 no rifle e na AK47 e 58 na pistola (normal: 70); o jogador anda a 12 (normal: 16); sensibilidade do mouse reduzida na proporção do campo de visão (no toque não muda); recuo e balanço atenuados. É possível mirar durante o saque.
- **O que desfaz a mira:** recarga, troca de item, morte, 3ª pessoa e perda de foco da janela. Na recarga, o botão direito ainda segurado volta a mirar no fim dela; o `Aim` fica desligado.

## Construção

- O jogador coloca blocos e construções por meio de um sistema de posicionamento (Placement System).
- O jogador pode derrubar estruturas inimigas, com tiros ou com a pá.

### Blocos

- **Quantidade:** o jogador tem 10 blocos a cada respawn.
- **Máximo carregado:** 10.
- **Coleta:** só a pá repõe blocos, 1 por bloco de terra quebrado (do monte ou colocado); tiro não dá bloco. Com o estoque cheio, o bloco quebra e não soma.
- **Como colocar:** item `Block` na barra de itens, com um bloco fantasma visível só para o dono onde a colocação é válida. Um toque ou clique coloca um bloco. Com ele na mão, não se atira.
- **Bloco colocado:** igual ao bloco de terra, com a mesma vida, e também pode ser destruído e coletado.
- **Posicionamento:** em grade, como no Minecraft, respeitando os blocos ao redor: o bloco encaixa na grade, encostado na face de um bloco ou no chão, sem ocupar o lugar de outro.
- **Alcance e intervalo (valores iniciais):** 20 studs e 0,25 s entre colocações.
- **Segurar:** com o botão ou o dedo pressionado, continua colocando onde o bloco fantasma estiver. Pular não impede colocar, inclusive embaixo dos próprios pés.
- **Ao colocar:** o bloco na mão dá uma batida leve e uma fumacinha aparece na base do bloco novo, vista por todos a até 100 studs (valor inicial).
- **Sem blocos:** o bloco some da mão, mas o item continua na barra e volta a aparecer quando o estoque sobe.
- **Onde é permitido colocar:** em todo o mapa, até 24 studs de altura (6 blocos) e fora de uma margem de 12 studs em volta de cada spawn. Não se ocupa o lugar de um jogador (inclusive o próprio) nem do cenário; pular e colocar embaixo dos pés é permitido.
- **Teto de blocos colocados no servidor:** 600 existentes ao mesmo tempo, sem contar o monte.
- **Bloco sem apoio:** fica flutuando.
- **Proteção ao nascer:** colocar um bloco não a cancela.

### Construções grandes

- Estruturas como torreta e barraca médica, escolhidas no loadout.
- Custam moedas. O sistema de moedas será implementado no futuro.
- **Lista, preço, efeito e limites:** A definir
- **Como funcionam enquanto não há moedas:** A definir
- **Vida das estruturas e dano:** A definir

## Terreno e escavação

- Cavar usa blocos removíveis, apenas em certas partes do mapa.
- A pá e os tiros causam dano em estruturas, terreno e blocos (apenas nas áreas permitidas).
- **Áreas escaváveis:** A definir
- **Blocos (versão inicial):** um único tipo, de terra, de 4x4x4 studs, com 75 de vida. São Parts, sem usar o Roblox Terrain.
- **Como quebrar:** 1 golpe de pá ou 3 tiros (25 por acerto, sem bônus de cabeça). Os dois times quebram qualquer bloco, e acertar um bloco não mostra o marcador de acerto.
- **Reação ao tiro:** a cada tiro que não quebra, o bloco encolhe e quica de volta, no estilo desenho animado e infantil, e fica mais vermelho conforme perde vida; o vermelho final é moderado. O golpe de pá não tem quique nem vermelho.
- **Quebra (pop):** em toda quebra, por pá ou tiro, o bloco some na hora para o jogo, o visual dele encolhe e pedacinhos de terra voam. Todos veem.
- **Som da pá:** quebrar terra com a pá toca um som no local do bloco, ouvido só por quem está perto. A quebra por tiro não tem esse som.
- **Restauração dos blocos:** bloco quebrado só volta no reinício da partida.

## Mapa

- **Layout:** mapa reto, com um grande monte de terra no centro separando os times.
- **Tamanho, altura do monte, coberturas e limites:** A definir
- **Bases:** uma por time, onde ele nasce. Detalhes (outras proteções, o que há nelas): A definir

## Controles e interface

- **Controles no Mobile:** A definir
- **Botões na tela (`Fire`, `Reload`, `Aim`, `View`):** aparecem só em quem joga por toque. Com mouse e teclado ficam escondidos (clique, `R`, botão direito e `V`); o contador de munição e a mira continuam.
- **Mira da pá:** ponto no centro da tela; tocar golpeia o bloco sob ele. Com a pá equipada, o bloco que o golpe atingiria ganha um contorno, só quando está ao alcance e pode ser destruído pela pá.
- **HUD:** A definir
- **Killfeed:** no canto superior direito, mostra a todos `matador, ícone da arma, vítima` nas eliminações feitas por um jogador, inclusive de bonecos de teste. Nomes na cor do time, ou brancos sem time. No máximo 5 linhas; cada uma fica 5 s e sai com animação para a direita, assim como a mais antiga quando chega a sexta. Nomes longos são cortados com reticências. A lista de jogadores do Roblox fica desativada, para não cobrir o killfeed. Ele aparece também por cima da tela de loadout.
- **Idioma do jogo:** inglês (UI e mensagens ao jogador).
- **Suporte a outras plataformas:** A definir

## Progressão e monetização

- **Ideia:** vender respawn instantâneo (sem a espera de 5 segundos).
- **Ideia futura (não implementada):** vender aumento do limite de blocos carregados por Robux. Formato: A definir
- **Demais itens e progressão:** A definir

## Arte e áudio

- **Estilo visual:** estilo Roblox. Detalhes: A definir
- **Personagens:** todos no modelo R6, inclusive os bonecos de teste. O corpo do jogador é sempre o R6 padrão: as malhas de corpo do avatar (`CharacterMesh`) são removidas ao nascer.
- **Braços na 1ª pessoa:** só com a cor de pele do avatar, sem camisa.
- **Sons das armas:** saque, tiro e recarga, ouvidos por quem está perto. Cada arma tem uma pasta em `ReplicatedStorage.Sounds` com o nome dela (ex.: `M4A1`, usada pelo rifle), com `<Nome>Equip`, `<Nome>Shoot` e `<Nome>Reload`. Guardar a arma ou morrer interrompe o som da recarga. Alcance (valores iniciais, em `src/shared/WeaponSoundConfig.luau`): tiro 250 studs, saque e recarga 40 studs.
- **Demais áudios:** A definir

## Ideias futuras

A definir
