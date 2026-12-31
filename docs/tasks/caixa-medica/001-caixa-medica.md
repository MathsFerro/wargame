# 001 - Caixa médica

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

O usuário pediu `/new-feature Caixa médica`. Item do backlog (Release 1.0.0):

"**Caixa médica:** primeiro gadget, como no BF3: o jogador carrega apenas uma e a arremessa, com uma física simples, sem nada complexo; onde ela para, passa a curar o dono e os aliados dentro da área. O modelo 3D, low-poly e em `Part`s, está em `src/shared/Models/MedKit.model.json`, seguindo a ref `docs/refs/3d/medkit/`. Há uma por jogador no mapa, que fica até o dono arremessar outra ou morrer. Outra só pode ser arremessada 60 s depois da anterior, e a nova substitui a antiga; se o inimigo a destruir antes, o dono espera o resto do tempo. A área é um círculo verde no chão, com sinais de `+` subindo, visível para todo o time do dono (no gráfico **Low**, os `+` ficam desligados e o círculo continua). A cura é de 2 de vida por segundo e começa assim que o jogador entra na área, desde que não tenha tomado hit nos últimos 2 s; um novo hit a interrompe por 2 s. Áreas sobrepostas não somam. O inimigo destrói a caixa com 5 tiros ou golpes de pá, e ela mostra uma barra de vida em um billboard em cima dela, visível para os dois times e escondida atrás de paredes. A área tem raio de 10 studs (valor inicial). Quando o dono morre, a caixa some, mas os 60 s continuam contando. O dono ganhará pontuação (XP) por curar, quando o sistema de XP existir. Dentro da área, os 2 por segundo substituem o 1 por segundo da regeneração natural, sem somar. Vem liberada enquanto não há moedas. Arremesso, recarga, cura e dano na caixa são decididos no server. Depende dos itens **Gadgets** e **Regeneração de vida**. Valores de balanceamento ficam em config. Preço, distância do arremesso e quanto o dono pontua: a definir. Só pode existir apenas 1 caixa médica por player colocada no mapa, se ele colocar outra, deve destruir a anterior se estiver viva."

### Objetivo

O jogador solta uma caixa que cura o dono e os aliados, para ajudar o time a se manter no combate.

### Escopo

- Soltar a caixa à frente do jogador, no lugar do uso provisório.
- Área de cura esférica, visível para o time do dono.
- Cura, pausa por hit e vignette de cura.
- Vida da caixa, destruição pelo inimigo e barra sobre ela.
- Troca do item provisório na mão pelo visual do modelo real.

### Fora de escopo

- XP e pontuação por curar.
- Preço, moedas e compra.
- Explosões e outros gadgets.
- Estatísticas e sons novos.
- Regeneração natural e barra de vida do jogador, entregues na [Regeneração de vida](../regeneracao-de-vida/001-regeneracao-de-vida-e-barra-de-vida.md).

### Regras e decisões

**Dependências**

- [Regeneração de vida 001](../regeneracao-de-vida/001-regeneracao-de-vida-e-barra-de-vida.md), que deve ser feita antes.
- [Estrutura de gadgets 001](../gadgets/001-estrutura-de-gadgets.md), que já entrega loadout, slot 4, uso, saque e recarga.

**Soltar (confirmado pelo usuário; a distância é valor inicial)**

- Um toque ou clique solta a caixa logo à frente, a 4 studs, sempre em pé. Não é um lançamento longo.
- Uma caixa por jogador: a nova substitui a anterior.
- Recarga de 90 s, que não zera com destruição da caixa, morte, reset, troca de time ou de loadout, nem reconexão no mesmo servidor. Em outro servidor, começa zerada.
- Sem chão, a caixa cai até o próximo apoio, inclusive quando cavam embaixo dela.
- Não se coloca bloco no lugar dela.
- Se cair para fora do mapa, some.

**Área (confirmada pelo usuário; substitui o círculo no chão do backlog)**

- Esfera de raio 17,5 (era 10; aumentada em 75% a pedido do usuário), que atravessa paredes e andares.
- Verde bem clarinho, para não atrapalhar o gameplay.
- Vista só pelos jogadores do time do dono, inclusive ele.
- Sinais de `+` sobem bem suaves do chão, dentro da esfera. No gráfico `Low`, os `+` ficam desligados e a esfera continua.

**Cura**

- 3 de vida por segundo (era 2; alterado a pedido do usuário), para o dono e os aliados dentro da área, até a vida máxima.
- Começa ao entrar na área, se o jogador não tomou hit nos últimos 2 s. Um novo hit a pausa por 2 s.
- Substitui a regeneração natural enquanto o jogador está na área, sem somar.
- Áreas sobrepostas não somam.
- A cada tick que cura de fato, o jogador curado vê um vignette verde clarinho na parte inferior da tela. Com a vida cheia, não aparece.

**Destruição**

- 5 tiros ou golpes de pá de inimigos, somados, destroem a caixa.
- Uma barra de vida sobre a caixa fica sempre visível para os dois times e escondida atrás de paredes.
- O dono e os aliados não causam dano.
- A caixa para as balas de todos, sem marcador de acerto nem número de dano.
- A caixa permanece quando o dono morre (pedido do usuário após a entrega; antes ela sumia). Ela some quando o dono sai do servidor ou troca de time.

**Demais**

- A Caixa médica continua liberada e marcada no loadout.
- O item na mão usa o visual de `src/shared/Models/MedKit.model.json`, com `+` branco, nunca uma cruz vermelha.
- Posição, recarga, cura, pausa e dano são decididos no server.

## Plano de execução

1. Completar a config com distância de soltar (4), raio (10), cura (3 por segundo), intervalo do tick, pausa por hit (2 s), acertos para destruir (5), visual e vignette (`src/shared/MedKitConfig.luau`).
2. Criar o service da caixa sobre o pool, com uma caixa ativa por jogador (`src/server/MedKit/MedKitService.luau`, `MedKitPool.luau`, `src/server/init.server.luau`).
3. Ligar o comportamento ao service: o server calcula a posição à frente a partir do próprio personagem e da direção já validada, sem atravessar parede, e assenta a caixa no apoio (`src/server/Gadget/Behaviors/MedKit.luau`). O `GadgetService` já cuida do uso e da recarga. Recalcular o apoio quando o que sustenta a caixa sumir.
4. Remover a caixa na substituição, na saída e na troca de time do dono.
5. Curar em tick fixo quem é do time, está vivo e dentro da esfera, com a pausa por hit e a regeneração natural suspensa, usando a API do service de regeneração.
6. Dar vida à caixa e tratar o dano de inimigos no tiro e na pá (`src/server/Weapon/ShotResolver.luau`, `src/server/Shovel/ShovelService.luau`, `src/server/Shovel/ShovelController.server.luau`, `src/shared/Modules/MeleeRayModule.luau`, que hoje faz a pá atravessar a caixa, e `src/client/Shovel/`). Os golpes seguem o alcance e a cadência da pá. Conferir o efeito de impacto em `src/shared/Modules/ShotRayModule.luau`.
7. Recusar bloco no lugar da caixa (`src/shared/Modules/BlockSpaceModule.luau`).
8. Declarar em `default.project.json` os Remotes, só do server para o client: estado das caixas (inclusive para quem entra depois ou troca de time) e tick de cura. O pedido de uso continua sendo o `UseGadget`.
9. Criar no client a esfera, os `+` com `ObjectPoolModule`, a barra sobre a caixa e o vignette, respeitando `GraphicsQuality.isLow()` (`src/client/MedKit/`).
10. Trocar o item na mão, a miniatura do slot e a pose para o visual do modelo (`src/shared/ViewModelConfig.luau`, `src/shared/HeldPoseConfig.luau`, `src/shared/InventoryConfig.luau`, `src/server/Gadget/GadgetToolFactory.luau`).
11. Atualizar o GDD (`docs/game-design.md`): Gadgets (cura, raio, recarga, destruição e fim da caixa provisória) e efeitos do gráfico `Low`.

## Plano de testes

Antes do Studio, rodar `stylua src`, `selene src` e `rojo build`. No Studio, usar servidor local com 3 jogadores (dono, aliado e inimigo).

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Soltar a caixa no chão plano | Ela fica à frente, em pé, com a esfera e os `+` para o time |
| 2 | Parede e buraco | Soltar de frente para uma parede e na beira de um buraco | Não atravessa a parede e assenta no apoio |
| 3 | Quem é curado | Dono, aliado e inimigo feridos na área, inclusive atrás de parede e em outro andar | Só dono e aliado curam 3/s, com o vignette |
| 4 | Pausa por hit | Levar um tiro dentro da área | A cura para por 2 s e volta |
| 5 | Vida cheia | Ficar na área com a vida cheia | Sem cura e sem vignette |
| 6 | Sobreposição | Duas caixas aliadas com áreas sobrepostas | Continua 3/s |
| 7 | Destruição | O inimigo acerta 5 vezes, misturando tiro e pá | A barra esvazia, a caixa some e a recarga segue |
| 8 | Fogo do time | Atirar e dar golpe de pá como dono e aliado | A caixa não perde vida |
| 9 | Fim da caixa | Morrer e resetar; depois trocar de time, sair e soltar outra após 90 s | A caixa fica na morte; nos demais casos não sobra a antiga; os 90 s não zeram |
| 10 | Apoio e blocos | Cavar embaixo da caixa e tentar colocar um bloco no lugar dela | A caixa cai, e o bloco é recusado |
| 11 | Visual | Ver como inimigo, no gráfico `Low` e com a câmera dentro e fora da esfera | O inimigo vê a caixa e a barra, sem a área; no `Low`, sem `+`; a esfera continua visível sem atrapalhar |
| 12 | Barra e celular | Olhar a barra atrás de parede e emular 667x375 | A barra some atrás da parede, e nada cobre os controles |
| 13 | Entrada tardia | Entrar com caixas já no mapa | A caixa, a barra e a área do time aparecem |
| 14 | Pedido inválido vindo do client | Disparar `UseGadget` sem a Tool na mão, em recarga, com direção inválida e várias vezes; disparar os Remotes novos pelo client | O server recusa ou ignora, sem erro |
| 15 | Regressão | Atirar, mirar, cavar, colocar bloco e trocar de item | Funcionam como antes |

## Critérios de aceite

- [ ] A caixa é solta logo à frente, e há no máximo uma por jogador.
- [ ] Só o time do dono vê a área e recebe a cura, nas regras acima.
- [ ] O jogador curado vê o vignette verde na parte inferior da tela a cada tick de cura.
- [ ] O inimigo destrói a caixa com 5 acertos.
- [ ] Posição, recarga, cura, pausa e dano são decididos no server.
- [ ] A caixa não é coberta por bloco nem fica flutuando.
- [ ] Armas, pá, blocos e loadout continuam funcionando como antes.

## Checklist

### Implementação

- [x] Config da Caixa médica
- [x] Service da caixa sobre o pool
- [x] Soltar à frente, assentar e cair sem apoio
- [x] Remoção e substituição
- [x] Cura, pausa por hit e suspensão da regeneração natural
- [x] Vida da caixa e dano por tiro e pá
- [x] Recusa de bloco no lugar da caixa
- [x] Remotes de estado e de cura (só o de cura; o estado vai por tag e atributos replicados)
- [x] Esfera, `+`, barra da caixa e vignette no client
- [x] Item na mão, miniatura e pose com o modelo real
- [x] GDD atualizado

### Verificação

- [ ] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: com 3 jogadores: cura só do dono e do aliado, pausa de 2 s após dano, aliado não danifica, granada inimiga destrói, +1 de XP por cura do aliado e nada ao curar a si mesmo. Falta: áreas sobrepostas, caixa sem apoio e troca de time ou saída do dono.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **passou**. Passou o que faltava: áreas sobrepostas não somam e a XP vai só para o dono da caixa mais próxima; sem apoio, a caixa cai até o próximo; some quando o dono sai. A remoção na troca de time foi vista com a Caixa de Terra, que usa o mesmo código.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Uma `Part` esférica costuma sumir com a câmera dentro dela. Escolher uma forma que continue visível e validar no Studio.
- Testar no Studio a task de gadgets, ainda em Test Pending (studio), antes de começar esta.
- Commitar as mudanças pendentes no caminho do tiro antes de começar esta.
- O jogo não é publicado antes desta task (regra do GDD para a caixa provisória).
- Preço e quanto o dono pontua continuam a definir e não bloqueiam a task.
- Decidido pelo usuário: golpear a caixa inimiga com a pá cancela a proteção ao nascer de quem golpeia, como ao golpear um inimigo. O tiro já cancela em qualquer caso.
- Não há nada para montar ou subir no Studio.
- QA não acionado; o usuário vai testar no Studio. O `stylua` não foi executado (não está instalado na máquina).
- Sugestões do code review, sem decisão do usuário: tiro deitado sobre a caixa pode ser recusado; soltar de frente para muro de 1 bloco; golpe de pá em inimigo em cima da caixa; folga nas paredes laterais; barra da caixa some além de 150 studs (a task diz "sempre visível"); otimizações (`CanTouch`, `UnreliableRemoteEvent`, pool dos `+`, overdraw no celular).
- Pedido do usuário após a entrega: a caixa respeita a colisão das construções. O posicionamento passou a usar o volume da caixa (`MedKitPlacement`). Essa mudança não passou por code review nem foi testada no Studio.
