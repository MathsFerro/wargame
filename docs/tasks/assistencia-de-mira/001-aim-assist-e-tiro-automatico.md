# 001 - Aim assist e tiro automático no Mobile

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-30
- **Release:** 1.0.0

## Descrição

### Demanda original
"Aim assist no Mobile e Tiro automático no mobile (se estiver ativada a config, deve atirar automaticamente quando entrar na mira)". Itens do backlog (Release 1.0.0):

> **Aim assist no Mobile:** ajuda suave de mira para quem joga por toque: com um inimigo perto do centro da mira, a câmera fica mais lenta e acompanha de leve o movimento dele, sem puxar a mira sozinha quando o jogador não está mexendo nela. Só vale para inimigos visíveis (nunca através de paredes, blocos ou cenário) e nunca para aliados. Liga e desliga no menu de Settings, começa ligado e é salvo com as outras settings. Só ajuda a girar a câmera: o server continua decidindo o tiro e o dano. Força, raio em volta da mira, distância máxima, diferença entre mirar pela arma e não mirar, se vale com a pá e com bonecos de teste e o texto do ajuste: a definir. _(Dificuldade: Média · Custo: M)_

> **Tiro automático no Mobile:** opção para quem joga por toque em que a arma (rifle, AK47 ou pistola) atira sozinha enquanto um inimigo visível e ao alcance está no centro da mira, mirando pela arma ou não, na cadência da arma e sem precisar segurar o **Fire**, que continua funcionando. Nunca atira em aliados nem através de paredes, blocos ou cenário. Liga e desliga no menu de Settings, começa desligado e é salvo com as outras settings. O tiro segue o mesmo caminho do tiro manual, validado no server. Tempo de reação antes do primeiro tiro, alcance máximo, se atira em bonecos de teste, se atira durante a proteção ao nascer (o que a cancelaria), se interrompe a corrida e o texto do ajuste: a definir. _(Dificuldade: Média · Custo: P)_

### Objetivo
No toque, o jogador gira a câmera e atira com o mesmo polegar. O aim assist facilita manter a mira no inimigo, e o tiro automático dispensa segurar o `Fire`.

### Escopo
- Detecção de alvo no client, usada pelas duas ajudas.
- Aim assist na rotação da câmera.
- Tiro automático, pelo mesmo caminho do tiro manual.
- Ajustes `Aim Assist` e `Auto Fire` no menu de Settings, salvos por jogador.
- Atualização do GDD.

### Fora de escopo
- Mouse, teclado e gamepad.
- Pá, martelo, gadgets, Binóculo e arremessáveis.
- Dano, cadência, precisão, Remote novo e validação do server.

### Regras e decisões

**Confirmadas pelo usuário**
- **Correndo:** o tiro automático para a corrida e atira.
- **Armas:** todas, inclusive as secundárias novas. A AWM só atira sozinha com a luneta aberta. Substitui a lista do backlog (rifle, AK47 e pistola).
- **Distância do tiro automático:** até 250 studs, ou menos quando a queda de dano da arma termina antes. O `Fire` mantém o alcance normal.

**As duas ajudas** (valores iniciais, em config)
- Só no toque, com o jogador vivo, arma de fogo na mão e nenhum menu aberto. Funcionam agachado, inclinado e no ar.
- Só com inimigo vivo e visível, sem proteção ao nascer. Bonecos de teste inimigos contam.
- Aliado, cenário, bloco, construção e fumaça bloqueiam; o arame farpado não.
- Ajustes `Aim Assist` (padrão `On`) e `Auto Fire` (padrão `Off`), com as opções `Off` e `On`, na categoria `Controls`, visíveis só no toque e salvos.

**Aim assist** (valores iniciais, em config)
- Vale para todas as armas de fogo, inclusive a AWM na luneta.
- O alvo é o inimigo mais perto do centro, a até 4° com campo de visão 70 (menos com zoom) e até 250 studs.
- O giro cai para 60% da velocidade, e a câmera acompanha 35% do movimento do alvo. Mirando pela arma: 50% e 45%.
- Só age com o dedo girando a câmera, com tolerância de 0,1 s, porque o toque pode não gerar movimento em todos os frames. Com o dedo parado ou fora da tela, a câmera não se move.
- Usa o ponto do corpo mais perto da mira, sem puxar para a cabeça.

**Tiro automático** (valores iniciais, em config)
- Atira após 0,15 s com o inimigo no centro da mira, na cadência da arma. Para assim que ele sai, e a espera recomeça, também ao trocar de alvo.
- O primeiro tiro interrompe a corrida; durante a espera, o jogador continua correndo. A corrida não volta entre os tiros.
- Não atira durante a própria proteção ao nascer, para não cancelá-la. O `Fire` continua atirando e a cancelando.
- Espera a recarga terminar, inclusive a bala por bala. Se ela foi cancelada com o pente vazio, só `Reload`, `Fire` ou sacar a arma de novo a recomeçam. A recarga automática no fim normal do pente não muda.
- Nas armas de vários projéteis, vale o do centro.
- O `Fire` manual não muda e tem prioridade.
- **Armas com luneta:** a regra vale para toda arma com `HasScope` em `src/shared/ViewModelConfig.luau`, sem exceção por nome. Só atira com a luneta totalmente aberta.
- **Distância máxima:** `min(250, DamageFalloff.EndDistance, Range)`, com os campos de `src/shared/WeaponConfig.luau` e sem lista por arma. `DamageFalloff` é opcional: sem ele, conta só o resto. Com os valores atuais:

| Arma | Distância máxima (studs) |
| --- | --- |
| Cano serrado | 35 |
| M870 | 60 |
| Glock 18 | 80 |
| MP5, Desert Eagle | 150 |
| Revólver .357 | 200 |
| M4A1, AK47, M249, AWM, Kar98k, pistola, M1911, Mauser C96 e MK23 | 250 |

## Plano de execução

**Dependências:** começar depois de `docs/tasks/botoes-de-toque/001-botoes-de-toque-mais-limpos.md` e `docs/tasks/novas-armas/006-novas-armas-secundarias.md`. As duas mexem nos mesmos arquivos, e a primeira cria a regra de `Fire` segurado usada no passo 6.

Não há Remote novo nem mudança em `src/server`: os ajustes usam o salvamento e a validação genéricos das settings, e o server recebe o mesmo pedido de tiro de hoje.

1. **Teste técnico em celular real:** confirmar que o `getRotation` interno do Roblox, já envolvido em `src/client/Settings/CameraSensitivity.luau`, responde ao fator no toque e aceita uma rotação somada. Registrar o resultado em Pendências e observações. Se falhar, parar e consultar o usuário sobre o aim assist; o tiro automático não depende disso.
2. **Config e Settings:**
   - Criar `src/shared/AimAssistConfig.luau` com raio, forças, distância, espera e tolerância do dedo.
   - Em `src/shared/SettingsConfig.luau`, acrescentar as duas escolhas em `Choices` e os textos, e trocar a trilha `CONTROLS  /  SPEED`, que deixa de descrever a categoria.
   - Em `src/client/Settings/SettingsMenu.luau`, `addChoice` está preso à categoria `GRAPHICS`: passa a receber a categoria, com a ordem correta entre os controles deslizantes.
   - Registrar as escolhas em `src/client/Settings/SettingsServiceClientController.client.luau`, com as linhas visíveis só no toque (`src/client/Input/TouchInput.luau`).
3. **Detecção de alvo** em `src/client/AimAssist/`: filtrar por time, distância e ângulo e só então lançar raios, no melhor candidato.
   - Reaproveitar `ShotRayModule` (o mesmo raio do server, que atravessa o arame), `SmokeVolumeModule` (a fumaça não bloqueia raios) e `CharacterLookupModule`, de `src/shared/Modules/`.
   - `src/server/Binoculars/BinocularsTargets.luau` serve de modelo para o ponto do corpo mais perto da mira.
   - Não usar `src/client/CombatFeedback/LineOfSight.luau`, que trata o arame como obstáculo.
4. **Aim assist:** módulo em `src/client/AimAssist/` que calcula a redução do giro e o acompanhamento, aplicados no ponto único de `src/client/Settings/CameraSensitivity.luau`. Se o `CameraInput` não for encontrado, a câmera segue normal, com o aviso que já existe.
5. **Tiro automático:** módulo em `src/client/AimAssist/` que diz se há alvo e conta a espera, ligado ao `update` de `src/client/Weapon/WeaponServiceClientController.client.luau`, pelo mesmo `tryFire` do tiro manual.
   - Não usar `pressTrigger`: ele recomeça a recarga com o pente vazio e interrompe a recarga bala por bala.
   - No começo de cada rajada, ajustar o `nextShotTime` como no aperto manual, para o segundo tiro não sair cedo demais.
   - Luneta aberta: `ViewModelHands.getScopeOpacity()` no máximo.
6. **Corrida:** enquanto o automático atira ou espera a cadência com o alvo na mira, contar como `Fire` segurado na regra criada por `botoes-de-toque/001` (`src/client/Sprint/SprintServiceClientController.client.luau`), para o jogador não correr e parar entre os tiros.
7. **GDD:** atualizar em `docs/game-design.md` as seções Combate, Corrida, Menu de Settings e Controles e interface.

**Riscos**
- **API interna:** `CameraInput.getRotation` não tem garantia de estabilidade e nunca foi testado com toque real (ver `docs/tasks/menu-de-settings/002-sensibilidade-no-mouse-e-no-toque.md`).
- **Custo no celular:** a detecção roda durante o combate. Medir antes e depois.
- **Equilíbrio:** celular e PC jogam juntos, e as duas ajudas somadas podem ficar fortes demais. Por isso os valores ficam em config.

## Plano de testes

**Código:** `stylua src`, `selene src` e `rojo build -o wargame.rbxl`. Conferir que `src/server` não mudou, que não há Remote novo, que os raios só rodam depois dos filtros e que o automático passa pelo `tryFire`.

**Studio:** toque no Device Emulator, bonecos de teste e 2 clients.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Ligar `Auto Fire` e pôr a mira em um inimigo; depois desligar | Atira após 0,15 s, na cadência, e para ao sair; desligado, só o `Fire` atira |
| 2 | Bloqueios | Pôr aliado, parede, bloco, construção e fumaça na frente do inimigo | Não atira nem ajuda a mira |
| 3 | Arame farpado | Mirar em um inimigo atrás do arame | Atira |
| 4 | Distância | Pouco antes e pouco depois do limite com cano serrado, M870, MP5 e M4A1 | Só atira sozinho dentro do limite; o `Fire` atira além dele |
| 5 | Luneta | AWM sem mirar, abrindo a luneta e com ela aberta | Só atira com ela toda aberta |
| 6 | Corrida | Correr até um inimigo entrar na mira, com M4A1 e Kar98k | Para e atira; não corre entre os tiros; volta 0,3 s depois do fim |
| 7 | Recarga | Gastar a última bala; recarregar a M870 com inimigo na mira; cancelar a recarga com o pente vazio | Espera a recarga, sem interrompê-la; cancelada, não a recomeça |
| 8 | Proteção ao nascer | Renascer com inimigo na mira; mirar em inimigo protegido | Não atira nem cancela a proteção; o `Fire` atira |
| 9 | Interrupções | Com o automático atirando, abrir um menu, morrer, trocar de arma e sacar pá e gadget | Para, e nada fica preso ao voltar |
| 10 | Aim assist | Girar a câmera perto de inimigo parado e andando, ligado e desligado; soltar ou parar o dedo | Ligado, gira mais devagar e acompanha; com o dedo parado, a câmera não se move |
| 11 | Salvamento | Mudar os ajustes, sair e voltar; usar `Reset`; entrar com dados antigos | Valores mantidos; padrões `On` e `Off` |
| 12 | Menu | Abrir `Controls` em 667x375 e em tela grande | Linhas alcançáveis ao rolar, com alvos de pelo menos 44 px |
| 13 | PC | Mouse e teclado, com `Auto Fire` salvo ligado | Sem as linhas no menu e sem nenhuma ajuda |
| 14 | Desempenho | MicroProfiler com vários personagens e fumaças, ajudas ligadas e desligadas | Custo registrado nesta task |
| 15 | Pedido inválido vindo do client | Enviar pelo Remote de settings já existente um valor fora de `Off` e `On` | O server recusa, e o que está salvo não muda |

**Só em celular real**
- Sensação e força do aim assist, sem tremor.
- Girar a câmera com um dedo e andar com o outro.
- FPS em aparelho fraco.
- Tiro automático com ping de verdade, em servidor publicado.
- Equilíbrio das duas ajudas juntas contra jogadores de PC.

## Critérios de aceite

- [ ] Com `Auto Fire` desligado, nenhum tiro sai sem o `Fire`.
- [x] Ligado, atira em inimigo visível no centro da mira após 0,15 s e para quando ele sai.
- [x] Nunca dispara com aliado, obstáculo, fumaça ou inimigo protegido na mira.
- [x] A distância máxima vem do catálogo de armas, sem lista por arma.
- [x] Arma com luneta só atira sozinha com ela aberta.
- [x] O primeiro tiro para a corrida, e ela não volta entre os tiros.
- [x] Não cancela a própria proteção, nem interrompe ou recomeça a recarga.
- [x] O aim assist só age com o dedo girando a câmera e nunca através de obstáculos ou fumaça.
- [ ] Os ajustes são salvos, voltam ao padrão com `Reset` e só aparecem no toque.
- [ ] Mouse, teclado, `Fire` manual e validação do server não mudam.
- [ ] Se o `CameraInput` não for encontrado, a câmera segue normal, com aviso no console.
- [x] Os valores ficam em config, e o GDD está atualizado.

## Checklist

### Implementação
- [ ] 1. Teste técnico do giro da câmera em celular real
- [x] 2. Config e ajustes no menu de Settings
- [x] 3. Detecção de alvo
- [x] 4. Aim assist
- [x] 5. Tiro automático
- [x] 6. Corrida com o tiro automático
- [x] 7. GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- **31/12/2026: erro (1 bug, gravidade baixa), sem teste em jogo.** A análise de código dos cenários passou, menos o BUG-1. O Studio não foi testado: já havia um play em andamento, que o QA não iniciou. Faltam no Studio todos os cenários do plano de testes, inclusive o desempenho, e o teste em celular real.
- **31/12/2026, no Studio: incompleto, sem bug novo.** Com toque emulado e um client, passaram: espera, cadência e parada do tiro automático; bloqueios, inclusive aliado e fumaça; arame; giro e acompanhamento do aim assist; câmera parada sem o dedo e com o analógico; BUG-1; corrida; recarga; proteção ao nascer; distância da M870, MP5 e AWM; luneta; menu, morte e troca de item; `Reset`; valores inválidos no Remote; e tiro automático desligado no PC. Não testados: celular real, desempenho no MicroProfiler, dois clients, salvar e reentrar, aim assist com o mouse, distância da M4A1 e das secundárias novas, e `Fire` durante a própria proteção.

- **2027-01-01, código e Studio:** **passou, sem bugs**. Conferidos em bots: o tiro automático atira com o inimigo na mira e para quando ele sai; com o chat em uso não atira e volta depois; `Aim Assist` e `Auto Fire` no menu, no toque. Falta: reentrar com os ajustes salvos, medir o desempenho e o celular real. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- [x] BUG-1 (baixa): o aim assist ignora um inimigo com metade do corpo à mostra enquanto a mira está sobre a cobertura ao lado dele; a ajuda só entra quando ela passa da quina. Reproduzir: no toque, com `Aim Assist` em `On`, inimigo a uns 40 studs com uma parede tampando metade do corpo e a mira sobre a parede, a 0,5 stud da quina. Causa: os 2 raios por inimigo acabam antes das partes visíveis (`limitCandidates`, em `src/client/AimAssist/AimTargets.luau`). Achado por simulação, não visto em jogo. Corrigido em 31/12/2026: os raios que sobram testam os outros pontos do corpo. Passou na simulação de 20 a 200 studs; retestado no Studio em 31/12/2026, a 40 studs, com sucesso.

## Pendências e observações

- Resultado do teste técnico do passo 1: ainda não feito em celular real. Lido no código dos PlayerScripts atuais: `getRotation` é chamado uma vez por frame, também no toque, e retorna radianos (X para a direita, Y para baixo), que a câmera soma direto ao giro. Se falhar no aparelho, `Camera.IsEnabled = false` em `src/shared/AimAssistConfig.luau` desliga só o aim assist.
- O acompanhamento considera o movimento do alvo visto da câmera, então o andar do próprio jogador também conta. Ele não age no eixo em que o alvo vem na direção da mira, para não a afastar dele.
- Depois de tocar em `Reload`, o tiro automático espera a resposta do server (até 1 s), para não interromper uma recarga bala por bala que ainda não começou no client.
- `src/client/AimAssist/AimTargets.luau` repete a geometria de `src/server/Binoculars/BinocularsTargets.luau`, porque a task não altera `src/server`. Unificar em `src/shared/Modules/` fica para depois.
- Dependências: `botoes-de-toque/001` e `novas-armas/006`, em Dev Doing na criação desta task.
- Valores a calibrar no celular: raio, forças, espera de 0,15 s, tolerância de 0,1 s e distância de 250 studs.
- Com a recarga cancelada e o pente vazio, quem usa só o tiro automático precisa tocar em `Reload` ou `Fire`.
- Além de 250 studs, a AWM só atira pelo `Fire`, por causa da distância escolhida.
- Code review: aprovado em 30/12/2026 e, depois de dois ajustes (raios por inimigo e proteção contra NaN na câmera), de novo em 31/12/2026.
- Sugestão em aberto, caso raro: no revólver, se o server recusar o tiro manual que interrompeu a recarga, o tiro automático pode interrompê-la de novo (`canAutoFire`).
- Limites aceitos do aim assist, até a mira passar da cobertura: não ajuda com só uma faixa estreita do corpo ou o topo da cabeça à mostra, nem com três ou mais inimigos escondidos mais perto da mira que o visível. Um inimigo escondido também pode gastar os raios de outro com meio corpo à mostra. Resolver pediria mais raios por frame.
- Outro limite: com um inimigo meio coberto perto da mira e outro bem visível mais longe, a ajuda pode acompanhar o segundo. Sugestão em aberto do code review (correção do BUG-1 aprovada em 31/12/2026): ajustar o comentário de `findNearest`, que diz "o inimigo visível mais perto da mira".
- Suspeita S-1 (QA, não provada): se o celular não emitir `WindowFocused` ao voltar ao jogo, as ajudas ficariam desligadas. Prevenção em `AimAssistAccess.luau`: um toque novo também as religa. Aprovada no code review de 31/12/2026, sem teste em jogo.
- Validada pelo usuário em 31/12/2026, ciente do que não foi testado. Os critérios desmarcados não têm teste completo em jogo.
- A conferir no celular: teste técnico do passo 1; giro e acompanhamento sem tremor; trocar de app, puxar as notificações ou usar o chat e tocar de novo; ajustes mantidos ao sair e voltar; FPS; e a força das duas ajudas juntas.
- Pedido do usuário em 31/12/2026, depois da conclusão: o tiro automático para enquanto o jogador digita no chat (`ChatInputBarConfiguration.IsFocused`, em `AutoFire.luau`). O aim assist e o `Fire` não mudam. Falta testar em jogo: tocar no chat com um inimigo na mira e, ao enviar ou fechar o teclado, o tiro voltar.
