# CLAUDE.md

**wargame**: jogo Roblox sincronizado com Rojo. Fale com o usuário em português (pt-BR).

## O jogo

FPS bem simples, no estilo Roblox, com foco em jogadores de Mobile. Dois times (azul e red) de 15 jogadores escolhem um loadout, nascem na base e atacam a base inimiga, podendo construir e derrubar estruturas e cavar em certas partes do mapa.

Toda decisão de design vem do GDD (`docs/game-design.md`). O que estiver como "A definir" deve ser perguntado ao usuário, não inventado.

@docs/game-design.md

## Referências

- **Tunnel War** (jogo do Roblox): referência para o nosso jogo. Serve de inspiração; as regras são as do GDD, e nomes, mapas e assets são próprios.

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
rojo build -o wargame.rbxl # gerar o arquivo do lugar
stylua src                 # formatar
selene src                 # lint
```

O comportamento em jogo só pode ser validado no Studio. Sem executar lá, não afirme que funciona.

## Fluxo de trabalho

| Recurso                     | Uso                                                              |
| --------------------------- | ---------------------------------------------------------------- |
| `/new-feature`              | Entende a demanda, cria a task em `docs/tasks/` e no backlog.    |
| `/implement-backlog`        | Implementa as tasks pendentes, uma por vez.                      |
| Agente `product-owner`      | Planeja e cria tasks. Não escreve código.                        |
| Agente `roblox-developer`   | Implementa, corrige e refatora.                                  |
| Agente `code-reviewer`      | Revisa a implementação. Não altera arquivos.                     |

Uma task só é marcada como concluída depois que o usuário confirmar a validação.

## Backlog

@docs/backlog.md
