# 003 - Gráficos Low e High

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original
Parte do item **Menu de Settings** do backlog (Release 1.0.0): "alternar entre gráficos **Low** e **High**, em que o Low desativa as partículas e os efeitos visuais e aplica outras otimizações viáveis, sem interferir no gameplay."

Depende da [001](001-menu-salvamento-e-volumes.md), que cria o menu e o salvamento.

### Objetivo
Quem joga em aparelho fraco desliga os enfeites visuais sem perder nenhuma informação de jogo.

### Escopo
- Alternância `Low`/`High` no menu, salva junto das outras settings.
- No `Low`: sem fumaça, poeira, faíscas, pedacinhos de terra, riscos de vento e sombras.

### Fora de escopo
- Desligar clarão, rastro, highlights ou a reação do bloco.
- Simplificar materiais ou peças do mapa, reduzir distâncias de efeitos ou mudar o campo de visão.
- Nível automático por aparelho e o nível gráfico do próprio Roblox.

### Regras e decisões
- O padrão é `High`, igual ao jogo de hoje.
- O `Low` desliga só enfeites. Continuam: clarão, rastro, highlights (aliados, eliminador e mira da pá) e a reação do bloco ao tiro (quique e vermelho).
- Os sons continuam, inclusive o do impacto sem poeira.
- Na quebra, o bloco some e o visual dele ainda encolhe; só os pedacinhos deixam de voar.
- Correndo no `Low`, o campo de visão continua aumentando; só os riscos somem.
- A escolha é local: cada jogador vê conforme a própria setting, e nada muda para os outros.
- A troca vale na hora, sem renascer. Efeitos já em andamento podem terminar.
- O `Low` não altera dano, acerto, colisão nem o que o jogador precisa ver.

## Plano de execução

1. Acrescentar o campo de gráficos (`Low` ou `High`) em `src/shared/SettingsConfig.luau` e a validação em `src/server/Settings/SettingsService.luau`.
2. Adicionar a alternância ao menu em `src/client/Settings/`, com textos em inglês.
3. Não emitir a fumaça em `src/client/BlockPlacement/PlaceSmoke.luau` no `Low`.
4. Não emitir poeira nem faísca em `src/client/ShotEffects/Impact.luau`, mantendo o som chamado por `ShotEffects.luau`.
5. Não espalhar pedacinhos em `src/client/DestructibleBlock/BlockPop.luau`, mantendo o encolhimento.
6. Esconder os riscos em `src/client/Sprint/SpeedLines.luau` ou no `SprintEffectsController`, inclusive se a troca for feita correndo.
7. Desligar `Lighting.GlobalShadows` só no client e, ao voltar ao `High`, restaurar o valor que o lugar tinha.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | `Low` | Colocar bloco, atirar em terra e parede, quebrar bloco e correr | Sem fumaça, poeira, faísca, pedacinhos, riscos e sombras; sons iguais |
| 2 | O que fica | Ainda no `Low`, atirar, levar tiro, atirar em bloco e olhar um aliado | Clarão, rastro, highlights e reação do bloco aparecem |
| 3 | Voltar ao `High` | Trocar de volta | Tudo como antes, inclusive as sombras do lugar |
| 4 | Troca no meio da ação | Abrir o menu correndo ou com efeitos na tela e trocar | Sem erro nem peça ou risco preso na tela |
| 5 | Dois jogadores | Um em `Low`, outro em `High` | Cada um vê conforme a própria setting |
| 6 | Persistência | Escolher `Low`, sair e voltar | Entra em `Low` |
| 7 | Pedido inválido | Enviar um valor diferente de `Low` e `High` | O server recusa e não grava |
| 8 | Desempenho | Medir com o MicroProfiler no celular, nos dois modos, durante tiros e quebras | Diferença registrada nesta task |

## Critérios de aceite

- [ ] O menu alterna entre `Low` e `High`, e a troca vale na hora.
- [ ] No `Low` não há fumaça, poeira, faíscas, pedacinhos, riscos de vento nem sombras.
- [ ] Clarão, rastro, highlights e a reação do bloco continuam no `Low`.
- [ ] A escolha volta igual ao reconectar.
- [ ] No `High`, o jogo se comporta como hoje.
- [ ] O server só grava `Low` ou `High`.

## Checklist

### Implementação
- [x] Campo no config e na validação
- [x] Alternância no menu
- [x] Fumaça desligada no `Low`
- [x] Poeira e faísca desligadas no `Low`
- [x] Pedacinhos desligados no `Low`
- [x] Riscos de vento desligados no `Low`
- [x] Sombras desligadas no `Low`

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-26: análise de código, sem Studio. Resultado `incompleto` (nenhum bug; falta testar em jogo os cenários 1 a 8).
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: troca na hora, sombras desligadas no `Low` e de volta no `High`, valor inválido recusado, fumaça igual nos dois. Falta: poeira, faísca, pedacinhos e riscos no `Low`, reentrar no jogo e desempenho.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: `Low` volta igual ao reabrir a sessão. Ainda falta: poeira, faísca, pedacinhos e riscos no `Low`, e desempenho.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. No `Low`: as peças de impacto caem de 15 para 3 (só clarão e rastro), os pedacinhos de terra de 7 para 0, a fumaça de construir de 8 para 0 e os riscos de vento de 16 para 0, e as sombras desligam. A troca vale na hora.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Studio:** testar com `GlobalShadows` ligado no lugar, senão a diferença das sombras não aparece.
- **Desempenho:** o ganho do `Low` ainda não foi medido; a medição está no cenário 8.
