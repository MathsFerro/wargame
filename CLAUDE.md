# CLAUDE.md

**wargame**: jogo Roblox sincronizado com Rojo. Fale com o usuário em português (pt-BR).

## O jogo

FPS bem simples, no estilo Roblox, com foco em jogadores de Mobile. Dois times (azul e red) de 10 jogadores escolhem um loadout, nascem na base e atacam a base inimiga, podendo construir e derrubar estruturas e cavar em certas partes do mapa.

Toda decisão de design vem do GDD (`docs/game-design.md`). O que estiver como "A definir" deve ser perguntado ao usuário, não inventado.

@docs/game-design.md

## Stack

Luau, Rojo, Wally, StyLua e Selene, com versões fixadas em `rokit.toml`. Não há framework de testes: a validação é `stylua`, `selene`, o build do Rojo e testes no Studio.

## Referências

Jogos que servem de inspiração. As regras são as do GDD, e nomes, mapas e assets são próprios.

- **Tunnel War** (jogo do Roblox)
- **Survive Evil Worms**
- **Operation Z-day**
- **Voxel Wars**

## Estado atual

O projeto tem apenas o esqueleto: um script de entrada no server, um no client e `src/shared/GameConfig.luau`. Nenhuma feature do GDD foi implementada. Os documentos podem citar módulos que ainda não existem.

## Arquitetura

Organização por feature, comunicação client/server, dados e itens premium.

@docs/architecture.md

| Pasta        | Destino no Roblox                           |
| ------------ | ------------------------------------------- |
| `src/server` | `ServerScriptService.Server`                |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` |
| `src/shared` | `ReplicatedStorage.Shared`                  |

O mapeamento está em `default.project.json`. Dependências são declaradas em `wally.toml`; não edite `Packages/` nem `ServerPackages/`.

## Código

Regras obrigatórias para todo código novo ou alterado. Em resumo: nunca confie no client.

@docs/best-practices.md

## Comandos

```sh
rokit install              # ferramentas
wally install              # dependências
rojo serve                 # sincronizar com o Studio
rojo sourcemap -o sourcemap.json # atualizar o luau-lsp ao criar arquivos
rojo build -o wargame.rbxl # gerar o arquivo do lugar
stylua src                 # formatar
selene src                 # lint
```

O comportamento em jogo só pode ser validado no Studio. Sem executar lá, não afirme que funciona.

## Como trabalhar

- Antes de criar um módulo, procure um similar no projeto e siga o mesmo padrão.
- Quando uma mudança exigir ação no Studio (montar algo no mapa, subir imagem ou som), avise o usuário explicitamente e diga o nome e o local que o código espera.

## Fluxo de trabalho

| Recurso                     | Uso                                                              |
| --------------------------- | ---------------------------------------------------------------- |
| `/new-backlog`              | Cria ou edita itens do backlog, com dificuldade e custo.         |
| `/new-feature`              | Entende a demanda, cria a task em `docs/tasks/<feature>/` e a registra.    |
| `/start-dev-pending`        | Pergunta qual task iniciar ou retomar e conduz o desenvolvimento. |
| `/qa`                       | Testa uma feature (código e Studio) e conduz a correção de bugs. |
| Agente `product-owner`      | Planeja e cria tasks. Não escreve código.                        |
| Agente `roblox-developer`   | Implementa, corrige e refatora.                                  |
| Agente `code-reviewer`      | Revisa a implementação. Não altera arquivos.                     |
| Agente `qa`                 | Testa a feature e reporta bugs. Não altera arquivos.             |
| Agente `modelador-3d`       | Cria e otimiza modelos 3D; resume as referências de `docs/refs/3d/`. |

Uma task só vai para **Done** depois que o usuário confirmar a validação.

## Status das tasks (kanban)

O andamento das tasks segue a metodologia kanban no quadro `docs/task-status.md`: cada task fica em uma única coluna e percorre o fluxo descrito nele. Consulte o quadro antes de iniciar ou retomar uma task e mantenha-o atualizado.

@docs/task-status.md

## Backlog

Lista de ideias do usuário para refinar em conjunto. Não implemente nem trate como decisão o que está aqui.

@docs/backlog.md
