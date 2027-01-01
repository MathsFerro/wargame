# 001 - Botões de toque mais limpos no Mobile

- **Status:** Test Done (studio)
- **Criada em:** 2026-12-30
- **Release:** 1.0.0

## Descrição

### Demanda original
> **Botões de toque mais limpos no Mobile:** reduz e organiza os botões de quem joga por toque, hoje 7 à direita com uma arma na mão, com quatro mudanças. (1) Os dois botões de Lean só aparecem ao mirar pela arma ou com a inclinação ligada. (2) O botão Sprint sai: a corrida começa ao empurrar o analógico de movimento até o fim, para a frente ou nas diagonais da frente, e nunca sozinha enquanto o jogador mira ou atira. (3) Os textos dos botões de toque dão lugar a ícones desenhados por código. (4) Tamanhos por importância, com Fire 80, Aim 60 e Reload e Crouch 50 (valores iniciais, em config), e botões mais transparentes, sem passar do alvo mínimo de 44 px. Teclado e mouse não mudam, e o server continua validando a velocidade. Muda as regras do GDD do botão Sprint e de quando os botões de Lean aparecem. Limite do analógico que liga e desliga a corrida, como ela volta depois de uma interrupção, tamanho dos botões de Lean e do Binóculo (Fire e Zoom), posições finais e desenho dos ícones: a definir. _(Dificuldade: Média · Custo: M)_

### Objetivo
No celular, os 7 botões à direita com uma arma na mão (`Fire`, `Reload`, `Aim`, `Sprint`, `Crouch` e dois de `Lean`) cobrem boa parte da tela. A meta é ficar com 4 no uso normal (6 ao mirar ou inclinado), mais fáceis de reconhecer e de acertar.

### Escopo
- Botões de `Lean` só ao mirar pela arma ou com a inclinação ligada.
- Remoção do botão `Sprint`: no toque, a corrida passa a ser comandada pelo analógico de movimento.
- Ícones desenhados por código no lugar dos textos dos botões de toque.
- Tamanhos por importância, fundo mais transparente e posições novas no celular.
- Medidas dos botões de toque e limites do analógico em uma config própria.

### Fora de escopo
- Teclado, mouse e gamepad.
- Validação do server: `SprintService` não muda, e não há Remote novo.
- Botões do topo, menu do martelo, `Edit Loadout` e `Revive`.
- Analógico próprio, aim assist e tiro automático.

### Regras e decisões

**Confirmadas pelo usuário**
- O analógico não desfaz nada: a corrida por ele só acontece em pé, sem mirar, sem inclinar e sem recarregar. Empurrá-lo não levanta o personagem, não endireita a inclinação, não tira a mira e não cancela a recarga.
- Depois de atirar, cavar ou construir com o analógico ainda no máximo, a corrida volta sozinha 0,3 s após o botão ser solto (`MovementConfig.ResumeDelay`). Enquanto o botão ou o dedo da ação continua segurado, não se corre, mesmo entre um tiro e outro (Kar98k, AWM, M870) ou entre golpes de pá.
- Ícones: `Fire` é uma bala; `Aim`, uma mira circular; `Reload`, uma seta em círculo; `Crouch`, um boneco agachado; `Lean`, um boneco inclinado, um para cada lado; `Zoom`, uma lupa. Botão ligado inverte as cores.

**Valores iniciais adotados (ajustáveis em config)**
- A corrida liga a 95% do curso do analógico e desliga abaixo de 80%. Os sentidos continuam os atuais (frente e diagonais da frente, com `SprintStartAngle` e `SprintStopAngle`).
- O analógico dinâmico é fixado para todos no toque (`default.project.json`), para o "toque para andar" não fazer o jogador correr sozinho.
- O zoom do Binóculo conta como mirar: com ele, o analógico não faz correr, e empurrá-lo não tira o zoom.
- Fechar um menu não retoma a corrida: é preciso recuar o analógico (abaixo de 80%) e empurrar de novo.

| Botão | Tamanho (px, no fator 1) |
| --- | --- |
| `Fire` (arma e Binóculo) | 80 |
| `Aim` e `Zoom` | 60 |
| `Reload`, `Crouch` e os dois de `Lean` | 50 |

- Transparência do fundo: 0,65 (hoje 0,5). Nenhum alvo de toque abaixo de 44 px.

**Posições no celular** (offset a partir do canto inferior direito, a calibrar no Studio)

| Botão | Posição |
| --- | --- |
| `Fire` | (-97, -92); antes, (-97, -80), que encostaria na barra com o fator menor |
| `Reload`, `Aim`, `Zoom` | como hoje |
| `Crouch` | (-192, -156), no lugar que era do `Lean` esquerdo (BUG-3; antes, (-187, -100)) |
| `Lean` direita | (-194, -248) |
| `Lean` esquerda | (-262, -248) |

**Comportamentos**
- Os botões de `Lean` aparecem com o jogador vivo, não deitado e: mirando pela arma, ou com a inclinação ativa, ou com o botão ligado. O zoom do Binóculo não os faz aparecer. A regra de começar a inclinar só com arma na mão não muda, e `Q` e `E` funcionam como hoje.
- A corrida pelo analógico não exige arma: vale com qualquer item e de mãos vazias.
- A interrupção por ação não exige soltar o analógico. O mesmo vale depois de mirar, recarregar, rastejar ou inclinar: com o analógico ainda no máximo, a corrida volta 0,3 s após o fim, como hoje acontece com o `Shift` segurado.
- Arame farpado e água continuam impedindo a corrida enquanto o jogador está neles.
- Trocar de item e pular continuam sem interromper a corrida.
- A sensação de velocidade, a mira escondida e o item abaixado continuam seguindo o estado de corrida, sem mudança.
- O `Shift` continua levantando, endireitando, tirando a mira e cancelando a recarga.

## Plano de execução

Caminhos relativos à raiz do projeto.

1. **Teste técnico primeiro:** confirmar no Studio e em um celular que `Humanoid.MoveDirection.Magnitude` reflete o quanto o analógico dinâmico foi empurrado (o lugar usa os PlayerScripts novos, com o Input Action System), e que o modo do analógico pode ser fixado por `StarterPlayer.DevTouchMovementMode`. Registrar o resultado em Pendências e observações. Se a magnitude não servir, parar e propor outra forma de leitura antes de seguir.
2. **Config:** criar `src/shared/TouchButtonConfig.luau` com tamanhos, transparência, posições e limites do analógico (95% e 80%). Mover para ela o `TouchButtons` de `src/shared/InventoryConfig.luau` e o `ZoomButton` de `src/shared/BinocularsConfig.luau`, atualizando quem os lê (`src/client/Input/TouchButtonLayout.luau`, `src/client/Binoculars/BinocularsHud.luau`, `src/client/Weapon/WeaponHud.luau`, `src/client/Lean/LeanInput.luau`).
3. **Componente e ícones:** unificar a criação dos botões, hoje repetida em `src/client/Input/createRoundButton.luau`, `src/client/Input/ToggleButton.luau` e `src/client/Camera/CameraModeButton.luau`, e criar em `src/client/Input/` o módulo dos ícones desenhados por código, com o estado ligado (cores invertidas). Manter o `Name` de cada botão, usado pelo `TouchButtonLayout` para achar a posição no celular. Aplicar em `src/client/Weapon/WeaponHud.luau` (`Fire`, `Reload`, `Aim`, este passando a mostrar quando está ligado), `src/client/Binoculars/BinocularsHud.luau` (`Fire`, `Zoom`), `src/client/Crouch/CrouchServiceClientController.client.luau` e `src/client/Lean/LeanInput.luau`.
4. **Lean:** mudar a regra de visibilidade em `src/client/Lean/LeanServiceClientController.client.luau`, usando `AimDownSightsState`.
5. **Corrida:** remover `src/client/Sprint/SprintButton.luau` e criar um módulo em `src/client/Sprint/` para a leitura do analógico (limites de ligar e desligar e exigência de recuar depois de um menu), usado por `src/client/Sprint/SprintServiceClientController.client.luau`. No caminho do analógico, não chamar o que o pedido de corrida desfaz (`requestSprint`: levantar, endireitar, tirar a mira, cancelar a recarga). Bloquear a corrida enquanto o `Fire` da arma, o `Fire` do Binóculo ou o dedo da pá estiver segurado. Vale só com `PreferredInput` de toque; o caminho do `Shift` não muda.
6. **Layout:** fixar o analógico dinâmico em `default.project.json` e ajustar as posições no celular e no tablet, conferindo o deslocamento em relação ao pulo do Roblox (calculado a partir do `FirePosition`).
7. **GDD:** atualizar em `docs/game-design.md` as seções Corrida (incluindo Recarga e corrida, em que o cancelamento passa a ser só do `Shift`), Agachar, Inclinar, Gadgets (Binóculo), Mira na tela e "Botões na tela".

**Riscos**
- **Leitura do analógico:** a documentação não garante que `MoveDirection` fique abaixo de 1 com o analógico parcial (passo 1).
- **Mesmos arquivos:** `docs/tasks/responsividade/001-escala-base-e-hud.md` está em Test Pending (studio) e mexe nos botões de toque; testar antes ou junto.
- **Corrida sem querer:** os limites de 95% e 80% precisam ser confirmados em um aparelho real.

## Plano de testes

Antes do Studio: `stylua src`, `selene src` e `rojo build -o wargame.rbxl`. Testar no Device Emulator e em um celular real.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Por toque, empurrar o analógico pouco e depois até o fim, para a frente e nas diagonais | Só corre no máximo, a 22; recuando abaixo do limite, volta a 16 |
| 2 | Sentidos | Empurrar até o fim de lado e para trás | Anda a 16, sem correr |
| 3 | Limite | Oscilar o dedo perto do máximo | A corrida não liga e desliga repetidamente |
| 4 | Ações com o analógico no máximo | Atirar (inclusive com Kar98k, AWM e M870), cavar segurando, construir, usar gadget, arremessar e segurar o `Fire` do Binóculo | A corrida para; não volta com o botão segurado; volta 0,3 s após soltar |
| 5 | Estados que impedem a corrida | Com o analógico no máximo, mirar, inclinar, recarregar (manual e automática) e rastejar | Nada é desfeito nem cancelado; não corre; volta 0,3 s após o fim |
| 6 | Binóculo | Ligar o zoom e empurrar o analógico até o fim | Não corre e o zoom continua |
| 7 | Água e arame | Atravessar o laguinho e o arame com o analógico no máximo | Não corre dentro; ao sair, a corrida volta |
| 8 | Menu | Abrir e fechar Settings, loadout e Scoreboard com o analógico no máximo | Não volta a correr até recuar e empurrar de novo |
| 9 | Morte e respawn | Morrer correndo e renascer | Renasce a 16, sem corrida presa |
| 10 | Lean | Mirar, inclinar, parar de mirar e desligar a inclinação; repetir deitado | Os botões aparecem ao mirar, ficam com a inclinação ligada, somem depois e nunca aparecem deitado |
| 11 | Ícones e estados | Ver todos os botões sobre céu, grama e terra; ligar `Aim`, `Crouch`, `Lean` e `Zoom` | Ícones legíveis; ligado com as cores invertidas |
| 12 | Telas | 568x320, 667x375, 932x430, 1366x1024, tela grande e com notch | Sem cobrir mira, barra de itens, vida, analógico ou pulo, e sem sobreposição |
| 13 | PC | Mouse e teclado: `Shift`, `Q`, `E`, `C`, botão direito e dicas de teclas | Tudo como antes, sem botões de toque |
| 14 | Aparelho real | Jogar uma partida no celular | Corrida confortável, sem começar sem querer, e ícones compreendidos |

Não há Remote novo, então não há cenário de pedido inválido; a validação da corrida no server não muda.

## Critérios de aceite

- [ ] Com uma arma na mão, sem mirar nem inclinar, há só `Fire`, `Aim`, `Reload` e `Crouch`.
- [ ] No toque, a corrida liga e desliga pelo analógico e nunca começa enquanto o jogador mira ou atira.
- [ ] Empurrar o analógico não desfaz agachar, inclinação, mira nem recarga.
- [ ] Depois de atirar, cavar ou construir, a corrida volta sozinha 0,3 s após o botão ser solto.
- [ ] Nenhum botão de ação mostra texto, e o estado ligado é visível.
- [ ] Os tamanhos vêm da config, e nenhum alvo fica abaixo de 44 px.
- [ ] Teclado, mouse e a validação do server não mudam.

## Checklist

### Implementação
- [x] 1. Teste técnico da leitura do analógico
- [x] 2. Config dos botões de toque
- [x] 3. Componente unificado e ícones
- [x] 4. Visibilidade dos botões de `Lean`
- [x] 5. Corrida pelo analógico e remoção do `Sprint`
- [x] 6. Analógico fixado e posições no celular e tablet
- [x] 7. GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-31, análise de código: **incompleto**. Nenhum bug de código comprovado; `stylua --check`, `selene src` e `rojo build` passaram. A parte no Studio ainda não foi feita (Studio em uso por outra sessão).
- Suspeita a confirmar no Studio: no toque, o `Activated` do martelo parece sair só ao soltar o dedo. Se valer para a pá, o "segurar para cavar" e o bloqueio da corrida com o dedo segurado não funcionam no celular.
- Divergência de documentação (baixa): o GDD diz que o `View` fica acima do `Crouch` no celular, e a config o põe acima do `Lean` direito (botão desativado).
- 2026-12-31, Studio (War Game, emulador, um client): **erro**, com os bugs abaixo. Passaram: `MoveAction` encontrada, limites e sentidos do analógico (simulado), `Fire` segurado, `Aim` e `Lean`, Settings, arame e água (por atributo), morte, PC (`Shift`, `Q`, `C`, dicas) e 667x375 e 568x320. Falta: Binóculo, gadget, granada, recarga, `Kar98k`, `AWM`, `M870`, tiro automático, loadout, Scoreboard, telas grandes e com notch, `Lean` no tablet e celular real.
- 2026-12-31, reteste no Studio (emulador): **erro** só pelo BUG-4. BUG-1, 2 e 3 confirmados (BUG-3 até cerca de 640 px de largura); UI menor e barras no canto passaram em 568x320, 667x375, 844x390 e iPad 13. Falta: celular real (dois dedos, arrastar ao tocar, sair do app segurando), `Revive` com preço, Binóculo.

- **31/12/2026, reteste (só código):** BUG-4 e botões de menu na lateral sem bug na análise; `stylua`, `selene` e build passaram. Falta o teste no Studio desses dois pontos (Studio ocupado por outra sessão).

- **2027-01-01, código e Studio:** **1 bug baixo (BUG-5), corrigido e retestado**. O BUG-4 não ocorre mais: a seta direita termina antes do `Crouch` em 568x320, 667x375 e 844x390. Em 568x320, 667x375, 844x390, 1024x768 e 1180x820, com arma, martelo, pá, Binóculo e arremessável, nenhum botão se sobrepõe, e todo alvo tem pelo menos 44 px. Conferidos também o `REVIVE`, loadout, loja, Profile, Scoreboard, Settings, resultado e votação. Observação: em 568x320, os botões do topo encostam cerca de 6 px no alto das abas `Shop` e `Profile`. Falta só o celular real. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- [x] BUG-1 (alta): no toque, segurar o dedo com a pá não golpeia nem repete ("segurar para cavar"); o `Activated` só sai ao soltar um toque curto. `src/client/Shovel/ShovelServiceClientController.client.luau`. Anterior a esta task. Visto só no emulador. Corrigido e conferido pelo desenvolvedor no emulador; sem reteste do QA.
- [x] BUG-2 (média): no toque, o dedo segurado com pá ou martelo não bloqueia a corrida pelo analógico. Mesma causa do BUG-1; arquivos da pá e `src/client/BlockPlacement/BlockPlacementServiceClientController.client.luau`. Corrigido (conferido só com a pá no emulador); sem reteste do QA.
- [x] BUG-3 (média): em 667x375, o `Crouch` cobre a seta direita do menu do martelo, e tocar nela agacha. `src/shared/TouchButtonConfig.luau`. Corrigido (conferido no iPhone XR, não em 667x375); sem reteste do QA.
- [x] BUG-4 (média): em 568x320, o `Crouch` cobre a seta direita do menu do martelo, e tocar nela deita o personagem. `src/shared/TouchButtonConfig.luau` e `src/shared/ConstructionConfig.luau`. Corrigido; retestado no Studio em 2027-01-01.
- [x] BUG-5 (baixa): no toque, em 667x375, com o Settings aberto por cima da tela de loadout, o botão do Scoreboard cobre o começo do `RESET`. `src/client/Hud/MenuButtons.luau`. Corrigido (com o Settings aberto, fica só o botão dele, também sobre o loadout); retestado no Studio em 2027-01-01.

## Pendências e observações

- Resultado do teste técnico do passo 1 (2026-12-30, playtest no `qa-place.rbxl`): **`MoveDirection.Magnitude` não serve.** Disparando o `DynamicThumbstickScriptableBinding` (o mesmo que o analógico usa) com 0,3, 0,5, 0,8 e 0,95, `MoveDirection` ficou sempre em 1,000 e só a velocidade variou (4,8 a 15,2). `StarterPlayer.PlayerModule.InputContexts.CharacterContext.MoveAction:GetState()` devolveu a magnitude exata. Não testado em celular real.
- Decisão do usuário (2026-12-30): ler a `MoveAction`. A leitura fica só em `src/client/Sprint/SprintStick.luau`.
- **Dependência de estrutura interna do Roblox:** `StarterPlayer.PlayerModule.InputContexts.CharacterContext.MoveAction`. Se uma atualização dos PlayerScripts mudar o caminho, o toque fica sem corrida (um `warn` no console); o `Shift` não muda.
- Tablet: os botões de `Lean` ficam lado a lado acima do `Aim`, no lugar que era do `Sprint` (a task só definia o celular).
- Conferido em playtest no War Game com o emulador de iPhone XR (2026-12-30), com o analógico simulado: limites de 95% e 80%, sentidos, mira, inclinação, agachado, `Fire` segurado, recarga, menu de Settings e visibilidade do `Lean`. Não conferido: pá, Binóculo, água, arame, morte, PC, tablet e celular real.
- Valores iniciais a calibrar no Studio e no celular: limites do analógico, transparência, tamanhos e posições.
- O botão `View` (3ª pessoa desativada, oculto) não tem ícone definido; ao usar o componente unificado, mantém o texto e o tamanho atuais. No celular, fica acima do `Aim` (`(-22, -232)`), sob o killfeed.
- Depois do code review (2026-12-30), a pedido do usuário: o botão ou o dedo do martelo segurado também bloqueia a corrida pelo analógico, como o `Fire` e a pá. Depende de `Activated` e `Deactivated` no celular; não conferido em jogo.
- Correção dos BUG-1 e 2 (2026-12-31): no toque, o dedo segurado é lido por `src/client/Input/WorldTouchHold.luau` (0,2 s parado, até 12 px; fora dos botões, do pulo e do analógico). Depende do nome interno `DynamicThumbstickFrame` dos PlayerScripts: se mudar, um polegar parado no analógico passa a contar como dedo segurado.
- Decisão do usuário (2026-12-31): subir os `Lean` e dar ao `Crouch` o lugar do `Lean` esquerdo, um pouco mais à esquerda e abaixo para não ficar sob o killfeed. Calculado para 667x375 e 568x320; não conferido em playtest.
- Pedido do usuário (2026-12-31), que amplia a task: "As UIs no mobile estão gigantes; Ajuste para ficar responsivo de acordo com a resolução usando scale; A barra de vida, shield e blocos, devem ficar menores e no canto inferior esquerdo sempre (no mobile)". No celular por toque o fator é `altura / 500`, entre 0,7 e 1, com piso de 44 px por alvo; vida, escudo e terra têm ainda 70% do tamanho e ficam no canto, sobre o analógico. As posições da tabela valem no fator 1: no celular elas encolhem junto, mantendo a distância até o pulo.
- Decisão do usuário (2026-12-31): as barras de vida e escudo ficam no tamanho atual, e no tablet a vida e o escudo ficam no canto.
- BUG-4 (568x320, `Crouch` sobre a seta do menu do martelo): em tela estreita, o menu desliza para a esquerda até ficar 4 px antes do `Crouch`; nas demais continua centralizado.
- Pedido do usuário (2026-12-31), que amplia o escopo: "Os botões de settings, loadout e leaderboard do mobile, devem ficar menores e no canto esquerdo centralizado; Devem ficar menos chamativo e com background transparency". Decisões: vale só no toque (celular e tablet); coluna no meio da borda esquerda, desenho de 36 px no fator 1 e área de toque de 44 px, fundo a 0,65 e sem borda; com loadout ou Scoreboard abertos voltam ao topo e, com só o Settings, fica a engrenagem no topo. A segunda linha de botões (`TopbarSecondRow`) deu lugar ao `MenuButtons`.
- Critérios: os três botões não cobrem vida, terra, placar, pulo, barra nem janelas; tocar e arrastar neles não move o personagem; PC e teclado não mudam.
- O `Aim` fica sob a 4ª e a 5ª linhas do killfeed cheio; não foi movido.
- Pedido do usuário (2026-12-31), que amplia o escopo: "Em todas telas, principalmente mobile, a vida, shield e o 60/60 das terras devem ficar no canto inferior esquerdo, nem que precise diminuir para encaixar; Diminua um pouquinho o tamanho da UI do inventário nos mobiles". Decisões: a vida deixa de subir acima da barra com mouse e teclado e encolhe até 45% para caber ao lado dela; tela de celular usa 70% na vida e na terra e 83% na barra de itens com qualquer entrada, com área de toque de 44 px por slot.
- Critérios: vida, escudo e terra no canto em 568x320, 667x375 (toque e teclado), 844x390, tablet e PC, sem cobrir a barra; tela grande de PC não muda; números da barra legíveis. Conferido só por cálculo, `stylua`, `selene` e build; falta o Studio.
