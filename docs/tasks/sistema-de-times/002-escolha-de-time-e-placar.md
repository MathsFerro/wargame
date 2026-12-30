# 002 - Escolha de time e novo placar

**Status:** Test Pending (code)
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

## Bugs encontrados
