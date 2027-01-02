# Status das tasks

Quadro kanban das tasks criadas pela skill `/new-feature`. Cada task aparece em uma única coluna, como uma linha `- [NNN - Nome da task](tasks/<feature>/NNN-nome-da-task.md) · Release X.Y.Z`, que muda de coluna conforme avança. A release é a seção do [backlog.md](backlog.md) em que está o item que originou a task.

## Fluxo

| Coluna | A task entra quando | Próximo passo |
| --- | --- | --- |
| Pending | é criada | implementar |
| Dev Doing | a implementação ou uma correção começa | `roblox-developer` |
| Dev Done | o desenvolvedor entrega o relatório | conferir e marcar o checklist |
| Test Pending (code) | o checklist de implementação está marcado | code review e QA de código |
| Test Doing (code) | o code review ou o QA de código começa | corrigir ou aprovar |
| Test Pending (studio) | os testes de código terminam | testar no Studio (usuário ou QA) |
| Test Done (studio) | o teste no Studio passa | validação final do usuário |
| Done | o usuário confirma a validação | commit e push |

- Quem move a task é quem conduz a skill, não os subagentes. A cada mudança, mova a linha e atualize o campo **Status** da task com o nome da coluna.
- A task passa por todas as colunas, mesmo que fique pouco tempo em uma delas.
- Se um teste ou a validação falhar e houver correção, a task volta para **Dev Doing** e percorre o fluxo de novo.
- Nenhuma task vai para **Done** sem a confirmação do usuário. Ao ir para **Done**, a novidade dela para o jogador é registrada em `src/shared/UpdatesConfig.luau`, ou a task recebe "nenhuma" ou "já coberta pelo resumo da 1.0.0" (etapa 5 de `.claude/skills/start-dev-pending/implementation.md`).
- Todo bug registrado pelo QA entra na seção **Bugs encontrados** da task.

## Pending

## Dev Doing

- [009 - Mapa da ponte](tasks/mapa/009-mapa-da-ponte.md) · Release 1.0.0

## Dev Done

## Test Pending (code)

- [001 - Modelos e ícones low poly dos itens](tasks/modelos-low-poly/001-modelos-e-icones-low-poly.md) · Release 1.0.0
- [008 - Cavar o chão até a bedrock](tasks/mapa/008-cavar-o-chao.md) · Release 1.0.0

## Test Doing (code)

- [001 - Menus no modelo 14](tasks/redesign-dos-menus/001-menus-no-modelo-14.md) · Release 1.0.0

## Test Pending (studio)

- [004 - Alerta de bandeira roubada](tasks/captura-a-bandeira/004-alerta-de-bandeira-roubada.md) · Release 1.0.0
- [001 - Aba de Updates](tasks/novidades-por-versao/001-aba-de-updates.md) · Release 1.0.0

## Test Done (studio)

- [002 - Navegação](tasks/bots/002-navegacao.md) · Release 1.0.0

## Done

- [001 - Leaderboard global (Top 100)](tasks/leaderboard/001-leaderboard-global.md) · Release 1.0.0 · Testada em 01/01/2027 10:20 · Concluída em 01/01/2027 10:20
- [008 - Arma Vector](tasks/novas-armas/008-arma-vector.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [007 - Novas armas primárias](tasks/novas-armas/007-novas-armas-primarias.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [006 - Novas armas secundárias](tasks/novas-armas/006-novas-armas-secundarias.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [005 - Rifle de ferrolho Kar98k](tasks/novas-armas/005-kar98k.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [004 - Rifle de precisão AWM](tasks/novas-armas/004-awm.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [003 - Escopeta M870](tasks/novas-armas/003-m870.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [002 - Metralhadora M249](tasks/novas-armas/002-m249.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - MP5 e novos níveis das primárias](tasks/novas-armas/001-mp5-e-novos-niveis.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Granada](tasks/granada/001-granada.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [002 - Liberação de itens com Robux](tasks/desbloqueio-de-itens/002-liberacao-com-robux.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Respawn em 8 segundos e Self-revive](tasks/self-revive/001-respawn-em-8-segundos-e-self-revive.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [002 - XP por arma (só salvamento)](tasks/xp-e-level/002-xp-por-arma.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - XP e Level](tasks/xp-e-level/001-xp-e-level.md) · Release 1.0.0 · Testada em 01/01/2027 08:23 · Concluída em 01/01/2027 09:06
- [001 - Aim assist e tiro automático no Mobile](tasks/assistencia-de-mira/001-aim-assist-e-tiro-automatico.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [002 - 2x XP pessoal](tasks/racao/002-xp-pessoal.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Ração](tasks/racao/001-racao.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Starter Pack](tasks/starter-pack/001-starter-pack.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Mais capacidade de terra (compra com Robux)](tasks/capacidade-de-terra/001-capacidade-de-terra.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Passe VIP](tasks/vip/001-passe-vip.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Pá com terra em dobro](tasks/pa-com-terra-em-dobro/001-pa-com-terra-em-dobro.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Participantes e preenchimento](tasks/bots/001-participantes-e-preenchimento.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Botões de toque mais limpos no Mobile](tasks/botoes-de-toque/001-botoes-de-toque-mais-limpos.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [001 - Binóculo](tasks/binoculo/001-binoculo.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [006 - Construção com hits do martelo](tasks/martelo-de-construcao/006-construcao-com-hits-do-martelo.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [005 - Parede com porta e Escada vertical](tasks/martelo-de-construcao/005-parede-com-porta-e-escada-vertical.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [004 - Chão de madeira e Parede com janela](tasks/martelo-de-construcao/004-chao-de-madeira-e-parede-com-janela.md) · Release 1.0.0 · Testada em 01/01/2027 05:48 · Concluída em 01/01/2027 09:06
- [004 - Captura a Bandeira](tasks/bots/004-captura-a-bandeira.md) · Release 1.0.0 · Testada em 01/01/2027 04:20 · Concluída em 01/01/2027 09:06
- [003 - Combate](tasks/bots/003-combate.md) · Release 1.0.0 · Testada em 01/01/2027 01:42 · Concluída em 01/01/2027 09:06
- [007 - Reparo de construções com o martelo](tasks/martelo-de-construcao/007-reparo-de-construcoes.md) · Release 1.0.0 · Concluída em 31/12/2026 20:07
- [001 - Killfeed](tasks/killfeed/001-killfeed.md) · Release 1.0.0 · Concluída em 31/12/2026 14:29
- [002 - Monte central escavável](tasks/mapa/002-monte-central-escavavel.md) · Release 1.0.0 · Concluída em 31/12/2026 14:14
- [004 - Morro central com túnel](tasks/mapa/004-morro-central-com-tunel.md) · Release 1.0.0 · Concluída em 31/12/2026 14:14
- [001 - Janela da loja](tasks/menu-de-shop/001-janela-da-loja.md) · Release 1.0.0 · Concluída em 31/12/2026 14:14
- [001 - Regeneração de vida e barra de vida](tasks/regeneracao-de-vida/001-regeneracao-de-vida-e-barra-de-vida.md) · Release 1.0.0 · Concluída em 31/12/2026 13:57
- [001 - Martelo, parede e rampa](tasks/martelo-de-construcao/001-martelo-parede-e-rampa.md) · Release 1.0.0 · Concluída em 31/12/2026 13:57
- [006 - Mapa Desfiladeiro, votação de mapa e tela de loading](tasks/mapa/006-mapa-desfiladeiro-e-votacao.md) · Release 1.0.0 · Concluída em 31/12/2026 13:57
- [005 - Mapa de trincheiras](tasks/mapa/005-mapa-de-trincheiras.md) · Release 1.0.0 · Concluída em 31/12/2026 13:57
- [007 - Mapa de floresta](tasks/mapa/007-mapa-de-floresta.md) · Release 1.0.0 · Concluída em 31/12/2026 07:16
- [002 - Loja como aba do loadout](tasks/menu-de-shop/002-loja-como-aba-do-loadout.md) · Release 1.0.0 · Concluída em 31/12/2026 07:16
- [003 - Construção livre com encaixe](tasks/martelo-de-construcao/003-construcao-livre-com-encaixe.md) · Release 1.0.0 · Concluída em 31/12/2026 07:16
- [001 - Granada de fumaça](tasks/granada-de-fumaca/001-granada-de-fumaca.md) · Release 1.0.0 · Concluída em 30/12/2026 23:44
- [001 - Estrutura de gadgets](tasks/gadgets/001-estrutura-de-gadgets.md) · Release 1.0.0 · Concluída em 30/12/2026 23:42
- [003 - Reinício do mapa](tasks/captura-a-bandeira/003-reinicio-do-mapa.md) · Release 1.0.0 · Concluída em 30/12/2026 23:42
- [002 - Partida e resultado](tasks/captura-a-bandeira/002-partida-e-resultado.md) · Release 1.0.0 · Concluída em 30/12/2026 23:42
- [001 - Mapa plano com barreiras, bases e decoração](tasks/mapa/001-mapa-plano-com-barreiras-bases-e-decoracao.md) · Release 1.0.0 · Concluída em 30/12/2026 23:22
- [001 - Escala base e HUD](tasks/responsividade/001-escala-base-e-hud.md) · Release 1.0.0 · Concluída em 30/12/2026 23:22
- [001 - Scoreboard](tasks/scoreboard/001-scoreboard.md) · Release 1.0.0 · Concluída em 30/12/2026 23:22
- [001 - Aba de Profile no loadout](tasks/tela-de-profile/001-aba-de-profile-no-loadout.md) · Release 1.0.0 · Concluída em 30/12/2026 23:22
- [004 - Menu amigável para crianças no mobile](tasks/menu-de-settings/004-menu-amigavel-para-criancas-no-mobile.md) · Release 1.0.0 · Concluída em 30/12/2026 23:22
- [003 - Gráficos Low/High](tasks/menu-de-settings/003-graficos-low-high.md) · Release 1.0.0 · Concluída em 30/12/2026 23:22
- [002 - Sensibilidade no mouse e no toque](tasks/menu-de-settings/002-sensibilidade-no-mouse-e-no-toque.md) · Release 1.0.0 · Concluída em 30/12/2026 23:22
- [002 - Escolha de time e novo placar](tasks/sistema-de-times/002-escolha-de-time-e-placar.md) · Release 1.0.0 · Concluída em 30/12/2026 23:22
- [002 - Tela de loadout no padrão da referência](tasks/loadout/002-tela-de-loadout-no-padrao-da-referencia.md) · Release 1.0.0 · Concluída em 30/12/2026 23:22
- [001 - Sistema de times (Azul e Red)](tasks/sistema-de-times/001-sistema-de-times.md) · Release 1.0.0 · Concluída em 30/12/2026 22:19
- [001 - Contagem de estatísticas](tasks/estatisticas-do-jogador/001-contagem-de-estatisticas.md) · Release 1.0.0 · Concluída em 30/12/2026 22:19
- [001 - Desbloqueio de itens por nível](tasks/desbloqueio-de-itens/001-desbloqueio-por-nivel.md) · Release 1.0.0 · Concluída em 30/12/2026 22:19
- [001 - Caixa médica](tasks/caixa-medica/001-caixa-medica.md) · Release 1.0.0 · Concluída em 30/12/2026 22:19
- [001 - Caixa de Terra](tasks/caixa-de-terra/001-caixa-de-terra.md) · Release 1.0.0 · Concluída em 30/12/2026 22:19
- [001 - Bandeira e capturas](tasks/captura-a-bandeira/001-bandeira-e-capturas.md) · Release 1.0.0 · Concluída em 30/12/2026 22:19
- [001 - Inclinar para os lados (Lean)](tasks/lean/001-inclinar-para-os-lados.md) · Release 1.0.0 · Concluída em 30/12/2026 22:19
- [001 - Agachar](tasks/agachar/001-agachar.md) · Release 1.0.0 · Concluída em 30/12/2026 22:19
- [001 - Skin de soldado](tasks/skin-de-soldado/001-skin-de-soldado.md) · Release 1.0.0
- [003 - Segurar para cavar](tasks/destruicao-de-blocos/003-segurar-para-cavar.md) · Release 1.0.0
- [003 - Túneis abertos no monte](tasks/mapa/003-tuneis-no-monte.md) · Release 1.0.0
- [002 - Barricada de sacos de areia e Arame farpado](tasks/martelo-de-construcao/002-barricada-e-arame-farpado.md) · Release 1.0.0
- [001 - Armas dropadas na morte](tasks/armas-dropadas-na-morte/001-armas-dropadas-na-morte.md) · Release 1.0.0
- [001 - Capacete por time](tasks/capacetes/001-capacete-por-time.md) · Release 1.0.0
- [001 - Caixa de Shields](tasks/caixa-de-shields/001-caixa-de-shields.md) · Release 1.0.0
- [001 - Instruções de teclas no PC](tasks/instrucoes-de-teclas/001-instrucoes-de-teclas-no-pc.md) · Release 1.0.0
- [002 - Previsão do impacto dos próprios tiros](tasks/efeitos-de-disparo-e-impacto/002-previsao-do-impacto-dos-proprios-tiros.md) · Release 1.0.0
- [001 - Menu, salvamento e volumes](tasks/menu-de-settings/001-menu-salvamento-e-volumes.md) · Release 1.0.0
- [003 - Crosshair dinâmico e precisão das armas](tasks/sistema-de-tiro/003-crosshair-dinamico-e-precisao.md) · Release 1.0.0
- [001 - Efeitos de disparo e impacto](tasks/efeitos-de-disparo-e-impacto/001-efeitos-de-disparo-e-impacto.md) · Release 1.0.0
- [001 - Sistema de tiro](tasks/sistema-de-tiro/001-sistema-de-tiro.md) · Release 1.0.0
- [001 - Sistema de Sprint](tasks/sistema-de-sprint/001-sistema-de-sprint.md) · Release 1.0.0
- [001 - Coleta e colocação de blocos](tasks/coleta-e-colocacao-de-blocos/001-coleta-e-colocacao-de-blocos.md) · Release 1.0.0
- [001 - Mirar com a arma (1ª pessoa)](tasks/mirar-com-a-arma/001-mirar-com-a-arma.md) · Release 1.0.0
- [001 - Spring Module](tasks/spring-module/001-spring-module.md) · Release 1.0.0
- [002 - Pá, tiros nos blocos e pop](tasks/destruicao-de-blocos/002-pa-tiros-e-pop.md) · Release 1.0.0
- [001 - Sistema de destruição de blocos](tasks/destruicao-de-blocos/001-destruicao-de-blocos.md) · Release 1.0.0
- [001 - ViewModel em primeira pessoa](tasks/camera-em-primeira-pessoa/001-viewmodel-em-primeira-pessoa.md) · Release 1.0.0
- [001 - Câmera em terceira pessoa](tasks/camera-em-terceira-pessoa/001-camera-em-terceira-pessoa.md) · Release 1.0.0
- [002 - Rifle e troca de armas](tasks/sistema-de-tiro/002-rifle-e-troca-de-armas.md) · Release 1.0.0
- [001 - Tela de loadout e Deploy](tasks/loadout/001-tela-de-loadout-e-deploy.md) · Release 1.0.0
- [001 - Itens na mão vistos pelos outros jogadores](tasks/itens-na-mao/001-itens-na-mao-vistos-pelos-outros.md) · Release 1.0.0
- [001 - UI do Inventário](tasks/ui-do-inventario/001-ui-do-inventario.md) · Release 1.0.0
- [001 - Feedback de acerto e dano](tasks/feedback-de-acerto-e-dano/001-feedback-de-acerto-e-dano.md) · Release 1.0.0
