# 001 - Inclinar para os lados (Lean)

- **Status:** Done
- **Criada em:** 2026-12-30

## Descrição

### Demanda original

Item "Lean (inclinar para os lados)" do `docs/backlog.md` (Release 1.0.0):

> **Lean (inclinar para os lados):** com uma arma na mão, o jogador inclina o corpo para a esquerda ou para a direita para espiar e atirar de trás de uma quina sem se expor por inteiro. No PC, inclina enquanto `Q` (esquerda) ou `E` (direita) estiver segurado e volta ao soltar; com um prompt de `E` na tela (arma no chão, bandeira ou Caixa de Shields), o `E` é do prompt e não inclina, e com o martelo na mão `Q` e `E` continuam trocando a construção. No toque, há dois botões, um para cada lado, que ligam e desligam a inclinação, em posições que não cobrem a mira nem os outros controles. A inclinação muda o jogo: a câmera, a origem do tiro e a área de acerto vão para o lado, sem atravessar paredes, os outros jogadores veem o personagem inclinado, a transição é suave e rápida, e tudo é validado no server, com os valores em config. No toque, apertar o botão do lado oposto leva a inclinação direto até o outro lado, sem precisar desligar antes. Como valores iniciais, o corpo inclina cerca de 20 graus, a câmera vai 1,5 stud para o lado com um leve giro de 8 graus e o jogador anda a 12 (o normal é 16). A precisão não muda. O Sprint cancela a inclinação, e inclinar interrompe a corrida (o último comando vence). Só dá para começar a inclinar com uma arma na mão, mas a inclinação já ativa continua ao pular, recarregar, trocar de item, ficar sem item, mirar (inclusive com a luneta) e agachar, e os botões de toque seguem na tela enquanto ela estiver ligada, para dar para desligar.

As decisões tomadas no refinamento substituem o texto acima onde divergem: deitar desliga a inclinação, e a cabeça vai até 1,5 stud junto com a câmera.

### Objetivo

Permitir que o jogador espie e atire de trás de uma quina expondo só parte do corpo, com o que ele vê, de onde o tiro sai e onde ele pode ser acertado indo juntos para o lado.

### Escopo

- `Q` (esquerda) e `E` (direita) segurados no PC.
- Dois botões de ligar e desligar no toque, ambos à direita, com troca direta de lado.
- Câmera, origem do tiro e área de acerto deslocadas para o lado, sem atravessar parede.
- Pose inclinada vista pelos outros jogadores.
- Velocidade reduzida e interação com corrida, deitar, prompts, martelo e menus.
- Validação no server, valores em config e dica de tecla.

### Fora de escopo

- 3ª pessoa (desativada hoje).
- Inclinação em bonecos de teste.
- Sons da inclinação.
- Ajuste no menu de Settings.
- Animação nova na ViewModel.
- Inclinar deitado.
- Apertar a validação da origem do tiro (`MaxOriginDistance`), que vira uma task de segurança separada.

### Regras e decisões

**Valores iniciais (em `src/shared/LeanConfig.luau`)**

| Valor | Inicial |
| --- | --- |
| Inclinação do corpo | 20 graus |
| Deslocamento da cabeça e da câmera para o lado | 1,5 stud |
| Giro da câmera | 8 graus |
| Velocidade inclinado | 12 (normal: 16) |

- Girar 20 graus leva a cabeça só cerca de 0,9 stud para o lado: o tronco se desloca mais cerca de 0,6 stud, para a cabeça chegar a 1,5. A câmera nunca passa da cabeça.

**Quando começa e continua**

- Só começa com arma primária ou pistola na mão.
- A inclinação ativa continua ao pular, recarregar, trocar de item, ficar sem item e mirar (inclusive com a luneta).
- Com a inclinação ativa e sem arma, ainda dá para trocar de lado no toque.
- A precisão não muda.

**Troca de lado**

- Entre adotar um lado e adotar o outro há pelo menos 0,3 s (`SideSwitchInterval`), inclusive no caminho desligar e ligar o outro. O server decide; o client espera o mesmo tempo mais uma folga.
- A tecla segurada (ou o botão ligado) aplica o novo lado assim que o intervalo passa, sem novo aperto.
- Desligar nunca espera, e voltar ao mesmo lado não precisa do intervalo.

**Teclas e botões**

- No PC, inclina enquanto a tecla estiver segurada. Com `Q` e `E` juntas, vale a última apertada; ao soltá-la, volta a outra, se ainda segurada.
- No toque, cada botão liga e desliga o seu lado, e o do lado oposto leva direto ao outro, sem desligar antes.
- Os botões ficam na tela enquanto a inclinação estiver ligada, para dar para desligar.
- Os dois botões ficam à direita: um na vaga do botão `View` e outro acima, calibrados em 667x375.
- Com um prompt de `E` na tela, o `E` é do prompt e não inclina. Um `E` já segurado quando o prompt aparece continua inclinando.
- Com o martelo na mão, `Q` e `E` continuam trocando a construção.
- Dica `[Q/E] Lean` no canto inferior direito, só com o jogador vivo.

**Corrida**

- O último comando vence: pedir corrida cancela a inclinação, e inclinar interrompe a corrida.
- Com `Shift` já segurado, apertar `Q` ou `E` inclina, e soltar retoma a corrida após 0,3 s.
- `Shift` apertado durante a inclinação a cancela, e só um novo aperto de `Q` ou `E` volta a inclinar.

**Deitado**

- Deitar desliga a inclinação já no comando, mesmo dado no ar.
- Pedir lean deitado é ignorado e não levanta o personagem, inclusive para quem está preso sob um teto.
- Levantar com `Q` ou `E` ainda segurada volta a inclinar assim que o personagem fica de pé, se houver arma na mão.
- Os botões de toque ficam escondidos deitado e reaparecem desligados ao levantar.

**Paredes**

- Sem espaço para inclinar tudo, inclina só o que cabe e completa quando abrir espaço.
- Nem a câmera, nem o corpo, nem a origem do tiro atravessam parede.

**Fim da inclinação**

- Morte, reset, queda, troca de time e abrir um menu que bloqueia ações a desligam. Fechar o menu não a retoma.

**Visão dos outros**

- O personagem aparece inclinado, e o tiro e o golpe acertam o corpo onde ele aparece. A raiz invisível, que continua no centro, não para tiro nem golpe.

**Segurança**

- O client envia só a intenção (-1, 0 ou 1). O server valida o argumento, a vida, a arma ao começar, o deitado, a corrida e o intervalo mínimo entre pedidos, calcula o espaço disponível e aplica a pose e a velocidade.
- O pedido de desligar nunca é descartado.

## Plano de execução

1. **Base**
   - Criar `src/shared/LeanConfig.luau`.
   - Criar `src/shared/Modules/LeanPoseModule.luau` (pose) e `src/shared/Modules/LeanSpaceModule.luau` (quanto cabe para o lado).
   - Declarar o `RemoteFunction` `SetLean` em `default.project.json`, que recebe -1, 0 ou 1 e retorna `{ Success, Message }`.
2. **Protótipo da pose no Studio**, antes do resto: conferir o tronco e a cabeça contra a parede, os pés no lugar e a cabeça a 1,5 stud. Se o corpo inclinado empurrar ou travar o personagem, rever a técnica antes de seguir.
3. **Server**
   - Criar `src/server/Lean/LeanService.luau` e `src/server/Lean/LeanController.server.luau`, e iniciar o service em `src/server/init.server.luau`.
   - Aplicar as validações de "Segurança".
   - Recalcular o espaço enquanto inclinado e publicar lado e quantidade como atributos do personagem.
   - Compor a pose com a do deitar em `src/server/Crouch/CrouchService.luau`, que hoje é quem escreve a `RootJoint`, e neutralizar a animação replicada nas juntas afetadas.
   - Nova origem `"Lean"` em `src/server/Movement/WalkSpeedService.luau` (vale a velocidade mais lenta).
   - Desligar ao deitar e ao correr, ligando com `CrouchService` e `src/server/Sprint/SprintService.luau`.
4. **Acerto e alcance**
   - A raiz invisível de quem está inclinado deixa de parar tiro e golpe em `src/shared/Modules/ShotRayModule.luau` e `src/shared/Modules/MeleeRayModule.luau`.
   - Proteger contra cabeça dentro da parede em `src/server/Weapon/WeaponService.luau`, `src/server/Modules/ReachModule.luau`, `src/shared/Modules/ThrowableTrajectoryModule.luau`, na pá, na construção e no Binóculo.
5. **Client**
   - Criar em `src/client/Lean/` o estado, a comunicação, o controller (teclas, botões, prompt com `PromptState`, martelo, menus) e a câmera (deslocamento e giro, sem acumular o giro entre frames).
   - Somar o deslocamento em `src/client/Camera/CameraFraming.luau`, parando na parede como em `src/client/Camera/ShoulderOffset.luau`.
   - Compor a pose em `src/client/Crouch/CrouchPose.luau`, inclusive para os outros jogadores.
   - Integrar com `src/client/Sprint/SprintServiceClientController.client.luau` e `src/client/Crouch/CrouchServiceClientController.client.luau`.
6. **Toque e dicas**
   - Posições dos dois botões em `src/shared/InventoryConfig.luau`, para celular e tablet.
   - Permitir esconder o botão em `src/client/Input/ToggleButton.luau`.
   - Linha nova em `src/shared/KeyHintsConfig.luau`.
7. **Fechamento:** rodar `stylua`, `selene` e o build do Rojo, e registrar as regras em `docs/game-design.md`.

## Plano de testes

Com 2 jogadores, com e sem latência simulada.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Teclas | Com arma, segurar e soltar `Q` e `E`, e usar as duas juntas | Lado certo, transição suave, velocidade 12 e volta ao centro |
| 2 | Espiar e atirar | Atrás de uma quina, inclinar e atirar | O tiro acerta o que está na mira e não é recusado |
| 3 | Área de acerto | O outro jogador atira na cabeça e no tronco expostos, e no centro antigo | Acerta onde o corpo aparece, e o vazio não recebe dano |
| 4 | Parede ao lado | Inclinar contra a parede e andar encostado | Inclinação parcial que completa ao abrir espaço, sem atravessar, travar ou empurrar |
| 5 | Cabeça junto à parede | Inclinado, atirar, usar a pá, um prompt, a granada e o Binóculo | Nada passa através da parede |
| 6 | Deitado | Deitar inclinado, pedir lean deitado (tecla e toque) e levantar com a tecla segurada | Conforme as regras de "Deitado" |
| 7 | Corrida | Correr e inclinar em todas as ordens, com `Shift` e com o botão `Sprint` | O último comando vence |
| 8 | Ações mantendo a inclinação | Inclinado, recarregar, trocar de item, ficar sem item, pular, mirar e usar a luneta | A inclinação continua |
| 9 | Prompt e martelo | Usar `E` e `Q` com prompt na tela e com o martelo na mão | Cada tecla age como definido |
| 10 | Toque | No emulador em 667x375 e em tablet, ligar, trocar de lado e desligar | Botões sem cobrir a mira nem outros controles |
| 11 | Fim da inclinação | Morrer, trocar de time e abrir um menu inclinado | Personagem reto e velocidade normal |
| 12 | Pedido inválido | Pelo command bar do client, chamar `SetLean` com tipo ou valor inválido, morto, sem arma, deitado e em rajada | O server recusa sem erro no console |

## Critérios de aceite

- [ ] PC e toque inclinam para os dois lados, com troca direta no toque.
- [ ] A cabeça e a câmera vão 1,5 stud para o lado, e a câmera não passa da cabeça.
- [ ] O tiro e o golpe acertam o corpo inclinado onde os outros o veem.
- [ ] Nem a câmera, nem o corpo, nem o tiro atravessam parede.
- [ ] A velocidade inclinado é 12, ou a menor entre as ativas.
- [ ] Deitado, corrida, prompt e martelo seguem as regras acima.
- [ ] Os botões cabem em 667x375 sem cobrir a mira.
- [ ] O server recusa pedidos inválidos.

## Checklist

### Implementação
- [x] 1. Config, módulos de pose e de espaço, e Remote `SetLean`
- [x] 2. Protótipo da pose conferido no Studio
- [x] 3. Service e controller do server, pose, velocidade, deitar e corrida
- [x] 4. Acerto e alcance (raiz invisível e cabeça na parede)
- [x] 5. Client: estado, entrada, câmera e pose
- [x] 6. Botões de toque e dica de tecla
- [x] 7. Build do Rojo e regras registradas no `docs/game-design.md`

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, só por código (Studio não autorizado): resultado **erro**, por causa do BUG-1. Parede (cenário 4) e toque (cenário 10) não testados; nada foi comprovado em jogo.

- 2026-12-30, reteste do BUG-1, só por código: resultado **incompleto**. Bug resolvido e sem regressão na leitura; falta o teste em jogo.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: teclas, 1,5 stud para cada lado, velocidade 12, paredes, corrida, deitado, pedidos inválidos e, no toque em 667x375, a troca direta de lado. Falta: tiro de outro jogador no corpo inclinado.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **passou**. Passou o que faltava: o tiro de outro jogador acerta a cabeça inclinada (dano de cabeça) e passa onde ela estava antes; os outros veem a inclinação, inclusive quem entrou depois.

## Bugs encontrados

- [x] BUG-1 (baixa): no toque, tocar `◀ Lean`, desligar, tocar `Lean ▶` e trocar para a pá em menos de 0,35 s deixa o pedido guardado, e ao sacar a arma o personagem inclina sozinho (`src/client/Lean/LeanServiceClientController.client.luau:104`, `src/client/Lean/LeanInput.luau:129`). Corrigido em `LeanInput.luau` (2026-12-30), retestado só por código.

## Pendências e observações

- **Dependência não validada:** a task agachar/001 ainda está em **Test Pending (code)**, e esta altera o mesmo código de pose. Vale validar o agachar no Studio antes, ou junto.
- **Tasks relacionadas:** agachar/001 (pose e deitar), sistema-de-sprint/001 (corrida), sistema-de-tiro/001 (origem e validação do tiro), mirar-com-a-arma/001 (mira), itens-na-mao/001 (pose vista pelos outros), martelo-de-construcao/001 (`Q` e `E`) e instrucoes-de-teclas/001 (dicas de teclas).
- **Origem do tiro:** o server aceita hoje qualquer origem a até 6 studs da cabeça com caminho livre, então um client modificado já consegue espiar sem inclinar. Tratar em task de segurança separada.
- **Atraso de rede:** o client inclina antes do server. Um tiro logo no começo, numa quina justa, pode ser recusado. Conferir no teste com latência.
- **GDD desatualizado:** a seção Controles e interface ainda diz "Quando o agachar for reativado", mas ele já está ativo (`CrouchConfig.IsEnabled = true`). Corrigir junto do passo 7.
- **Protótipo (passo 2):** conferido num playtest com cópia do código de pose e espaço, não com os módulos do projeto, porque o Studio não estava recebendo o Rojo. O jogo completo (client, dois jogadores, latência) não foi testado.
