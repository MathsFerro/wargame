# wargame

Jogo Roblox sincronizado com [Rojo](https://rojo.space).

## Pré-requisitos

- [Roblox Studio](https://create.roblox.com)
- [Rokit](https://github.com/rojo-rbx/rokit)

## Setup

```sh
rokit install
wally install
rojo plugin install
```

## Desenvolvimento

```sh
rojo serve
```

No Studio, abra o plugin do Rojo e clique em **Connect**.

Para gerar o arquivo do lugar: `rojo build -o wargame.rbxl`

## Qualidade

```sh
stylua src
selene src
```

## Tasks

O andamento das tasks segue a metodologia kanban no quadro [docs/task-status.md](docs/task-status.md), que descreve as colunas e o fluxo.

## Estrutura

| Pasta        | Destino no Roblox                          |
| ------------ | ------------------------------------------ |
| `src/server` | `ServerScriptService.Server`               |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` |
| `src/shared` | `ReplicatedStorage.Shared`                 |

Dependências são declaradas em `wally.toml`.
