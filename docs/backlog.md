# Backlog

Ideias do jogo anotadas pelo usuário, para refinar em conjunto depois. Nada aqui está decidido: só vira regra no `game-design.md` ou task via `/new-feature` quando o usuário pedir. Skills e agentes não registram tasks neste arquivo; o andamento delas fica no quadro kanban [task-status.md](task-status.md).

Itens novos entram pela skill `/new-backlog`. **Dificuldade** (Baixa, Média, Alta) mede o risco técnico e **Custo** (P, M, G) o volume de trabalho, considerando a implementação pelo Claude. A escala está em `.claude/skills/new-backlog/SKILL.md`.

## Ideias

- [ ] **Sistema de tiro:** tiro da pistola por Raycast, sem instanciar objetos, com cadência, pente limitado, recarga e reserva de munição sem limite; o client envia a intenção e o server valida e aplica o dano em jogadores, estruturas, terreno e blocos. Valores de dano, cadência e pente a definir. _(Dificuldade: Alta · Custo: M)_
- [ ] **Sistema de destruição de blocos:** estruturas, terreno escavável e blocos das áreas permitidas têm vida e são danificados por picareta e tiros até quebrar; a cada golpe o bloco reage com uma animação com Spring e anima até o vermelho, voltando à cor original. Vida, dano e restauração dos blocos a definir. _(Dificuldade: Alta · Custo: G)_
- [ ] **Câmera em primeira pessoa:** modo padrão ao entrar no jogo, com um ViewModel (braços e item na mão) próprio para cada arma e equipamento, a começar pela pistola e pela picareta, com animações de equipar, usar e recarregar quando fizer sentido. _(Dificuldade: Média · Custo: M)_
- [ ] **Câmera em terceira pessoa:** ativada e desfeita por um botão de alternar, sem zoom por scroll ou pinça; o personagem gira e inclina o corpo acompanhando a mira, visível também para os outros jogadores, e o tiro continua indo para o centro da mira. _(Dificuldade: Média · Custo: M)_
- [ ] **Loja de armas:** parte da tela de loadout (layout a definir), para ver as armas com seus atributos (dano, cadência, munição), comprar com moeda ganha jogando ou com Robux e equipar, com preço e posse validados no server. _(Dificuldade: Alta · Custo: G)_
- [ ] **UI do Player:** HUD pensado primeiro para Mobile, com vida, munição, arma/equipamento atual, mira e botões de toque (atirar, recarregar, trocar item), seguindo o padrão de `docs/refs/ui/`. _(Dificuldade: Média · Custo: M)_
- [ ] **KillFeed:** lista temporária na tela com o nome de quem eliminou, o ícone da arma e o nome de quem morreu, sobre uma faixa escura e com os nomes nas cores dos times, seguindo a ref `docs/refs/ui/KillFeed/`. _(Dificuldade: Baixa · Custo: P)_
- [ ] **Modo Team Deathmatch:** dois times de até 15 jogadores, partida de 10 minutos; vence quem chegar primeiro a 100 kills ou, no fim do tempo, quem tiver mais kills (placar igual dá empate). Placar com cronômetro no topo da tela (ref `docs/refs/ui/Placar/`), tela de vitória, derrota ou empate e reinício da partida. _(Dificuldade: Média · Custo: M)_
