# 001 - Desbloqueio de itens por nível

- **Status:** Done
- **Criada em:** 2026-12-29

## Descrição

### Demanda original
"Desbloqueio de itens por nível e Robux". Item do backlog (Release 1.0.0): "algumas armas, equipamentos e gadgets do loadout começam bloqueados e são liberados de graça quando o jogador chega a um certo nível. Quem quiser o item antes pode liberá-lo com Robux, de forma permanente, com um Game Pass por item, cuja posse é consultada no Roblox sem ser copiada no DataStore. Moedas não liberam itens. O card bloqueado mostra o nível exigido e a opção de compra, e o item liberado pode ser equipado normalmente. O server confere nível ou posse ao equipar e no `Deploy`, e a compra é verificada pelo `PlayerPremiumItemsService`. Depende do item **XP e Level**."

O item foi dividido em duas tasks. Esta é a primeira: o desbloqueio por nível. A compra com Robux é a [002](002-liberacao-com-robux.md).

**Depende de:** [xp-e-level/001](../xp-e-level/001-xp-e-level.md) (nível do jogador). Usa os mesmos arquivos de [loadout/002](../loadout/002-tela-de-loadout-no-padrao-da-referencia.md).

### Objetivo
Dar uso ao nível: o jogador começa com o básico e ganha itens novos ao evoluir.

### Escopo
- Nível exigido por item do loadout.
- Server confere o nível no `Deploy` e no `Confirm` (tecla `T`), nos quatro slots.
- Jogador sem gadget: nenhum gadget na barra nem marcado no loadout.
- Card e painel de detalhes bloqueados, com o nível exigido.
- Liberação ao vivo, com a tela aberta.
- Aviso dos itens liberados ao subir de nível.
- Saldo de moedas removido da tela de loadout.
- GDD atualizado.

### Fora de escopo
- Robux, Game Pass e `PlayerPremiumItemsService` (task 002).
- Moedas e loja.
- Skins e attachments.
- Mudança nos atributos das armas.

### Regras e decisões

**Confirmadas pelo usuário**

| Item (Id no código) | Libera no nível |
| --- | --- |
| Rifle / M4A1 (`Rifle`), Pistola (`Pistol`), Granada (`Grenade`) | 1 (livres) |
| AK47 (`AK47`) | 3 |
| Caixa médica (`MedKit`) | 5 |
| Fumaça (`Smoke`) | 5 |
| Caixa de Shields (`ShieldBox`) | 8 |

- A pá continua sempre entregue.
- Do nível 1 ao 4 o jogador não tem gadget: o slot 4 fica vazio e nenhum gadget vem marcado.
- Moedas não liberam itens. O saldo de moedas sai da tela de loadout.
- A AK47 não muda de força.
- Ao chegar ao nível 5, a Caixa médica é liberada mas não é marcada sozinha: o jogador toca em `Equip`.

**Do plano aprovado**
- A Caixa de Shields e a Caixa médica passam a ser bloqueadas para todos, inclusive quem já jogou.
- Card bloqueado: cadeado e `LVL N`. No painel da direita, `Reach level N`.
- Sem dados carregados (carregando, falha ou sessão perdida), valem só os itens livres.
- Ao subir de nível, o `Level Up!` mostra também o que foi liberado.
- Uma arma ainda bloqueada pega do chão continua usável até morrer (já está no GDD).

**Detalhamento (sugestão, não confirmada)**
- Gadget vazio é a string vazia no `Loadout`. O server o aceita em qualquer nível.
- A escolha já aceita continua valendo nos renascimentos, mesmo que a sessão de dados seja perdida depois.
- Pedido com item bloqueado é recusado por inteiro, com `Item is locked`, sem trocar a escolha anterior.
- No widget de XP, depois do `Level Up!`, o texto `Unlocked: <nomes>` ocupa o lugar do texto e da barra por mais 2 s. Se mais de um nível subir de uma vez, lista todos os itens liberados. O widget não cresce para baixo, para não encostar no killfeed.

## Plano de execução

1. Criar `src/shared/UnlockConfig.luau` com o nível exigido por Id (item sem entrada é livre) e `src/shared/Modules/UnlockModule.luau` com a regra "liberado neste nível?" e "itens liberados entre dois níveis", usada por server e client.
2. Tirar o bloqueio antigo: remover `IsUnlocked` e `Price` de `src/shared/GadgetConfig.luau` e `src/shared/ThrowableConfig.luau`, e o aviso de gadget padrão bloqueado em `src/server/Gadget/GadgetService.luau`.
3. Tornar o gadget opcional no padrão: `DefaultLoadout.Gadget` vazio em `src/shared/LoadoutConfig.luau` (e rever `GadgetConfig.DefaultGadget`, que deixa de ter uso, inclusive o `assert` no `GadgetService.init`).
4. Em `src/server/Loadout/LoadoutService.luau`, uma única checagem para os quatro slots, com o nível calculado no server (`DataService.getXp` e `LevelModule`; sem sessão, nível 1). Gadget vazio é válido. `LoadoutController.server.luau` não precisa de Remote novo.
5. Sem gadget no nascimento: `src/server/Equipment/StarterToolService.luau` não cria a Tool quando a escolha é vazia. O padrão vale também para o renascimento automático.
6. Barra de itens sem gadget: o slot 4 fica visível e apagado, sem número, anel nem ícone de um nascimento anterior (`src/client/Inventory/InventorySlot.luau`, `InventoryHud.luau` e `InventoryServiceClientController.client.luau`, que hoje não limpam um slot já preenchido). Conferir teclas, scroll e toque.
7. Loadout sem gadget: a seção `GADGETS` mostra estado vazio (sem miniatura, `NONE`) e o painel abre em um card da seção, sem marcar nada (`src/client/Loadout/LoadoutSlots.luau`, `LoadoutScreen.luau` e `LoadoutItemList.luau`, que hoje indexam o item equipado sem tratar ausência).
8. Estado bloqueado por jogador no client, lendo o atributo `ProgressLevel` (nil vale nível 1) e atualizando ao vivo: `src/client/Loadout/LoadoutCatalog.luau` (sem `IsLocked` fixo), `LoadoutItemList.luau`, `LoadoutCard.luau` (cadeado e `LVL N`, com volta ao normal ao liberar) e `LoadoutDetails.luau` (`Reach level N`, botão inativo).
9. Remover o saldo de moedas do header (`src/client/Loadout/LoadoutLayout.luau`) e, se ficar sem uso, `createCoinAmount` em `LoadoutElements.luau`.
10. Aviso de item liberado no widget (`src/client/Progression/ProgressionHud.luau`, textos e tempo em `src/shared/ProgressionConfig.luau`).
11. Atualizar `docs/game-design.md`: Loadout, Gadgets, Arremessáveis, Progressão e a menção ao saldo de moedas. Sai a regra de que gadgets são comprados com moedas e a de que as caixas vêm liberadas.

## Plano de testes

Servidor local com acesso à API de DataStore. Para os níveis, reduzir temporariamente a curva em `ProgressionConfig` e restaurar depois. Os bonecos de teste dão XP.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Nível 1 | Entrar com registro novo, abrir as quatro seções e dar `Deploy` | Só rifle, pistola e granada liberados; nasce sem gadget, sem erro no Output |
| 2 | Slot 4 vazio | Tecla `4`, toque no slot e scroll pela barra | Nada é sacado; o scroll pula o slot; o slot segue apagado |
| 3 | Níveis 3, 5 e 8 | Subir de nível em cada faixa | AK47 no 3, Caixa médica e fumaça no 5, Caixa de Shields no 8 |
| 4 | Vários níveis de uma vez | Cruzar o 3 e o 5 com um ganho (curva reduzida) | `Level Up!` e depois todos os itens liberados, sem cobrir o killfeed |
| 5 | Tela aberta | Subir de nível com o loadout aberto (granada ou arame) | Card destrava sem reabrir a tela |
| 6 | Pedido inválido | Chamar `Deploy` e `SaveLoadout` pelo console do client com item bloqueado, Id inexistente e gadget vazio | Bloqueado e inexistente recusados, escolha anterior mantida; vazio aceito |
| 7 | Client adulterado | Alterar o atributo `ProgressLevel` pelo console do client e equipar | A tela pode destravar, mas o server recusa |
| 8 | Sem sessão | Desligar o acesso à API | Só os itens livres; `Deploy` funciona |
| 9 | Arma do chão | No nível 1, pegar a AK47 deixada por um boneco e morrer | Usa até morrer; renasce com o rifle |
| 10 | Confirmar em vida | Abrir com `T`, equipar item recém-liberado, `Confirm` e renascer | Item entregue no próximo nascimento |
| 11 | Celular 667x375 | Emular o aparelho | Cards com `LVL N` e painel cabem; header sem saldo |

## Critérios de aceite

- [ ] A tabela de níveis vale no server.
- [ ] Item bloqueado não pode ser equipado, nem por pedido forjado.
- [ ] Sem gadget não há erro nem item fantasma no slot 4.
- [ ] O card bloqueado mostra cadeado e `LVL N`, e destrava ao subir de nível com a tela aberta.
- [ ] A subida de nível informa o que foi liberado.
- [ ] Nenhum saldo de moedas aparece na tela.

## Checklist

### Implementação
- [x] 1. `UnlockConfig` e `UnlockModule`
- [x] 2. Remoção de `IsUnlocked` e `Price`
- [x] 3. Padrão sem gadget
- [x] 4. Checagem de nível no `LoadoutService`
- [x] 5. Nascimento sem gadget
- [x] 6. Barra de itens sem gadget
- [x] 7. Tela de loadout sem gadget
- [x] 8. Card e detalhes bloqueados, ao vivo
- [x] 9. Saldo de moedas removido
- [x] 10. Aviso de item liberado
- [x] 11. GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Build do Rojo sem erros
- [x] Code review do `code-reviewer` (os dois obrigatórios corrigidos; a última correção foi conferida pelo QA de código)
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-29, só análise de código: **incompleto** (nada executado em jogo), sem bugs. Falta no Studio: cenário 11, visual do cadeado, do slot 4 e do texto `Unlocked:`, tempos do widget e teste com vários jogadores.
- O cenário 8 do plano não simula falta de sessão: sem acesso à API, o `ProfileStore` abre uma sessão em memória. Para testar, faça `DataService.getXp` devolver `nil` temporariamente.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: níveis no server, cards bloqueados, destravar com vários níveis de uma vez, `Item is locked` e pedidos inválidos, 667x375. Falta: sem sessão de dados.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **passou**. Passou o que faltava: sem sessão de dados, o item bloqueado é recusado com `Item is locked` e os livres são aceitos.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- XP e Level está em `Test Pending (studio)` e Loadout 002 em `Test Pending (code)`: convém validá-las antes.
- [tela-de-profile/001](../tela-de-profile/001-aba-de-profile-no-loadout.md) mexe nas mesmas telas (e prevê manter o saldo no header): não desenvolver as duas ao mesmo tempo, e, depois desta, não recolocar o saldo.
- O teste 9 de [gadgets/001](../gadgets/001-estrutura-de-gadgets.md) usa `IsUnlocked`, que deixa de existir.
- `docs/refs/ui-guide.md` não existe: avisar o usuário antes de criar a UI. A base visual é `docs/refs/ui/Loadout/LoadoutRef1.png`, que já mostra cadeado e nível exigido.
