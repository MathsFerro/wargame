# 001 - Botões de toque mais limpos no Mobile

- **Status:** Dev Doing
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
| `Fire`, `Reload`, `Aim`, `Zoom` | como hoje |
| `Crouch` | (-187, -100) |
| `Lean` direita | (-94, -166) |
| `Lean` esquerda | (-150, -166) |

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

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Resultado do teste técnico do passo 1 (2026-12-30, playtest no `qa-place.rbxl`): **`MoveDirection.Magnitude` não serve.** Disparando o `DynamicThumbstickScriptableBinding` (o mesmo que o analógico usa) com 0,3, 0,5, 0,8 e 0,95, `MoveDirection` ficou sempre em 1,000 e só a velocidade variou (4,8 a 15,2). `StarterPlayer.PlayerModule.InputContexts.CharacterContext.MoveAction:GetState()` devolveu a magnitude exata. Não testado em celular real.
- Decisão do usuário (2026-12-30): ler a `MoveAction`. A leitura fica só em `src/client/Sprint/SprintStick.luau`.
- **Dependência de estrutura interna do Roblox:** `StarterPlayer.PlayerModule.InputContexts.CharacterContext.MoveAction`. Se uma atualização dos PlayerScripts mudar o caminho, o toque fica sem corrida (um `warn` no console); o `Shift` não muda.
- Tablet: os botões de `Lean` ficam lado a lado acima do `Aim`, no lugar que era do `Sprint` (a task só definia o celular).
- Conferido em playtest no War Game com o emulador de iPhone XR (2026-12-30), com o analógico simulado: limites de 95% e 80%, sentidos, mira, inclinação, agachado, `Fire` segurado, recarga, menu de Settings e visibilidade do `Lean`. Não conferido: pá, Binóculo, água, arame, morte, PC, tablet e celular real.
- Valores iniciais a calibrar no Studio e no celular: limites do analógico, transparência, tamanhos e posições.
- O botão `View` (3ª pessoa desativada, oculto) não tem ícone definido; ao usar o componente unificado, mantém o texto e o tamanho atuais.
