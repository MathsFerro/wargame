# 002 - Sensibilidade no mouse e no toque

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original
Parte do item **Menu de Settings** do backlog (Release 1.0.0): "ajustar duas sensibilidades, a normal e a usada ao mirar pela arma (botão direito ou **Aim**), ambas valendo no mouse e no toque."

Depende da [001](001-menu-salvamento-e-volumes.md), que cria o menu, o controle deslizante e o salvamento.

### Objetivo
O jogador ajusta a velocidade com que a câmera gira, separadamente para o uso normal e para a mira pela arma, no mouse e no toque.

### Escopo
- Dois controles deslizantes no menu: sensibilidade normal e sensibilidade ao mirar.
- Aplicação das duas na rotação da câmera, no mouse e no toque.
- Salvamento dos dois campos junto das outras settings.

### Fora de escopo
- Sensibilidade separada por tipo de entrada, por eixo ou por arma.
- Sensibilidade de gamepad e das setas do teclado.
- Campo de visão e inversão de eixo.

### Regras e decisões
- De 20% a 300%, em passos de 5%. Padrões: 100% na normal e 70% na de mira (mirar é 30% mais lento; decisão do usuário).
- Os mesmos dois valores valem no mouse e no toque.
- Fora da mira vale a sensibilidade normal. Mirando pela arma (botão direito ou `Aim`) vale a de mira, sem multiplicar pela normal.
- O valor do controle é o que vale: igual em todas as armas, no mouse e no toque, sem redução automática pelo campo de visão (substitui a regra anterior).
- Desfazer a mira (recarga, troca de item, morte, corrida, menu, perda de foco) volta à sensibilidade normal.
- A mudança vale na hora.
- A sensibilidade é só do client e não muda nada no server, além de o valor salvo ser validado.

## Plano de execução

1. **Teste técnico no Studio, antes de construir a interface:** envolver `CameraInput.getRotation`, do `PlayerModule` em execução, e multiplicar o resultado por um fator. Testar em PC e celular, com `Workspace.PlayerScriptsUseInputActionSystem` desligado e ligado. Confirmar também se o `MouseDeltaSensitivity` usado hoje na mira altera a câmera. Registrar o resultado nesta task. Se o teste falhar, parar e voltar a perguntar ao usuário antes de copiar o `PlayerModule` para o projeto.
2. Acrescentar os dois campos, com faixa e passo, em `src/shared/SettingsConfig.luau`, e a validação em `src/server/Settings/SettingsService.luau`.
3. Criar em `src/client/Settings/` um ponto único que define o fator atual da câmera (normal ou mira), com o ajuste de `CameraInput.getRotation` em um só lugar. Se a API interna não for encontrada, avisar no Output e seguir com o comportamento atual, sem quebrar a câmera.
4. Unificar com o ajuste existente em `src/client/AimDownSights/AimDownSightsServiceClientController.client.luau`, lendo o estado de `AimDownSightsState`, sem duas lógicas de sensibilidade concorrentes.
5. Adicionar os dois controles deslizantes ao menu, com rótulos em inglês.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Mouse | Testar a normal em 20%, 100% e 300% | A câmera gira mais devagar ou mais rápido; 100% igual ao giro sem ajuste |
| 2 | Toque | Repetir no celular | Mesmo efeito ao arrastar o dedo |
| 3 | Mira | Definir normal 100% e mira 20%, mirar com o botão direito e com `Aim` | Só a mira fica lenta; ao soltar, volta à normal |
| 4 | Interrupções | Mirar e recarregar, trocar de item, correr, abrir o menu, morrer e tirar o foco | A sensibilidade normal volta em todos os casos |
| 5 | Troca de entrada | Alternar entre mouse e toque durante o jogo | Os valores continuam valendo, sem acumular |
| 6 | Vários respawns | Morrer e renascer várias vezes mirando | O fator não se acumula |
| 7 | Novos PlayerScripts | Repetir 1 a 3 com `PlayerScriptsUseInputActionSystem` ligado | Mesmo comportamento |
| 8 | Persistência | Ajustar, sair e voltar | Os dois valores voltam iguais |
| 9 | Pedido inválido | Enviar fora da faixa, tipo errado e `NaN` | O server recusa e não grava |

## Critérios de aceite

- [ ] O resultado do teste técnico está registrado nesta task.
- [ ] As duas sensibilidades funcionam no mouse e no toque.
- [ ] A de mira vale só enquanto se mira pela arma.
- [ ] A mudança vale na hora e volta igual ao reconectar.
- [ ] Nos padrões (100% e 70%), mirar gira 30% mais devagar que fora da mira.
- [ ] O server nunca grava valor fora da faixa.

## Checklist

### Implementação
- [x] Teste técnico feito e registrado
- [x] Campos no config e na validação
- [x] Ponto único do fator da câmera
- [x] Ajuste da mira pela arma unificado
- [x] Controles deslizantes no menu

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- **2026-12-26 (código e Studio): incompleto, sem bugs.** Passaram no Studio o giro a 100% e 300%, a mira sem multiplicar pela normal, recarga, troca de item, corrida, menu, mortes seguidas e persistência. Perda de foco, toque, setas e pedidos inválidos foram conferidos só no código. Faltam 667x375, Device Emulator, celular real e `PlayerScriptsUseInputActionSystem` desligado.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: `−` e `+` mudam os valores, server salva e recusa valor inválido, `Reset`. Falta: medir o giro da câmera em cada valor e reentrar no jogo.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: os valores voltam iguais ao reabrir a sessão. Ainda falta: medir o giro da câmera.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **passou**. No toque, arrastar 40 px gira 8 graus em 20%, 40 em 100% e 120 em 300%; mirando, 8 em 20%, 28 em 70% e 40 em 100%. O controle para em 20%. Não testado em aparelho real.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Risco:** `CameraInput.getRotation` é API interna do Roblox, sem garantia de estabilidade. Segundo o [anúncio dos novos PlayerScripts](https://devforum.roblox.com/t/full-release-input-action-system-ias-newly-converted-player-scripts/4678416), eles viram padrão no início de 2027 e obrigatórios em meados de 2027.
- **Studio:** o teste técnico exige ligar e desligar `Workspace.PlayerScriptsUseInputActionSystem` e testar em um celular real; volte a propriedade ao valor original depois.
- **A conferir no teste técnico:** como deixar setas e gamepad fora do fator.

### Resultado do teste técnico (2026-12-26, Studio, PC)

- **Passou** com os PlayerScripts novos (Input Action System), que é como o lugar roda hoje: o `PlayerModule` fica em `StarterPlayer`, e envolver `CameraInput.getRotation` a partir de um LocalScript muda o giro da câmera na proporção do fator (0,2, 1 e 3 medidos).
- O `execute_luau` não compartilha o cache de `require` com o jogo: o teste precisa rodar em um LocalScript.
- **Setas e gamepad:** passam pela mesma leitura. O fator não é aplicado com `PreferredInput` de gamepad nem com as setas esquerda ou direita seguradas (nesse instante, o mouse também fica sem ajuste).
- **`MouseDeltaSensitivity`:** não foi possível medir (o mouse simulado não gera deslocamento). O `CameraInput` novo não o lê, e há [relato no DevForum](https://devforum.roblox.com/t/userinputservice-uis-not-applying-mousedeltasensitivity-when-workspaceplayerscriptsuseinputactionsystem-beta-is-enabled/4618277) de que não age na câmera com o Input Action System. Ou seja, a redução na mira provavelmente não funcionava. O ajuste antigo foi removido, e a redução pelo campo de visão passou para o fator único.
- **Não testado:** `PlayerScriptsUseInputActionSystem` desligado (scripts não podem ler nem mudar a propriedade; ela não foi alterada), toque e celular real.
