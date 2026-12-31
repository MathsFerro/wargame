# 002 - Escolha de time e novo placar

**Status:** Done
**Release:** 1.0.0

## Demanda

O jogador escolhe o time ao conectar e a cada partida, numa tela `Choose a Team`. O placar ganha outro layout e fica junto ao topo. Regras em `docs/game-design.md` (Times, Captura a Bandeira e XP e nível).

## Decisões

- O time que ficaria com mais de 2 de vantagem, ou já com 15, fica bloqueado. A regra de amigos e o sorteio saíram.
- O widget de XP encolheu para caber ao lado do placar.

## Checklist

- [x] Remote `ChooseTeam` validado no server
- [x] Tela `Choose a Team`, antes do loadout e a cada partida
- [x] Placar azul, cronômetro, vermelho e legenda, no topo
- [x] Widget de XP estreito
- [x] `stylua`, `selene` e build do Rojo

## Testar no Studio

- [ ] Entrar: a tela de time aparece antes do loadout, e o `Deploy` nasce na base escolhida
- [ ] Com 2 ou mais jogadores: o time com 2 de vantagem fica `FULL`
- [ ] Fim da partida: depois do loading, todos escolhem de novo
- [ ] Em 667x375 e em tela grande: placar, widget de XP, killfeed e botões do topo não se sobrepõem

## QA

- 2026-12-30, análise de código: **erro**, com 1 bug visual de gravidade baixa, corrigido. `ChooseTeam`, equilíbrio, volta à escolha a cada partida e placar sem bugs na leitura; `stylua`, `selene` e build passaram.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **erro**. Passou: tela de escolha, `FULL`, recusa no intervalo, nova escolha a cada partida, `Deploy` na base escolhida, azul à esquerda no resultado (BUG-1, conferido pela ordem na tela). Falta: ver a imagem da tela de resultado no celular.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: quem entra com a partida em andamento vê `Choose a Team`. Ainda falta: ver a imagem da tela de resultado no celular.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. Passou o que faltava: em 667x375, o resultado mostra azul à esquerda e vermelho à direita (BUG-1 retestado), e os botões da segunda linha não cobrem o placar (BUG-2 retestado).

## Bugs encontrados

- [x] BUG-1 (baixa): a tela de resultado mostrava o vermelho à esquerda, ao contrário do placar do topo. Ver no fim da partida. `src/client/Match/MatchResultScreen.luau`. Corrigido no código e retestado no Studio em 2026-12-30.
- [x] BUG-2 (média): em 667x375 (aparelhos com menos de cerca de 810 px de largura), os botões do topo cobrem as capturas do azul e o cronômetro. Ver em jogo, no toque. Em 932x430, iPad e telas maiores não acontece. Corrigido em 2026-12-30, como o usuário escolheu: os botões do loadout e do Scoreboard descem para uma segunda linha (`src/client/Hud/TopbarSecondRow.luau`). Falta retestar no Studio.
