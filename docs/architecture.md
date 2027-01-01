# Arquitetura

## Organização
- Folder By Feature: cada feature tem sua própria pasta.
- Exceção: Constantes e Enums ficam em `Shared/` e seguem Folder By Type.
- Valores de balanceamento (dano, tempos, limites, preços exibidos) ficam em configs em `src/shared/`, nunca soltos na lógica.
- Exceção: preços em Robux não ficam em config. São definidos no Creator Hub e lidos do Roblox em execução (`GetProductInfoAsync`, no client).
- `src/shared` é mapeada inteira: subpastas novas não precisam de ajuste no `default.project.json`.

## Convenções
- PascalCase para pastas, classes e módulos; camelCase para funções e variáveis; UPPER_SNAKE para constantes.
- Classes POO usam metatables. Toda classe que abre conexões as desconecta no `Destroy`.
- Módulos auxiliares compartilhados ficam em `src/shared/Modules/` e terminam em `Module`.
- Use `pcall` em chamadas externas que podem falhar (DataStore, MarketplaceService, `InvokeServer`), não para envolver lógica interna.
- Todo texto visível ao jogador é em inglês, inclusive o `Message` dos services. Código, comentários e docs seguem em português.

## Padrão de arquivos por feature

**Server** (`src/server/<feature>`)
Por exemplo:
- `<feature>Service.luau`: lógica da feature.
- `<feature>Controller.server.luau`: script de entrada, só se necessário.
- Classes POO adicionais, conforme a necessidade.

**Client** (`src/client/<feature>`)
- `<feature>ServiceClient.luau`: comunicação com o server, se necessário.
- `<feature>ServiceClientController.client.luau`: script de entrada, só se necessário.
- Classes POO adicionais, conforme a necessidade.

## Inicialização
- Services do server são inicializados em `src/server/init.server.luau`.
- Por causa desse arquivo, o Rojo transforma `src/server` no Script `ServerScriptService.Server`, e as pastas das features são filhas dele: `require(script.<feature>.<feature>Service)`.

## UI
- Toda `ScreenGui` define `ScreenInsets`: `DeviceSafeInsets` por padrão (usa a faixa da barra do Roblox e respeita o notch), `None` em efeitos de tela cheia e `TopbarSafeInsets` em botões da barra do topo. Nunca deixe o padrão do Roblox.
- As referências para criar e desenvolver as UIs ficam em `docs/refs/ui/`. Toda UI deve seguir o padrão dessa pasta.
- O padrão visual (cores, fontes, espaçamentos, componentes e estados) está em [docs/refs/ui-guide.md](refs/ui-guide.md). Leia o guia antes de criar ou redesenhar uma UI, sem reler as imagens a cada vez, e siga a tela de loadout como implementação de referência.
- Um padrão visual novo ou alterado, aprovado pelo usuário, entra no guia na mesma mudança.
- Cores e medidas ficam em config em `src/shared/`, nunca soltas na UI. O que for usado por mais de uma tela vai para uma config comum, sem cópia de valores.
- Toda UI nova é conferida no Studio em 667x375 e em tela grande.
- **Escala do HUD:** `src/shared/Modules/ScreenScaleModule.luau`. Os elementos de uma tela de HUD são filhos de `createRoot(screen)`, que aplica o `UIScale`; um botão posicionado pelo `TouchButtonLayout` já é escalado por ele. Dentro do contêiner, `AbsoluteSize` vem escalado e precisa ser dividido por `getScale()` antes de virar Offset.

## Sistema de tiro
- O tiro é feito via Raycast.
- O cálculo do tiro não deve instanciar Parts nem nenhum outro objeto.
- Os efeitos (clarão, rastro e impacto) rodam no client e usam um conjunto de objetos com teto, reaproveitado por Object Pool.

## Object Pool
- Objetos criados e removidos com frequência (bolinhas, efeitos) usam `src/shared/Modules/ObjectPoolModule.luau` em vez de `Instance.new`/`Destroy` a cada uso.
- O objeto precisa de um estado "parado" (`OnRelease`) e de uma forma de ser reconfigurado ao sair do pool (`OnAcquire` ou um método como `Activate`).
- O pré-aquecimento (`InitialSize`) é sempre em lotes (`BatchSize`, padrão 25, um lote por frame). Nunca crie o pool inteiro de uma vez; `Acquire` antes do fim do aquecimento cria sob demanda.

## Spring
`src/shared/Modules/SpringModule.luau` é a mola do projeto: um valor que persegue um alvo com inércia e, se configurado, ultrapassa e volta.

**Quando usar:** animações visuais no client que precisam mudar de alvo no meio do movimento ou reagir a empurrões (recuo, golpe, câmera, UI). Não reescreva essa matemática em uma feature. O estado do jogo nunca depende da mola.

**Tipos:** `number`, `Vector2`, `Vector3`, `UDim2` e `Color3`. O tipo do valor inicial define o tipo da mola.

**Configuração** (campo omitido usa o preset de `src/shared/SpringConfig.luau`):

| Campo | Efeito |
| --- | --- |
| `Frequency` | Rapidez, em Hz. Maior que zero. |
| `DampingRatio` | Menor que 1 balança; 1 ou mais não ultrapassa (partindo do repouso); 0 nunca para. |
| `Manual` | `false` (padrão): atualiza sozinha. `true`: avança só com `Step`. Definido apenas na criação. |

**API**

| Método | Efeito |
| --- | --- |
| `SpringModule.new(initialValue, options?)` | Cria a mola em repouso no valor inicial. |
| `Bind(callback)` | Recebe o valor a cada mudança. Um novo `Bind` substitui o anterior. |
| `SetTarget(target)` | Persegue o alvo mantendo a velocidade. |
| `Impulse(velocity)` | Soma à velocidade (golpe, recuo) sem mudar o alvo. |
| `SetPosition(position)` | Salta para o valor e zera a velocidade, sem mudar o alvo. |
| `Configure({ Frequency?, DampingRatio? })` | Muda o comportamento, inclusive durante o movimento. Campo omitido mantém o atual. |
| `GetPosition()` | Valor atual. |
| `IsAtRest()` | `true` quando parou no alvo. |
| `Step(deltaTime)` | Avança uma mola manual. |
| `Destroy()` | Remove da atualização e libera o callback. |

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local spring = SpringModule.new(part.Size, { Frequency = 4, DampingRatio = 0.5 })
spring:Bind(function(size)
	part.Size = size
end)
spring:SetTarget(Vector3.new(6, 6, 6))

-- Quando o dono da animação deixar de existir
spring:Destroy()
```

**Sempre chame `Destroy`** quando o objeto animado ou quem criou a mola deixar de existir. Sem isso, uma mola em movimento continua sendo atualizada e mantém as referências do callback. Depois do `Destroy`, os outros métodos geram erro.

Entradas inválidas (tipo não suportado ou diferente do inicial, `NaN`, infinito, `Frequency` menor ou igual a zero, `DampingRatio` ou `deltaTime` negativos, `Step` em mola automática) geram erro.

## Princípios
- Siga o [guia de boas práticas](best-practices.md) em todo código novo ou alterado.
- SOLID, Clean Code e Clean Architecture.
- Código simples, legível, fácil de manter e seguro.
- Nunca confiar no client.

## Participantes
- Um participante é um jogador ou um bot: `Participant` em `src/shared/Modules/ParticipantModule.luau` (`Player` ou o `ObjectValue` do bot em `ReplicatedStorage.Bots`, que dura enquanto ele ocupa a vaga).
- Regra que vale para os dois usa o módulo (`fromCharacter`, `getTeam`, `getName`, `getId`) em vez de `Players:GetPlayerFromCharacter`. O que é salvo, comprado ou enviado por Remote continua só com `Player`.
- Quem guarda estado por participante o libera quando o bot sai (ver `Bot.Destroy`).

## Comunicação client/server
- Usar os objetos nativos do Roblox: `RemoteEvent`, `RemoteFunction`, `BindableEvent`, `BindableFunction`.
- Os Remotes ficam em `ReplicatedStorage.Events` e são declarados no `default.project.json` (`"$className": "RemoteEvent"` ou `"RemoteFunction"`), nunca criados à mão no Studio.
- Todo handler de Remote no server deve:
  - validar tipo e range de cada argumento;
  - checar se o player tem permissão para a ação;
  - aplicar rate limit quando fizer sentido.

## Retorno dos services
- Métodos de service no server que respondem a um pedido (comprar, construir, trocar loadout) retornam `{ Success = boolean, Message = string }`, com campos extras se necessário.
- O client sempre confere `Success` antes de usar o resultado.

```lua
return { Success = false, Message = "Not enough coins" }
```

## Dados
- O schema dos dados, a lógica e o gerenciamento ficam em `src/server/Data/DataService.luau`, em conjunto com `src/server/Player/PlayerController.server.luau`.
- Nunca acessar DataStore fora do `DataService`. Única exceção: `src/server/Data/LeaderboardStore.luau`, só para os `OrderedDataStore` dos rankings globais, que são cópias dos totais do `DataService`.
- Todo DataStore do jogo usa `player.UserId` como chave.

## Áudio
- Todo som novo entra em um dos `SoundGroup` do `SoundService`: `Music` (músicas) ou `SFX` (efeitos). Os grupos são declarados no `default.project.json`, e o volume deles segue o menu de Settings.
- Em sons criados por código no client, use `src/client/Settings/SoundGroups.luau`.

## Itens premium (Robux)
- Toda compra é verificada no server: os Game Passes em `src/server/Player/PlayerPremiumItemsService.luau` e os Developer Products em `src/server/Player/PlayerProductsService.luau`.
- Os IDs dos Developer Products ficam em `src/shared/ProductConfig.luau`. O recibo é tratado por `BindReceiptHandler`, registrado só para os IDs da feature; não use `ProcessReceipt`.
- O saldo comprado e o `PurchaseId` são gravados juntos pelo `DataService`, e o recibo só é confirmado ao Roblox depois da gravação. O aviso de fim da janela de compra não prova a compra.
- A posse de Game Pass não é salva no DataStore. Os atributos que o service publica no `Player` servem só para o client exibir.