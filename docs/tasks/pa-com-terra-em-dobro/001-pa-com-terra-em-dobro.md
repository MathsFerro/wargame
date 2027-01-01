# 001 - Pá com terra em dobro

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-31

## Descrição

### Demanda original
Pedido do usuário: "Pá com terra em dobro (item do backlog, Release 1.0.0): Game Pass de 79 Robux".

Item de `docs/backlog.md` (Release 1.0.0):

> Game Pass de compra única e permanente, com preço inicial de 79 Robux, definido no Creator Hub e mostrado como o Roblox o informa. Cada golpe de pá aceito do comprador que daria 1 de terra passa a dar 2, tanto no bloco de terra quebrado quanto na Caixa de Terra, que continua gastando só 1 do estoque por golpe, para o comprador não esvaziar a caixa do time mais rápido que os outros. O máximo carregado, o custo, a vida e os hits das construções, o alcance e a cadência da pá não mudam, e o que passar do máximo se perde. É vendido na aba Shop do Menu de Shop, com um card próprio em inglês que passa a ✔ OWNED depois da compra; sem ID, fora de venda ou sem preço, mostra COMING SOON. A posse é consultada no Roblox e conferida no server, sem ser salva no DataStore, e vale na hora, inclusive em compra feita com o jogador vivo. Muda as regras do GDD de 1 de terra por bloco e por golpe na Caixa de Terra. Desenho do ícone, textos do card e posição dele na loja: a definir. Depende do item Menu de Shop.

### Objetivo
Dar a quem constrói muito a opção de juntar terra duas vezes mais rápido com a pá, sem mudar o combate, o máximo carregado nem o ritmo em que a Caixa de Terra do time se esgota.

### Escopo
- Game Pass permanente, com preço inicial de 79 Robux.
- 2 de terra por golpe de pá que daria 1, no bloco de terra quebrado e na Caixa de Terra.
- Card próprio na aba `Shop`, com ícone desenhado por código.
- Atualização do GDD.

### Fora de escopo
- Máximo carregado, custo, vida e hits das construções.
- Alcance, cadência e dano da pá.
- Estoque de 200 e gasto por golpe da Caixa de Terra.
- Venda fora da aba `Shop`.
- Remote novo ou dado salvo novo.

### Regras e decisões

**Ganho de terra**
- Falta 1 para o máximo: o comprador recebe 1 e o resto se perde. Na Caixa de Terra, ela gasta 1.
- Com o estoque cheio, nada soma e a caixa não gasta.
- Caixa com estoque 1: o comprador recebe 2 (até o máximo dele), a caixa gasta 1 e é destruída.
- Não dobram: devolução de 50% da própria construção, obra expirada, Self-revive e o estoque do nascimento.
- Tiro e granada continuam sem dar terra.
- `Blocks Destroyed` continua contando 1 por bloco.
- Com passes de capacidade, o ganho dobra até o máximo comprado; o máximo não muda.

**Posse**
- Consultada no Roblox e conferida só no server, sem salvar no DataStore. Vale a regra dos demais passes: teste grátis não conta e a posse comprada vale sem os dados carregados.
- Compra com o jogador vivo vale a partir do primeiro golpe depois que o server confirma a posse, sem renascer.

**Card (decisões do usuário)**
- Linha inteira, logo abaixo de `MORE DIRT`.
- Título `2x DIRT`, texto `Every dig gives 2 dirt. Forever!`.
- Ícone de pá com cubos de terra, desenhado por código.
- Botão com o preço lido do Roblox; `✔ OWNED` depois da compra; `COMING SOON` sem ID, fora de venda ou sem preço.
- A janela de compra só abre pelo toque no botão; tocar no card só o faz reagir.

**Ordem de trabalho (decisão do usuário)**
- Implementar agora, por cima das alterações sem commit do Passe VIP (`vip/001`) e da capacidade de terra (`capacidade-de-terra/001`), testando a loja com os três juntos.

### Análise de impacto

| Arquivo | Situação hoje | Mudança |
| --- | --- | --- |
| `src/shared/UnlockConfig.luau` | IDs dos passes em `PASS_IDS` | Chave nova `DoubleDirt`, com ID 0 até o cadastro |
| `src/shared/BlockPlacementConfig.luau` | `BlocksPerDig = 1` | Chave do passe e multiplicador 2 |
| `src/server/BlockPlacement/BlockInventoryService.luau` | `add` vale para coleta e devoluções | `addDug`, só para a terra cavada |
| `src/server/Shovel/ShovelService.luau` | `strikeBlock` usa `add` | Usar `addDug` |
| `src/server/DirtBox/DirtBoxService.luau` | `DirtPerHit` é o que o jogador recebe e o que sai do estoque | Separar o gasto do recebido |
| `src/client/Shop/`, `src/shared/ShopConfig.luau` | VIP, `MORE DIRT`, 2x XP, Starter Pack e Self-revive | Card `2x DIRT` abaixo de `MORE DIRT`, ícone e textos |
| `docs/game-design.md` | 1 de terra por bloco e por golpe na caixa | Registrar o passe e o card |

Reaproveitados sem mudar o comportamento: `PlayerPremiumItemsService` (consulta, repetições e `isConfirmed`), `LoadoutPassServiceClient` (posse, preço e compra), `createPassButtons` e `refreshSinglePass` (três estados do botão). O `LoadoutServiceClientController` já só equipa o que está no catálogo, e o contador de terra calcula o `+N` pela diferença, então mostra `+2` sozinho.

### Riscos
- **Devoluções dobradas:** o multiplicador não pode ficar em `BlockInventoryService.add`.
- **Alterações sem commit:** VIP e capacidade de terra mexem nos mesmos arquivos da loja e do estoque; preservá-las.
- **Rolagem:** a aba já rola em 667x375 e o card novo aumenta a rolagem.
- **Tamanho de módulo:** `ShopContent.luau` já passa de 500 linhas; pôr o card ou o ícone em módulo próprio se ajudar.

## Plano de execução

Sem Remote novo nem dado salvo novo.

1. **Config** (`src/shared/UnlockConfig.luau`, `src/shared/BlockPlacementConfig.luau`): incluir `DoubleDirt = 0` em `PASS_IDS`; declarar a chave do passe e o multiplicador 2.
2. **Terra cavada no server** (`src/server/BlockPlacement/BlockInventoryService.luau`, `src/server/Shovel/ShovelService.luau`): criar `addDug(player, amount)`, que aplica o multiplicador quando `PlayerPremiumItemsService.isConfirmed` confirma o passe, sem pausar a thread, e respeita o máximo como hoje; `strikeBlock` passa a usá-lo.
3. **Caixa de Terra** (`src/server/DirtBox/DirtBoxService.luau`): o estoque continua perdendo `DirtPerHit` por golpe e o jogador recebe por `addDug`. Nada pode pausar a thread entre conferir o estoque e gastá-lo.
4. **Card da loja** (`src/client/Shop/`, `src/shared/ShopConfig.luau`): linha inteira abaixo de `MORE DIRT`, incluída na animação de entrada, com ícone de pá e cubos de terra por código, textos em config e os estados de preço, `✔ OWNED` e `COMING SOON`. Ajustar a altura e a rolagem da aba; atualizar o card quando chegam a posse e o preço.
5. **GDD** (`docs/game-design.md`): Terra (coleta), Caixa de Terra, Loja e Monetização.
6. **Ação do usuário no Creator Hub:** criar o Game Pass (79 Robux, teste grátis desligado) e informar o ID para `src/shared/UnlockConfig.luau`.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Sem passe | Cavar um bloco e golpear a Caixa de Terra | +1 em cada; a caixa gasta 1 |
| 2 | Com passe | Cavar um bloco e golpear a Caixa de Terra | +2 no contador em cada; a caixa gasta 1 |
| 3 | Perto do máximo e cheio | Com o passe, golpear em `49/50` e em `50/50` | Para em 50; cheio, nada soma e a caixa não gasta |
| 4 | Fim do estoque | Com o passe, golpear a caixa com estoque 1 | Recebe 2 e a caixa é destruída |
| 5 | Com passe de capacidade | Ter os dois tipos de passe e cavar | +2 por golpe até o máximo comprado |
| 6 | O que não dobra | Deixar uma obra expirar, destruir a própria peça, reviver e nascer | Valores iguais aos de hoje; nasce com 50 |
| 7 | Compra vivo, morto e na tela de loadout | Comprar pelo card em cada situação | `✔ OWNED`, +2 no golpe seguinte, sem erro no console e sem mudar o item equipado |
| 8 | Compra cancelada | Abrir a janela e cancelar | Nada muda |
| 9 | Pedido inválido do client | Disparar o aviso de fim de compra sem ter comprado | Continua +1 |
| 10 | Estados do card | Passe com ID 0, fora de venda e à venda | `COMING SOON`, `COMING SOON` e preço |
| 11 | Layout da loja | Abrir a aba `Shop` com os cards de VIP, `MORE DIRT` e `2x DIRT`, em 667x375 e tela grande, em `Low` e `High` | Ordem correta, sem texto cortado e a aba rola até o fim |

Os cenários de compra dependem do ID cadastrado.

## Critérios de aceite

- [ ] O comprador recebe 2 de terra por bloco quebrado e por golpe na Caixa de Terra.
- [ ] A Caixa de Terra gasta sempre 1 por golpe.
- [ ] O máximo carregado é respeitado.
- [ ] Sem o passe nada muda; devoluções, Self-revive e nascimento não dobram.
- [ ] A posse é decidida no server, não é salva no DataStore e vale sem renascer.
- [ ] O card fica em linha inteira abaixo de `MORE DIRT` e mostra o preço do Roblox, `COMING SOON` ou `✔ OWNED`.
- [ ] A janela de compra só abre pelo botão.

## Checklist

### Implementação
- [x] 1. Chave do passe e multiplicador nas configs
- [x] 2. `addDug` e uso no golpe em bloco
- [x] 3. Caixa de Terra com o gasto separado do recebido
- [x] 4. Card `2x DIRT` na loja
- [x] 5. GDD atualizado
- [ ] 6. Game Pass criado no Creator Hub e ID no `UnlockConfig` (usuário)

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-31, somente análise de código (sem Studio): `erro`, com 1 bug baixo no GDD (BUG-1) e nenhum defeito no código. `stylua --check`, `selene src` e `rojo build` passaram. Não testado: layout da loja, `+2` em jogo, compra real e toque no celular.

- **2027-01-01, código e Studio:** **passou, sem bugs**, com a posse simulada. Conferidos: +2 no bloco e na Caixa de Terra, que gasta 1; parada no máximo e sem gasto com o jogador cheio; com estoque 1, dá 2 e a caixa é destruída; vale sem renascer; card em `COMING SOON` e `✔ OWNED`. Falta a compra real, que depende do ID do passe. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- [x] BUG-1 (baixa): em `docs/game-design.md`, "Terra do mapa" ainda diz que a pá dá 1 de terra por bloco, sem citar o passe de terra em dobro. Corrigido; conferido no texto, sem reteste do QA.

## Pendências e observações

- Falta o usuário criar o Game Pass. Com o ID 0, o card mostra `COMING SOON` e o ganho de terra não muda.
- Compra pelo site do Roblox durante a partida vale no próximo nascimento (decisão do usuário).
- A loja deve ser testada junto com `vip/001` e `capacidade-de-terra/001`, que estão no mesmo conjunto de alterações sem commit.
