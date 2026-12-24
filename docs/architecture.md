# Arquitetura

## Organização
- Folder By Feature: cada feature tem sua própria pasta.
- Exceção: Constantes e Enums ficam em `Shared/` e seguem Folder By Type.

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

## Object Pool
- Objetos criados e removidos com frequência (bolinhas, projéteis, efeitos) usam `src/shared/Modules/ObjectPoolModule.luau` em vez de `Instance.new`/`Destroy` a cada uso.
- O objeto precisa de um estado "parado" (`OnRelease`) e de uma forma de ser reconfigurado ao sair do pool (`OnAcquire` ou um método como `Activate`). Exemplo: `src/server/BallRain/Ball.luau`.
- O pré-aquecimento (`InitialSize`) é sempre em lotes (`BatchSize`, padrão 25, um lote por frame). Nunca crie o pool inteiro de uma vez; `Acquire` antes do fim do aquecimento cria sob demanda.

## Princípios
- Siga o [guia de boas práticas](best-practices.md) em todo código novo ou alterado.
- SOLID, Clean Code e Clean Architecture.
- Código simples, legível, fácil de manter e seguro.
- Nunca confiar no client.

## Comunicação client/server
- Usar os objetos nativos do Roblox: `RemoteEvent`, `RemoteFunction`, `BindableEvent`, `BindableFunction`.
- Os Remotes Events ficam em `ReplicatedStorage.Events`.
- Todo handler de Remote no server deve:
  - validar tipo e range de cada argumento;
  - checar se o player tem permissão para a ação;
  - aplicar rate limit quando fizer sentido.

## Dados
- O schema dos dados, a lógica e o gerenciamento ficam em `src/server/Data/DataService.luau`, em conjunto com `src/server/Player/PlayerController.server.luau`.
- Nunca acessar DataStore fora do `DataService`.

## Itens premium (Robux)
- A verificação de itens comprados com Robux é feita em `src/server/Player/PlayerPremiumItemsService.luau`.
- Toda compra deve ser verificada no server por esse service.