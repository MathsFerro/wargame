# 001 - Agachar

- **Status:** Done
- **Criada em:** 2026-12-26
- **Release:** 1.0.0

## Descrição

### Demanda original
Pedido do usuário: agachar no PC com o `Ctrl` esquerdo e no mobile com um botão, com animação suave, porém rápida, e animação também no personagem em 3ª pessoa, para os outros jogadores verem.

Item do backlog:

> **Agachar:** no PC, o jogador fica agachado enquanto segura o `Ctrl` esquerdo; no toque, um botão **Crouch** liga e desliga. A transição é suave, porém rápida. Agachar muda o jogo: a câmera e a área de acerto descem, permitindo se esconder atrás de um bloco, e o jogador anda mais devagar, com velocidade e área de acerto validadas no server. Os outros jogadores veem o personagem agachando e andando agachado, e a 1ª pessoa acompanha a descida da câmera. Entre agachar e correr, o último comando vence: pedir corrida levanta o personagem e agachar interrompe a corrida. O jogador só levanta se houver espaço acima. Velocidade e altura ao agachar, posição do botão, pulo enquanto agachado e efeito na mira e na precisão: a definir.

### Objetivo
Permitir que o jogador se esconda atrás de blocos e passe por vãos baixos (túneis e janelas), trocando velocidade por proteção.

### Escopo
- Agachar com o `Ctrl` esquerdo (segurado) e com o botão `Crouch` no toque (liga e desliga).
- Câmera e área de acerto descem junto com o corpo.
- Personagem agachando e andando agachado, visto pelos outros jogadores.
- Velocidade reduzida, aplicada pelo server.
- Passagem por vão de 1 bloco (4 studs) no nível do chão.
- Recuo visual menor enquanto agachado.
- Convivência com a corrida, a mira, o tiro, a recarga, a pá e a colocação de blocos.

### Fora de escopo
- Deslizar e deitar.
- Mudança de precisão, dano ou cadência (a precisão fica no item "Crosshair dinâmico" do backlog).
- Sons de agachar.
- Animação enviada ao Roblox.
- Câmera em 3ª pessoa, que segue desativada.
- Anti-cheat de movimento.
- Pulo agachado para passar por janela elevada.

### Regras e decisões

**Entrada**
- PC: agachado enquanto o `Ctrl` esquerdo estiver segurado. Perder o foco da janela solta a tecla.
- Toque: o botão `Crouch`, à esquerda do `Aim`, liga e desliga. Segue o padrão do botão `Sprint`: só aparece no toque, com qualquer item e de mãos vazias, e some com o jogador morto e antes do primeiro spawn. Passar a usar mouse e teclado o desliga.
- Parar de andar não desliga o `Crouch`.

**Valores iniciais (em `src/shared/CrouchConfig.luau`)**

| Valor | Inicial |
| --- | --- |
| Descida | 1,5 stud (topo da cabeça a 3,5 studs do chão) |
| Velocidade andando agachado | 8 (normal: 16) |
| Duração da transição | cerca de 0,15 s |
| Recuo visual que sobra agachado | 50% |

**Comportamento**
- Câmera e área de acerto descem juntas.
- Mirando agachado, a velocidade continua 8 (vale a mais lenta).
- O recuo visual agachado é 50% do recuo atual. Mirando, o fator se multiplica pelo da mira (`RecoilScale`). Precisão, dano, cadência e balanço não mudam.
- Atirar, mirar, recarregar, cavar, colocar bloco e trocar de item funcionam agachado e não levantam o personagem.
- O vão precisa estar no nível do chão. O jogador passa por 4 studs de altura.

**Levantar**
- Só levanta se houver espaço acima.
- Soltar o `Ctrl` ou desligar o botão sob um teto: continua agachado e levanta sozinho ao sair.
- Outros personagens não contam como teto (ninguém prende outro ficando em cima).

**Pulo**
- Com espaço livre: levanta, pula e desliga o botão `Crouch`.
- Sem espaço: o pulo é bloqueado.
- Não se agacha no ar. Com o `Ctrl` segurado, agacha ao pousar.

**Corrida**
- O último comando vence. Agachar interrompe a corrida.
- `Shift` levanta o personagem, mesmo parado, e o `Ctrl` ainda segurado não o agacha de novo.
- Soltar o `Ctrl` com o `Shift` segurado volta a correr após 0,3 s (`ResumeDelay`).
- Sob um teto, pedir corrida não levanta nem corre. Com o `Shift` segurado, a corrida começa ao sair.

**Blocos**
- Um bloco não pode ocupar o lugar de um jogador agachado. As pernas dobradas não contam (continuam recebendo tiros).
- A célula acima de um agachado (de 4 a 8 studs) fica livre: o bloco é colocado e ele só levanta ao sair ou quando o bloco for quebrado.
- Colocar um bloco sob os próprios pés segue a mesma regra de quem está em pé.

**Morte**
- Morte, reset, queda e troca de time limpam o estado, a velocidade, as teclas e o botão. O renascimento é em pé, a 16.

## Plano de execução

Abordagem principal (**A**): `Humanoid.HipHeight` -1,5, que desce o corpo inteiro, inclusive o `HumanoidRootPart`; os quadris são dobrados por `C0` para as pernas não entrarem tanto no chão. O client dono suaviza a transição e o server define o valor final.

Plano **B**: `RootJoint` -1,3 com `HipHeight` -0,2. O topo do `HumanoidRootPart` fica em 3,8 studs, a câmera precisa descer a diferença por `Humanoid.CameraOffset` (pelo dono atual, `CameraFraming`/`CameraSway`) e o raio do tiro (`ShotResolver` no server e `WeaponAim` no client) passa a ignorar o `HumanoidRootPart`, para não sobrar uma área de acerto invisível. Não usar `CanQuery = false` na raiz.

Se A e B falharem no teste de viabilidade, parar e voltar ao usuário antes de tentar colisão própria.

1. Validar no Studio e commitar a task de Sprint, que usa os mesmos arquivos e ainda não foi commitada.
2. Teste de viabilidade no Studio com protótipo descartável (A e, se falhar, B):
   - túnel de 4 studs de altura e 1 bloco de largura, curto e longo, reto, na diagonal e em curva;
   - entrar e sair na borda do teto;
   - agachar e levantar parado, andando, ao cair e na borda de um bloco;
   - desníveis do mapa;
   - 2 jogadores com latência simulada: o outro vê a descida e o tiro acerta onde o corpo aparece;
   - aparência das pernas vistas pelos outros, inclusive sobre uma ponte de blocos.

   Passa se atravessar 10 vezes seguidas sem travar nem quicar, no PC e no emulador de celular. Registrar a opção escolhida nesta task e descartar o protótipo.
3. Criar `src/shared/CrouchConfig.luau` (descida, velocidade, transição, recuo, teclas, nome do atributo `IsCrouching`, mola e pose dos quadris) e o módulo compartilhado de checagem de espaço para levantar (`src/shared/Modules/CrouchSpaceModule.luau`): volume sobre o personagem até a altura em pé, só peças com colisão, ignorando personagens e acessórios.
4. Server:
   - `src/server/Crouch/CrouchService.luau` e `CrouchController.server.luau`;
   - remote `SetCrouching` (`RemoteFunction`, retorno `{ Success, Message }`) em `default.project.json`;
   - validar no handler: argumento booleano, personagem vivo, fora do ar para agachar, espaço livre para levantar e intervalo mínimo entre começos. Desligar o atributo e liberar a velocidade na morte e na remoção do personagem;
   - publicar o atributo `IsCrouching` e aplicar o valor final da altura;
   - nova origem `"Crouch"` em `src/server/Movement/WalkSpeedService.luau`;
   - inicializar o service em `src/server/init.server.luau`.
5. Client, em `src/client/Crouch/` (mesmo padrão de `src/client/Sprint/`): estado, comunicação, `Ctrl`, botão `Crouch`, transição suave com `SpringModule`, pulo (levantar ou bloquear), levantar sozinho ao sair do teto, não agachar no ar e voltar a agachar se o server recusar o levantar.
6. Pose das pernas agachado e andando agachado, aplicada a todos os personagens em todos os clients (junto de `src/client/Aim/AimPose.luau`), com `SpringModule`. Os valores de pé das juntas são fixos, para quem entra depois não tomar a pose agachada como original. O andar agachado é só visual.
7. Integrar com a corrida (`src/server/Sprint/SprintService.luau` e `src/client/Sprint/SprintServiceClientController.client.luau`) e reduzir o recuo visual em `src/client/ViewModel/ViewModel.luau`.
8. Ajustar `src/shared/Modules/BlockSpaceModule.luau`: a posição dos pés (`hasClearedCell` e `isStanding`) passa a considerar o `HipHeight`.
9. Atualizar `docs/game-design.md`: nova seção "Agachar" e ajuste da frase "O personagem não agacha", da seção Corrida, que vale só para a corrida.
10. Rodar `stylua src`, `selene src` e `rojo build`.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Teclado | Segurar e soltar o `Ctrl` esquerdo | Agacha e levanta suavemente em cerca de 0,15 s |
| 2 | Toque | No emulador, tocar em `Crouch` duas vezes | Liga e desliga; o botão fica à esquerda do `Aim` sem cobrir outros |
| 3 | Esconderijo | Agachar atrás de 1 bloco e receber tiros de frente; depois levantar | Agachado não é atingido e não vê por cima; em pé enxerga por cima |
| 4 | Área de acerto | Com 2 jogadores, atirar no agachado, acima dele, na cabeça e nas pernas | Acerta só onde o corpo aparece; o tiro na cabeça dá dano de cabeça |
| 5 | Visão dos outros | O segundo jogador observa agachar, andar e levantar, mirando para cima e para baixo | Pose correta, braços com o item e cabeça seguindo a mira |
| 6 | Entrada tardia | Entrar com alguém já agachado e depois vê-lo levantar | Vê agachado e depois em pé, sem juntas tortas |
| 7 | Túnel | Atravessar túnel de 4 studs reto, diagonal e em curva | Passa sem travar nem quicar |
| 8 | Sob o teto | Dentro do túnel, soltar o `Ctrl` (ou desligar o botão), pular e depois sair | Continua agachado, o pulo não faz nada e levanta sozinho ao sair |
| 9 | Pulo livre | Agachado em área aberta, pular pelo teclado e pelo botão do Roblox | Levanta, pula e o `Crouch` desliga; com `Ctrl` segurado, agacha ao pousar |
| 10 | No ar | Apertar `Ctrl` durante um pulo ou queda | Só agacha ao pousar |
| 11 | Velocidade | Andar agachado, mirando e sem mirar | 8 nos dois casos; volta a 16 (ou 12 mirando) ao levantar |
| 12 | Ações | Agachado, atirar, mirar, recarregar, cavar, colocar bloco e trocar de item | Tudo funciona e o personagem continua agachado |
| 13 | Recuo | Atirar em pé e agachado, mirando e sem mirar | Recuo visual menor agachado; o ponto atingido não muda |
| 14 | Corrida | `Shift` e depois `Ctrl`; `Ctrl` e depois `Shift`; o mesmo com os botões; soltar o `Ctrl` com `Shift` segurado | Vence o último comando, sem alternar sozinho; a corrida volta após 0,3 s ao soltar o `Ctrl` |
| 15 | Corrida sob teto | Dentro do túnel, apertar `Shift` e sair segurando | Não levanta nem corre dentro; corre ao sair |
| 16 | Bloco sobre agachado | Colocar um bloco na célula acima de um agachado e tentar na célula dele | Acima é colocado e ele não levanta; na célula dele é recusado |
| 17 | Bloco sob os pés | Agachado, colocar um bloco embaixo de si, pulando | Mesma regra de quem está em pé |
| 18 | Morte e reset | Morrer, resetar e trocar de time agachado, inclusive no túnel | Renasce em pé, a 16, com o botão desligado |
| 19 | Pedido inválido | Pelo command bar do client, chamar `SetCrouching` com tipo errado, morto, em rajada e para levantar sob o teto | O server recusa sem erro no console |

## Critérios de aceite

- [ ] O `Ctrl` esquerdo segurado e o botão `Crouch` agacham e levantam, com transição suave de cerca de 0,15 s.
- [ ] O topo da cabeça desce a 3,5 studs, e a câmera e a área de acerto acompanham.
- [ ] Agachado atrás de 1 bloco, o jogador não é atingido de frente.
- [ ] Os outros jogadores veem o personagem agachado e andando agachado, inclusive quem entra depois.
- [ ] A velocidade agachado é 8, aplicada pelo server, inclusive mirando.
- [ ] O jogador passa por um vão de 1 bloco no nível do chão sem travar nem quicar.
- [ ] Sem espaço acima, não levanta nem pula, e levanta sozinho ao sair se não houver comando de agachar.
- [ ] Com espaço livre, o pulo levanta, pula e desliga o botão.
- [ ] Entre agachar e correr, vale o último comando, sem alternância sozinha.
- [ ] O recuo visual é menor agachado, sem mudar precisão, dano ou cadência.
- [ ] Atirar, mirar, recarregar, cavar e colocar blocos funcionam agachado.
- [ ] Morte, reset e troca de time limpam o estado.

## Checklist

### Implementação
- [ ] 1. Task de Sprint validada e commitada
- [ ] 2. Teste de viabilidade concluído e opção (A ou B) registrada
- [x] 3. `CrouchConfig` e módulo de checagem de espaço
- [x] 4. Server: service, controller, remote, velocidade e inicialização
- [x] 5. Client: estado, entradas, botão, transição e pulo
- [x] 6. Pose das pernas e andar agachado para todos
- [x] 7. Integração com a corrida e redução do recuo
- [x] 8. `BlockSpaceModule` considerando o `HipHeight`
- [x] 9. GDD atualizado
- [x] 10. `stylua`, `selene` e build do Rojo

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-26, só análise de código: incompleto. Nenhum bug confirmado; `selene` e build passaram. Falta o teste em jogo.
- Suspeitas a conferir no Studio, com latência: pular logo na saída do túnel pode agachar de novo no ar; `Shift` e `Ctrl` juntos podem deixar o item abaixado a 16 se os remotes chegarem fora de ordem; sobe e desce ao pousar; em celular pequeno (568x320) o botão `Crouch` pode cobrir a mira.
- Regras a confirmar: no toque, agachado e parado, o botão `Sprint` não levanta (o `Shift` levanta); caindo agachado, pular levanta no ar sem pular.
- 2026-12-30, análise de código: **sucesso**, pelas regras atuais do GDD (tecla `C`, deitado, velocidade 6). Nenhum bug na leitura; `stylua`, `selene` e build passaram.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: tecla `C` e toque, altura da câmera, velocidade 6, teto, pulo, corrida e pedidos inválidos. Falta: tiro no deitado, visão dos outros e entrada tardia.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **passou**. Passou o que faltava: o tiro acerta o corpo deitado e passa na altura de quem está em pé; os outros veem o personagem deitado, inclusive quem entrou depois.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **2026-12-26, a pedido:** a tecla passou de `Ctrl` esquerdo para `C`. Onde esta task diz `Ctrl`, leia `C`. 
- **Reativado em 2026-12-26, a pedido:** `CrouchConfig.IsEnabled = true`. Agachar passou a deitar e rastejar: velocidade 6, todas as ações liberadas, câmera e área de acerto no chão (regras no GDD, seção Agachar). Descrição, plano e critérios acima são da versão agachada.
- **`C` como toggle (a pedido):** um aperto deita, outro levanta; teclado e botão `Crouch` dividem o mesmo estado, que não desliga ao trocar de tipo de entrada.
- **Rastejar, como foi feito:** tronco pela `RootJoint`, `HipHeight` -1,8; cabeça e braços compensam no `AimPose`; o raio do tiro, da mira e da pá ignora a `HumanoidRootPart` de quem está deitado. Em Play, sem latência, o server viu tronco e pernas a 0,55 stud do chão, cabeça a 1,05 e velocidade 6. Faltam: túnel, parede, levantar, tiro em deitado, emulador de celular e 2 jogadores.
- **Passo 2 concluído: abordagem A (`HipHeight` -1,5).** No Studio, em Play, sem latência: 10 passagens a 8 studs/s em túnel de 4 studs curto, longo, a 45 graus e em L, sem travar nem quicar (raiz constante em 1,5; topo da cabeça em 3,5). Zigue-zague contra as paredes, pulo e descida de degrau também passaram.
- Limitação da abordagem A: agachado só se sobe degrau de até 0,5 stud (1 stud já barra, como o spawn). Em pé nada muda.
- Do passo 2 falta: emulador de celular e 2 jogadores com latência.
- O passo 1 (commit da Sprint) não foi feito, a pedido.
- O botão de toque comum ao `Sprint` e ao `Crouch` fica em `src/client/Input/ToggleButton.luau`.
- **Pose no server (decisão após o code review):** o server aplica a mesma pose dos quadris (`src/shared/Modules/CrouchPoseModule.luau`), para o tiro acertar as pernas onde aparecem; os clients suavizam a transição. No Studio, o raycast do server acertou as duas pernas à frente e atrás do tronco.
- **Balanço do andar agachado:** não diverge na amplitude. Andando, a perna direita variou de -105 a 14 graus em relação ao tronco, no server e no client. Só a fase pode atrasar pela latência (não medido).
- As pernas de quem está agachado não ocupam célula (`BlockSpaceModule`), para a pose no server não recusar blocos à frente ou atrás.
- Saída de túnel com latência: `CeilingExitDelay` de 0,25 s, contado da primeira checagem livre. Com 234 ms de ping, levantou sem sobe e desce, 0,28 s depois de sair do teto (uma passagem).
- O braço que segura um item pode ocupar a célula à frente, em pé ou agachado.
- Como não há joelho no R6, as pernas podem atravessar um pouco o chão. A pose é ajustada visualmente no Studio.
- Como na corrida, não há anti-cheat de movimento: a velocidade e a altura são definidas pelo server, mas a física é do client.
- Atalhos com `Ctrl` (como `Ctrl` + `W`) podem ser capturados pelo Studio durante o teste.
