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
- **Escolha e balanceamento de times:** A definir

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

## Loadout

A seleção aparece quando o jogador conecta.

- **Armas (versão inicial):** pistola.
- **Ferramentas (versão inicial):** picareta, para cavar.
- **Kits e outros itens:** A definir

## Construção

- O jogador coloca peças prontas por meio de um sistema de posicionamento (Placement System).
- O jogador pode derrubar estruturas inimigas, com tiros ou com a picareta.
- **Peças disponíveis:** A definir
- **Custo e limites de construção:** A definir
- **Vida das estruturas e dano:** A definir

## Terreno e escavação

- Cavar usa blocos removíveis, apenas em certas partes do mapa.
- A picareta e os tiros causam dano em estruturas, terreno e blocos (apenas nas áreas permitidas).
- **Áreas escaváveis:** A definir
- **Restauração dos blocos:** A definir

## Mapa

- **Layout e tamanho:** A definir
- **Bases:** uma por time. Detalhes (proteção, o que há nelas): A definir

## Controles e interface

- **Controles no Mobile:** A definir
- **HUD:** A definir
- **Idioma do jogo:** inglês (UI e mensagens ao jogador).
- **Suporte a outras plataformas:** A definir

## Progressão e monetização

- **Ideia:** vender respawn instantâneo (sem a espera de 5 segundos).
- **Demais itens e progressão:** A definir

## Arte e áudio

- **Estilo visual:** estilo Roblox. Detalhes: A definir
- **Áudio:** A definir

## Ideias futuras

A definir
