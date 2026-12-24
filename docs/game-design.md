# Game Design: wargame

Documento de design do jogo (GDD). Registre aqui somente decisões confirmadas; o que ainda não foi decidido fica como **A definir**.

## Visão geral

- **Gênero:** FPS bem simples, no estilo Roblox.
- **Plataforma foco:** Mobile.
- **Times:** 2 (azul e red), com 15 jogadores cada.

## Loop principal

1. O jogador conecta no servidor.
2. Seleciona o loadout.
3. Dá respawn na base do seu time.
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
- **Identificação:** cor no chat (com canal de time) e highlight nos aliados (contorno e leve preenchimento, em cor forte do time), que não atravessa paredes. Não há nome nem barra de vida acima dos personagens. O avatar não é pintado: corpo e roupa ficam como são.

## Votação do modo de jogo

- Em um servidor novo, o modo da primeira partida é sorteado, sem votação.
- Quando a partida estiver perto de acabar, aparece um menu para votar entre os modos de jogo.
- O menu fica na tela por cerca de 20 segundos.
- Ele some quando o jogador escolhe um modo ou quando o tempo esgota.
- **Momento em que o menu aparece (placar que dispara a votação):** A definir
- **Empate ou ninguém votar:** A definir

## Morte e respawn

- Respawn automático após 5 segundos.
- Botão para trocar de loadout.
- **Proteção ao nascer:** `ForceField` de 3 segundos. Atirar durante a proteção a cancela.
- **Corpo:** some da tela de todos no momento da morte, inclusive o dos bonecos de teste.
- **Câmera de morte:** fica no local da morte até o respawn e só gira, acompanhando quem eliminou o jogador, que ganha um highlight vermelho visível através das paredes. Sem eliminador (queda, reset, troca de time), fica parada e sem highlight. A mira e os botões Fire e Reload ficam escondidos até o respawn, e também antes do primeiro spawn.

## Câmera

- **Modos:** 1ª pessoa (padrão ao entrar) e 3ª pessoa, alternados por um botão na tela ou pela tecla `V`. O modo escolhido se mantém após o respawn. Não há zoom por scroll ou pinça nem Shift Lock.
- **Botão:** embaixo, à esquerda do Reload; fica oculto com o jogador morto e antes do primeiro spawn. Visual provisório.
- **3ª pessoa:** câmera sobre o ombro direito, a 10 studs (valor inicial), com o mesmo balanço suave da 1ª pessoa. O personagem gira com a câmera, e o tiro e a pá vão para o centro da mira, salvo obstáculo entre a cabeça e o alvo.
- **Pose de mira:** cabeça e braços inclinam com a mira (até 60 graus, valor inicial); tronco e pernas ficam retos. Os outros jogadores veem a inclinação mesmo de quem está em 1ª pessoa.
- **Arma no personagem:** pistola provisória de blocos na mão, visível para os outros e, na 3ª pessoa, para o próprio jogador. Fica escondida com a pá equipada.

## Loadout

A seleção aparece quando o jogador conecta.

- **Escolhas:** uma arma primária, uma arma secundária e uma construção grande.
- **Armas (versão inicial):** pistola.
- **Armas primárias e secundárias disponíveis:** A definir
- **Ferramentas (versão inicial):** pá, para cavar.
- **Kits e outros itens:** A definir

## Combate

- **Pistola (valores iniciais):** 25 de dano no corpo e 50 na cabeça, 4 tiros por segundo, pente de 12, recarga de 1,5 s, alcance de 300 studs e reserva sem limite.
- **Disparo:** segurar o botão atira continuamente, na cadência da arma.
- **Fogo amigo:** não há.
- **Pá (valores iniciais):** quebra o bloco de terra em 1 golpe, 1 golpe a cada 0,25 s e alcance de 10 studs.
- **Troca de item:** pela barra de itens do Roblox. Com a pá equipada, a pistola fica guardada.
- **Tempo de saque:** 0,25 s na pistola e na pá. Sempre que o item aparece na mão, inclusive no respawn, ainda não se atira nem se cava. A recarga não é bloqueada.
- **Troca durante a recarga:** guardar a pistola cancela a recarga e o pente fica como estava. Com o pente vazio, ela recomeça do zero ao sacar de novo.
- **Sensação na primeira pessoa:** recuo só visual (não desloca a mira) e balanço suave da arma e da câmera.

## Construção

- O jogador coloca blocos e construções por meio de um sistema de posicionamento (Placement System).
- O jogador pode derrubar estruturas inimigas, com tiros ou com a pá.

### Blocos

- **Quantidade:** o jogador tem 10 blocos a cada respawn.
- **Coleta:** destruir terra com a pá dá blocos ao jogador.
- **Bloco colocado:** igual ao bloco de terra, com a mesma vida, e também pode ser destruído e coletado.
- **Posicionamento:** em grade, como no Minecraft, respeitando os blocos ao redor: o bloco encaixa na grade, encostado na face de um bloco ou no chão, sem ocupar o lugar de outro.
- **Máximo de blocos carregados:** A definir
- **Coleta por tiro:** A definir
- **Onde é permitido colocar, alcance e bloco sem apoio:** A definir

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
- **Mira da pá:** ponto no centro da tela; tocar golpeia o bloco sob ele. Com a pá equipada, o bloco que o golpe atingiria ganha um contorno, só quando está ao alcance e pode ser destruído pela pá.
- **HUD:** A definir
- **Killfeed:** no canto superior direito, mostra a todos `matador, ícone da arma, vítima` nas eliminações feitas por um jogador, inclusive de bonecos de teste. Nomes na cor do time, ou brancos sem time. No máximo 5 linhas; cada uma fica 5 s e sai com animação para a direita, assim como a mais antiga quando chega a sexta. Nomes longos são cortados com reticências. A lista de jogadores do Roblox fica desativada, para não cobrir o killfeed.
- **Idioma do jogo:** inglês (UI e mensagens ao jogador).
- **Suporte a outras plataformas:** A definir

## Progressão e monetização

- **Ideia:** vender respawn instantâneo (sem a espera de 5 segundos).
- **Demais itens e progressão:** A definir

## Arte e áudio

- **Estilo visual:** estilo Roblox. Detalhes: A definir
- **Personagens:** todos no modelo R6, inclusive os bonecos de teste.
- **Braços na 1ª pessoa:** só com a cor de pele do avatar, sem camisa.
- **Áudio:** A definir

## Ideias futuras

A definir
