# 001 - Tela de loadout e Deploy

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Loadout com arma primária, secundária e construção

Linha do backlog:

> **Loadout com arma primária, secundária e construção:** o jogador escolhe uma arma primária, uma secundária e uma construção grande. Armas disponíveis e layout da tela: a definir. _(Dificuldade: Média · Custo: M)_

Depende de [sistema-de-tiro/002](../sistema-de-tiro/002-rifle-e-troca-de-armas.md), que cria o rifle, o catálogo de armas e a entrega dos itens.

### Objetivo

O jogador escolhe o equipamento antes de entrar na partida e pode revê-lo ao morrer.

### Escopo

- Tela de loadout na entrada, com nascimento pelo botão "Deploy".
- Cartões por slot: primária, secundária e construção, com nome e atributos.
- Botão "Edit Loadout" durante a morte.
- Escolha validada e guardada no server durante a sessão.
- Slot de construção visível e bloqueado, com "Coming soon".

### Fora de escopo

- Outras armas além do rifle e da pistola.
- Construções grandes (efeito, colocação e destruição), moedas, loja e compra com Robux.
- Salvar o loadout entre sessões.
- Kits, sons novos, tela e HUD definitivas.
- Botão `Switch Team`, que continua oculto.

### Regras e decisões

**Confirmadas com o usuário**

- A primária é o rifle e a secundária é a pistola.
- O "Deploy" é exigido só na entrada: ninguém nasce pela primeira vez sem tocar nele.
- Na morte, o jogador renasce sozinho em 5 s, com o mesmo loadout.
- Se tocar em "Edit Loadout", a contagem não o faz nascer: ele só nasce ao tocar em "Deploy", nunca antes dos 5 s contados da morte.
- O slot de construção aparece bloqueado, com "Coming soon".
- A tela é provisória e simples, pensada para Mobile. Não há referência de UI nem `docs/refs/ui-guide.md`.

**Padrões aprovados com o plano**

- A escolha já vem marcada; depois, fica marcada a última usada.
- A tela não tem limite de tempo, e o "Deploy" é a única saída.
- Se o time mudar com a tela aberta, ela continua e o jogador nasce na base nova.

**Definições técnicas**

- Com uma arma por slot, ainda não há escolha real: a tela deixa a estrutura pronta para as próximas armas.
- Os cartões são montados a partir do catálogo (`src/shared/WeaponConfig.luau`). Uma arma nova no catálogo aparece no slot dela sem mudar a tela, e nenhum atributo é repetido na UI.
- O client envia só os ids escolhidos. O server confere tipo, se o id existe, se cabe no slot e se o jogador pode nascer agora.
- O pedido recusado retorna `{ Success = false, Message }`, com `Message` em inglês. O client confere `Success` antes de fechar a tela e chama o `InvokeServer` com `pcall`.
- Há limite de pedidos para "Deploy" e "Edit Loadout".
- "Deploy" repetido, ou enviado com o jogador vivo ou nascendo, não cria outro personagem.
- Um "Deploy" feito antes de o time ser definido fica pendente, e o jogador nasce assim que tiver time.
- Antes de completar os 5 s, o botão "Deploy" fica desativado e mostra a contagem; o server também recusa.
- Queda do mapa e reset contam como morte.
- A tela fecha sempre que um novo personagem nasce, mesmo que o renascimento automático tenha acontecido junto com o toque em "Edit Loadout".
- Com a tela aberta, o cursor fica livre e nenhum toque ou clique atira, cava ou coloca bloco.
- Todos os textos da tela são em inglês.
- Não há dados persistidos.

## Plano de execução

1. Criar o `LoadoutService`, que valida, guarda a escolha de cada jogador na sessão, limpa na saída e informa ao módulo de entrega quais armas dar (`src/server/Loadout/LoadoutService.luau`, `src/server/Equipment/`, `src/server/init.server.luau`).
2. Mudar o `TeamService` para não criar o personagem na entrada, expor o pedido de nascimento e o adiamento do respawn pela API pública e respeitar os 5 s desde a morte (`src/server/Team/TeamService.luau`).
3. Declarar o `RemoteFunction` `Deploy` e o `RemoteEvent` `EditLoadout` em `ReplicatedStorage.Events` (`default.project.json`).
4. Criar a entrada dos Remotes, com validação de tipo, id, slot, estado do jogador e limite de pedidos (`src/server/Loadout/LoadoutController.server.luau`).
5. Criar a comunicação no client (`src/client/Loadout/LoadoutServiceClient.luau`).
6. Criar a tela provisória, com os cartões por slot lidos do catálogo, o slot bloqueado e o "Deploy" (`src/client/Loadout/LoadoutScreen.luau`).
7. Criar o controle: abrir na entrada, mostrar "Edit Loadout" na morte, contar os 5 s, liberar o cursor, bloquear as ações por trás da tela e fechar no nascimento (`src/client/Loadout/LoadoutServiceClientController.client.luau`, reaproveitando `src/client/Input/TouchInput.luau`).
8. Registrar no GDD (`docs/game-design.md`) o fluxo de "Deploy", o "Edit Loadout" na morte e o slot de construção bloqueado.

**Ação no Studio (usuário):** reiniciar o `rojo serve` e reconectar, por causa do `default.project.json`. Não há upload de assets.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Entrar, conferir a tela e tocar em "Deploy" | Sem personagem antes; depois nasce na base do time com o rifle na mão e os quatro itens |
| 2 | Espera na tela | Ficar mais de um minuto sem tocar em nada | O jogador não nasce e não há erro |
| 3 | Morte sem editar | Morrer e não tocar em nada | Renasce sozinho em 5 s com o mesmo loadout |
| 4 | Editar antes dos 5 s | Morrer, tocar em "Edit Loadout" e esperar | Não nasce sozinho; "Deploy" só libera após os 5 s |
| 5 | Editar depois de esperar | Manter a tela aberta por 30 s e tocar em "Deploy" | Nasce na hora, uma única vez |
| 6 | Toque no limite | Tocar em "Edit Loadout" no instante do renascimento | Ou a tela fica e espera o "Deploy", ou o jogador nasce e a tela fecha; nunca fica presa |
| 7 | Queda, reset e time | Cair do mapa, resetar e mudar o time pelo server com a tela aberta | A morte é tratada igual; o "Deploy" nasce na base nova |
| 8 | Ações por trás | Clicar e tocar fora dos botões com a tela aberta | Nada atira, cava ou coloca bloco; o cursor fica livre no PC |
| 9 | Pedido inválido vindo do client | Na Command Bar do client, chamar `Deploy` com tipo errado, id falso, slot trocado, vivo, antes dos 5 s e muitas vezes seguidas; disparar `EditLoadout` vivo | `{ Success = false }`, sem erro no server, sem personagem duplicado e sem respawn travado |
| 10 | Saída | Com 2 jogadores, um sai com a tela aberta | Sem erro no server |
| 11 | Mobile | Emulador (telas pequenas e grandes) e celular real | Os cartões e o "Deploy" cabem, são fáceis de tocar e não são cobertos pela interface do Roblox |

## Critérios de aceite

- [x] Ninguém nasce pela primeira vez sem tocar em "Deploy".
- [x] A tela mostra o rifle, a pistola e seus atributos, lidos do catálogo.
- [x] O slot de construção aparece bloqueado, com "Coming soon".
- [x] "Edit Loadout" aparece na morte e segura o respawn até o "Deploy".
- [x] Sem tocar nele, o renascimento continua automático em 5 s.
- [x] Ninguém renasce antes dos 5 s.
- [x] O server recusa escolhas e pedidos inválidos.
- [x] A câmera de morte, o killfeed, os times e a troca de itens continuam funcionando.
- [x] Funciona no Mobile, sem erros no Output.

## Checklist

### Implementação

- [x] `LoadoutService`
- [x] Nascimento sob pedido no `TeamService`
- [x] Remotes `Deploy` e `EditLoadout`
- [x] Entrada e validação dos Remotes
- [x] Comunicação no client
- [x] Tela de loadout
- [x] Botão na morte, contagem, cursor e bloqueio de ações
- [x] `docs/game-design.md` atualizado

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-24: análise de código (sem Studio). Resultado incompleto: nenhum bug encontrado; layout, toque, cursor e tempos dependem de teste em jogo.
- Dúvidas de regra em aberto: O jogo terá suporte a retrato no Mobile?
- Decidido na validação: o killfeed aparece por cima da tela de loadout (`KillFeedConfig.DisplayOrder`). Ajuste feito depois do teste do usuário, ainda não testado no Studio.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Ordem:** implementar depois de [sistema-de-tiro/002](../sistema-de-tiro/002-rifle-e-troca-de-armas.md).
- A task altera o spawn de [sistema-de-times/001](../sistema-de-times/001-sistema-de-times.md). Retestar entrada, respawn e troca de time.
- A tela é provisória. Uma referência em `docs/refs/ui/` e o `docs/refs/ui-guide.md` ficam para a versão definitiva.
- O que o jogador vê ao fundo antes do primeiro nascimento depende do mapa, que ainda não é o definitivo.
