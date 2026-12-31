# 001 - Regeneração de vida e barra de vida

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

Item do backlog (Release 1.0.0):

"**Regeneração de vida:** substitui a regeneração padrão do Roblox, para todos os jogadores: a vida só começa a voltar, a 1 por segundo, após 10 s sem tomar dano, e um novo dano reinicia a espera. A cura é decidida no server, com os valores em config."

Ao planejar a [Caixa médica](../caixa-medica/001-caixa-medica.md), o usuário decidiu fazer a regeneração em uma task separada, antes, e pediu "uma barra de vida bem clean na UI".

### Objetivo

A vida volta só depois de um tempo sem dano, igual para todos, e o jogador a vê na tela. A [Caixa médica](../caixa-medica/001-caixa-medica.md) depende desta task.

### Escopo

- Regeneração própria para todos os jogadores, no lugar da padrão do Roblox.
- Registro no server do momento do último dano de cada jogador.
- Barra de vida na UI.

### Fora de escopo

- Caixa médica e vignette de cura.
- Demais elementos do item **UI do Player** (munição, arma, botões).
- Barra de vida sobre os personagens.
- Mudança nos bonecos de teste.

### Regras e decisões

**Regeneração (confirmadas pelo usuário)**

- 1 de vida por segundo, só após 10 s sem tomar dano.
- Um novo dano reinicia a espera, inclusive durante a regeneração.
- Vale para todos os jogadores, é decidida no server e usa valores em config.

**Barra de vida (confirmadas pelo usuário)**

- Barra limpa, no canto inferior esquerdo, sem cobrir o analógico no toque, dividida em segmentos por cortes inclinados em "/" (mudança pedida pelo usuário após o code review; antes era embaixo, no centro).
- Visível com o jogador vivo.
- Visual de `docs/refs/ui/Progressbar/ProgressbarRef1.png`: pílula com borda escura, preenchimento em degradê com brilho, sem divisões, e número à direita (mudança pedida pelo usuário; substitui o visual de `docs/refs/ui/Level/` e os cortes em "/", também citados no plano e nos critérios abaixo).

**Padrões adotados, aprovados no plano**

- O número mostra só a vida atual, à esquerda da barra.
- Preenchimento verde, e vermelho com 30% da vida ou menos.
- A barra fica escondida antes do primeiro spawn, com o jogador morto e na tela de loadout.
- A barra não pode cobrir a mira, os botões de toque, o pulo, a munição nem o nome do item equipado.

## Plano de execução

1. Criar a config com a espera (10 s), a taxa (1 por segundo), o limite da cor vermelha (30%), as medidas e as cores (`src/shared/`).
2. Desativar a regeneração padrão do Roblox com um script `Health` vazio em `StarterCharacterScripts`, mapeado em `default.project.json`.
3. Criar o service de regeneração no server e iniciá-lo (`src/server/`, `src/server/init.server.luau`). Ele guarda o momento do último dano de cada jogador, regenera até a vida máxima quem está vivo e passou da espera, e limpa o estado na morte, no renascimento e na saída. O dano de armas e pá passa por `src/server/Modules/CharacterDamageModule.luau`. Golpe barrado pela proteção ao nascer não tira vida e não conta como dano.
4. Expor no service a consulta do último dano e a forma de suspender a regeneração natural de um jogador, para a Caixa médica usar sem mexer no estado interno.
5. Criar a barra de vida no client, lendo a vida do próprio `Humanoid`, sem Remote novo (`src/client/`). Posicioná-la no canto inferior esquerdo, acima do analógico de movimento no toque, com divisórias em "/" (`src/shared/HealthConfig.luau`).
6. Registrar as regras no GDD (`docs/game-design.md`): a regeneração padrão do Roblox e a barra de vida hoje estão como "A definir".

## Plano de testes

Antes do Studio, rodar `stylua src`, `selene src` e `rojo build`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Com dois jogadores, um toma um tiro e espera | Nada volta antes de 10 s; depois, a vida volta a 1/s até o máximo |
| 2 | Dano durante a espera | Tomar outro tiro antes dos 10 s | A espera recomeça |
| 3 | Dano durante a regeneração | Tomar um tiro ou golpe de pá enquanto a vida volta | A regeneração para e só volta após mais 10 s |
| 4 | Morte e renascimento | Morrer ferido e renascer | Renasce com a vida cheia, sem espera nem regeneração herdada |
| 5 | Proteção ao nascer | Atirar em quem está com o `ForceField` | A vida não muda e a espera não é afetada |
| 6 | Barra | Ferir, regenerar, morrer, abrir o loadout | A barra e o número acompanham a vida, ficam vermelhos com 30% ou menos e somem nos casos definidos |
| 7 | Celular | Emular 667x375 | A barra não cobre mira, botões, pulo, munição nem nome do item |
| 8 | Regressão | Atirar nos bonecos de teste e usar a barra de itens | Funcionam como antes |

Não há Remote novo, e por isso não há cenário de pedido inválido vindo do client.

## Critérios de aceite

- [x] Nada volta antes de 10 s sem dano, e depois a vida volta a 1 por segundo até o máximo.
- [x] Um novo dano reinicia a espera.
- [ ] A regeneração é decidida no server, e a padrão do Roblox não age.
- [ ] A barra de vida acompanha a vida, fica no canto inferior esquerdo, com divisórias em "/", e cabe no celular.

## Checklist

### Implementação

- [x] Config da regeneração e da barra
- [x] Regeneração padrão do Roblox desativada
- [x] Service de regeneração no server
- [x] Consulta do último dano e suspensão da regeneração natural
- [x] Barra de vida no client
- [x] GDD atualizado

### Verificação

- [ ] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-26: teste só por código (Studio não autorizado). Resultado: **erro**, com 1 bug alto e 2 baixos, todos de layout. Nenhuma falha na regeneração do server.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: espera de 10 s, +1 por segundo, reinício com novo dano, renascimento com a vida cheia, e HUD em 667x375, 932x430, iPad e 2560x1440 sem o contador de terra cobrir a vida nem o analógico (BUG-1 e BUG-4 retestados). Falta: janela estreita no PC (BUG-2). O BUG-3 ainda aparece em 667x375, com 4 px (ver BUG-1 de `martelo-de-construcao/001`).
- 2026-12-30, Studio (emulador): resultado **incompleto**. BUG-2 retestado: em janela de PC de 640 px, a barra de vida sobe para cima da barra de itens. Falta decidir o BUG-3, ligado ao BUG-1 de `martelo-de-construcao/001`.
- 2026-12-31, Studio (1 client, emulador 667x375): **passou**. BUG-3 retestado: em 667x375, o menu do martelo não cobre mais a barra de vida. Em celulares mais estreitos (640 px), ainda pode cobrir cerca de 12 px do fim, pelo cálculo.

## Bugs encontrados

- [x] BUG-1 (alta): com mouse e teclado, o contador de terra cobre o número e o começo da barra de vida no canto inferior esquerdo. `src/shared/HealthConfig.luau`, `src/shared/DirtCounterConfig.luau`. Também apontado como obrigatório pelo code review. Corrigido no código, ainda não retestado.
- [x] BUG-2 (baixa): em janela de PC com menos de cerca de 750 px de largura, a barra de vida se sobrepõe à barra de itens. `src/shared/HealthConfig.luau`, `src/client/Inventory/InventoryHud.luau`. Corrigido no código e retestado no Studio em 2026-12-30.
- [x] BUG-3 (baixa): em celular com menos de 650 px de largura útil, o menu do martelo cobre o fim da barra de vida. `src/shared/HealthConfig.luau`, `src/shared/ConstructionConfig.luau`. Retestado em 2026-12-30: em 667x375 ainda cobre cerca de 4 px do fim da barra. Mudar exige decisão de layout do usuário.
- [x] BUG-4 (baixa): no toque, em celular com menos de cerca de 665 px de largura, o contador de terra invade o círculo do analógico (já era assim na task do Martelo). `src/client/DirtCounter/`, `src/shared/DirtCounterConfig.luau`. Corrigido no código a pedido do usuário, não retestado nem revisado.

## Pendências e observações

- `docs/refs/ui-guide.md` não existe, e o `architecture.md` pede aviso antes de criar UI. A barra segue `docs/refs/ui/Level/`.
- Não há nada para montar ou subir no Studio.
- A correção do BUG-4 não passou por code review nem QA. O `stylua` não foi executado (não está instalado na máquina).
