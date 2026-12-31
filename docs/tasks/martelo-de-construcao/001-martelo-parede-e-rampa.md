# 001 - Martelo, parede e rampa

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

> Colocar um martelinho de construção no lugar do bloco que temos hoje no inventário; remover a aba Blocks do Loadout; esse martelo vai permitir construir coisas que vão custar terras; as construções devem encaixar no grid atual.
>
> Vamos reativar o dano por tiro nas terras, aumentar para 5 tiros. Já implemente também a rampa e a parede de metal, tanto o modelo 3D quanto a usabilidade.

A task foi criada junto com a implementação, a pedido do usuário, sem passar pelo `/new-feature`.

### Objetivo

Dar mais uso à terra, com cobertura (parede) e acesso à altura (rampa).

### Escopo

- Martelo no slot 6 e fim da seção `Blocks` do loadout.
- Menu de escolha, parede de metal, rampa de metal, vermelho do dano e devolução ao dono.
- Terra com 5 tiros e limite de 30.

### Fora de escopo

- Explosões, sons próprios do metal, giro manual e outras construções.

### Regras e decisões

Ver **Construção** no [GDD](../../game-design.md).

## Plano de execução

1. Catálogo, grade e modelos (`src/shared/ConstructionConfig.luau`, `src/shared/Modules/Construction*.luau`).
2. Server: validação, criação, dano e devolução (`src/server/BlockPlacement`, `src/server/Construction`).
3. Client: fantasma, menu e vermelho do dano (`src/client/BlockPlacement`, `src/client/Construction`).
4. Martelo na mão, na barra e loadout sem `Blocks`.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Menu | Equipar o slot 6, apertar `Q` e `E` | Nome e custo trocam e dão a volta |
| 2 | Construir | Parede e rampa nas quatro direções | Fantasma e construção coincidem; a rampa sobe para longe |
| 3 | Sem terra | Gastar tudo | Fantasma e custo ficam vermelhos, aviso de falta de terra aparece e nada é construído |
| 4 | Dano | Atirar e usar a pá | Fica avermelhada, sem barra de vida; após 10 s sem dano, a vida volta a 3 por segundo |
| 5 | Devolução | Dono destrói; outro jogador destrói (2 clients) | Dono recebe 4 (parede) ou 3 (rampa); no outro caso, ninguém recebe |
| 6 | Toque | Emulador de celular | Menu destacado, sem cobrir botões |
| 8 | Encaixe | Construir 4 rampas subindo e 4 paredes empilhadas | Cada uma encaixa na anterior até 24 studs |
| 7 | Pedido inválido | `PlaceBlock` com id ou direção inexistentes | Ignorado |

## Critérios de aceite

- [ ] Parede e rampa encaixam na grade e gastam o custo certo.
- [x] Só o dono recebe os 50%.
- [x] O menu funciona no teclado e no toque.
- [ ] O bloco de terra cai com 5 tiros.

## Checklist

### Implementação
- [x] Catálogo, grade e modelos
- [x] Server
- [x] Client
- [x] Martelo e loadout

### Verificação
- [ ] `stylua` nos arquivos alterados (não instalado na máquina)
- [ ] `selene src` sem avisos novos (não instalado na máquina)
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

Conferido no Studio pelos dados do jogo, sem ver o 3D: parede (450 de vida, 6 golpes de pá, +4 de terra ao dono), rampa (sobe para longe, personagem chega ao topo, 15 de dano por tiro de rifle) e menu trocando com `E`.

## QA

- 2026-12-30, análise de código: **sucesso**. Custo, dano, regeneração, devolução de 50%, teto de 600 e menu conferem com o GDD; `stylua`, `selene` e build passaram. O encaixe na grade foi substituído pela [003](003-construcao-livre-com-encaixe.md) e é testado lá.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **erro**. Passou: custos, vida, danos, devolução ao dono, cadência, menu e fantasma no toque, pedidos inválidos. Falta: destruição por outro jogador sem devolução.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: peça destruída por inimigo ou aliado não devolve terra ao dono. Ainda falta: nada além do bug aberto.
- 2026-12-31, Studio (1 client, emulador 667x375): **passou**. BUG-1 retestado: o menu não encosta no `Crouch` nem na barra de vida, tocar na seta troca a construção sem agachar, e `Barbed Wire · 3` cabe.

## Bugs encontrados

- Corrigido antes da entrega: a fábrica da ferramenta não tinha sido atualizada e o jogador nascia sem itens.
- Corrigido em 2026-12-26 (falta testar no Studio): mirando logo à esquerda de uma rampa, o fantasma não aparecia, porque a peça de 2 de largura só crescia para a direita da célula mirada. Valia também para a parede.
- [x] BUG-1 (baixa): em 667x375, no toque, o menu do martelo cobre cerca de 36 px do botão `Crouch` e 4 px do fim da barra de vida. Ver com o martelo na mão. `src/shared/ConstructionConfig.luau`. Corrigido e retestado em 2026-12-31: o `Crouch` mudou de lugar (`botoes-de-toque/001`), e o menu passou de 250 para 238 px.

## Pendências e observações

- Ajuste pedido pelo usuário: parede de 6x6 studs com moldura de madeira e rampa de madeira vazada.
- Conferir o visual dos modelos, do martelo na mão e do menu.
- Sons `ImpactDirt` e `ImpactHard` não existem em `ReplicatedStorage.Sounds.Impacts` (anterior a esta task).
