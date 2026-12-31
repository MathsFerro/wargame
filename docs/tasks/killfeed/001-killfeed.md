# 001 - Killfeed

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Killfeed

Linha do backlog:

> **KillFeed:** lista temporária na tela com o nome de quem eliminou, o ícone da arma e o nome de quem morreu, sobre uma faixa escura e com os nomes nas cores dos times, seguindo a ref `docs/refs/ui/KillFeed/`. _(Dificuldade: Baixa · Custo: P)_

Acréscimo do usuário, sobre a posição, o limite e a saída das linhas:

> Canto superior direito,
>
> Máximo de 5;
>
> Deve desparecer com uma animação para direita após 5s;
>
> Se chegar o 6°, com o máximo sendo 5, o mais antigo deve rodar a animação de desaparecer e sumir;
>
> Lembre-se de dar o destroy nos frames quando sumir e após finalizar as animações;

### Objetivo

Mostrar a todos os jogadores, por alguns segundos, quem eliminou quem e com qual arma, para dar retorno imediato do combate.

### Escopo

- Linha `[matador] [ícone da arma] [vítima]` sobre uma faixa escura, mostrada a todos os jogadores.
- Eliminações feitas por um jogador com a pistola, inclusive de bonecos de teste com `Humanoid`.
- Nomes na cor do `Team`, ou branco sem time.
- Lista no canto superior direito, com no máximo 5 linhas ativas.
- Saída de cada linha com animação para a direita, pelo tempo ou pelo limite, seguida de `Destroy`.

### Fora de escopo

- Placar, contagem de kills e modo Team Deathmatch.
- Criação, atribuição e balanceamento de times.
- Mortes sem matador (queda, reset), assistências e sequência de kills.
- Animação de entrada, ícone de tiro na cabeça e destaque das linhas do próprio jogador.
- Som, tela de morte e histórico para quem entra depois.

### Regras e decisões

**Confirmadas com o usuário**

| Item | Regra |
| --- | --- |
| Cor dos nomes | Cor do `Team` do jogador; branco sem time |
| Mortes exibidas | Eliminações feitas por um jogador, inclusive de bonecos com `Humanoid` |
| Nome exibido | `DisplayName` |
| Ícone da pistola | `rbxassetid` que o usuário vai passar; até lá, o texto "Pistol" |
| Posição | Canto superior direito |
| Limite | 5 linhas |
| Tempo na tela | 5 s por linha, e então sai com animação para a direita |
| Sexta eliminação | A linha mais antiga sai com a mesma animação |
| Limpeza | `Destroy` do frame depois de terminada a animação |
| Nomes longos | Largura máxima por nome, com o excesso em reticências; a linha não passa do centro da tela |
| Lista de jogadores do Roblox | Desativada no client, para não cobrir o killfeed |

**Definições técnicas (aprovadas com o plano)**

- A linha mais nova entra embaixo (suposição ajustável; o usuário não tratou da ordem).
- A linha aparece direto, sem animação de entrada.
- O server é o único que decide o que entra na lista. O client não envia nada.
- É eliminação quando o dano do tiro leva a vida do alvo de maior que zero para zero. Tiros em um alvo já morto não geram linha.
- Fogo amigo, `ForceField` e acertos que não matam não geram linha.
- Os nomes e as cores são definidos no momento da morte, então a linha não muda se alguém sair ou trocar de time.
- O boneco aparece com o nome do próprio modelo, em branco.
- Cada linha tem um frame externo, posicionado pelo `UIListLayout`, e um interno, que desliza. O layout controla a posição dos filhos diretos, por isso o externo não é animado.
- A saída usa o `SpringModule` com `DampingRatio = 1`, para não voltar. Como a mola não tem evento de término, a linha é destruída no `Bind` quando `IsAtRest()` for `true`.
- A animação leva a linha inteira para fora da área visível.
- O `Destroy` da linha destrói a mola e o frame e cancela o tempo pendente. Cada linha sai uma única vez.
- Uma linha que já está saindo não conta no limite nem reinicia a animação. Por um instante pode haver 6 na tela.
- A UI não bloqueia o toque e usa `ResetOnSpawn = false`.
- Sem Object Pool: é uma exceção à regra do `docs/architecture.md`, porque o usuário pediu o `Destroy` das linhas e o volume é baixo.
- Duração, limite, ícones, cor neutra e parâmetros da mola ficam em config.

## Plano de execução

1. Criar a config do killfeed, com duração (5 s), limite (5), ícone por arma (vazio até o usuário passar o ID), texto reserva "Pistol", cor neutra, parâmetros da mola de saída e o tipo da entrada enviada pela rede (`src/shared/KillFeedConfig.luau`).
2. Dar um identificador à pistola, usado para escolher o ícone (`src/shared/WeaponConfig.luau`).
3. Declarar o `RemoteEvent` `KillFeedEntry` em `ReplicatedStorage.Events`, usado só do server para o client (`default.project.json`).
4. Criar o service, que monta a entrada (nomes, cores e identificador da arma) e avisa um observador, no mesmo padrão do `observeAmmo` do `WeaponService`. Ele não conhece Remotes nem UI (`src/server/KillFeed/KillFeedService.luau`).
5. Criar o controller, que liga o observador ao Remote com `FireAllClients`, sem handler `OnServerEvent` (`src/server/KillFeed/KillFeedController.server.luau`).
6. Fazer a resolução do disparo informar, além do acerto, o personagem eliminado, se houver (`src/server/Weapon/ShotResolver.luau`).
7. Informar a eliminação ao `KillFeedService`, mantendo o marcador de acerto como está (`src/server/Weapon/WeaponService.luau`).
8. Criar a classe de uma linha, com os frames, nomes, ícone ou texto reserva, tempo de 5 s, animação de saída e `Destroy` (`src/client/KillFeed/KillFeedEntry.luau`).
9. Criar a UI da lista, com o `ScreenGui`, a ordem das linhas e o limite de 5 (`src/client/KillFeed/KillFeedHud.luau`).
10. Criar a comunicação e o script de entrada, que recebem o Remote e entregam a linha à UI (`src/client/KillFeed/KillFeedServiceClient.luau`, `src/client/KillFeed/KillFeedServiceClientController.client.luau`).
11. Registrar no design a posição, o limite, o tempo, a saída, as mortes exibidas e as cores (`docs/game-design.md`).

Não há dados persistidos. O `KillFeedService` é usado pelo `WeaponService` e não precisa de inicialização em `src/server/init.server.luau`, a menos que passe a guardar estado ou abrir conexões.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

Preparação no Studio (usuário):

- Reiniciar o `rojo serve` e reconectar, por causa da mudança no `default.project.json`.
- Criar um chão e vários bonecos em Avatar > Rig Builder, com o `HumanoidRootPart` ancorado.
- Usar Test > Start Server com 2 ou 3 jogadores e o emulador de dispositivo.
- Para as cores, criar dois times no serviço `Teams`, com atribuição automática.
- Esperar o `ForceField` de spawn acabar antes de testar jogador contra jogador.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Sem times, eliminar um boneco | Uma linha no canto superior direito, com os dois nomes em branco e o ícone ou "Pistol" |
| 2 | Jogador contra jogador | Com 3 clients, eliminar um jogador de outro time | Todos veem a mesma linha, com `DisplayName` e as cores dos times |
| 3 | Sem eliminação | Acertar sem matar, atirar em aliado e em alvo com `ForceField` | Nenhuma linha |
| 4 | Corpo caído | Continuar atirando depois da morte | Uma única linha por morte |
| 5 | Limite | Fazer 6 eliminações em menos de 5 s | A mais antiga desliza para a direita e some; ficam as 5 mais novas, a última embaixo |
| 6 | Tempo | Eliminar um alvo e esperar | Aos 5 s a linha desliza para a direita e some, sem voltar |
| 7 | Rajada na expiração | Fazer várias eliminações, incluindo uma quando a mais antiga está para sair | Cada linha sai uma única vez, sem erro no Output |
| 8 | Respawn e saída | Morrer e renascer com linhas na tela; fazer a vítima sair do servidor | A lista continua, sem duplicar nem dar erro |
| 9 | Limpeza | Depois que a lista esvaziar, inspecionar o `PlayerGui` no Explorer | Não sobra nenhum frame de linha |
| 10 | Celular | No emulador, inclusive com notch, usar nomes de 20 caracteres | Nomes cortados com reticências, mira, botões e controles do Roblox livres, e a linha sai por completo |
| 11 | Pedido forjado pelo client | Na Command Bar de um client, chamar `FireServer` no `KillFeedEntry` | Nenhuma linha aparece para os outros jogadores |

## Critérios de aceite

- [x] Toda eliminação pela pistola aparece uma única vez para todos os jogadores, decidida só pelo server.
- [x] A linha mostra matador, ícone da arma (ou "Pistol") e vítima sobre faixa escura, como na ref.
- [x] Os nomes são o `DisplayName`, na cor do time, ou branco sem time.
- [x] Há no máximo 5 linhas ativas; a sexta faz a mais antiga sair com a animação.
- [x] Cada linha começa a sair 5 s depois de entrar, deslizando para a direita.
- [x] O frame e a mola são destruídos após o fim da animação, sem sobras no `PlayerGui`.
- [x] A lista não bloqueia o toque nem cobre controles no celular.
- [x] O respawn não apaga nem duplica a UI.

## Checklist

### Implementação

- [x] `KillFeedConfig.luau`
- [x] Identificador da arma em `WeaponConfig.luau`
- [x] Remote `KillFeedEntry` em `default.project.json`
- [x] `KillFeedService.luau`
- [x] `KillFeedController.server.luau`
- [x] Personagem eliminado em `ShotResolver.luau`
- [x] Aviso da eliminação em `WeaponService.luau`
- [x] `KillFeedEntry.luau`
- [x] `KillFeedHud.luau`
- [x] `KillFeedServiceClient.luau` e `KillFeedServiceClientController.client.luau`
- [x] Decisões registradas no `docs/game-design.md`

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-24, só pelo código (Studio não autorizado): resultado **erro**. Lógica do server, limite, tempo, saída e limpeza passaram na leitura; há um bug de layout e uma suspeita.

- 2026-12-24, reteste só pelo código: resultado **incompleto**. BUG-1 e BUG-2 corrigidos na leitura, sem bugs novos; falta confirmar no Studio.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: linha igual entre jogadores, nome da arma, máximo de 5 linhas. Falta: nomes de 20 caracteres em 667x375.
- 2026-12-30, Studio (até 4 clients locais e emulador de celular): resultado **erro**. Passou: nomes de 20 letras cortados, máximo de 5 linhas, a sexta tira a mais antiga e o toque atravessa a lista. Falhou: BUG-3.
- 2026-12-31, Studio (1 client, emulador 667x375): BUG-3 retestado com o layout novo dos botões: **continua**. Com 5 linhas, a 3ª e a 4ª cobrem o `Crouch`, que agora fica sempre à direita e no alto, e a 5ª cobre parte do `Aim`.
- 2026-12-31, Studio (cópia de testes, 1 client, emulador 667x375): resultado **aprovado**. BUG-3 não acontece mais com a interface menor do celular: 5 linhas com nomes de 19 letras terminam em y 85, acima do `Lean` direito (86, por cálculo) e do `Aim` (125). Passou também: a sexta tira a mais antiga, a linha sai após 5 s, não sobram frames, a lista continua após morrer e renascer e o `FireServer` forjado não mostra nada. A sessão dos botões de toque conferiu 844x390 e iPad 13. Sobra, em 568x320: as linhas 4 e 5 passam cerca de 9 px sobre o `Lean` direito e 2 px sobre o `Aim`, que continuam funcionando. Não testado: celular real.

## Bugs encontrados

- [x] BUG-1 (média): no celular em paisagem, com 5 linhas e `DisplayName` de 20 caracteres, a faixa passa do centro e pode cobrir a mira (calculado, confirmar no emulador). `src/client/KillFeed/KillFeedEntry.luau`, `KillFeedHud.luau`. Corrigido em 2026-12-24, não retestado.
- [x] BUG-2 (média, suspeita): no PC e no tablet, a lista de jogadores do Roblox pode cobrir o killfeed. `src/client/KillFeed/KillFeedHud.luau`. Corrigido em 2026-12-24, não retestado.
- [x] BUG-3 (baixa): em 667x375, as linhas 4 e 5 do killfeed aparecem por cima dos botões `Lean`, `Sprint` e `Aim`, mesmo com nomes curtos. Os botões continuam funcionando. Ver com 5 eliminações seguidas, no toque. `src/client/KillFeed/`. Resolvido em 2026-12-31 pelo novo layout dos botões de toque.

## Pendências e observações

- O usuário ainda vai passar o `rbxassetid` do ícone da pistola. A implementação não depende dele.
- `docs/refs/ui-guide.md` não existe; a UI segue direto a imagem em `docs/refs/ui/KillFeed/`.
- O `SpringModule` e o Sistema de tiro ainda não foram validados no Studio. Mudanças neles podem afetar esta task.
- O placar do Team Deathmatch vai precisar do mesmo aviso de eliminação; a generalização fica para a task do modo.
