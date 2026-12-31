# 001 - Estrutura de gadgets

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

O usuário pediu `/new-feature Gadgets`. Item do backlog (Release 1.0.0):

"**Gadgets:** estrutura para o jogador carregar um gadget, escolhido na tela de loadout, cada um com função própria para ajudar o próprio jogador ou o time (substitui o antigo slot de construção grande). A estrutura é escalável: um gadget novo entra com a sua configuração e o seu comportamento, sem reescrever o loadout, o inventário ou a validação. Inclui o catálogo de gadgets em config, a seção **Gadgets** do loadout (hoje apagada, com `Coming soon`), o slot 4 da barra de itens e o uso como item na mão, como a pá e o bloco (seleciona o slot e toca ou clica para usar), visto também pelos outros jogadores. A escolha e o uso são validados no server. Gadgets são comprados com moedas, num sistema que fica para depois; até lá, só a Caixa médica vem liberada e os demais aparecem com cadeado e preço. Este item entrega só a estrutura: a Caixa médica e os próximos gadgets (como uma torreta) são itens à parte. Preço, o que a compra dá (uso único ou posse permanente) e como testar a estrutura antes do primeiro gadget: a definir."

### Objetivo

O jogador escolhe um gadget no loadout, leva-o no slot 4 e o usa como item na mão. Um gadget novo entra só com a configuração, o comportamento e o visual dele.

### Escopo

- Catálogo de gadgets em config.
- Seção `Gadgets` do loadout ativa, com card, detalhes e `Equip`.
- Slot 4 da barra de itens (tecla `4`, toque, clique e scroll).
- Item visto na 1ª pessoa e pelos outros jogadores.
- Uso com recarga por tempo, validado no server.
- Caixa médica provisória: usar só dispara a recarga, sem curar.

### Fora de escopo

- Arremesso, cura, área, vida da caixa e mudança na regeneração (item **Caixa médica**).
- Torreta e outros gadgets.
- Moedas, compra, Robux e XP.
- Limite de usos.
- Salvar o loadout ou a recarga entre sessões.
- Preço e o que a compra dá (uso único ou posse permanente): continuam a definir.

### Regras e decisões

**Confirmadas pelo usuário**

- A Caixa médica entra no catálogo de forma provisória. O jogo não é publicado antes da task da Caixa médica.
- Só há recarga por tempo, definida por gadget, sem limite de usos.
- A recarga continua contando após morte, reset e troca de loadout.

**Recomendações e suposições, aprovadas pelo usuário no resumo**

Catálogo e loadout:

- Um gadget por jogador, no slot 4.
- A Caixa médica vem liberada e já marcada no loadout.
- A estrutura suporta gadget bloqueado com preço (card com cadeado e recusa no server), mas nenhum card bloqueado aparece por enquanto. Tocar em um card bloqueado só mostra os detalhes, sem compra.
- A escolha do gadget segue a das armas: trocar com o jogador vivo vale no próximo nascimento, e a escolha vale só para a sessão.

Recarga:

- A recarga provisória da Caixa médica é de 60 s.
- Sair e voltar ao mesmo servidor não zera a recarga. Em outro servidor, ela começa zerada.
- Cada gadget tem a própria recarga. Trocar de gadget não zera a do anterior nem passa para o novo.
- A troca de time não zera a recarga.
- Durante a recarga, o item some da mão, continua selecionável no slot 4, e o slot mostra o anel com o tempo restante.

Uso:

- Toque ou clique com o gadget na mão. Saque de 0,25 s, como a pá e o bloco.
- Usar interrompe a corrida e não cancela a proteção ao nascer.
- Com o gadget na mão há só o ponto central, sem tiro nem recarga de arma, e os botões `Fire` e `Reload` ficam escondidos.
- Com o menu de Settings ou a tela de loadout abertos, o uso e a tecla `4` ficam bloqueados, como os demais itens.

Visual:

- Visual provisório: caixinha verde com um `+` branco, feita por código. Não usar cruz vermelha, que é um emblema protegido.
- Textos ao jogador em inglês.

## Plano de execução

1. Criar o catálogo com id, nome, descrição, preço, liberado, recarga (60 s na Caixa médica) e o gadget padrão (`src/shared/GadgetConfig.luau`).
2. Incluir `Gadget` no tipo do loadout. `Deploy` e `SaveLoadout` passam a recebê-lo, e o server valida tipo e id, recusa gadget inexistente ou bloqueado e guarda a escolha da sessão (`src/shared/WeaponConfig.luau` ou um tipo de loadout próprio, `src/server/Loadout/LoadoutService.luau`, `src/server/Loadout/LoadoutController.server.luau`, `src/client/Loadout/LoadoutServiceClient.luau`, `src/client/Loadout/LoadoutServiceClientController.client.luau`, inclusive a checagem de "nada mudou" no `Confirm`).
3. Criar a fábrica da Tool, o service, o controller e um módulo de comportamento por gadget (`src/server/Gadget/`, inicialização em `src/server/init.server.luau`). A Tool segue o padrão do bloco: sem soltar, sem colisão e fora dos raios. O comportamento da Caixa médica não faz nada além de o uso iniciar a recarga. A recarga é guardada por `UserId` e por gadget, para sobreviver à morte e à reconexão no mesmo servidor.
4. Declarar em `default.project.json` os Remotes do pedido de uso e do estado da recarga. O pedido leva a direção da mira, para o arremesso futuro. O server valida o tipo e o valor da direção (inclusive `NaN` e infinito), o jogador vivo, a Tool na mão, o saque, a recarga e a frequência.
5. Entregar o gadget escolhido a cada nascimento, na ordem da barra, e informar ao client a recarga em andamento (`src/server/Equipment/StarterToolService.luau`).
6. Criar a entrada de toque ou clique e o estado da recarga no client, respeitando o `ActionLock` das telas de Settings e loadout e interrompendo a corrida (`src/client/Gadget/`). Durante a recarga, esconder o item na mão, como o bloco sem estoque (`HeldItemModule.isHoldingHiddenItem`, `ViewModelHands.setEmpty`).
7. Trocar o slot reservado pelo gadget, com miniatura, nome, enquadramento e anel de recarga visível também com o item guardado (`src/shared/InventoryConfig.luau`, `src/client/Inventory/`).
8. Ativar a seção `Gadgets`, adaptando cards, lista e detalhes, que hoje só aceitam arma. O gadget mostra descrição no lugar das barras de atributos (`src/client/Loadout/LoadoutScreen.luau`, `LoadoutSlots.luau`, `LoadoutWeaponList.luau`, `LoadoutCard.luau`, `LoadoutDetails.luau`).
9. Adicionar o item da 1ª pessoa e a pose vista pelos outros (`src/shared/ViewModelConfig.luau`, `src/shared/HeldPoseConfig.luau`).
10. Registrar as regras nas seções Gadgets, Loadout e Combate do GDD (`docs/game-design.md`).

## Plano de testes

Antes do Studio, rodar `stylua src`, `selene src` e `rojo build`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Entrar, abrir `Gadgets` no loadout e tocar em `Deploy` | Caixa médica marcada no loadout e presente no slot 4 |
| 2 | Seleção do slot | Selecionar o slot 4 por tecla, toque, clique e scroll | O gadget é equipado e aparece na mão |
| 3 | Visão dos outros | Com dois jogadores, um equipa o gadget | O outro vê o item e a pose |
| 4 | Uso | Tocar ou clicar com o gadget na mão | O item some, o anel conta 60 s e ninguém é curado |
| 5 | Uso durante a recarga | Tocar ou clicar de novo | Nada acontece |
| 6 | Recarga persistente | Usar e então morrer, resetar, trocar loadout, trocar time ou reconectar no mesmo servidor | A recarga continua do ponto certo |
| 7 | Fim da recarga | Esperar os 60 s | O item volta e pode ser usado |
| 8 | Ações | Usar correndo, durante o saque e sob proteção ao nascer | Interrompe a corrida, não usa durante o saque e mantém a proteção |
| 9 | Gadget bloqueado | Bloquear a Caixa médica temporariamente na config, abrir o loadout e pedir para equipar | Card com cadeado e preço, e o server recusa |
| 10 | Pedido inválido vindo do client | Disparar o pedido sem a Tool na mão, com direção inválida e várias vezes em sequência; enviar gadget inexistente no `Deploy` e no `SaveLoadout` | O server recusa ou ignora, sem erro |
| 11 | Celular | Emular 667x375 | Loadout e barra sem corte nem sobreposição |
| 12 | Regressão | Atirar, mirar, cavar, colocar bloco e trocar de item | Funcionam como antes |

## Critérios de aceite

- [ ] O gadget é escolhido no loadout, chega ao slot 4 e é usado por toque ou clique.
- [ ] Os outros jogadores veem o item na mão.
- [ ] Escolha, bloqueio e recarga são decididos pelo server.
- [ ] A recarga não é zerada por morte, reset, troca de loadout ou de time, nem reconexão no mesmo servidor.
- [ ] Um gadget novo exige só a entrada no catálogo, o comportamento e o visual, sem mudar loadout, inventário ou validação.
- [ ] Armas, pá e bloco continuam funcionando como antes.

## Checklist

### Implementação

- [x] Catálogo de gadgets em config
- [x] Gadget no loadout, com validação no server
- [x] Fábrica, service, controller e comportamento provisório da Caixa médica
- [x] Remotes de uso e recarga, com as validações
- [x] Entrega do gadget no nascimento
- [x] Entrada de uso e estado da recarga no client
- [x] Slot 4 da barra de itens com anel de recarga
- [x] Seção `Gadgets` do loadout
- [x] Item na 1ª pessoa e pose vista pelos outros
- [x] GDD atualizado

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: escolha, slot 4, uso, anel e aviso de recarga, bloqueio por nível no server e recarga zerada na partida nova. Falta: gadget visto por outro jogador e recarga mantida após morte e reconexão.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: Caixa médica na mão vista por outro jogador e recarga mantida após a morte. Ainda falta: recarga mantida ao sair e voltar ao mesmo servidor.
- 2026-12-30, Studio (2 clients locais): resultado **passou**. Passou o que faltava: ao sair e voltar ao mesmo servidor, o item vem escondido, o uso é recusado com `Still recharging` e volta a funcionar no fim do tempo. Como o teste local troca o `UserId` de quem volta, a mesma identidade foi simulada em uma cópia do service.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Não publicar o jogo antes da task da Caixa médica: até lá, o jogador veria um item sem efeito.
- `docs/refs/ui-guide.md` não existe, e o `architecture.md` pede aviso antes de criar UI. A seção segue a referência `docs/refs/ui/Loadout/` e a tela de loadout atual.
- [loadout/002](../loadout/002-tela-de-loadout-no-padrao-da-referencia.md) ainda está em Test Pending (code), e [tela-de-profile/001](../tela-de-profile/001-aba-de-profile-no-loadout.md) altera a mesma tela. Não desenvolver gadgets e profile ao mesmo tempo.
- Não há nada para montar ou subir no Studio.
- A Caixa médica depende desta task. A decisão de a recarga continuar após a morte também responde, para ela, se a morte do dono zera os 60 s (não zera).
