# 001 - Escala base e HUD

- **Status:** Done
- **Criada em:** 2026-12-29

## Descrição

### Demanda original
> **Responsividade: escala base e HUD:** resolve o HUD pequeno demais em telas grandes. Um módulo compartilhado calcula um fator de escala único, `max(1, min(largura / largura de referência, altura / altura de referência))`, aplica com `UIScale` e o atualiza quando a tela muda de tamanho. A referência começa em 1280x720 (valor inicial, em config, a calibrar no Studio): até ela, a interface mantém o tamanho de hoje, preservando no celular o alvo de toque de 44 px e o texto legível; acima dela, cresce sempre junto com a tela, sem teto. A posição e a ancoragem usam `Scale`, sem distorcer os elementos. Este item cria o módulo e o aplica ao HUD (vida, escudo, terra, barra de itens, mira, placar, killfeed, XP, avisos, dicas de teclas) e aos botões de toque, reposicionados em volta do analógico e do pulo do Roblox, que não seguem o fator. Vale para celular, tablet, PC e telas largas, em paisagem (retrato fica fora), sem cortar, sobrepor nem cobrir os controles e respeitando o notch. As medidas em pixels do GDD passam a valer com o fator 1. _(Dificuldade: Média · Custo: M)_

### Objetivo
O HUD é desenhado em pixels (Offset) e fica pequeno em telas grandes. Uma escala única faz o HUD e os botões de toque crescerem junto com a tela, sem mudar nada em telas até 1280x720.

### Escopo
- Módulo compartilhado de escala e a config da referência.
- HUD: vida, escudo, contador de terra, barra de itens, mira, marcador de acerto, pente, barra de recarga, efeitos de eliminação (caveiras, total, barra de tempo, lista, impacto), arcos de dano, placar, killfeed, widget de XP, `LEVEL UP!`, avisos, dicas de teclas e os escudos que sobem na vinheta da Caixa de Shields.
- Menu do martelo, botão `Edit Loadout` e barra de marcação do Binóculo.
- Botões de toque: `Fire`, `Reload`, `Aim`, `Zoom`, `Sprint`, `Crouch` e `View` (este oculto enquanto a 3ª pessoa estiver desativada).

### Fora de escopo
- Janelas e telas: loadout e Profile, Settings, Scoreboard, resultado da partida, votação de mapa e loading (item "Responsividade: janelas e telas" do backlog).
- Ícones no mundo: billboards, marcadores, barras sobre objetos, número de dano e prompts próprios (item "Responsividade: ícones no mundo").
- Botões da barra do Roblox (Settings e Scoreboard), analógico, pulo e `Switch Team` (oculto).
- Vinhetas (as bordas; os escudos que sobem na da Caixa de Shields estão no escopo), riscos de vento e moldura do Binóculo, que já são proporcionais à tela.
- Retrato.

### Regras e decisões
- **Fator:** `max(1, min(largura / 1280, altura / 720))`, sem teto, atualizado quando a tela muda de tamanho. A referência 1280x720 é o valor inicial, em config, a calibrar no Studio.
- **Exemplos:** celulares e 1024x768 = 1; 1366x1024 = 1,07; 1920x1080 = 1,5; 2560x1440 e 3440x1440 = 2; 3840x2160 = 3.
- **Até 1280x720** o HUD fica exatamente como hoje.
- **Placar e `LEVEL UP!`:** usam o maior entre a escala própria de hoje e o fator novo. Nenhum dos dois encolhe, e em telas grandes continuam crescendo sem teto.
- **Centro da tela:** mira, marcador de acerto, efeitos de eliminação e arcos de dano escalam. O vão do desvio da mira continua representando o cone em pixels reais da tela.
- **Controles do Roblox:** analógico e pulo não seguem o fator; os elementos em volta deles não podem cobri-los.
- **Toque:** alvos com pelo menos 44 px. Tablet por toque segue o mesmo fator.
- **Celular ou tablet:** continua decidido pelos pixels reais (menor lado até 500).
- **Medidas do GDD** em pixels valem com o fator 1.
- **Ícones do escudo:** os escudos que sobem ao receber escudo seguem o fator; as bordas da vinheta continuam proporcionais à tela.
- **Botões de toque acima do fator 1:** o conjunto se desloca para a esquerda do pulo.
- Só visual no client: sem Remotes, dados ou validações no server.

## Plano de execução

Caminhos relativos a `src/`.

**Base técnica, válida para todos os passos:**
- Em cada `ScreenGui` de HUD, um contêiner raiz: `Frame` transparente, ancorado em (0, 0), com `Size = UDim2.fromScale(1 / s, 1 / s)` e um `UIScale` com `Scale = s`. Os Offsets escalam e as ancoragens em Scale continuam corretas, sem reescrever posições. Os elementos passam a ser filhos do contêiner.
- Os `UIScale` de animação já existentes (`SkullRow`, `CoinReward`, pulso do escudo, número da terra) ficam em descendentes e apenas se multiplicam. Não reaproveitá-los para a escala da tela.
- `AbsoluteSize` e `AbsolutePosition` passam a vir escalados: nunca devolvê-los como Offset dentro do contêiner (escalaria duas vezes).
- Cores, medidas e referência ficam em config em `src/shared/`. Conexões são desfeitas no `Destroy`.

1. Criar o módulo e a config: calcula o fator pelo `ViewportSize` da câmera, avisa as mudanças, permite ler o fator atual e cria o contêiner raiz. (`shared/Modules/ScreenScaleModule.luau`, config nova em `shared/`)
2. Aplicar ao centro da tela: mira e ponto, marcador de acerto, pente, barra de recarga, efeitos de eliminação e arcos de dano. Na mira, o vão na unidade do contêiner é `MIN_GAP + cone / s`, para o cone continuar do tamanho real. (`client/Weapon/Crosshair.luau`, `client/Weapon/WeaponHud.luau` na tela `WeaponAim`, `client/CombatFeedback/CombatFeedbackServiceClientController.client.luau` para os arcos; a vinheta continua proporcional)
3. Aplicar, na mesma entrega, aos elementos empilhados na parte de baixo: barra de itens, vida e escudo, contador de terra, menu do martelo e dicas de teclas. "Cabe ao lado da barra?" passa a usar a largura `viewport / s`; as alturas ligadas ao analógico são divididas por `s`, para continuarem em pixels reais; "é celular?" continua em pixels reais. (`client/Inventory/InventoryHud.luau`, `client/Health/HealthHud.luau`, `client/Health/HealthHudLayout.luau`, `client/DirtCounter/DirtCounterHud.luau`, `client/DirtCounter/DirtCounterServiceClientController.client.luau`, `client/Construction/ConstructionMenu.luau`, `client/KeyHints/KeyHintsHud.luau`)
4. Aplicar ao topo e aos avisos: XP, killfeed, avisos e `Edit Loadout` com o contêiner raiz. No placar e no `LEVEL UP!`, trocar a escala própria por `max(escala própria, s)`, sem somar um contêiner por cima. A distância do topo do placar (`FlagConfig.Hud.Top`) precisa escalar com `s`, para ele continuar abaixo do widget de XP. No `LEVEL UP!`, o cálculo da posição usa a escala final e o `MinTop` acompanha `s`. (`client/Progression/ProgressionHud.luau`, `client/KillFeed/KillFeedHud.luau`, `client/Notification/Notification.luau`, `client/Loadout/LoadoutEditButton.luau`, `client/Flag/FlagHud.luau`, `client/Progression/LevelUpNotification.luau`)
5. Aplicar aos botões de toque e à barra do Binóculo. Os botões são posicionados a partir da área fixa do pulo do Roblox: escalam o tamanho e os vãos entre eles, não a distância ocupada pelo pulo. As medidas do pulo são conferidas no Studio. (`client/Input/TouchButtonLayout.luau`, `client/Input/createRoundButton.luau`, `client/Input/ToggleButton.luau`, `client/Camera/CameraModeButton.luau`, `client/Weapon/WeaponHud.luau`, `client/Binoculars/BinocularsHud.luau`, `shared/InventoryConfig.luau`, `shared/BinocularsConfig.luau`)
6. Registrar a regra de escala no `docs/game-design.md` e uma seção curta no `docs/architecture.md` e no `docs/refs/ui-guide.md`.

**Riscos**
- **Pulo no tablet:** se o `Fire` escalar junto com o deslocamento, encosta no pulo entre os fatores 1,02 e 1,5, o que inclui o 1366x1024.
- **Placar e `LEVEL UP!`:** aplicar o contêiner e a escala própria juntos escalaria duas vezes.
- **Traços e texto:** `UIStroke`, texto e miniaturas 3D da barra de itens podem perder nitidez ou proporção nos fatores 2 e 3; conferir no Studio.
- **Killfeed:** a saída da linha soma a largura absoluta, já escalada, a um Offset (`client/KillFeed/KillFeedEntry.luau`). O efeito esperado é só deslizar um pouco mais longe.
- **Widgets empilhados:** vida, terra, barra e menu do martelo precisam mudar juntos, assim como XP, placar e killfeed.

## Plano de testes

Usar o Device Emulator do Studio, com resoluções personalizadas quando faltar o preset. Toque em celular e tablet; mouse e teclado no PC.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Sem mudança até a referência | 667x375, 932x430, 1024x768 e 1280x720, comparando com a versão anterior | HUD igual ao de hoje, inclusive placar e `LEVEL UP!` |
| 2 | Telas grandes e largas | 1366x768, 1920x1080, 2560x1440, 3440x1440 e 3840x2160 | HUD cresce na proporção do fator, sem cortes nem sobreposições; texto e traços nítidos |
| 3 | Tablet por toque | 1366x1024 | Botões não encostam no pulo nem no analógico |
| 4 | Notch | Celular com notch, nos dois sentidos da paisagem | Nada sob o recorte |
| 5 | Redimensionar | Mudar o tamanho durante o jogo, morto e após renascer | HUD se ajusta na hora, sem renascer e sem escala dupla |
| 6 | Janela estreita no PC | Mouse e teclado em janela sem espaço ao lado da barra | A vida sobe para cima da barra; a terra continua acima da vida |
| 7 | Tudo junto | Escudo, ganho de terra, martelo, recarga, pente baixo, sequência de eliminações e aviso de falta de terra | Nenhum elemento sobrepõe outro; animações funcionam |
| 8 | Topo cheio | Killfeed com 5 linhas, ganho de XP e placar; subir de nível com itens liberados | XP, placar e killfeed não se cobrem; o aviso não cobre a mira |
| 9 | Precisão | Ligar temporariamente `Spread.IsEnabled` e comparar o vão em 1280x720 e 1920x1080 | O vão representa o cone real; desfazer a alteração depois |
| 10 | Binóculo | Zoom e segurar para marcar, por toque e por mouse | Barra abaixo do centro, `Fire` e `Zoom` no lugar |

Antes do Studio: `stylua src`, `selene src` e `rojo build -o wargame.rbxl`. Não há Remote novo, então não há cenário de pedido inválido.

## Critérios de aceite

- [ ] Até 1280x720, o HUD é igual ao de hoje.
- [ ] Acima disso, todos os elementos do escopo crescem na proporção do fator (placar e `LEVEL UP!` pelo maior entre o fator próprio e o novo) e acompanham o redimensionamento sem renascer.
- [ ] Nada fica cortado, sobreposto ou sobre o analógico, o pulo, a barra do Roblox ou o notch, em nenhum dos tamanhos testados.
- [ ] A mira e o marcador de acerto continuam no centro da tela, e o desvio representa o cone real.
- [ ] Os alvos de toque têm pelo menos 44 px.
- [ ] Janelas, telas e ícones no mundo não mudam.

## Checklist

### Implementação
- [x] 1. Módulo de escala e config
- [x] 2. Centro da tela
- [x] 3. Barra de itens, vida, terra, menu do martelo e dicas de teclas
- [x] 4. XP, placar, killfeed, `LEVEL UP!`, avisos e `Edit Loadout`
- [x] 5. Botões de toque e barra do Binóculo
- [x] 6. Documentação da regra de escala

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **erro**. Passou: 932x430, iPad e 2560x1440 sem cortes nem sobreposição, e ajuste na hora ao mudar o tamanho. Falta: telas ultralargas, notch e janela estreita no PC. Em 667x375 vale o BUG-2 de `sistema-de-times/002`.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. Passou o que faltava: iPhone com notch (13 e 16 Pro Max), Android 705x338, iPad, 3440x1440, 800x600 e PC de 640 px de largura, sem corte nem sobreposição no HUD que é desta task. O que o menu do martelo e o killfeed cobrem em 667x375 está em `martelo-de-construcao/001` e `killfeed/001`. Não testado em aparelho real.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- A referência 1280x720 é calibrada no teste. A escala do sistema operacional conta: 1080p a 125% chega como cerca de 1536x864 (fator 1,2).
- As medidas da área do pulo do Roblox ainda não foram conferidas no Studio.
- O placar e o `LEVEL UP!` hoje já passam de 1 em 1280x720 (1,5 e cerca de 1,67), por causa da escala própria.
