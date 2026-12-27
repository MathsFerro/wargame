# 001 - Instruções de teclas no PC

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

Item do backlog (Release 1.0.0):

> **Instruções de teclas no PC:** textos no lado direito da tela, um por linha (`[B] Loadout`, `[Shift] Sprint`, `[Y] Settings`), só para quem joga com mouse e teclado. Cada linha aparece apenas quando a tecla age: `Sprint` some com o jogador morto e antes do primeiro spawn, e todas somem na tela de loadout e no menu de Settings. Inclui a tecla nova `B`, que abre a tela de loadout vivo ou morto: morto, vale como o botão `Edit Loadout`; vivo, a troca passa a valer no próximo nascimento, sem matar o jogador, com o pedido validado no server. Como fechar a tela aberta em vida (ela não tem botão de fechar), se `B` também a fecha, o que fica bloqueado enquanto ela está aberta, a altura dos textos no lado direito e o visual deles: a definir. _(Dificuldade: Média · Custo: M)_

### Objetivo

Quem joga com mouse e teclado descobre, olhando para a tela, quais teclas pode usar naquele momento.

### Escopo

- Três linhas de texto na borda direita: `[B] Loadout`, `[Shift] Sprint` e `[Y] Settings`.
- Visibilidade por linha, conforme o dispositivo, os menus abertos e o jogador vivo ou morto.
- Teste no Studio da tecla `B`, que já está implementada.

### Fora de escopo

- Qualquer mudança na tecla `B`, na tela de loadout ou no server.
- Outras teclas (`R`, `1` a `6`, `V`, `Ctrl`, botão direito).
- Dicas para toque ou gamepad.
- Remapear teclas ou esconder as dicas pelas settings.

### Regras e decisões

**Confirmadas com o usuário (2026-12-26)**

- A tecla `B` já está no código e no [GDD](../../game-design.md) (seção Loadout). Esta task faz os textos e testa o `B` como está. Os pontos "a definir" do backlog sobre fechar a tela e o que fica bloqueado já estão respondidos no GDD.
- Posição: meio da borda direita, uma linha por tecla, alinhadas à direita.
- Visual: texto limpo, branco com contorno escuro, inclusive a tecla (sem amarelo), sem fundo.

**Visibilidade**

| Linha | Aparece quando |
| --- | --- |
| `[B] Loadout` | vivo ou morto, com a tela de loadout e o Settings fechados |
| `[Shift] Sprint` | vivo, com a tela de loadout e o Settings fechados |
| `[Y] Settings` | vivo ou morto, com a tela de loadout e o Settings fechados |

- Só aparecem com mouse e teclado (`PreferredInput`), e acompanham a troca de dispositivo durante o jogo.
- Antes do primeiro spawn a tela de loadout está aberta, então nenhuma linha aparece.
- `Y` continua abrindo o Settings sobre a tela de loadout, mas a linha fica escondida, como pede o item.
- Morte inclui dano, reset, queda do mapa e troca de time.
- Os textos não capturam cliques nem toques.

**Comportamento do `B` já implementado (referência para o teste)**

- Vivo: abre a tela com o aviso em amarelo e o botão `Confirm`. `Confirm` ou `B` salvam a escolha e fecham, sem matar o jogador. A escolha vale no próximo nascimento.
- Morto: vale como o botão `Edit Loadout`.
- Não age com o chat em uso nem com o Settings aberto.
- Quem morre com a tela aberta passa para o `Deploy`.

## Plano de execução

1. Criar a config com a ordem das linhas, os rótulos, o nome exibido da tecla de corrida (`Shift`) e as medidas (`src/shared/KeyHintsConfig.luau`). As teclas vêm de `LoadoutConfig.ToggleKey`, `SettingsConfig.Menu.ToggleKey` e `MovementConfig.SprintKeys`. Fontes e cor do texto seguem o `SettingsConfig.Menu`.
2. Criar a UI, sem regra de negócio: lista vertical no meio da borda direita, com contorno no texto, sem capturar entrada e com `Destroy` (`src/client/KeyHints/KeyHintsHud.luau`).
3. Criar o script de entrada, que recalcula a visibilidade a partir do estado atual a cada mudança (`src/client/KeyHints/KeyHintsServiceClientController.client.luau`), usando:
   - `src/client/Input/KeyboardInput.luau` (`observe`) para o dispositivo;
   - `src/client/Input/ActionLock.luau` (`isLocked`, `onChanged`) para a tela de loadout e o Settings;
   - vida e morte no modelo de `src/client/Loadout/LoadoutServiceClientController.client.luau`, incluindo a queda do mapa (`AncestryChanged`).
4. Registrar as dicas em "Controles e interface" (`docs/game-design.md`).
5. Rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

Sem Remotes, dados ou mudança no server.

**Sem guia de UI:** `docs/refs/ui-guide.md` não existe. Avisar o usuário antes de criar a UI.

**Ação no Studio (usuário):** nenhuma além dos testes. Não há upload de assets.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Entrar no PC e tocar em `Deploy` | Nenhuma linha na tela de loadout; as três aparecem após o nascimento |
| 2 | Morte | Morrer, resetar e cair do mapa | Ficam `B` e `Y`; `Sprint` volta ao renascer |
| 3 | Settings | Abrir e fechar com `Y`, vivo e morto | Todas somem e voltam com as linhas certas |
| 4 | `B` vivo, com troca | Apertar `B`, equipar outra arma e tocar em `Confirm` | Não morre; a nova arma vem no próximo nascimento |
| 5 | `B` vivo, sem troca | Apertar `B` duas vezes | A tela abre e fecha, o cursor volta a ficar preso, os controles funcionam e as linhas voltam |
| 6 | `B` morto | Morrer, apertar `B` e esperar a contagem | Abre com `Deploy` e não renasce sozinho |
| 7 | Morrer com a tela aberta | Abrir com `B` vivo e morrer antes de confirmar | Passa para o `Deploy` com a contagem |
| 8 | Chat e Settings | Digitar `b` e `y` no chat; apertar `B` com o Settings aberto | Nada abre |
| 9 | Toque | Emulador de celular; depois voltar para mouse e teclado | Sem linhas no toque; voltam com o teclado |
| 10 | Sobreposição | Janela pequena no PC, com o killfeed em 5 linhas | Não cobre mira, killfeed nem barra de itens |
| 11 | Pedido inválido vindo do client | Na Command Bar do client, chamar `SaveLoadout` com id falso e slot trocado | `{ Success = false }` e a escolha anterior é mantida |

## Critérios de aceite

- [ ] As linhas aparecem só com mouse e teclado, no meio da borda direita, alinhadas à direita.
- [ ] O texto, inclusive a tecla, é branco com contorno escuro e sem fundo.
- [ ] `Sprint` some com o jogador morto, e as três somem na tela de loadout, antes do primeiro spawn e no Settings.
- [ ] As linhas não bloqueiam cliques nem cobrem a mira, o killfeed ou a barra de itens.
- [ ] As teclas exibidas vêm das configs.
- [ ] A tecla `B` se comporta como o GDD descreve.

## Checklist

### Implementação

- [x] Config das dicas
- [x] UI das linhas
- [x] Visibilidade por dispositivo, menus e vida
- [x] `docs/game-design.md` atualizado

### Verificação

- [ ] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Há alterações não commitadas em arquivos de loadout e settings; esta task só cria arquivos novos em `src/`, para não interferir nelas.
- Com o chat em uso as teclas não agem, mas o item não pede para esconder as linhas nesse caso: elas continuam visíveis.
- Se o teste do `B` falhar, registrar em "Bugs encontrados" desta task.
- 2026-12-26: o usuário pediu para marcar como Done, sem QA. Os cenários de teste e os critérios de aceite ficam desmarcados porque não houve relato de teste no Studio.
- O code review pediu só a ordem dos `require`, já corrigida à mão. O `stylua` não está instalado nesta máquina e não rodou.
- Possível sobreposição com o killfeed em janela baixa (cerca de 430 px de altura ou menos); se aparecer, descer as linhas pelo `KeyHintsConfig`.
- 2026-12-26: ajuste pedido pelo usuário, que substitui a posição e a ordem descritas acima: canto inferior direito e linhas do texto mais curto para o mais longo (`[B] Loadout`, `[Y] Settings`, `[Shift] Sprint`). Falta testar no Studio.
- 2026-12-26: a pedido do usuário, `[C] Crouch` entra no topo da lista, mas só com o agachar ativado (`CrouchConfig.IsEnabled`), que continua desligado.
- 2026-12-26: o usuário confirmou a task como Done e o item foi marcado no backlog.
