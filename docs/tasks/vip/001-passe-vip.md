# 001 - Passe VIP

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-31
- **Release:** 1.0.0

## Descrição

### Demanda original

`/new-feature VIP`, a partir da linha do backlog:

> **Passe VIP:** Game Pass de compra única e permanente, com preço inicial de 149 Robux, definido no Creator Hub e mostrado como o Roblox o informa. Não mexe no combate: não muda dano, vida, escudo, área de acerto nem os pontos do Scoreboard. Dá cinco vantagens. (1) **Tag no chat:** `[VIP]` em dourado antes do prefixo de nível (`[VIP] [12] Nome:`), sem mudar a cor do time, o canal nem os balões. (2) **Scoreboard:** o nome em dourado, com uma coroa, sem pintar a linha, para não se confundir com o destaque da linha do próprio jogador. (3) **20% de XP a mais, permanente:** vale para toda a XP do jogador e soma ao 2x (boost pessoal ou **Ração**), dando 2,2x, sem valer para a XP por arma; o server precisa acumular as frações, para o bônus não se perder nos ganhos pequenos. (4) **Capacete e mochila:** continuam na cor do time, com detalhes dourados. (5) **Uniforme:** camisa e calça escuras com detalhes dourados (cinto, alças e punhos, que o comprador também vê nos braços em 1ª pessoa), sem ficar todo dourado; as faixas dos braços continuam na cor do time. Na aba `Shop` do **Menu de Shop**, o VIP tem destaque, com um card próprio que ocupa a linha inteira do grid, mostra as vantagens em inglês e o botão com o preço, e passa a `✔ OWNED` depois da compra. A posse é consultada no Roblox e conferida no server, sem ser salva no DataStore, e o server aplica a XP e o visual. Muda as regras do GDD de que a XP nunca passa de 2x, do visual da skin de soldado, do chat, do Scoreboard e da loja. Posição do card na loja (sugestão: no topo, acima do 2x XP), se uma compra feita com o jogador vivo troca o visual na hora ou no próximo nascimento, o tom do dourado, o desenho da coroa e do uniforme e os textos do card: a definir. Depende do item **Menu de Shop**. _(Dificuldade: Alta · Custo: M)_

### Objetivo

Oferecer um passe permanente que dá status (tag, coroa e visual) e progressão mais rápida, sem vantagem no combate.

### Escopo

- Game Pass `VIP`, com a posse conferida no server e nunca salva.
- Tag `[VIP]` dourada no chat.
- Nome dourado com coroa no Scoreboard.
- +20% de XP permanente.
- Capacete e mochila na cor do time, com detalhes dourados.
- Uniforme grafite com dourado, também nos braços em 1ª pessoa.
- Card em destaque no topo da aba `Shop`, com `COMING SOON` e `✔ OWNED`.

### Fora de escopo

- Dano, vida, escudo, área de acerto e qualquer outro valor de combate.
- Pontos do Scoreboard, o `+50` da eliminação e a XP por arma.
- Tag ou coroa no killfeed, no Profile ou sobre o personagem.
- VIP em bots e bonecos de teste.
- Assinatura ou VIP temporário.

### Regras e decisões

Confirmadas com o usuário:

- Compra com o personagem vivo: tag, coroa e XP valem na hora; uniforme, capacete e mochila mudam no próximo nascimento (inclusive o Self-revive, que cria um personagem novo).
- Uniforme grafite quase preto com ouro quente `Color3.fromRGB(255, 198, 36)`.
- Card no topo da loja, acima do 2x XP, na linha inteira. A aba passa a exigir rolagem em 667x375.
- Task única: o ID do passe só é cadastrado com as cinco vantagens prontas, porque a venda abre sozinha com o ID.
- Textos do card: título `VIP` e as linhas `[VIP] chat tag`, `Gold name + crown`, `+20% XP forever`, `Gold helmet & backpack` e `Elite uniform`. A coroa é desenhada por código.

Regras:

- **Compra:** passe único e permanente. Preço inicial de 149 Robux no Creator Hub, lido do Roblox. Teste grátis desligado. Com ID 0, nada é consultado e o card mostra `COMING SOON`; o mesmo sem preço ou fora de venda.
- **Chat:** `[VIP] [12] Nome:`. Só o `[VIP]` é dourado; cor do time, canal e balões não mudam. Sem dados carregados, `[VIP] Nome:`.
- **Scoreboard:** nome dourado com coroa, sem pintar a linha. O fundo e a barra da linha do próprio jogador continuam. A ordem não muda.
- **XP:** o multiplicador soma o bônus ao boost: 1,2x sem 2x e 2,2x com o boost pessoal ou a Ração (nunca 2,4x). Os dois 2x continuam sem se acumular entre si.
- **Alcance da XP:** toda XP do jogador (pontos, inclusive contra bots, apoio, tempo jogado, fim de partida, construção inimiga e boneco). A XP por arma não muda.
- **Frações:** a XP creditada e salva é sempre inteira, e a sobra é acumulada para os próximos ganhos. A sobra fica em memória por `userId` enquanto o servidor durar (menos de 1 XP se perde), sem mudar o schema.
- **Exemplos:** 5 curas seguidas dão 6 XP; kill no corpo dá 60 (110 com 2x); vitória dá 240 (440 com 2x); derrota ou empate dá 60 (110 com 2x). A tela de resultado, o widget e as linhas de `Heal`, `Shield` e `Time Played` mostram o valor creditado.
- **Capacete e mochila:** a cor do time continua legível; o dourado é só detalhe. Só visuais, sem colisão nem mudança na área de acerto.
- **Uniforme:** cinto, alças e punhos dourados, sem ficar todo dourado. As faixas dos braços continuam na cor do time. Sem os IDs das imagens VIP, o VIP usa o uniforme comum.
- **Posse:** dados não carregados não tiram tag, coroa nem visual. Uma consulta que falha conta como "não tem" até a próxima. Além das repetições na entrada e depois de uma compra (mesma regra dos outros passes), um passe ainda não confirmado é consultado de novo a cada nascimento, sem atrasá-lo, como na capacidade de terra (decisão do usuário). A posse que chegar assim vale na hora para tag, coroa e XP, e para o visual no nascimento seguinte.
- **Validação:** posse, XP e visual são decididos no server. O atributo `OwnsPass_Vip` serve só para o client exibir. Não há Remote novo, mudança no `default.project.json` nem campo novo no DataStore.

## Plano de execução

1. **Config e posse.** Criar `VipConfig` com o `ItemId` (`Vip`), o bônus em percentual (20), o dourado e os textos da tag (`src/shared/VipConfig.luau`, novo). Acrescentar `Vip = 0` em `PassIds` e ajustar o comentário, que hoje fala só em itens do loadout (`src/shared/UnlockConfig.luau`). A consulta na entrada, o atributo e as consultas após a compra já vêm do `PlayerPremiumItemsService`, sem mudança nele.
2. **Guarda no loadout.** `observeOwnership` percorre todos os `PassIds`, e o controller chama `screen:equip(itemId)` para a compra pedida na sessão: ignorar o `Vip`, que não é item (`src/client/Loadout/LoadoutServiceClientController.client.luau`).
3. **XP.** Aplicar o bônus em `addXp`, único crédito de XP do jogador, com conta inteira: `total = base * (multiplicadorDoBoost * 100 + bônus) + sobra[userId]`; creditar `total // 100` e guardar `total % 100`. Consultar a posse com `isConfirmed`, que não pausa a thread (nunca `ownsItem` aqui). Devolver a XP creditada, como hoje, para os avisos. A sobra não é apagada quando o jogador sai (`src/server/Progression/ProgressionService.luau`). Não tocar em `onKill`, que dá a XP por arma.
4. **Chat.** `addPrefix` hoje sai cedo quando não há nível, o que esconderia a tag: montar a tag e o nível separadamente e só devolver `nil` se não houver nenhum dos dois. `[VIP]` com cor por RichText em `PrefixText`, antes do nível, preservando o prefixo original. Continua sendo o único `OnIncomingMessage` (`src/client/Progression/ChatLevelPrefix.luau`).
5. **Scoreboard.** Campo `isVip` na entrada, falso para bots (`src/client/Scoreboard/ScoreboardRoster.luau`; o `AttributeChanged` já observado cobre a compra durante a partida). Na linha, nome dourado e coroa antes dele, com o nome ainda cortado por reticências sem invadir as colunas. As linhas são reaproveitadas: sem VIP, desfazer cor, coroa e recuo. O cabeçalho não muda (`src/client/Scoreboard/ScoreboardRow.luau`, medidas em `src/shared/ScoreboardConfig.luau`).
6. **Loja.** Card VIP no topo, na linha inteira e mais alto que os demais. Hoje `ROW_COUNT = 3` e as três linhas têm a mesma altura, tanto em `getHeight` quanto no tamanho de cada linha: passar a aceitar uma altura própria para o VIP e reordenar as linhas. Três estados como o Starter Pack (`BUY` com preço, `COMING SOON`, `✔ OWNED`), por `LoadoutPassServiceClient`; atualizar em `show` e `refreshPasses`; entrar primeiro na animação (`src/client/Shop/ShopContent.luau`, `ShopPanel.luau`, `ShopAnimations.luau` se necessário, ícone de coroa em `ShopIcons.luau`, textos, cores e medidas em `src/shared/ShopConfig.luau`). A coroa usada no card e no Scoreboard é a mesma, sem desenho duplicado. No `Low` valem as regras atuais da aba.
7. **Decisão do visual por personagem.** `VipService` decide uma única vez por personagem, a partir de `isConfirmed`, e grava um atributo no `Model`. Quem chegar primeiro (uniforme ou equipamento) decide, e os demais leem o mesmo valor, sem depender da ordem dos `CharacterAdded`. Assim, a compra com o personagem vivo não muda nada nele (`src/server/Vip/VipService.luau`, novo; inicialização em `src/server/init.server.luau`, se necessária).
8. **Uniforme.** Variante VIP no gerador, com cinto, alças e punhos dourados (`assets/images/uniform/generate_uniform.ps1`, gerando `shirt_vip.png` e `pants_vip.png`). IDs, cor da manga e cor do punho em `src/shared/UniformConfig.luau`. `dress` escolhe o template pelo atributo do personagem; bots e bonecos seguem no uniforme comum (`src/server/Appearance/AppearanceService.luau`).
9. **Capacete e mochila.** Mochila: hoje só tem `Handle` e `Flap`, na cor do time; acrescentar 2 ou 3 peças pequenas de detalhe, invisíveis em quem não é VIP (`src/shared/Models/SoldierBackpack.model.json`). Capacete: dourar `Rim` e `Buckle` (`src/shared/Models/Helmet.rbxm`). Cuidados no pool: aplicar cor e transparência dos detalhes em **toda** retirada, VIP ou não, para a peça reaproveitada não herdar o dourado; há duas peças chamadas `Buckle`, e o `FindFirstChild` de hoje pega só uma (`src/shared/GearConfig.luau`, `src/server/Gear/GearPool.luau`, `src/server/Gear/GearService.luau`).
10. **Braços em 1ª pessoa.** Manga grafite e um anel de punho dourado quando o personagem for VIP e houver a camisa VIP; a faixa do time não muda. Garantir que o viewmodel use o valor certo mesmo se o atributo replicar depois de ele ser montado (`src/client/ViewModel/ViewModelBuilder.luau`, medidas em `src/shared/ViewModelConfig.luau`).
11. **GDD.** Registrar: XP em dobro (a regra "nunca passa de 2x" ganha a exceção de 2,2x), skin de soldado, braços na 1ª pessoa, Scoreboard, nível no chat, Loja e Monetização (`docs/game-design.md`). Se o card introduzir um padrão visual novo, registrar em `docs/refs/ui-guide.md`.

## Plano de testes

Use dois jogadores, um deles sem o passe. A compra de teste no Studio pode não registrar a posse; nesse caso, validar a compra no jogo publicado.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Sem ID | Jogar com `PassIds.Vip = 0` | Card `COMING SOON`; chat, Scoreboard, XP e visual como antes |
| 2 | Sem passe | Com o ID cadastrado, jogar sem comprar | Card com o preço; nenhuma vantagem |
| 3 | Compra com vivo | Comprar pela loja com o personagem vivo | `✔ OWNED`, tag, coroa e XP na hora; visual só no próximo nascimento; nada é equipado no loadout |
| 4 | Cancelar | Abrir a compra e cancelar | Nada muda |
| 5 | Reentrada | Sair e voltar com o passe | Todas as vantagens desde o primeiro nascimento posterior à confirmação da posse |
| 6 | Chat | Mensagem no canal geral e no do time, com e sem dados | `[VIP] [12] Nome:` ou `[VIP] Nome:`; cores do time e balões iguais |
| 7 | Scoreboard | VIP na própria coluna e na do outro, com nome longo; trocar a ordem das linhas | Dourado e coroa só no VIP; destaque da própria linha mantido; nada sobra em linha reaproveitada |
| 8 | XP sem 2x | 5 curas em um aliado; uma kill no corpo; fim de partida | 6 XP; 60 XP; 240 na vitória ou 60 na derrota |
| 9 | XP com 2x | Repetir com o boost pessoal e com a Ração | 110 por kill; 440 ou 110 no fim; o `+50` e os pontos não mudam |
| 10 | XP por arma | Matar com uma arma e conferir o salvo | Sem o bônus |
| 11 | Visual | Nos dois times, em 1ª pessoa e visto pelo outro | Grafite e dourado, faixas e cor do time legíveis |
| 12 | Ciclo de vida | Morrer, renascer, usar Self-revive, trocar de time, mudar de partida | Visual correto em todo nascimento |
| 13 | Pool | O VIP sai ou morre e outro jogador nasce | Ninguém sem passe recebe dourado |
| 14 | Combate | Comparar dano, escudo e área de acerto com e sem passe | Idênticos |
| 15 | Telas | Loja e Scoreboard em 667x375 e tela grande, também no `Low` | Card inteiro com rolagem, botão com pelo menos 44 px, textos legíveis |
| 16 | Pedido inválido | Pelo client, pedir `Vip` como item do loadout e forjar o atributo `OwnsPass_Vip` | O server recusa o item e não dá XP nem visual |

## Critérios de aceite

- [ ] As cinco vantagens valem só para quem tem o passe.
- [ ] Tag, coroa e XP valem logo após a compra; o visual, no nascimento seguinte.
- [ ] Nenhum valor de combate, ponto do Scoreboard ou XP por arma muda.
- [ ] A XP segue 1,2x ou 2,2x, é salva como inteiro e não perde frações durante o servidor.
- [ ] A posse é decidida no server e não é salva no DataStore.
- [ ] A cor do time continua legível no capacete, na mochila e nas faixas.
- [ ] A peça de equipamento reaproveitada não carrega o dourado para quem não é VIP.
- [ ] O card fica no topo da loja, cabe em 667x375 com rolagem e mostra o preço do Roblox, `COMING SOON` ou `✔ OWNED`.

## Checklist

### Implementação
- [x] 1. `VipConfig` e `PassIds.Vip`
- [x] 2. Guarda do `Vip` no loadout
- [x] 3. Bônus de XP com sobra acumulada
- [x] 4. Tag no chat
- [x] 5. Nome dourado e coroa no Scoreboard
- [x] 6. Card na loja
- [x] 7. `VipService` e atributo no personagem
- [x] 8. Uniforme VIP
- [x] 9. Capacete e mochila
- [x] 10. Braços em 1ª pessoa
- [x] 11. GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-31: só análise de código, resultado **incompleto** (nada executado em jogo). Cenários 1 a 10, 12 a 14 e 16 corretos no código; 11 e 15 não testados. Nenhum bug.

- **2027-01-01, código e Studio:** **passou, sem bugs**, com a posse simulada. Conferidos: chat `[VIP] [21]` no geral e no do time; nome dourado com coroa; XP de 1,2x sem perder frações (5 ganhos de 1 dão 6) e de 2,2x com boost (110 e 165); uniforme, capacete, mochila e punho no nascimento seguinte, com as faixas na cor do time; card na loja. Falta a compra real, que depende do ID do passe. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Ações do usuário no Creator Hub:** criar o Game Pass `VIP` (149 Robux, à venda, teste grátis desligado) e informar o ID, que vai em `UnlockConfig.PassIds.Vip`. Cadastrar só com a task pronta.
- **Imagens:** enviadas e cadastradas em `UniformConfig` em 31/12/2026 (camisa `103883087457023`, calça `127912168273396`); falta conferir vestidas no Studio.
- **Capacete:** conferir no Studio se `Rim` e `Buckle` aceitam cor (são uniões ou peças dentro do `.rbxm`; só o `UsePartColor` do `Shell` está documentado). Se não aceitarem, ligar `UsePartColor` e salvar o `Helmet.rbxm` de novo.
- **Risco:** as tasks `racao/001`, `racao/002` e `starter-pack/001` estão em Test Pending (studio) e mexem na mesma área (XP, loja e posse), e há muitas alterações sem commit. Recomenda-se validar e fazer commit antes de implementar.
- **Sugestão fora do escopo:** o backlog ainda mostra o item Menu de Shop desmarcado, embora a task `menu-de-shop/002` esteja em Done.
- **Guarda do loadout (item 2):** é coberta pelo teste `LoadoutCatalog.Items[itemId]`, feito pela task de mais capacidade de terra. Sem ele, a compra do VIP gera erro em `screen:equip`.
- **Loja:** a task de mais capacidade de terra também pediu o topo. O VIP fica em primeiro e o card de terra logo abaixo (confirmado pelo usuário).
