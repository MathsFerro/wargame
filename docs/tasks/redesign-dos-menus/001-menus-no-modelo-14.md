# 001 - Menus no modelo 14

- **Status:** Test Doing (code)
- **Criada em:** 2027-01-01
- **Release:** 1.0.0
- **Novidade para o jogador:** já coberta pelo resumo da 1.0.0

## Descrição

### Demanda original
Pedido do usuário, fora do backlog:

> Altere os menus para esse modelo da 14; Agora faça o Scoreboard e a escolha de time nesse mesmo estilo;

O "modelo 14" é o visual de mosaico com trilha de níveis, aprovado em mockups de 667x375 que estão no canvas de Design do usuário, nas pranchas `M14A`, `M14B`, `M14C`, `T14SHOP`, `T14PROFILE`, `T14TOP`, `T14UPDATES`, `T14SIDEARM`, `T14GADGET`, `T14THROW`, `T14SETTINGS`, `T14SCORE`, `T14TEAM` e `T14TEAMFULL`. Cada prancha está salva como imagem em `docs/refs/ui/Modelo14/<prancha>.png` (667x375, em escala 2x, na fonte Press Start 2P do mockup). Os scripts que geraram as pranchas ficaram em uma pasta temporária da sessão e podem não existir mais: as medidas usadas nesta task foram copiadas deles (ver "Medidas de referência").

O usuário confirmou que a troca é nas telas reais do jogo (código Luau), com task, e tudo de uma vez.

**Tasks relacionadas, nas mesmas telas:** [loadout/002](../loadout/002-tela-de-loadout-no-padrao-da-referencia.md), [menu-de-shop/002](../menu-de-shop/002-loja-como-aba-do-loadout.md), [tela-de-profile/001](../tela-de-profile/001-aba-de-profile-no-loadout.md), [leaderboard/001](../leaderboard/001-leaderboard-global.md), [novidades-por-versao/001](../novidades-por-versao/001-aba-de-updates.md), [menu-de-settings/004](../menu-de-settings/004-menu-amigavel-para-criancas-no-mobile.md), [scoreboard/001](../scoreboard/001-scoreboard.md) e [sistema-de-times/002](../sistema-de-times/002-escolha-de-time-e-placar.md).

### Objetivo
Trocar o visual e a disposição de oito telas pelo modelo 14. O jogador passa a ver o loadout inteiro de uma vez, o próximo item a liberar e a comparação de cada item com o equipado. Nenhuma regra de jogo, validação no server ou dado salvo muda.

### Escopo
- Aba `Loadout` em mosaico e menu do `CHANGE` (trilha de níveis) para os 4 slots.
- Abas `Shop`, `Profile`, `Top 100` e `Updates`.
- Menu de Settings, Scoreboard e `Choose a Team`.
- `docs/game-design.md` e `docs/refs/ui-guide.md` atualizados na mesma task.

### Fora de escopo
- Tela de morte e menu de compra do Self-revive (só precisam continuar funcionando como hoje).
- Resultado da partida, votação de mapa e loading.
- HUD, killfeed, botões de toque e menu do martelo.
- Gamepad.
- O item de backlog "Responsividade: janelas e telas".
- Remotes, services, DataStore e os textos da aba `Updates`.

### Regras e decisões

**Confirmadas pelo usuário nas perguntas**
- Tudo em uma única task, na Release 1.0.0.
- **Faixa do topo:** a faixa da barra do Roblox continua livre (botão do Roblox, botões de menu do toque e aviso amarelo). `Loadout` e o menu do `CHANGE` começam logo abaixo dela, quase encostando, e vão até o pé da tela (pedido do usuário após o teste no Studio); o Scoreboard mantém os 52 px; a largura segue o mockup (cerca de 98% da tela, hoje 90%). Nenhuma regra dos botões de menu muda.
- **Settings:** no toque em jogo continua no alto à esquerda, sem véu e sem cobrir o analógico, o pulo e os botões de ação, no estilo 14 compactado e com rolagem. Centrado e com o fundo escurecido só no PC e quando aberto por cima da tela de loadout.
- **Updates:** os textos aprovados ficam (7 categorias, linhas de até 60 letras), em blocos de altura variável, com quebra de linha e rolagem. O fluxo de Done não muda.

**Aprovadas junto com o plano**

Geral
- A barra `LEVEL N` do header continua em todas as abas.
- O botão `X` é vermelho (`LockedColor`) nas telas do modelo 14, com 44 px.
- Em tela grande, cada tela tem medida fixa de desenho e `UIScale` uniforme, centrada, sem distorcer.
- `docs/architecture.md` e `docs/best-practices.md` não mudam.

Mosaico da aba `Loadout`
- Um bloco grande para a primária, com as barras de atributo e o botão `CHANGE` amarelo.
- Um bloco para a secundária e uma linha para o gadget e outra para o arremessável, cada um com o próprio `CHANGE`.
- Um bloco dourado `NEXT UNLOCK`.
- O `DEPLOY` (ou `Confirm`) continua abaixo da janela, com a mensagem de recusa ao lado.

Bloco `NEXT UNLOCK`
- Mostra o item de menor nível acima do nível do jogador, sem passe comprado, de qualquer slot.
- No empate, vale a ordem primária, secundária, gadget e arremessável.
- A barra é a XP que falta até o nível dele.
- Sem dados carregados, ou sem item restante, o bloco some.
- Não é tocável.

Trilha de níveis
- Um nó por nível que tem item no slot (`LV n`).
- A Vector fica em um nó `PACK`, no fim da trilha de `Primary`.
- Item comprado com Robux aparece liberado, mesmo em um nó ainda cinza.

Menu do `CHANGE`
- Abre no item equipado, com a trilha já rolada até ele.
- `EQUIP` equipa e o menu continua aberto; só o `X` do menu volta ao mosaico. No toque, o `X` do canto da tela fica escondido enquanto ele está aberto.
- `T` com o jogador vivo confirma e fecha tudo.
- Quem morre com o menu aberto volta ao mosaico (pedido do usuário após o teste no Studio).
- Enche a largura da tela, no mesmo limite de cima e de baixo do conjunto do `Loadout`, e o aviso amarelo continua na barra do topo. Com ele aberto, o mosaico, as abas e o `DEPLOY` ficam escondidos, para nenhum clique chegar a eles.
- Enquanto o `Deploy` está em andamento (`Deploying...`), o `EQUIP` fica apagado, como hoje.

Comparação de atributos
- Pela fração da barra, contra o item equipado no slot.
- Verde é melhor, vermelho é pior e amarelo é igual ou o próprio equipado.
- Um traço branco marca na barra o valor do equipado.
- Gadgets e arremessáveis mostram a descrição, sem barras.

Item bloqueado
- Faixa `LEVEL N` (na Vector, `STARTER PACK`).
- Botão inativo `REACH LV N` (na Vector, `IN PACK`), com `BUY R$` ao lado quando há passe à venda e preço lido.
- As regras de compra, posse e validação não mudam.

Shop
- Mosaico fixo, sem rolagem, com os textos curtos do mockup.
- Continuam `COMING SOON`, `✔ OWNED`, o passo `n/3` da terra e o saldo de revive.
- Os selos `SAVE N%` continuam calculados pelos preços lidos do Roblox.
- A regra do gráfico `Low` vale para as animações que restarem.

Profile
- Rótulos curtos: `FLAGS`, `STRUCTURES`, `BLOCKS` e `BEST GUN`.
- Sem o título `Combat`.
- Os valores e as mensagens de carregando e de indisponível não mudam.

Top 100
- Categorias em uma coluna.
- Os 3 primeiros formam um pódio, que rola junto com a lista.
- Com menos de 3 jogadores, as vagas vazias do pódio somem.
- `ONLY VS REAL PLAYERS` continua em `FLAGS` e `WINS`.
- `UPDATES EVERY 5 MIN` vai para junto do `DEPLOY`.

Scoreboard
- Moldura amarela, sem o placar dos times nem o cronômetro, que ficam só no HUD (pedido do usuário após o teste no Studio), e uma linha por vaga do time em cada coluna (`TeamConfig.MaxPlayersPerTeam`, hoje 10; o mockup mostra 12).
- O `X` só existe no toque e é o do canto superior direito (`src/client/Hud/MenuButtons.luau`), que fecha o menu de cima; o Scoreboard não ganha outro. No PC continua o `Tab` segurado.
- O toque atravessa fora dos botões.
- A coluna `LVL` passa a `LV`.

Choose a Team
- `PLAYERS N/10` conta só jogadores reais; o máximo vem de `TeamConfig.MaxPlayersPerTeam` (o mockup mostra 12).
- O bloco inteiro do time é o botão.
- Só o título e os dois blocos, sem a frase do rodapé nem o bloco `VS` com placar, tempo e mapa (pedido do usuário após o teste no Studio). O título é `CHOOSE YOUR TEAM`. O placar do HUD continua no topo, e o conjunto fica abaixo dele, sem cobri-lo.
- A recusa aparece abaixo dos blocos, só quando acontece.
- O conjunto deixa livre a coluna dos botões de menu, à esquerda.

Killfeed
- Continua por cima do loadout e pode cobrir o `X` do menu do `CHANGE` por até 5 s.
- Fica aceito, como no selo da aba `Updates`, desde que o `X` continue tocável.

**Medidas de referência do mockup (667x375, tela inteira)**

São o ponto de partida. No jogo, a altura de `Loadout` e Scoreboard encolhe para a faixa do topo ficar livre (hoje a área de conteúdo da janela tem 219 px de altura em 667x375, contra 274 no mockup), e os valores finais são calibrados no Studio.

| Tela | Medidas (px) |
| --- | --- |
| Header | altura 32; abas de 78x26 |
| Mosaico | primária 430x180; secundária 215x180; linhas de gadget e arremessável 213x88 |
| Menu do `CHANGE` | painel 655x363 com contorno amarelo de 3; barra da trilha com 8 de altura; nós de 52x26; cartões de 101x68; painel de detalhe 635x107 |
| Shop | `VIP` 252x325; `STARTER PACK` 393x88; dois 2x XP de 194x96; quatro cards pequenos de 93,75x129 |
| Top 100 | botões de categoria de 100x44 |
| Settings | janela 527x335 |
| Scoreboard | quadro 655x363; bloco de placar 122x44 com 5 gomos; linhas de 22 |
| Choose a Team | bloco de time 250x270; bloco `VS` 75x150 |

## Plano de execução

Não há Remote, dado salvo nem validação nova no server: tudo o que as telas mostram já chega ao client (`Teams`, `FlagConfig.ScoreAttribute`, `MatchConfig.EndsAtAttribute` e `StateAttribute`, `MapConfig.MapIdAttribute`, os atributos de nível e XP do `Player`, `UnlockConfig` e `LoadoutPassServiceClient`).

**Padrão de todas as fases**
- Medidas, cores e textos ficam na config da tela em `src/shared/`; o que for comum a mais de uma tela vai para `src/shared/UiConfig.luau`.
- O desenho fica nos módulos da tela em `src/client/<feature>/`.
- `TextSize` = tamanho do mockup / 0,6, com mínimo de 11 (no mockup cada letra tem a largura do tamanho; no Roblox, `UiConfig.FontCharacterWidth`, 0,6 do `TextSize`).
- As fontes vêm sempre do `UiConfig`: `Font` no texto comum e `TitleFont` em títulos, botões e números de destaque. Nenhuma família de fonte é escrita nas telas. O mockup foi desenhado em Press Start 2P; no jogo vale a fonte que estiver no `UiConfig` (ver Pendências).
- Todo alvo de toque tem pelo menos 44 px. O mockup erra nos botões de preço dos dois 2x XP (42) e no `-` e `+` do Settings (44x36): corrigir.
- `ScreenInsets` segue o `architecture.md`.
- `src/client/Settings/SettingsElements.luau` não muda de aparência nem de assinatura: é usado por telas fora do escopo.
- `ShopContent.createReviveCards` fica preservado, com a mesma assinatura e o mesmo visual, para `src/client/Revive/ReviveOfferWindow.luau`.
- Reaproveitados sem mudança: os `*ServiceClient`, `LoadoutCatalog`, `LoadoutPassServiceClient`, `LevelModule`, `EntranceModule`, `TeamRulesModule` e todo o server. Os controllers só mudam onde a fase indica.
- Código e config que deixarem de ser usados são removidos.
- `stylua`, `selene src` e build do Rojo ao fim de cada fase.

1. **Peças comuns**
   - Módulo novo com as peças do modelo 14 (sugestão: `src/client/Ui/TileElements.luau`): bloco, bloco dourado, botão `X`, gomos, botão de preço e barra de comparação.
   - Cores novas em `src/shared/UiConfig.luau`.
   - Módulo do próximo desbloqueio (sugestão: `src/client/Loadout/LoadoutNextUnlock.luau`), usado por `Loadout` e `Profile`.
   - Leitura única de placar, tempo e mapa (sugestão: `src/client/Match/MatchScoreState.luau`), extraída de `src/client/Flag/FlagServiceClientController.client.luau` e usada também por Scoreboard (só o mapa) e Times. O placar do HUD continua igual.
2. **Janela e mosaico do Loadout**
   - `src/client/Loadout/LoadoutLayout.luau`: largura nova, faixas de 52 px mantidas em cima e embaixo.
   - `src/client/Loadout/LoadoutScreen.luau` e módulos novos dos blocos: primária, secundária, linhas de gadget e arremessável e `NEXT UNLOCK`. A API pública usada pelo controller não muda.
   - `src/shared/LoadoutConfig.luau`.
   - Saem `LoadoutSlots`, `LoadoutItemList` e `LoadoutCard`.
   - Entrada dos blocos pelo `EntranceModule`; trocar de aba e voltar repete a entrada, como hoje.
   - O aviso amarelo (`LoadoutWarning.luau`) continua na faixa do topo, só na aba `Loadout`.
3. **Menu do `CHANGE`**
   - Módulos novos da trilha (nós, cartões e painel de detalhe) no lugar de `LoadoutDetails` e `LoadoutStats`.
   - No toque, a trilha é arrastada, com a dica `SWIPE`. No PC, a roda do mouse rola a trilha na horizontal e há duas setas clicáveis nas pontas.
   - Estados do botão: `EQUIP`, `EQUIPPED` e `REACH LV N` (ou `IN PACK`) com `BUY R$`.
   - Subir de nível com o menu aberto destrava o cartão na hora, sem equipar nada.
   - `src/client/Loadout/LoadoutServiceClientController.client.luau`: `T`, morte e fechamento com o menu aberto.
   - Conferir que o killfeed não captura toque sobre o `X`.
4. **Shop**
   - `src/client/Shop/ShopContent.luau`, `ShopPanel.luau`, `ShopAnimations.luau` e `src/shared/ShopConfig.luau`, em mosaico fixo, sem rolagem.
   - Conferir a tela de morte depois da mudança (`createReviveCards` e `ShopAnimations`).
5. **Profile, Top 100 e Updates**
   - `src/client/Profile/ProfilePanel.luau` e `src/shared/ProfileConfig.luau`.
   - `src/client/Leaderboard/LeaderboardPanel.luau`, módulo novo do pódio e `src/shared/LeaderboardConfig.luau`.
   - `src/client/Updates/UpdatesPanel.luau` e `UpdatesElements`, e só as medidas de `src/shared/UpdatesConfig.luau`.
   - `UpdatesConfig.Versions`, `UpdatesServiceClient` e o server de Updates não mudam.
6. **Settings**
   - `SettingsSidebar`, `SettingsSliderRow`, `SettingsChoice`, `SettingsHeader` e `SettingsMenu`, em `src/client/Settings/`, e `SettingsConfig.Menu`.
   - `SettingsElements.placeWindow` continua valendo no toque; o véu entra só no PC e sobre a tela de loadout.
7. **Scoreboard**
   - `src/client/Scoreboard/ScoreboardBoard.luau`, `ScoreboardRow.luau` e `src/shared/ScoreboardConfig.luau`, com o quadro abaixo da faixa do topo.
   - O `X` do toque já existe em `MenuButtons.luau`: só conferir que o quadro não fica sob ele.
8. **Choose a Team**
   - `src/client/Team/TeamSelectScreen.luau`, `TeamServiceClientController.client.luau` e `TeamConfig.SelectScreen`.
9. **Documentos**
   - `docs/game-design.md`: Loadout (tela, ver e equipar, itens bloqueados, compra na tela, entrada, Profile e Updates), Loja, Times, Scoreboard, Top 100 e Menu de Settings.
   - `docs/refs/ui-guide.md`: seções das telas reescritas e componentes novos (mosaico, trilha, cartão de item, comparação, bloco dourado, gomos e `X`).

## Plano de testes

Não há Remote novo, então não há cenário de pedido inválido vindo do client; a validação do server é coberta pela regressão (cenário 15).

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Entrar, escolher o time, trocar os 4 slots pelo `CHANGE`, `DEPLOY` | Nasce com os itens equipados; o mosaico atualiza a cada troca |
| 2 | 667x375 no toque | Emulador de celular; abrir as 8 telas | Nada cortado nem sob a faixa do topo; alvos com 44 px ou mais; textos com 11 ou mais |
| 3 | Tela grande e proporções | 1920x1080, ultralarga e tablet 4:3 | Telas centradas, escala uniforme, sem distorção |
| 4 | Mouse e teclado | Trilha com a roda e as setas; `T` com o menu do `CHANGE` aberto; `Tab`; `Y` | A trilha rola; `T` confirma e fecha; Scoreboard sem `X`; Settings centrado com véu |
| 5 | Item bloqueado e compra | Nível baixo: ver a AK47 e a Vector; `BUY R$`; cancelar e comprar | Faixa e botões corretos; cancelar não muda nada; comprado fica liberado e marcado |
| 6 | Comparação | Ver arma melhor, pior, igual e a equipada; ver um gadget | Cores e traço branco corretos; o gadget mostra a descrição |
| 7 | Sem dados carregados | Simular falha de sessão | Sem `LEVEL N` e sem `NEXT UNLOCK`; só itens livres; Profile e Top 100 com as mensagens atuais; Updates normal |
| 8 | Subida de nível com a tela aberta | Ganhar XP até subir | O cartão destrava, a trilha e o `NEXT UNLOCK` atualizam, nada é equipado |
| 9 | Gráfico `Low` | Abrir a Shop em `Low` e em `High` | No `Low`, sem brilho, pulso e ícones flutuando |
| 10 | Shop | Comprar 2x XP, revive e passe; ver item sem ID | Preços do Roblox, saldo atualiza, `✔ OWNED` e `COMING SOON` corretos, sem rolagem |
| 11 | Tela de morte | Morrer sem saldo e abrir o menu de compra do revive | Igual a antes |
| 12 | Settings no toque em jogo | Abrir vivo no celular; andar e pular | No alto à esquerda, sem véu, controles livres, a lista rola, os ajustes salvam |
| 13 | Scoreboard e times | Abrir com placar 2x1; time cheio; intervalo; entrada sem time | Na escolha de time, só o título e os blocos, com jogadores e capturas certos; no Scoreboard, só o mapa e os jogadores; `FULL` apagado; recusa `Wait for the next match` |
| 14 | Killfeed sobre o `CHANGE` | Gerar eliminações com o menu aberto | O `X` continua tocável |
| 15 | Regressão | Morrer com cada aba aberta, intervalo, partida nova, item bloqueado no `Deploy`, selo `NEW` simulado | As mesmas regras de hoje |

## Critérios de aceite

- [ ] As 8 telas seguem o modelo 14, com a faixa da barra do Roblox livre: o `Loadout` e o menu do `CHANGE` começam logo abaixo dela, e o Scoreboard mantém os 52 px.
- [ ] Tudo cabe em 667x375 sem corte, com alvos de 44 px ou mais e texto de 11 ou mais, e escala sem distorção em tela grande.
- [ ] O mosaico mostra os 4 itens equipados e o `NEXT UNLOCK` correto; o menu do `CHANGE` equipa, compara e vende conforme as regras desta task.
- [ ] A trilha é navegável no toque e com o mouse.
- [ ] A Shop não rola em 667x375 e mantém os preços lidos do Roblox, os estados e a regra do `Low`.
- [ ] O Settings no toque em jogo não cobre o analógico, o pulo nem os botões de ação.
- [ ] `Choose a Team` mostra jogadores e capturas de cada time, e o Scoreboard, jogadores e mapa, iguais ao estado do server, sem Remote novo.
- [ ] A aba `Updates` mostra exatamente os textos aprovados, e o selo `NEW` funciona como antes.
- [ ] A tela de morte, o resultado, a votação e o loading não mudaram.
- [ ] O GDD e o `ui-guide.md` descrevem as telas novas, sem regra antiga sobrando.

## Checklist

### Implementação
- [x] Fase 1: peças comuns
- [x] Fase 2: janela e mosaico do Loadout
- [x] Fase 3: menu do `CHANGE`
- [x] Fase 4: Shop
- [x] Fase 5: Profile, Top 100 e Updates
- [x] Fase 6: Settings
- [x] Fase 7: Scoreboard
- [x] Fase 8: Choose a Team
- [x] Fase 9: GDD e `ui-guide.md`

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Troca de fonte em andamento:** na criação da task, outra frente de trabalho estava trocando a fonte do jogo de Press Start 2P para Montserrat (`UiConfig.Font` e `UiConfig.TitleFont`), com ajustes de `TextSize` e larguras nas configs e nos módulos das mesmas telas (`LoadoutConfig`, `ShopConfig`, `ProfileConfig`, `LeaderboardConfig`, `ScoreboardConfig`, `SettingsConfig`, `UpdatesConfig`, `LoadoutCard`, `LoadoutDetails`). A implementação desta task só começa depois de essa troca terminar, para as duas não escreverem nos mesmos arquivos ao mesmo tempo, e parte dos tamanhos que ela deixar.
- **Times de 10:** o limite por time passou de 12 para 10 (`TeamConfig.MaxPlayersPerTeam`) depois que os mockups foram feitos. As telas leem o valor da config.
- **Commit antes de começar:** os arquivos da troca de fonte e os que ela mistura com outras mudanças ficam fora do commit inicial; conferir o `git status` antes da fase 1.
- **[novidades-por-versao/001](../novidades-por-versao/001-aba-de-updates.md) (Test Pending (studio)):** esta task não toca o server, o Remote nem o `UpdatesServiceClient`. Os cenários 3 a 5 dela (selo com versão real) continuam válidos. Os cenários visuais 1 e 2 dela passam a ser os desta task. Recomendado concluí-la antes da fase 5.
- **Telas fora do escopo:** resultado, votação, loading e tela de morte ficam no visual antigo. Alinhá-las ao modelo 14 seria outra task.
- **Conta do criador:** ela possui todos os Game Passes, então nenhum item aparece bloqueado no teste dela. O estado bloqueado e a compra precisam de outra conta.
- **Killfeed:** se o `X` coberto incomodar no teste, a alternativa é esconder o killfeed com o menu do `CHANGE` aberto. Muda uma regra do GDD e exige decisão do usuário.
- **`X` do canto no toque:** criado pela frente de correções mobile (item 002 de `docs/bugs.md`) durante esta task. Com um menu aberto no toque, os três botões de menu somem e fica esse `X`.
- **Comportamento em jogo:** só pode ser validado no Studio.
