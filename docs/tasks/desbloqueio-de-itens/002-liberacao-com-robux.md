# 002 - Liberação de itens com Robux

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-29

## Descrição

### Demanda original
"Desbloqueio de itens por nível e Robux". Item do backlog (Release 1.0.0), na parte: "Quem quiser o item antes pode liberá-lo com Robux, de forma permanente, com um Game Pass por item, cuja posse é consultada no Roblox sem ser copiada no DataStore. Moedas não liberam itens. O card bloqueado mostra o nível exigido e a opção de compra [...] a compra é verificada pelo `PlayerPremiumItemsService`."

**Depende de:** [001 - Desbloqueio de itens por nível](001-desbloqueio-por-nivel.md).

### Objetivo
Deixar quem quiser ter um item bloqueado antes do nível, de forma permanente, pagando com Robux.

### Escopo
- Um Game Pass para cada item bloqueado: AK47, Caixa médica, Fumaça e Caixa de Shields.
- Posse consultada no Roblox e conferida no server.
- Botão de compra com o preço no painel de detalhes.
- Item liberado e marcado logo após a compra.

### Fora de escopo
- Moedas e loja.
- Presentear.
- Itens consumíveis (Developer Products).
- Teste grátis do passe.
- Mudança nos atributos das armas.
- Ícones dos passes.

### Regras e decisões

**Confirmadas pelo usuário**
- Todos os itens bloqueados podem ser liberados antes com Robux, cada um com o seu Game Pass.
- A AK47 é vendida sem mudar a força.
- O preço é definido no Creator Hub, e a tela só o mostra.
- Moedas não liberam itens.

**Do plano aprovado**
- A posse não é salva no DataStore.
- O preço é lido do Roblox em execução, nunca de config, e não aparece no card: só no painel da direita.
- A compra só abre por toque no botão, sem pop-up automático.
- O item comprado fica liberado em qualquer nível e já fica marcado na tela. Como qualquer escolha, vale no `Deploy` ou no `Confirm`.
- Sem dados carregados, os itens comprados continuam liberados.

**Detalhamento (sugestão, não confirmada)**
- Falha ao consultar a posse não libera o item nem quebra o loadout; o server tenta de novo em um próximo pedido.
- Falha ao ler o preço, passe fora de venda ou sem ID configurado: o botão de compra não aparece e fica só `Reach level N`.
- Compra cancelada não muda nada e não mostra mensagem.
- Os passes ficam com o teste grátis desligado, que é o padrão dos passes novos. Se for ligado, a posse permanente precisa ser confirmada pelo campo `Owned` de `GetPassOwnershipAsync`, pois o evento de compra também dispara no teste.
- Se a compra terminar com a tela já fechada, o item aparece liberado na próxima abertura.

## Plano de execução

1. Acrescentar o ID do passe de cada item em `src/shared/UnlockConfig.luau` (0 enquanto não houver).
2. Criar `src/server/Player/PlayerPremiumItemsService.luau`: consulta a posse na entrada com `UserOwnsGamePassAsync` em `pcall`, escuta `PromptGamePassPurchaseFinished` no server, confirma a posse, publica em atributos do `Player` e limpa o estado na saída. Iniciar em `src/server/init.server.luau` antes de `TeamService.init()`.
3. Em `src/server/Loadout/LoadoutService.luau`, liberar por nível ou por posse, perguntando ao `PlayerPremiumItemsService`. Os atributos servem só para o client exibir.
4. No client, ler a posse e atualizar card, painel e marcação ao vivo (`src/client/Loadout/`).
5. Em `src/client/Loadout/LoadoutDetails.luau`, botão de compra com o preço de `GetProductInfoAsync` (`IsForSale` e `PriceInRobux`), chamado no client, com `pcall`, e `PromptGamePassPurchase` só no toque. A chamada de `MarketplaceService` fica em um módulo de comunicação próprio.
6. Atualizar `docs/game-design.md` com a regra da compra e `docs/architecture.md`, registrando que preços em Robux são exceção à regra de preços exibidos em config (mudança prevista no plano aprovado).

Referências: [Passes](https://create.roblox.com/docs/production/monetization/passes), [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService) e [Regional pricing](https://create.roblox.com/docs/production/monetization/regional-pricing).

## Plano de testes

Com o jogo publicado e os passes criados. No Studio a compra é de teste e não cobra Robux.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | No nível 1, tocar no card bloqueado, comprar no painel e dar `Deploy` | Preço igual ao da janela de compra; item libera, fica marcado e é entregue |
| 2 | Cancelar | Abrir a compra e cancelar | Continua bloqueado |
| 3 | Reentrar | Comprar, sair e entrar de novo (servidor publicado) | Continua liberado |
| 4 | Sem posse | Pedir item bloqueado pelo console do client, inclusive após alterar o atributo de posse | Server recusa |
| 5 | Falha na consulta | Simular erro na consulta de posse e na de preço | Nada é liberado, o botão não aparece na falha de preço e o loadout funciona |
| 6 | Sem sessão de dados | Com o passe comprado, desligar o acesso à API | Item comprado liberado; os de nível bloqueados |
| 7 | Compra com a tela mudando | Comprar pela tela aberta com `T` e morrer com a janela de compra aberta | Sem erro; item liberado na tela |
| 8 | Toques | Tocar em cards bloqueados e subir de nível | A janela de compra só abre pelo botão |
| 9 | Celular 667x375 | Emular o aparelho | `Reach level N` e botão com preço cabem sem cortar |

## Critérios de aceite

- [ ] A posse é verificada só no server.
- [ ] A compra libera o item de forma permanente, em qualquer nível.
- [ ] O preço mostrado é o do Roblox.
- [ ] Nada sobre a posse é gravado no DataStore.
- [ ] A janela de compra só abre por toque no botão.

## Checklist

### Implementação
- [x] 1. IDs dos passes no `UnlockConfig`
- [x] 2. `PlayerPremiumItemsService`
- [x] 3. Nível ou posse no `LoadoutService`
- [x] 4. Posse na tela de loadout
- [x] 5. Botão de compra com o preço
- [x] 6. GDD e `architecture.md` atualizados

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Build do Rojo sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-29, só análise de código: **erro** (BUG-1 e uma suspeita não comprovada). Nada executado em jogo; os IDs dos passes estão em 0.

- 2026-12-29, reteste das correções, só código: **incompleto**, sem bugs. Falta o teste no jogo publicado, com os IDs preenchidos.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: pedido sem posse recusado e botão `BUY` escondido sem ID. Falta: tudo o que envolve compra, porque os IDs dos passes ainda são 0.

- **2027-01-01, código e Studio:** **passou, sem bugs**, com a posse simulada: o item comprado entra no `Deploy` no nível 1, e o bloqueado é recusado. Falta a compra real, que depende dos IDs dos passes. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- [x] BUG-1 (baixa): abrir e cancelar a compra várias vezes seguidas esgota o limite de frequência e o server ignora o fim de uma compra real; o item fica bloqueado até outra janela de compra ou reentrar (`src/server/Player/PlayerPremiumItemsService.luau`, `onPromptFinished`). Corrigido em 2026-12-29; correção retestada só no código.

## Pendências e observações

- Ação do usuário: com o jogo publicado, criar os 4 Game Passes no Creator Hub (AK47, Caixa médica, Fumaça e Caixa de Shields), definir os preços, colocá-los à venda e informar os IDs.
- A AK47 elimina um pouco antes do rifle (cerca de 1,2 s contra 1,4 s): vendê-la dá uma pequena vantagem a quem paga. Risco aceito pelo usuário.
- `PlayerPremiumItemsService` é citado em `docs/architecture.md`, mas ainda não existe no código.
- Conferir na documentação a API de posse antes de implementar: a referência do `MarketplaceService` consultada mostra `UserOwnsGamePassAsync`; o `GetPassOwnershipAsync` foi visto apenas no guia de Passes.
- Suspeita de cache: a posse passou a ser consultada com `GetPassOwnershipAsync` (campo `Owned`), no lugar de `UserOwnsGamePassAsync`, com novas tentativas por cerca de 2 minutos após a compra. O cache desse método não está documentado: confirmar no jogo publicado.
