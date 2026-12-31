# 001 - Bandeira e capturas

- **Status:** Done
- **Criada em:** 2026-12-29
- **Release:** 1.0.0

## Descrição

### Demanda original
"Modo Captura a Bandeira"

Do item do backlog, a parte desta task:

"Há uma bandeira em cada base. Na bandeira inimiga, um prompt segurado por 2 s a pega; o portador fica marcado com um item de bandeira sobre a cabeça, visível para todos os jogadores, dos dois times. Ao levar a bandeira inimiga até a própria base, o time ganha 1 ponto e ela volta à base de origem. Se o portador morrer, a bandeira fica no local da morte, e um jogador do time dono dela precisa ir até lá e segurar o prompt por 2 s para devolvê-la à base. O time que a roubou também pode pegá-la de volta no chão, segurando o prompt por 2 s; se o novo portador morrer, os 60 s recomeçam. Se ninguém a devolver nem a pegar em 60 s, ela volta sozinha; nos últimos 5 s, pisca na tela dos inimigos do time dono até desaparecer. Para pontuar, a própria bandeira precisa estar na base do time. O portador não tem nenhuma limitação (velocidade, armas e construção continuam normais)."

É a primeira de três tasks. As outras são a [002 - Partida e resultado](002-partida-e-resultado.md) e a [003 - Reinício do mapa](003-reinicio-do-mapa.md).

### Objetivo
Dar aos times um objetivo: roubar a bandeira inimiga, levá-la à própria base e defender a sua. Já é jogável com 2 jogadores.

### Escopo
- Uma bandeira por base, criada por código sobre um marcador do mapa.
- Pegar, carregar, derrubar, devolver, retomar e capturar.
- Marcador do portador e da bandeira caída.
- Área protegida contra construção sobre a bandeira.
- Placar de capturas na tela, sem cronômetro.
- Captura a Bandeira como único modo no GDD, sem Team Deathmatch nem votação.

### Fora de escopo
- Duração, limite de capturas, fim de partida e tela de resultado (002).
- Pontos, XP e estatísticas (002).
- Reinício do mapa (003).
- Sons, avisos de texto e linha no killfeed para a bandeira.
- Modelo detalhado ou animação da bandeira.
- Proteger a área da bandeira contra caixas de gadget, escavação ou armas no chão.

### Regras e decisões

**Modo** (confirmado)
- Há só a Captura a Bandeira. Team Deathmatch e votação saem do jogo.

**Interação**
- Na bandeira inimiga, na base ou caída, o prompt pega. Na própria bandeira caída, devolve. Todos levam 2 s.
- Na própria bandeira na base não há prompt.
- O toque cancela ao soltar, morrer ou sair do alcance. Tomar dano não cancela.
- Vale o primeiro toque que se completar.
- Alcance do prompt: 8 studs (valor inicial).
- Só dá para pegar com pelo menos 1 jogador em cada time.
- Pegar a bandeira cancela a proteção ao nascer.
- O prompt da bandeira tem prioridade sobre os de arma no chão e de Caixa de Shields.
- Como nos outros prompts: `E` no teclado, toque no celular, `E` não troca a construção do martelo com o prompt na tela, e o menu de Settings, a tela de loadout e o Scoreboard aberto no toque o bloqueiam.

**Portador**
- Sem limitações de velocidade, armas, gadgets ou construção.

**Queda e retorno**
- Morte, reset, saída do servidor e troca de time derrubam a bandeira no local.
- Queda do mapa, ou um local sem apoio embaixo, devolve a bandeira à base na hora.
- Caída, ela assenta no apoio abaixo. Se o apoio for quebrado, cai até o próximo, sem reiniciar os 60 s.
- Volta sozinha após 60 s. Cada nova queda reinicia os 60 s.
- Nos últimos 5 s, pisca só na tela dos inimigos do time dono.

**Captura**
- O portador entra na zona de 12 x 12 studs centrada na própria bandeira, com ela na base.
- A zona tem limite de altura: 12 studs acima do chão do marcador (valor inicial), para ninguém pontuar do alto de uma torre.
- Quem espera na zona pontua assim que a própria bandeira volta.
- A captura soma 1 ao time, e a bandeira roubada volta à base.

**Visibilidade** (confirmado)
- O portador tem um item de bandeira sobre a cabeça. Ele e a bandeira caída são vistos pelos dois times, através de paredes e fumaça, em qualquer distância.
- Só somem com a câmera dentro da fumaça.

**Área protegida** (confirmado)
- Nada é construído nas 2 x 2 células (6 x 6 studs) da bandeira, em qualquer altura: blocos e peças do martelo.
- Dá para fortificar em volta. Parede ou barricada na borda da área é permitida, mas não cruzando o meio.

**Placar**
- No topo, no centro, segundo `docs/refs/ui/Placar/PlacarRef1.png`: vermelho à esquerda, azul à direita, rótulo `FLAGS`, o número do próprio time entre colchetes e uma barra de progresso por time, cheia em 5 capturas.
- Fica escondido na tela de loadout.
- Sem limite de capturas nesta task: o número continua subindo.

**Valores**
- Em `src/shared/FlagConfig.luau`.

## Plano de execução

1. Criar `src/shared/FlagConfig.luau`: tag e atributos, tempos (2 s, 60 s, 5 s), alcance, zona de captura, área protegida e medidas do visual e do marcador.
2. Criar as bandeiras no server, sobre os marcadores, em `Model` com `ModelStreamingMode = Persistent` e `Part`s na cor do time, no padrão da `DirtPileFactory` (`src/server/Flag/FlagFactory.luau`). Avisar no Output se faltar marcador. Elas não colidem nem param tiros.
3. Criar o `FlagService` (`src/server/Flag/FlagService.luau`) com os estados na base, carregada e caída, e o placar de capturas, publicados em atributos para os clients. Inicializar em `src/server/init.server.luau`.
4. Declarar o Remote `SetFlagHeld` em `default.project.json`. O client envia o time da bandeira e se está segurando. O server mede os 2 s e valida tipo, vida, time, estado da bandeira, alcance, visão, jogadores nos dois times e frequência dos pedidos (`src/server/Flag/FlagController.server.luau`).
5. No server, tratar queda, troca de time, saída, apoio quebrado, retorno em 60 s e captura.
6. Prompt no client, com a prioridade sobre os outros (`src/client/Flag/`, `src/client/Input/NearestPrompt.luau`).
7. Marcadores do portador e da bandeira caída, com base em `src/client/Team/AllyMarker.luau` e sem distância máxima, e o pisca-pisca (`src/client/Flag/`).
8. Área protegida na regra compartilhada de colocação, que vale para o fantasma e para o server (`src/shared/Modules/BlockPlacementModule.luau` e `BlockSpaceModule.luau`).
9. Placar de capturas (`src/client/Flag/`), seguindo `docs/refs/ui-guide.md`, com cores e medidas em config.
10. Atualizar o `docs/game-design.md`: modos de jogo (sai o Team Deathmatch e a votação), regras da bandeira, área protegida, marcadores e placar.

**Ação no Studio (usuário):** criar em `Workspace.Map` duas `Part`s ancoradas com a tag `FlagMarker` e o atributo `Team`: `Blue` com a base centrada em (0, 0, -330) e `Red` em (0, 0, 330). Reiniciar o `rojo serve` por causa do `default.project.json`.

## Plano de testes

Usar Test > Start Server com pelo menos 2 jogadores.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Pegar a bandeira inimiga, levar à base e repetir com o outro time | Placar soma 1; a bandeira volta à base; o portador anda, atira e constrói normalmente |
| 2 | Morte do portador | Matar o portador; devolver; repetir e retomar; repetir e esperar | Devolve e retoma em 2 s; volta sozinha em 60 s; pisca nos últimos 5 s só para os inimigos do time dono |
| 3 | Sem a própria bandeira | Entrar na zona com a própria bandeira fora; depois devolvê-la | Não pontua; pontua assim que ela volta |
| 4 | Casos de borda | Reset, troca de time, saída, queda do mapa e apoio cavado | Cai no local ou volta à base, conforme as regras |
| 5 | Toque interrompido e disputa | Soltar antes dos 2 s, tomar dano segurando e dois jogadores juntos | Soltar cancela; dano não cancela; só um fica com a bandeira |
| 6 | Construção | Construir sobre a bandeira, no alto, na borda e com parede cruzando o meio | Recusa sobre a bandeira e no meio; aceita em volta |
| 7 | Altura da zona | Entrar na zona no alto de uma torre | Não pontua acima de 12 studs |
| 8 | Visibilidade | Olhar o portador e a bandeira caída atrás do monte, de longe e através de fumaça; depois com a câmera dentro dela | Visíveis em todos os casos, menos com a câmera dentro |
| 9 | Prompts juntos | Morrer com a bandeira, deixando a arma no mesmo lugar | Aparece o prompt da bandeira |
| 10 | Time vazio | Tentar pegar sem ninguém no outro time | Recusado |
| 11 | Pedido inválido | Disparar `SetFlagHeld` pelo console: de longe, com time inexistente, com a própria na base e com envios repetidos | Recusado, sem erro |
| 12 | Tela | Conferir prompt e placar em 667x375 e em tela grande, e com um celular no emulador | Cabem sem cobrir os controles |

## Critérios de aceite

- [ ] Cada base tem a bandeira do seu time.
- [ ] Pegar, levar, derrubar, devolver, retomar e capturar funcionam, decididos no server.
- [ ] Só se pontua com a própria bandeira na base e dentro da zona, respeitada a altura.
- [ ] A bandeira caída volta em 60 s e pisca como definido.
- [ ] Portador e bandeira caída são vistos pelos dois times como definido.
- [ ] Nada é construído sobre a bandeira.
- [ ] O server recusa pedidos inválidos.
- [ ] Placar e prompt funcionam no celular.
- [ ] O GDD registra o modo como único e as regras da bandeira.
- [ ] Não há erros nem avisos novos no Output.

## Checklist

### Implementação
- [x] Config da bandeira
- [x] Criação das bandeiras sobre os marcadores
- [x] `FlagService` com estados e placar
- [x] Remote `SetFlagHeld` e validações
- [x] Queda, retorno e captura
- [x] Prompt com prioridade
- [x] Marcadores e pisca-pisca
- [x] Área protegida
- [x] Placar de capturas
- [ ] Marcadores montados no Studio pelo usuário
- [x] `docs/game-design.md` atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado (duas rodadas; o último ajuste, do `LEVEL UP!`, não passou por nova revisão)
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-29, código e Studio: resultado **erro** (2 bugs). Fluxo principal, pedidos inválidos, área protegida e tamanho novo passaram. Não testados: saída do portador, disputa entre 2 jogadores, visibilidade através de monte e fumaça, `E` com o martelo, cancelar a proteção ao nascer, 667x375 e toque. Os marcadores não existem no lugar; o QA os criou só no Play e rodou cópias dos módulos.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: com 3 jogadores: pegar, soltar antes dos 2 s, capturar, altura e limite da zona, sem a própria bandeira, devolver, retomar, retorno em 60 s, apoio quebrado, queda do mapa, saída do portador, time vazio, pedidos inválidos e área protegida. Falta: disputa entre dois jogadores e marcadores através do monte (a captura de tela do Studio não mostra ícones por cima de tudo). Em 667x375 vale o BUG-2 de `sistema-de-times/002`.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **passou**. Passou o que faltava: com dois jogadores segurando o prompt, leva quem completa primeiro. Os marcadores e o `STEAL` foram conferidos em cópias sem o `AlwaysOnTop`, porque a captura de tela do Studio não mostra ícones por cima de tudo. O corte do placar em 667x375 está no BUG-2 de `sistema-de-times/002`.

## Bugs encontrados

- [x] BUG-1 (média): `LEVEL UP!` falso a cada 5 s no Studio, que esconde o placar; bloco `-- TEMPORÁRIO` em `src/client/Progression/ProgressionServiceClientController.client.luau` (fora desta task, sem commit). Dar Play e esperar. Corrigido, correção não retestada.
- [x] BUG-2 (baixa): com o ícone de 18 px, o mastro encosta no losango do aliado portador (`Marker.CarrierOffset` em `src/shared/FlagConfig.luau`). Corrigido, correção não retestada.

## Pendências e observações

- A proteção é só sobre a bandeira: dá para cercá-la com paredes na borda, e o atacante precisa derrubá-las.
- Valores sugeridos pelo Product Owner, para ajustar no teste: alcance do prompt (8 studs) e altura da zona de captura (12 studs).
- O mapa (`mapa/001`) e os times ainda não foram validados no Studio.
- Conferir no Studio a ordem de desenho do marcador em relação à fumaça.
- Decisões no desenvolvimento: o placar some enquanto o `LEVEL UP!` está na tela; a proteção contra construção vale só na base.
- Sugestões do revisor não aplicadas: linha de visão e clique do prompt; alocações por frame no client; `watchSupport` pode voltar a só `Destroying`.
- Para a task 002: a captura usa a posição do personagem (um teleporte de exploit pontuaria); exigir tempo mínimo de percurso quando houver pontos.
- Conferir no Studio: linha longa do killfeed pode cobrir a ponta direita do placar em 667 de largura.
- Pedido do usuário durante o QA: bandeira pequena, com metade da altura do boneco (mastro de 2,6 studs, `FlagConfig.Visual`). O ícone sobre o portador, de tamanho fixo na tela, não mudou. Conferir no Studio.
- Pedido do usuário: ícone do portador e da bandeira caída menor (de 28 para 18 px, `FlagConfig.Marker`). Substitui a nota anterior de que o ícone não mudou. Conferir no Studio.

## Ajuste: chamada `STEAL` (2026-12-29)

- Pedido do usuário: billboard informativo sobre a bandeira inimiga (ver GDD, Captura a Bandeira).
- [x] Implementado
- [ ] Testado no Studio
