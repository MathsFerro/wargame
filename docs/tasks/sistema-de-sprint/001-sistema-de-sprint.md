# 001 - Sistema de Sprint

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original
"**Sistema de Sprint:** o jogador corre enquanto segura o Shift; no toque, um botão **Sprint** liga e desliga a corrida. Com arma ou item na mão, ele abaixa em uma animação suave e volta quando a corrida para, vista pelo próprio jogador na 1ª pessoa e pelos outros no personagem. Atirar, mirar, cavar ou colocar bloco interrompe a corrida; recarregar não. Não há fôlego (stamina), e a velocidade é validada no server e fica em config. Velocidade de corrida, sentidos em que se pode correr (só para a frente ou qualquer um), se a corrida volta sozinha depois de uma interrupção e posição do botão: a definir. _(Dificuldade: Média · Custo: M)_"

Os itens "a definir" da linha foram decididos com o usuário e estão em **Regras e decisões**.

### Objetivo
Permitir atravessar o mapa mais rápido, em troca de abrir mão do item na mão enquanto se corre.

### Escopo
- Corrida com o Shift segurado no teclado e com um botão `Sprint` liga/desliga no toque.
- Velocidade de corrida em config, aplicada pelo server.
- Item na mão (rifle, AK47, pistola, pá ou bloco) abaixando e voltando suavemente, na 1ª pessoa e no personagem visto pelos outros.
- Interrupção da corrida por tiro, mira, pá e colocação de bloco.

### Fora de escopo
- Fôlego (stamina), agachar e deslizar.
- Balanço mais forte ao correr e sons novos.
- Corrigir o encaixe dos itens vistos pelos outros jogadores (item separado do backlog).
- Gamepad.
- Proteção contra exploit de movimento (o server define o `WalkSpeed`, mas o movimento é simulado no client).

### Regras e decisões

**Velocidade e sentido**
- Correndo: 22. Normal: 16. Mirando: 12, como hoje.
- Só se corre para a frente e nas diagonais da frente.
- Parado, de lado ou de costas com o Shift segurado, a velocidade é 16 e o item fica erguido. Ao voltar a andar para a frente, a corrida começa.
- Dá para correr de mãos vazias.
- Não há fôlego.

**Controles**
- Teclado: corre enquanto o Shift (esquerdo ou direito) estiver segurado. Perder o foco da janela solta o Shift.
- Toque: o botão `Sprint` liga e desliga. Fica acima do `Aim`.
- Toque: parar de andar desliga o `Sprint`. Tocar nele parado não faz nada. Andar de lado ou de costas com ele ligado não é parar: a velocidade volta a 16 e o botão continua ligado.
- Toque: passar a usar mouse e teclado desliga o `Sprint` ligado pelo botão.
- O botão aparece com qualquer item e de mãos vazias, e some com o jogador morto e antes do primeiro spawn.

**Interrupções**
- Tiro, golpe de pá, colocação de bloco e mira interrompem a corrida. A ação sai na hora; subir o item é só visual.
- O tiro interrompe quando sai de fato.
- O golpe de pá interrompe mesmo no ar.
- A colocação interrompe só quando há bloco no estoque e o jogador aciona a colocação. Segurando, a corrida fica interrompida até soltar ou o estoque acabar.
- Recarregar interrompe (mudança pedida pelo usuário em 2026-12-26). Pedir corrida durante a recarga a cancela; um Shift já segurado antes não cancela, e a corrida volta após a recarga. Com o pente vazio, o gatilho recomeça a recarga.
- Trocar de item e pular não interrompem.
- Morrer desliga a corrida, e o jogador renasce a 16.

**Retomada**
- Teclado: se o Shift continuar segurado, a corrida volta 0,3 s (valor inicial, em config) após o fim da ação.
- Toque: a interrupção desliga o `Sprint`; para correr, é preciso tocar de novo.

**Mira**
- Pedir corrida mirando desfaz a mira, inclusive um pedido de mira que aguarda o fim da recarga.
- Mirar correndo interrompe a corrida. No teclado, ao soltar o botão direito, o Shift ainda segurado retoma.
- O último comando vence.

**Visual**
- "Abaixar" se refere ao item na mão (e aos braços que o seguram), não ao personagem: não há agachamento.

**Sensação de velocidade** (pedido do usuário em 2026-12-26)
- Correndo, o campo de visão aumenta levemente (70 para 78) e riscos de vento discretos aparecem nas bordas da tela. Valores iniciais em `SprintEffectConfig`.
- O campo de visão passa a ter um dono único (`client/Camera/FieldOfView.luau`), usado pela mira e pela corrida.

## Plano de execução

Passos em ordem. Os passos 1 a 3 mudam a base sem alterar o jogo; ao fim do 7 a corrida já pode ser testada sem a animação.

1. **Config** (`src/shared/MovementConfig.luau`, `src/shared/WeaponConfig.luau`)
   - Criar o config com velocidade normal (16), de corrida (22), ângulo máximo em relação à frente para correr (cerca de 50 graus, para aceitar a diagonal com folga no joystick), atraso de retomada (0,3 s), intervalo mínimo entre pedidos de ligar (0,1 s), teclas e nome do atributo `IsSprinting`.
   - Mover `NormalWalkSpeed` de `WeaponConfig` para o novo config. `AimWalkSpeed` continua em cada arma.

2. **Dono único da velocidade** (`src/server/Movement/WalkSpeedService.luau`, `src/server/AimDownSights/AimDownSightsService.luau`)
   - Só o `WalkSpeedService` escreve `Humanoid.WalkSpeed`. Mira e corrida pedem a ele, e sair de uma não pode apagar a velocidade da outra.
   - `AimDownSightsService` passa a usá-lo, sem mudar o comportamento atual da mira.

3. **Remote** (`default.project.json`)
   - `SetSprinting` (`RemoteEvent`) em `ReplicatedStorage.Events`.

4. **Server da corrida** (`src/server/Sprint/SprintService.luau`, `src/server/Sprint/SprintController.server.luau`, `src/server/init.server.luau`)
   - O controller valida que o argumento é booleano. O client envia só a intenção; a velocidade vem sempre do config.
   - Ligar exige personagem vivo. Um pedido de ligar antes do intervalo mínimo é adiado, não descartado. Desligar é sempre atendido na hora.
   - Ao ligar, desfazer a mira (inclusive o pedido de mira pendente).
   - Publicar o atributo `IsSprinting` no personagem.
   - Desligar na morte, na remoção do personagem e na saída do jogador, liberando conexões e threads.

5. **Interrupção no server** (`WeaponService.luau`, `ShovelService.luau`, `BlockPlacementService.luau`, `AimDownSightsService.luau`, `SprintService.luau`)
   - Tiro aceito, golpe aceito, bloco colocado e início de mira cortam a corrida, e um novo pedido de ligar só vale depois do atraso de retomada. Isso cobre um client modificado.
   - Os services avisam por observadores, sem dependência circular com o `SprintService`.
   - `BlockPlacementService.observePlaced` aceita um só observador (usado pela fumacinha) e não informa o jogador: criar um aviso próprio, sem quebrar o atual.

6. **Entrada no client** (`src/client/Sprint/SprintState.luau`, `SprintServiceClient.luau`, `SprintServiceClientController.client.luau`)
   - `SprintState`: se o jogador está correndo e os avisos de interrupção, no mesmo padrão de `AimDownSightsState`.
   - O controller trata Shift, sentido do movimento em relação à câmera, parada, atraso de retomada, foco da janela e morte, e envia `SetSprinting` só quando o estado muda.
   - Ao pedir corrida, desfazer a mira no client, inclusive com o botão direito segurado durante a recarga.

7. **Botão de toque** (`src/client/Sprint/SprintButton.luau`)
   - `ScreenGui` própria, porque a tela dos botões de `WeaponHud` é escondida sem arma na mão.
   - Acima da posição do `Aim`, no visual provisório dos demais botões, com indicação de ligado e desligado. Visível só com `TouchInput` e com o jogador vivo.

8. **Interrupção no client** (controllers de `Weapon`, `AimDownSights`, `Shovel` e `BlockPlacement`)
   - Avisar o `SprintState` no momento da ação, sem atrasá-la: tiro disparado, mira ligada, golpe de pá e colocação acionada (ver **Interrupções**).

9. **Item abaixado na 1ª pessoa** (`src/client/ViewModel/ViewModelSprint.luau`, `ViewModel.luau`, `ViewModelHands.luau`, `ViewModelServiceClientController.client.luau`, `src/shared/ViewModelConfig.luau`)
   - Pose abaixada por item em config, com transição pela `SpringModule`.
   - A pose segue a corrida de fato (movendo-se no sentido permitido), não apenas o Shift segurado.
   - Saque, recarga, golpe e recuo continuam funcionando junto com a pose.

10. **Item abaixado visto pelos outros** (`src/client/Aim/AimPose.luau`, `AimServiceClientController.client.luau`)
    - Lendo `IsSprinting`, baixar suavemente os braços com arma, pá ou bloco.
    - Correndo, a cabeça continua seguindo a mira e os braços abaixados não. Ao parar, a arma volta à pose de mira, e pá e bloco voltam à pose de segurar.

11. **Documentação** (`docs/game-design.md`)
    - Registrar velocidade, sentidos, controles, interrupções, retomada e o item abaixado.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Segurar Shift andando para a frente e soltar | Velocidade 22 e item abaixa; volta a 16 e o item sobe, com transição suave |
| 2 | Sentidos | Com Shift, andar em diagonal, de lado, de costas e ficar parado | Corre só para a frente e nas diagonais; nos demais, 16 e item erguido |
| 3 | Todos os itens | Correr com rifle, AK47, pistola, pá, bloco, sem blocos e de mãos vazias | Corre em todos; o item visível abaixa |
| 4 | Tiro | Atirar correndo, soltar e manter o Shift | Tiro sai na hora; retoma após 0,3 s, sem o item subir e descer entre tiros seguidos |
| 5 | Pá e bloco | Golpear no ar e em bloco; colocar um bloco e segurar colocando | Ação imediata; retoma com o Shift depois que a ação termina |
| 6 | Sem estoque | Sem blocos, clicar com o bloco na mão correndo | A corrida não é interrompida |
| 7 | Recarga | Apertar `R` correndo com o Shift segurado; esvaziar o pente; durante a recarga, apertar o Shift ou tocar em `Sprint`; atirar com o pente vazio; repetir com latência simulada | A recarga para a corrida; pedir corrida cancela a recarga e o som dela; Shift já segurado só retoma depois; o gatilho recomeça a recarga; a automática não é cancelada sozinha |
| 8 | Mira e corrida | Mirar e apertar Shift; correr e mirar; apertar Shift na recarga com o botão direito segurado | O último comando vence; 22 ou 12, nunca os dois estados juntos |
| 9 | Troca, pulo e foco | Trocar de item e pular correndo; tirar o foco da janela | Troca e pulo não interrompem; perder o foco para a corrida |
| 10 | Toque: liga e desliga | Ligar, desligar, parar, tocar parado, andar de lado | Desliga ao parar; parado não liga; de lado fica ligado a 16 |
| 11 | Toque: ações | Atirar, mirar, cavar e colocar bloco correndo | O `Sprint` desliga e não volta sozinho |
| 12 | Botão | Emulador de celular e tablet, com cada item e de mãos vazias; morrer | Acima do `Aim`, sem cobrir o pulo nem o killfeed; some morto |
| 13 | Morte | Morrer correndo e renascer, no teclado e no toque | Nasce a 16 com o item erguido; no toque, botão desligado |
| 14 | Dois jogadores | Observar o outro correr com arma, pá e bloco, olhando para cima e para baixo | Braços abaixam e voltam suavemente; a cabeça segue a mira |
| 15 | Pedido inválido | Enviar texto, número e `nil` em `SetSprinting`; pedir morto; rajada; manter o pedido de correr atirando | Ignorado sem erro; o tiro corta a corrida e a velocidade não fica presa em 22 |
| 16 | Regressão da mira | Ligar e desligar a mira várias vezes, sem e com o Shift | 12 mirando e 16 fora, como antes |
| 17 | Sensação de velocidade | Correr e parar; correr e mirar; morrer correndo; emulador de celular | O campo de visão abre e volta suave; os riscos ficam nas bordas e somem; mirar fica em 50 ou 58; botões continuam funcionando |

## Critérios de aceite

- [x] No teclado, segurar Shift faz correr a 22; soltar volta a 16.
- [x] No toque, o botão `Sprint`, acima do `Aim`, liga e desliga a corrida e desliga sozinho ao parar.
- [x] Só se corre para a frente e nas diagonais.
- [x] O item na mão abaixa e volta suavemente, visto pelo dono na 1ª pessoa e pelos outros no personagem.
- [x] Tiro, mira, pá e bloco interrompem a corrida sem atrasar a ação; a recarga também interrompe; troca de item e pulo não.
- [x] Pedir corrida durante a recarga a cancela.
- [x] No teclado a corrida retoma com o Shift segurado; no toque o `Sprint` desliga.
- [x] Pedir corrida desfaz a mira, e mirar interrompe a corrida.
- [x] O server define a velocidade a partir do config, recusa pedidos inválidos e volta a 16 ao soltar, interromper ou renascer.
- [x] Velocidades e tempos são editáveis em config.
- [x] Correndo, o campo de visão aumenta levemente e há um efeito de vento discreto na tela.

## Checklist

### Implementação
- [x] `MovementConfig` criado e velocidade normal movida de `WeaponConfig`
- [x] `WalkSpeedService` como único dono do `WalkSpeed`, usado pela mira
- [x] Remote `SetSprinting` declarado em `default.project.json`
- [x] `SprintService` e controller com validações, iniciados no `init.server.luau`
- [x] Interrupção no server por tiro, pá, bloco e mira
- [x] Estado, comunicação e entrada da corrida no client
- [x] Botão `Sprint` em tela própria
- [x] Interrupção no client por tiro, mira, pá e bloco
- [x] Pose abaixada na 1ª pessoa
- [x] Pose abaixada vista pelos outros
- [x] Regras registradas no GDD
- [x] Campo de visão e efeito de vento ao correr
- [x] Recarga interrompe a corrida, e pedir corrida cancela a recarga

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] `stylua` e `selene` no campo de visão e no vento (ferramentas não instaladas nesta máquina)
- [ ] Code review do campo de visão e do vento
- [x] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-25 (somente código): incompleto. Nenhum bug confirmado; cenários 12 e 14 não testados. Suspeita a conferir no Studio: em celular pequeno, o killfeed com 5 linhas pode cobrir o botão `Sprint`.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- As tasks de coleta e colocação de blocos, times, sistema de tiro 001 e killfeed ainda não passaram pelo teste no Studio. Esta task mexe em código de tiro e de blocos, então um bug antigo pode parecer do Sprint.
- Se os itens vistos pelos outros já aparecem mal encaixados, a pose abaixada herda o problema; a correção é do item de backlog próprio.
- O sentido da corrida é decidido no client; o server valida velocidade, estado e interrupções.
- O `architecture.md` pede o guia `docs/refs/ui-guide.md` para UI nova, e ele não existe. Avisar o usuário antes de criar o botão.
- Valores de pose, ângulo de sentido e atraso de retomada são iniciais e devem ser ajustados no Studio.
