# 001 - Mirar com a arma (1ª pessoa)

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> **Mirar com a arma (1ª pessoa):** com o rifle ou a pistola, segurar o botão direito do mouse mira e soltar volta ao normal; no toque, um botão **Aim** junto do Fire liga e desliga a mira. Ao mirar, o FOV diminui e a arma vai em lerp suave da posição de descanso até o centro da tela, com o olho atrás da alça (`RearSight`) alinhada com a massa (`FrontSight`), e o ponto central da tela fica escondido; o tiro continua indo para o centro. A mira se desfaz ao recarregar, trocar de item, morrer ou mudar para a 3ª pessoa, que fica fora do escopo. FOV, posição e velocidade do lerp são próprios de cada arma, em config. Efeito na velocidade de andar, na sensibilidade da câmera e no recuo: a definir. _(Dificuldade: Média · Custo: M)_

Sobre o jeito de fazer, o usuário pediu: "implemente da forma que achar melhor".

### Objetivo

Hoje o jogador não consegue olhar pela mira do rifle nem da pistola. A feature aproxima a visão pela alça e pela massa, no mouse e no toque, ao custo de andar mais devagar.

### Escopo

- Mirar com o rifle e com a pistola na 1ª pessoa: botão direito segurado no mouse e botão `Aim` no toque.
- FOV menor e arma indo suavemente até o centro da tela, com alça e massa alinhadas.
- Alças das duas armas refeitas como dois postes com um vão.
- Velocidade de andar reduzida enquanto mira, aplicada pelo server.
- Sensibilidade do mouse reduzida enquanto mira.
- Recuo e balanço da arma atenuados enquanto mira.

### Fora de escopo

- Mira na 3ª pessoa.
- Mudança de dano, precisão, cadência ou alcance.
- Pose de mira da arma vista pelos outros jogadores.
- Redução de sensibilidade no toque.
- Gamepad.
- Ícone ou arte final do botão `Aim`.

### Regras e decisões

**Confirmadas pelo usuário**

- Botão direito: mira enquanto segurado. Botão `Aim`: um toque liga, outro desliga.
- Só na 1ª pessoa, com rifle ou pistola.
- Mirando, o jogador anda a **12** (normal 16), com as duas armas.
- A câmera fica menos sensível **só no mouse**, na proporção do FOV.
- As alças (`RearSight`) viram **dois postes com vão**. A arma vista na mão muda junto, porque as mesmas peças formam a Tool.

**Definidas no plano aprovado (valores iniciais, editáveis em config)**

| Valor | Rifle | Pistola |
| --- | --- | --- |
| FOV mirando (normal: 70) | 50 | 58 |
| Velocidade mirando (normal: 16) | 12 | 12 |

- Cada arma tem em config o FOV, a mola do lerp, a distância do olho até a alça e a escala de recuo e de balanço.
- A posição centrada da arma é calculada a partir das peças de mira, sem números soltos na lógica.
- Recuo e balanço são reduzidos ao mirar, para a mira não sair do centro.
- O ponto de mira (`+`) some ao mirar. O marcador de acerto (`X`) continua.
- É possível mirar durante o saque.
- A recarga (manual ou por pente vazio) desfaz a mira. Com o botão direito ainda segurado, ela volta sozinha ao fim da recarga. No toque, fica desligada.
- Trocar de item, morrer, ir para a 3ª pessoa ou a janela perder o foco desfaz a mira.
- Em toda saída da mira, FOV, velocidade, sensibilidade e ponto de mira voltam ao normal.
- Botão direito com pá, bloco, mãos vazias ou na 3ª pessoa não faz nada.
- `Aim` aparece só no toque, logo acima do `Reload`, com o visual provisório dos botões atuais, e segue a visibilidade dos demais controles da arma (escondido sem arma na mão e com o jogador morto).

**Casos de borda (decorrem das regras acima; detalhe sugerido)**

- Trocar de rifle para pistola com o botão direito segurado desfaz a mira. É preciso apertar de novo.
- Se o botão direito for solto durante a recarga, a mira não volta.
- Se o `Aim` sumir porque o jogador passou a usar mouse ou teclado, a mira ligada por ele é desfeita.

## Plano de execução

1. **Peças e config visual** (`src/shared/ViewModelConfig.luau`, `docs/3d/models/m4a1/README.md`)
   - Trocar `RearSight` por `RearSightLeft` e `RearSightRight` nas duas armas. Os nomes precisam ser diferentes, porque `ViewModel.setItemVisible` procura cada peça pelo nome.
   - No rifle, os postes sobem até a altura da massa (topo em 0,46), sobre uma base. Na pistola, alça e massa já têm o mesmo topo (0,37).
   - O vão precisa deixar a massa visível.
   - Adicionar um bloco `Aim` por arma (FOV, mola, distância do olho, escala de recuo e balanço), com tipo próprio. A pá e o bloco não têm `Aim`.
   - Atualizar a receita do rifle no README do modelo.
2. **Velocidade em config** (`src/shared/WeaponConfig.luau`)
   - Adicionar `AimWalkSpeed = 12` ao tipo `Weapon` e a cada arma.
   - Declarar em config a velocidade normal (16), usada para restaurar.
3. **Server** (novo `src/server/AimDownSights/`, com service e controller; `default.project.json`; `src/server/init.server.luau`)
   - Declarar o `RemoteEvent` `SetAiming` em `ReplicatedStorage.Events`.
   - O client envia só um booleano. O server valida o tipo, se o jogador está vivo e se tem uma arma na mão (mesma regra do `WeaponService`: `HeldItemModule.findWeapon`, recusando várias ferramentas com `CharacterModule.hasSeveralTools`). A velocidade vem sempre do config.
   - Restaurar a velocidade quando o pedido for desligar, ao começar uma recarga, ao guardar ou trocar a arma e no renascimento.
   - `WeaponService.observeAmmo` aceita um único observador, já em uso. Para saber da recarga, expor no `WeaponService` uma forma de observar que não substitua a atual.
   - Rate limit apenas para ligar, para um pedido de desligar nunca ser descartado. Intervalo curto, em config, para não recusar um clique repetido normal.
   - Liberar estado e conexões quando o jogador sair.
4. **Client: estado e entrada** (novo `src/client/AimDownSights/`)
   - Estado "está mirando" no padrão de `src/client/Camera/CameraMode.luau`, com o aviso de mudança, e um script de entrada próprio, sem inflar o `WeaponServiceClientController`.
   - Tratar `MouseButton2` (ignorando entrada já processada pela UI ao apertar, mas não ao soltar), o botão `Aim` e o envio ao server só quando o estado mudar.
   - Desfazer a mira em recarga, troca de item, morte, 3ª pessoa e perda de foco. Reutilizar `CameraMode.onChanged`, `HeldItemModule.findWeapon`, `TouchInput.observe` e `WeaponServiceClient.onAmmoChanged`.
5. **ViewModel** (`src/client/ViewModel/ViewModel.luau`, `ViewModelHands.luau`)
   - Progresso de 0 a 1 com `SpringModule` (`Manual`, sem ultrapassar o alvo), usado para interpolar do descanso até o centro e para o FOV.
   - Atenuar, na mesma proporção, recuo, balanço da passada e atraso de giro. O recuo gira a arma em torno da origem dela, então a rotação precisa ser reduzida o bastante para a massa ficar perto do centro.
   - O FOV volta a 70 mesmo quando o ViewModel é destruído (troca de item, morte) ou escondido (3ª pessoa).
6. **HUD** (`src/client/Weapon/WeaponHud.luau`)
   - Botão `Aim` no mesmo contêiner de toque do `Fire` e do `Reload`. Posição sugerida: acima do `Reload`, sem disputar espaço com o pulo.
   - Esconder só o ponto de mira, sem desligar a tela que também mostra o marcador de acerto.
7. **Sensibilidade** (`src/client/AimDownSights/`)
   - Ao mirar, reduzir `UserInputService.MouseDeltaSensitivity` na proporção do FOV (FOV mirando / 70). Ao sair, restaurar o valor anterior.
8. **GDD** (`docs/game-design.md`)
   - Registrar a mira (controles, o que a desfaz) e a velocidade reduzida.

## Plano de testes

Antes do Studio: `stylua src`, `selene src` e `rojo build`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Com o rifle e depois com a pistola, segurar e soltar o botão direito, andando | Transição suave; FOV, velocidade e ponto de mira mudam e voltam |
| 2 | Tiro mirando | Atirar mirando em alvos perto e longe, inclusive blocos e bonecos de teste | O acerto é no centro da tela, no topo da massa; o `X` aparece |
| 3 | Alinhamento | Mirar parado, andando, pulando, virando e atirando em sequência | Parado, alça, massa e centro ficam alinhados; em movimento, continuam legíveis e perto do centro |
| 4 | Recarga no mouse | Segurando o botão direito, apertar `R` e também esvaziar o pente | A mira se desfaz, a velocidade volta a 16 e, ao fim, a mira volta sozinha |
| 5 | Recarga no toque | No emulador, ligar o `Aim` e recarregar | A mira se desfaz e continua desligada |
| 6 | Outras saídas | Mirando, trocar de item, apertar `V`, morrer, renascer e tirar o foco da janela | Tudo volta ao normal em cada caso, inclusive após renascer |
| 7 | Sem arma | Botão direito com pá, bloco, mãos vazias e na 3ª pessoa | Nada muda |
| 8 | Sensibilidade | Comparar o giro com o mouse mirando e sem mirar | Menor mirando e igual ao anterior ao sair |
| 9 | Celular e tablet | No emulador, usar `Aim`, `Fire`, pulo e arrastar a câmera juntos | Funcionam juntos; o `Aim` não cobre o pulo, os outros botões nem a barra de itens |
| 10 | Dois jogadores | O segundo jogador observa o primeiro andar mirando e olha a arma na mão | Velocidade reduzida e arma com visual correto |
| 11 | Pedido inválido | Disparar `SetAiming` com texto, número e `nil`; enviar `true` com a pá, morto e em rajada | O server ignora, sem erro e sem alterar a velocidade indevidamente |
| 12 | Desligar sempre vale | Ligar e desligar a mira muito rápido várias vezes | A velocidade nunca fica presa em 12 |

## Critérios de aceite

- [x] O botão direito mira enquanto segurado, e o botão `Aim` liga e desliga.
- [x] Alça, massa e centro da tela ficam alinhados com a arma parada, no rifle e na pistola.
- [x] O tiro continua indo para o centro da tela.
- [x] A velocidade é 12 mirando e 16 em todas as saídas da mira.
- [x] O FOV muda para 50 no rifle e 58 na pistola, e volta a 70 em todas as saídas.
- [x] A sensibilidade do mouse cai ao mirar e é restaurada ao sair.
- [x] O ponto de mira some e o marcador de acerto continua.
- [x] Recarga, troca de item, morte, 3ª pessoa e perda de foco desfazem a mira.
- [x] FOV, posição e velocidade do lerp são editáveis por arma na config.
- [x] O server valida o `SetAiming` e define a velocidade a partir do próprio config.

## Checklist

### Implementação
- [x] Alças em dois postes, bloco `Aim` por arma e receita do rifle atualizada
- [x] `AimWalkSpeed` e velocidade normal em config
- [x] Service, controller e Remote `SetAiming` no server
- [x] Estado, entrada e envio ao server no client
- [x] Lerp até o centro, FOV e atenuação de recuo e balanço no ViewModel
- [x] Botão `Aim` e ocultação do ponto de mira no HUD
- [x] Sensibilidade do mouse ao mirar
- [x] Mira e velocidade registradas no GDD

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## QA

- 2026-12-24, só pela análise do código (Studio não autorizado): incompleto. Nenhum bug confirmado; alinhamento em movimento, toque, sensibilidade e dois jogadores dependem do Studio.
- Suspeitas para conferir no Studio: em telas estreitas (~568 px) o `Aim` pode encostar no contador de munição; o botão direito solto com o menu do Roblox aberto pode deixar a mira presa.

## Pendências e observações

- Tasks relacionadas: [sistema-de-tiro/001](../sistema-de-tiro/001-sistema-de-tiro.md), [sistema-de-tiro/002](../sistema-de-tiro/002-rifle-e-troca-de-armas.md) e [camera-em-primeira-pessoa/001](../camera-em-primeira-pessoa/001-viewmodel-em-primeira-pessoa.md).
- `docs/refs/ui-guide.md` não existe. O botão `Aim` usa o visual provisório dos botões atuais.
- Os braços, a coronha e o tubo do rifle podem ocupar a parte de baixo da tela com o olho perto da arma. A distância do olho é ajustada no Studio.
- `src/shared/ViewModelConfig.luau` e outros arquivos tinham mudanças não commitadas na criação da task; vale commitar antes de implementar.
- Há features em Test Pending (studio); um bug delas pode se misturar com os desta.
- Nenhuma ação de montagem no mapa ou upload de asset é necessária.
