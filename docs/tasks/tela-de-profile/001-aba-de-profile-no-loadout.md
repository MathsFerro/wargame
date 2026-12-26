# 001 - Aba de Profile no loadout

- **Status:** Pending
- **Criada em:** 2026-12-26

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
- Dez cartões em grade de 5 colunas por 2 linhas: `Kills`, `Deaths`, `K/D`, `Headshots`, `Best Streak`, `Assists`, `Best Weapon`, `Blocks Placed`, `Blocks Destroyed` e `Play Time`.
- Pedido dos dados ao server, só para leitura.

### Fora de escopo
- Primeiro login.
- Perfil de outros jogadores.
- Botão ou tecla novos.
- Nível, XP e botão `X`.
- Outras abas da referência.

### Regras e decisões

**Confirmadas pelo usuário**
- O Profile é uma aba do loadout. Isso substitui a regra "sem abas" do GDD.
- No celular, com o jogador vivo, não há como abrir o Profile: ele é visto na entrada e na morte (`Edit Loadout`). Aceito.
- `Deploy` (ou `Confirm`, com o jogador vivo) continua visível nas duas abas.
- Sem primeiro login; "melhor arma" (uma só) no lugar de uma lista de kills por arma.

**Do plano aprovado**
- A tela sempre abre em `Loadout`. O saldo de moedas continua no header.
- `Deploy` e `Confirm` usam as armas equipadas.
- `B`, contagem de respawn e escurecimento do fundo funcionam igual nas duas abas. Quem morre com a tela aberta fica na aba atual.
- O aviso amarelo de troca no respawn só aparece na aba `Loadout`.
- Os dados são pedidos ao abrir a aba. Enquanto isso, `Loading...`; se o pedido falhar ou não houver sessão de dados, uma mensagem de indisponível, nunca zeros.
- K/D com 2 casas. Sem mortes, é igual ao número de kills.
- Melhor arma é a com mais kills, inclusive a pá. No empate, vale a ordem do catálogo (primárias e secundárias por `MenuOrder`, depois a pá). Sem kills, `-`.
- Textos em inglês.

**Detalhamento**
- A melhor arma aparece pelo `DisplayName` (a pá como `Shovel`).
- `Play Time` em horas e minutos (ex.: `2h 05m`), ou só minutos abaixo de 1 hora (ex.: `12m`).
- Os valores são os do momento em que a aba foi aberta. Reabrir a aba atualiza.
- Resposta que chega depois de o jogador sair da aba ou fechar a tela é ignorada.

## Plano de execução

1. Declarar o `RemoteFunction` `GetProfile` em `ReplicatedStorage.Events` (`default.project.json`).
2. Criar `src/shared/ProfileConfig.luau` com a lista e a ordem dos cartões, os textos, as medidas e o limite de pedidos.
3. Em `src/server/Data/DataService.luau`, criar a leitura de `Stats`: espera o carregamento, devolve uma cópia já com o tempo de jogo da sessão atual e devolve `nil` sem sessão.
4. Criar `src/server/Profile/ProfileService.luau` e `ProfileController.server.luau`: sem argumentos do client, sempre os dados de quem pediu, com rate limit (limpo na saída) e retorno `{ Success, Message }` mais as estatísticas. A melhor arma é decidida no server.
5. Criar `src/client/Profile/ProfileServiceClient.luau` (`InvokeServer` com `pcall`) e o painel de cartões, no padrão de `LoadoutElements` e `SettingsElements`, com os três estados (carregando, dados e indisponível).
6. Em `src/client/Loadout/LoadoutLayout.luau` e `LoadoutScreen.luau`, trocar o título pelas duas abas e alternar entre as três colunas e o painel, mantendo o rodapé. O aviso amarelo passa a considerar a aba. Os módulos novos devem evitar que esses dois arquivos cresçam além do necessário.
7. Atualizar `docs/game-design.md`: remover "sem abas" e registrar as regras do Profile e da contagem.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Jogar, gerar estatísticas, morrer, `Edit Loadout`, abrir `Profile` | Os números batem com as ações feitas |
| 2 | Antes do spawn, vivo e morto | Alternar as abas nos três estados, no PC (`B`) | Alternância sem travar; `Deploy`/`Confirm` sempre visível |
| 3 | Celular 667x375 | Emular o aparelho e abrir a aba | 10 cartões sem rolagem nem corte, sem cobrir o killfeed |
| 4 | Jogador novo | Entrar com registro vazio | Zeros, K/D `0.00`, melhor arma `-` |
| 5 | Sem sessão | Desligar o acesso à API | Mensagem de indisponível; `Deploy` funciona |
| 6 | Resposta atrasada | Simular demora no server e trocar de aba ou fechar antes da resposta | Sem erro e sem conteúdo na aba errada |
| 7 | Aviso amarelo | Vivo, abrir com `B` e alternar as abas | Aviso só na aba `Loadout` |
| 8 | Morte e respawn com a aba aberta | Morrer com `Profile` aberto; depois renascer | Fica na aba, com a contagem no `Deploy`; no nascimento a tela fecha |
| 9 | Pedido abusivo | Chamar `GetProfile` em sequência e com argumentos pelo console do client | Rate limit recusa; argumentos ignorados; só os próprios dados |
| 10 | Regressão do loadout | `Equip`, `Deploy`, `Confirm`, `B` e reabrir a tela | Igual a antes; abre em `Loadout` |

## Critérios de aceite

- [ ] As abas `Loadout` e `Profile` aparecem no header e a tela abre em `Loadout`.
- [ ] Os 10 cartões cabem sem rolagem em 667x375.
- [ ] Os números batem com o que o server salvou.
- [ ] Sem dados, aparece a mensagem de indisponível, não zeros.
- [ ] O loadout continua funcionando como antes.

## Checklist

### Implementação
- [ ] 1. Remote `GetProfile`
- [ ] 2. `ProfileConfig`
- [ ] 3. Leitura de `Stats` no `DataService`
- [ ] 4. Service e controller no server
- [ ] 5. Pedido e painel no client
- [ ] 6. Abas na tela de loadout
- [ ] 7. GDD atualizado

### Verificação
- [ ] `stylua` nos arquivos alterados
- [ ] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- `docs/refs/ui-guide.md` não existe: avisar o usuário antes de criar a UI. A base visual é `docs/refs/ui/Loadout/`.
- A task [loadout/002](../loadout/002-tela-de-loadout-no-padrao-da-referencia.md) ainda aguarda teste e usa os mesmos arquivos: convém concluí-la antes.
