# CLAUDE.md

# Projeto: Chicken Royale

## Visão geral
Detalhes do game design: @docs/game-design.md

## Stack e ferramentas
- Luau
- Rojo 7.x, Wally e Rokit (`rokit.toml` fixa rojo, wally, stylua e selene; `rokit install` instala tudo)
- StyLua (`stylua.toml`) + Selene (`selene.toml`, `std = "roblox"`) + luau-lsp (usa o `sourcemap.json`; regenerar com `rojo sourcemap -o sourcemap.json` ao criar arquivos).
- Não há framework de testes nem comando de teste. A validação é `stylua`, `selene`, o build do Rojo e testes no Studio.

## Estado atual do repositório
- Um único place, sem lobby (os jogadores esperam na própria arena, protegidos até a partida começar), e um único projeto Rojo: `default.project.json`. Visão do jogo e roadmap em `docs/GDD.md`.
- `Packages/` só existe depois de `wally install`; sem a pasta o Rojo falha.
- Tarefas em `docs/tasks/<feature>/NNN-nome.md`.

## Estrutura de pastas (mapeamento Rojo)
- `src/game/server` -> `ServerScriptService` (pasta inteira mapeada: `src/game/server/<Feature>` vira `ServerScriptService.<Feature>`; não existe `ServerScriptService.Server`)
- `src/game/client` -> `StarterPlayer.StarterPlayerScripts` (idem: `src/game/client/<Feature>` vira `StarterPlayerScripts.<Feature>`)
- `src/shared/Configs` -> `ReplicatedStorage.Configs`
- `src/shared/Modules` -> `ReplicatedStorage.Modules`
- `src/shared/Enums` -> `ReplicatedStorage.Enums`
- `src/shared/Data` -> `ReplicatedStorage.Data`
- `Packages` -> `ReplicatedStorage.Packages`
- Nova feature em `server`/`client` não precisa de mapeamento. Nova pasta em `src/shared` precisa: adicionar no `default.project.json`, senão ela não chega ao Studio.
- `src/shared/Modules/Zone` é o ZonePlus copiado (`.lua`, código de terceiros): não formatar nem editar.

## Arquitetura
@docs/architecture.md

## Features reutilizáveis
Guias autocontidos para replicar features em outros projetos: `docs/features/README.md` (índice e protocolo de execução). Ao mudar o contrato de uma feature (API, schema, remotes, configs), atualizar o `.md` correspondente em `docs/features/`.

## UI / GUI
- Toda interface segue @docs/ui-style.md (fonte da verdade: cores em hex, fonte, tamanhos, cantos, sombras e layout por tela), @docs/patterns/HUD_Pattern_v2.md (catálogo de componentes) e as imagens em `docs/patterns/references/` (`ui-kit.png`, `buttons.png`, `screens.png`).
- Antes de criar ou alterar uma tela, abra a imagem de referência correspondente e a linha da tela em `docs/ui-style.md`.
- Use o tema centralizado (`UiConfig` + `UiModule`), nunca cores, tamanhos ou tempos soltos no código. Mudou um valor de estilo: atualize `docs/ui-style.md` e o `UiConfig` juntos.
- `docs/patterns/HUD_Pattern.md` (v1) é legado: só vale para telas que ainda não migraram.
- Upload de imagens/ícones e sons novos são ações no Studio: me avisar explicitamente.

Ponto de entrada do server do jogo: `src/game/server/ServerInit/init.server.luau`

## Convenções de código
- Pastas, classes e módulos: PascalCase; funções e variáveis: camelCase; constantes: UPPER_SNAKE.
- Sufixos de arquivo: `Service` (lógica server), `Controller` (script de entrada server, `.server.luau`), `ServiceClient` (lógica client), `ServiceClientController` (script de entrada client, `.client.luau`). Helpers compartilhados em `src/shared/Modules` usam `*Module`. Pastas com módulo principal usam `init.luau`.
- Classes POO usam metatables;
- Use `pcall` apenas em chamadas externas que podem falhar (DataStore, MarketplaceService, `InvokeServer`). Não envolva lógica interna em `pcall`.
- Métodos dos services server sempre retornam `{ Success = boolean, Message = string, ... }` (campos extras se necessário). O client sempre valida `Success`.
  ```lua
  return { Success = false, Message = "Não há moedas suficientes" }
  ```
- Comentários só quando realmente necessários.
- Todo texto visível ao jogador (UI, nomes e instruções de minigames, mensagens) é em inglês. Código, comentários, docs e `Message` dos services seguem em português.

## Regras do Roblox neste projeto
- Nunca confiar no client: toda validação no server.
- Nunca usar `wait()`, `spawn()`, `delay()`; usar `task.wait/spawn/delay`.
- Toda conexão deve ser desconectada no `Destroy` da classe.
- Valores de balanceamento ficam em `src/shared/Configs/`, nunca hardcoded.

## Remotes
- Ficam em `ReplicatedStorage.Events` e são declarados no `default.project.json` (`"$className": "RemoteEvent"` / `"RemoteFunction"`). Remote novo: adicionar lá, não criar à mão no Studio.

## Coisas que existem só no Studio (não estão no repo)
- `Workspace.Arenas.<Nome>` (com a pasta `Spawns`): o server procura os spawns por esses nomes. Não há lobby.
- `ReplicatedStorage.Sounds` (`ClockTickSound`, `RollSound`, `RollEndSound`): os sons são criados no Studio e o client os toca por `SoundModule.PlayLocal(nome)` (`src/shared/Modules/SoundModule.luau`).

## Comandos
- `rojo serve` / `rojo build -o chickenroyale.rbxlx`
- `wally install`
- `stylua src` · `selene src`

## Como trabalhar
- Antes de criar um módulo novo, procure um similar e siga o padrão
- Mudanças que exijam ação no Studio: me avisar explicitamente
- Tarefas ficam em `docs/tasks/` (template em `docs/tasks/_template.md`); use as skills `new-task`, `run-task` e `resume-task`. 

Sempre que uma feature for concluída e validada pelo usuário, recomendar a execução da Skill /game-backlog-manager para sincronizar o backlog com o estado atual do projeto.