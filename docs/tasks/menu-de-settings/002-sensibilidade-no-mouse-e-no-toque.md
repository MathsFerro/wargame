# 002 - Sensibilidade no mouse e no toque

- **Status:** Pending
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
- De 20% a 300%, em passos de 5%, padrão 100%. Com 100%, o jogo se comporta como hoje.
- Os mesmos dois valores valem no mouse e no toque.
- Fora da mira vale a sensibilidade normal. Mirando pela arma (botão direito ou `Aim`) vale a de mira, sem multiplicar pela normal.
- A de mira se aplica sobre o comportamento atual: no mouse, continua a redução proporcional ao campo de visão; no toque, não há redução automática.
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
| 1 | Mouse | Testar a normal em 20%, 100% e 300% | A câmera gira mais devagar ou mais rápido; 100% igual a hoje |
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
- [ ] Com as duas em 100%, a câmera se comporta como hoje.
- [ ] O server nunca grava valor fora da faixa.

## Checklist

### Implementação
- [ ] Teste técnico feito e registrado
- [ ] Campos no config e na validação
- [ ] Ponto único do fator da câmera
- [ ] Ajuste da mira pela arma unificado
- [ ] Controles deslizantes no menu

### Verificação
- [ ] `stylua` nos arquivos alterados
- [ ] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Risco:** `CameraInput.getRotation` é API interna do Roblox, sem garantia de estabilidade. Segundo o [anúncio dos novos PlayerScripts](https://devforum.roblox.com/t/full-release-input-action-system-ias-newly-converted-player-scripts/4678416), eles viram padrão no início de 2027 e obrigatórios em meados de 2027.
- **Studio:** o teste técnico exige ligar e desligar `Workspace.PlayerScriptsUseInputActionSystem` e testar em um celular real; volte a propriedade ao valor original depois.
- **A conferir no teste técnico:** como deixar setas e gamepad fora do fator.
