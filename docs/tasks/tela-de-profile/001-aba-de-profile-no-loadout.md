# 001 - Aba de Profile no loadout

- **Status:** Done
- **Criada em:** 2026-12-26
- **Revisada em:** 2026-12-29

## Descrição

### Demanda original
"Tela de Profile". Item do backlog (Release 1.0.0): "tela em que o jogador vê as próprias estatísticas e outras informações salvas sobre ele no `DataService` (como kills, mortes, razão K/D, tempo de jogo e primeiro login), com os valores enviados pelo server, só para leitura, e textos em inglês. Segue o padrão da tela de loadout (`docs/refs/ui/Loadout/`) e precisa caber no Mobile."

Informações escolhidas pelo usuário: "Kills, mortes, K/D, headshots, melhor sequência, tempo de jogo, assistências, melhor arma, blocos colocados e destruídos".

**Depende de:** [estatisticas-do-jogador/001](../estatisticas-do-jogador/001-contagem-de-estatisticas.md), que conta e salva os valores.

**Anteriores na mesma tela:** [loadout/001](../loadout/001-tela-de-loadout-e-deploy.md) e [loadout/002](../loadout/002-tela-de-loadout-no-padrao-da-referencia.md).

### Objetivo
O jogador ver as próprias estatísticas em uma aba da tela de loadout.

### Escopo
- Abas `Loadout` e `Profile` no header da tela de loadout, no lugar do título.
- Coluna à esquerda (cartão do jogador): foto do avatar, nome, nível, barra de XP e o texto `1,234 / 2,000 XP`.
- À direita, os 12 números agrupados: `Combat` em grade 3x2 (`Kills`, `Deaths`, `K/D`, `Headshots`, `Assists`, `Best Streak`) e, abaixo, duas listas lado a lado: `Match` (`Wins`, `Flags Captured`, `Play Time`) e `Build` (`Blocks Placed`, `Blocks Destroyed`, `Best Weapon`).
- Pedido dos dados ao server, só para leitura.

### Fora de escopo
- Primeiro login.
- Perfil de outros jogadores.
- Botão ou tecla novos.
- Derrotas e empates, e o botão `X`.
- Outras abas da referência.

### Regras e decisões

**Confirmadas pelo usuário**
- O Profile é uma aba do loadout. Isso substitui a regra "sem abas" do GDD.
- No celular, com o jogador vivo, não há como abrir o Profile: ele é visto na entrada e na morte (`Edit Loadout`). Aceito.
- `Deploy` (ou `Confirm`, com o jogador vivo) continua visível nas duas abas.
- A aba mostra também `Wins`, `Flags Captured`, o nível e a XP (revisão de 2026-12-29).
- Sem primeiro login; "melhor arma" (uma só) no lugar de uma lista de kills por arma.

**Do plano aprovado**
- A tela sempre abre em `Loadout`.
- `Deploy` e `Confirm` usam as armas equipadas.
- `T`, contagem de respawn e escurecimento do fundo funcionam igual nas duas abas. Quem morre com a tela aberta fica na aba atual.
- O aviso amarelo de troca no respawn só aparece na aba `Loadout`.
- Os dados são pedidos ao abrir a aba. Enquanto isso, `Loading...`; se o pedido falhar ou não houver sessão de dados, uma mensagem de indisponível, nunca zeros.
- K/D com 2 casas. Sem mortes, é igual ao número de kills.
- Melhor arma é a com mais kills, inclusive a pá, a granada e o arame farpado. No empate, vale a ordem do catálogo (primárias e secundárias por `MenuOrder`, depois pá, granada e arame). Sem kills, `-`.
- Textos em inglês.

**Detalhamento**
- A melhor arma aparece pelo `DisplayName` (a pá como `Shovel`).
- `Play Time` em horas e minutos (ex.: `2h 05m`), ou só minutos abaixo de 1 hora (ex.: `12m`).
- Os valores são os do momento em que a aba foi aberta. Reabrir a aba atualiza. O nível e a XP vêm do mesmo pedido, calculados pela curva de `ProgressionConfig`.
- Resposta que chega depois de o jogador sair da aba ou fechar a tela é ignorada.
- Com a mensagem de indisponível, tocar em `Profile` repete o pedido.

## Plano de execução

1. Declarar o `RemoteFunction` `GetProfile` em `ReplicatedStorage.Events` (`default.project.json`).
2. Criar `src/shared/ProfileConfig.luau` com a lista e a ordem dos cartões, os textos, as medidas e o limite de pedidos, reaproveitando as cores de `UiConfig` e o padrão de `docs/refs/ui-guide.md`.
3. Em `src/server/Data/DataService.luau`, criar a leitura de `Stats`: espera o carregamento, devolve uma cópia já com o tempo de jogo da sessão atual e devolve `nil` sem sessão (a `getStats` atual não espera o carregamento nem confere a sessão).
4. Criar `src/server/Profile/ProfileService.luau` e `ProfileController.server.luau`: sem argumentos do client, sempre os dados de quem pediu, com rate limit (limpo na saída) e retorno `{ Success, Message }` mais as estatísticas. A melhor arma é decidida no server.
5. Criar `src/client/Profile/ProfileServiceClient.luau` (`InvokeServer` com `pcall`) e o painel de cartões, no padrão de `LoadoutElements` e `SettingsElements`, com a faixa de nível e os três estados (carregando, dados e indisponível).
6. Em `src/client/Loadout/LoadoutLayout.luau` e `LoadoutScreen.luau`, trocar o título pelas duas abas e alternar entre as três colunas e o painel, mantendo o rodapé. O aviso amarelo passa a considerar a aba. Os módulos novos devem evitar que esses dois arquivos cresçam além do necessário.
7. Atualizar `docs/game-design.md`: remover "sem abas" e registrar as regras do Profile e da contagem.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Jogar, gerar estatísticas, morrer, `Edit Loadout`, abrir `Profile` | Os números batem com as ações feitas |
| 2 | Antes do spawn, vivo e morto | Alternar as abas nos três estados, no PC (`T`) | Alternância sem travar; `Deploy`/`Confirm` sempre visível |
| 3 | Celular 667x375 | Emular o aparelho e abrir a aba | Cartão do jogador e 12 números sem rolagem nem corte, sem cobrir o killfeed |
| 4 | Jogador novo | Entrar com registro vazio | Nível 1, `0 / 500 XP`, zeros, K/D `0.00`, melhor arma `-` |
| 5 | Sem sessão | Forçar `return nil` no começo de `DataService.loadStats` (sem acesso à API, o ProfileStore simula a sessão) | Mensagem de indisponível; `Deploy` funciona |
| 6 | Resposta atrasada | Simular demora no server e trocar de aba ou fechar antes da resposta | Sem erro e sem conteúdo na aba errada |
| 7 | Aviso amarelo | Vivo, abrir com `T` e alternar as abas | Aviso só na aba `Loadout` |
| 8 | Morte e respawn com a aba aberta | Morrer com `Profile` aberto; depois renascer | Fica na aba, com a contagem no `Deploy`; no nascimento a tela fecha |
| 9 | Pedido abusivo | Chamar `GetProfile` em sequência e com argumentos pelo console do client | Rate limit recusa; argumentos ignorados; só os próprios dados |
| 10 | Regressão do loadout | `Equip`, `Deploy`, `Confirm`, `T`, comprar um item e reabrir a tela | Igual a antes; abre em `Loadout` |

## Critérios de aceite

- [ ] As abas `Loadout` e `Profile` aparecem no header e a tela abre em `Loadout`.
- [ ] O cartão do jogador e os 12 números cabem sem rolagem em 667x375.
- [ ] Os números batem com o que o server salvou.
- [ ] Sem dados, aparece a mensagem de indisponível, não zeros.
- [ ] O loadout continua funcionando como antes.

## Checklist

### Implementação
- [x] 1. Remote `GetProfile`
- [x] 2. `ProfileConfig`
- [x] 3. Leitura de `Stats` no `DataService`
- [x] 4. Service e controller no server
- [x] 5. Pedido e painel no client
- [x] 6. Abas na tela de loadout
- [x] 7. GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## QA

- 2026-12-29, só código: incompleto. Nenhum bug; cenários 1, 2 e 4 a 10 passaram por análise. Layout em 667x375 (cenário 3) e todo o teste em jogo não foram feitos.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: aba no PC e em 667x375 sem corte, registro novo (nível 1, `0 / 500 XP`, `0.00`, `-`), aviso amarelo só na aba `Loadout`. Falta: sem sessão, morte com a aba aberta e pedido repetido. No PC, vale o BUG-2 de `loadout/002`.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: sem sessão, o perfil fica indisponível; pedidos repetidos são limitados. Ainda falta: morte com a aba aberta.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. Passou o que faltava: morrer com a aba aberta continua em `Profile`, o botão conta (`DEPLOY (7)`) e o `Deploy` funciona. A mensagem de indisponível e o pedido repetido foram conferidos só no código.

## Pendências e observações

- A base visual é o `docs/refs/ui-guide.md`, com a tela de loadout como referência.
- A task [loadout/002](../loadout/002-tela-de-loadout-no-padrao-da-referencia.md) ainda aguarda teste e usa os mesmos arquivos.
- Depois de aprovado o visual no Studio, registrar no `ui-guide.md` as abas do header, o cartão do jogador e os blocos com título.
- 2026-12-29: o usuário não aprovou o layout em faixa e grade 6x2 e escolheu o formato "Cartão do jogador". Code review e QA anteriores valem para o layout antigo.
