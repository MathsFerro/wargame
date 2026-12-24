# 002 - Rifle e troca de armas

- **Status:** Done
- **Criada em:** 2026-12-24

## Descrição

### Demanda original

> Loadout com arma primária, secundária e construção

Linha do backlog:

> **Loadout com arma primária, secundária e construção:** o jogador escolhe uma arma primária, uma secundária e uma construção grande. Armas disponíveis e layout da tela: a definir. _(Dificuldade: Média · Custo: M)_

Acréscimo do usuário:

> Cada arma vai dar danos diferentes, deixe de forma parametrizavel arma por arma para que quando no futuro eu adiciona-las a gente consiga editar facilmente;

A demanda foi dividida em duas tasks. Esta entrega o rifle e a troca de armas. A tela fica em [loadout/001](../loadout/001-tela-de-loadout-e-deploy.md), que depende desta.

Task anterior da feature: [sistema-de-tiro/001](001-sistema-de-tiro.md).

### Objetivo

O jogador passa a ter um rifle automático além da pistola e alterna entre os dois. As armas viram dados de um catálogo, para que os valores de cada uma sejam editados sem mexer na lógica.

### Escopo

- Rifle automático (arma primária) e pistola (arma secundária), entregues a todos.
- Catálogo tipado de armas, com uma entrada por arma.
- As duas armas como `Tool` na barra de itens.
- Entrega dos quatro itens (rifle, pistola, pá e bloco) a cada nascimento, em ordem.
- Pente, cadência, recarga e saque independentes por arma.
- Rifle provisório de blocos em 1ª pessoa e na mão do personagem.
- Rifle no killfeed.

### Fora de escopo

- Tela de loadout, botão "Deploy" e escolha de armas ([loadout/001](../loadout/001-tela-de-loadout-e-deploy.md)).
- Outras armas e mecânicas novas (vários projéteis, zoom).
- Construções grandes, moedas, loja e compra com Robux.
- Sons novos, modelos finais, ícones enviados ao Roblox e HUD definitiva.
- Salvar dados entre sessões.

### Regras e decisões

**Confirmadas com o usuário**

| Item | Rifle | Pistola |
| --- | --- | --- |
| Id | `Rifle` | `Pistol` |
| Nome exibido (em inglês) | Rifle | Pistol |
| Slot | Primária | Secundária |
| Dano no corpo | 17 | 25 |
| Dano na cabeça | 34 | 50 |
| Dano em bloco | 25 (3 tiros) | 25 (3 tiros) |
| Tiros por segundo | 7 | 4 |
| Pente | 30 | 12 |
| Recarga | 2 s | 1,5 s |
| Alcance | 300 studs | 300 studs |
| Saque | 0,35 s | 0,25 s |

**Armas parametrizáveis (requisito do usuário)**

- Cada arma tem a própria entrada no catálogo (`src/shared/WeaponConfig.luau`), tipada, com todos os valores da tabela acima.
- Server, client, HUD e, depois, a tela de loadout leem só do catálogo. Nenhum valor de arma fica na lógica, e não há `if` por nome de arma.
- O dano na cabeça é um valor próprio de cada entrada, e não um multiplicador comum.
- Mudar um valor é editar um número na entrada da arma.
- Adicionar uma arma é criar uma entrada no catálogo e a aparência dela (peças na mão, item em `ViewModelConfig.luau` e ícone ou texto do killfeed), sem mexer na lógica de tiro.
- Armas com mecânica nova (vários projéteis, zoom) continuam pedindo código.
- As tolerâncias de rede do server não são atributos de arma e ficam uma vez só, na mesma config.

**Comportamento**

- As duas armas atiram segurando o gatilho, têm reserva sem limite e não têm fogo amigo.
- O bônus de cabeça não vale para blocos, e acertar um bloco não mostra o marcador de acerto.
- Os pentes das duas armas enchem a cada nascimento.
- Guardar uma arma cancela a recarga dela, e o pente fica como estava. Com o pente vazio, a recarga recomeça do zero no saque seguinte.
- O saque vale sempre que a arma aparece na mão, inclusive no nascimento. A recarga não é bloqueada por ele.
- Atirar cancela a proteção ao nascer.
- Sem arma na mão (pá, bloco ou mãos vazias), não há tiro nem recarga, e o contador e os botões `Fire` e `Reload` ficam escondidos.

**Padrões aprovados com o plano**

- Ordem na barra: rifle, pistola, pá e bloco.
- O jogador nasce com o rifle na mão.

**Definições técnicas**

- O server decide qual é a arma pela `Tool` que está no personagem. O client não envia id, dano, alcance nem munição no tiro.
- O aviso de munição do server para o client passa a identificar a arma.
- Os itens são entregues por um só módulo, na mochila de cada jogador, no lugar do `StarterPack`, para a ordem da barra ser garantida.
- A escolha de quais armas entregar deve ficar em um único ponto, para a [loadout/001](../loadout/001-tela-de-loadout-e-deploy.md) trocar apenas esse ponto.
- As peças das armas ficam fora dos raios e sem peso, como na pistola atual, para não interceptar tiros nem atrapalhar o movimento.
- O tiro continua por Raycast, sem criar objetos por disparo.
- O recuo e os balanços continuam os atuais, iguais para as duas armas.

## Plano de execução

1. Transformar a config em um catálogo tipado por id e slot, com as duas armas e as tolerâncias à parte (`src/shared/WeaponConfig.luau`).
2. Trocar a regra "sem `Tool` é pistola" por uma consulta de qual arma do catálogo está na mão, e ajustar quem a usa (`src/shared/Modules/HeldItemModule.luau`).
3. Criar as `Tool` das duas armas a partir das peças da config, visíveis para os outros pelo próprio Roblox, substituindo o modelo soldado de hoje (`src/server/HeldWeapon/HeldWeaponService.luau`).
4. Criar um só módulo que entrega rifle, pistola, pá e bloco a cada nascimento, em ordem, e equipa o rifle. Retirar a entrega pelo `StarterPack` (`src/server/Equipment/`, `src/server/Shovel/ShovelService.luau`, `src/server/BlockPlacement/BlockPlacementService.luau`, `src/server/init.server.luau`).
5. Manter no server um pente, uma cadência e uma recarga por arma, reaproveitando `src/server/Weapon/Magazine.luau` e o saque de `src/server/Equipment/DrawService.luau` com a duração da arma na mão (`src/server/Weapon/WeaponService.luau`).
6. Aplicar o dano no corpo, na cabeça e em bloco e o alcance da arma usada, e informar o id dela ao killfeed (`src/server/Weapon/ShotResolver.luau`, `src/server/Weapon/WeaponService.luau`).
7. Atualizar o aviso de munição com a arma e ajustar a entrada dos Remotes (`src/server/Weapon/WeaponController.server.luau`, `src/client/Weapon/WeaponServiceClient.luau`).
8. No client, usar a cadência, o saque, a recarga, o alcance e o pente da arma na mão no gatilho, no contador e na mira (`src/client/Weapon/WeaponServiceClientController.client.luau`, `WeaponHud.luau`, `WeaponAim.luau`).
9. Adicionar o rifle ao ViewModel por configuração, tratar as mãos vazias (hoje o item padrão é a pistola) e aplicar a pose de mira às duas armas (`src/shared/ViewModelConfig.luau`, `src/client/ViewModel/`, `src/client/Aim/AimPose.luau`).
10. Dar ao rifle um ícone provisório ou texto no killfeed (`src/shared/KillFeedConfig.luau`).
11. Registrar no GDD (`docs/game-design.md`) as armas e os valores, o slot de cada uma, a ordem na barra, o rifle na mão ao nascer e a pistola como item da barra.

Não há Remote novo nem dados persistidos.

**Ação no Studio (usuário):** reconectar o Rojo. Não há montagem no mapa nem upload de assets. Conferir se não sobrou `Tool` de teste no `StarterPack` do lugar.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Nascer e alternar entre os quatro itens | Ordem rifle, pistola, pá e bloco; rifle na mão ao nascer |
| 2 | Cadência e dano | Atirar com cada arma no corpo e na cabeça de um boneco | Rifle: 7 tiros/s, 6 no corpo ou 3 na cabeça para eliminar. Pistola: 4 tiros/s, 4 no corpo ou 2 na cabeça |
| 3 | Blocos | Atirar em um bloco com cada arma | Quebra no 3º tiro, sem marcador de acerto |
| 4 | Pentes independentes | Gastar balas em uma arma, trocar e voltar | Cada arma mantém o próprio pente (30 e 12) |
| 5 | Recarga interrompida | Trocar de item durante a recarga, com pente parcial e vazio | Recarga cancelada; com o pente vazio, recomeça no saque |
| 6 | Saque | Segurar o gatilho e trocar de arma | O primeiro tiro sai só após 0,35 s (rifle) ou 0,25 s (pistola) |
| 7 | Sem arma na mão | Equipar pá e bloco, depois guardar tudo | Sem tiro, recarga, contador ou botões de atirar; pá e bloco continuam funcionando |
| 8 | Respawn | Gastar balas, morrer e renascer | Pentes cheios, um item de cada na barra e rifle na mão |
| 9 | Dois jogadores | Test > Start Server, em 1ª e 3ª pessoa | Cada um vê a arma certa na mão do outro, com a pose de mira; o killfeed mostra a arma usada |
| 10 | Pedido inválido vindo do client | Na Command Bar do client, disparar `FireWeapon` e `ReloadWeapon` sem arma na mão, com tipos errados e muitas vezes seguidas | Recusado, sem erro no server e sem exceder a cadência da arma |
| 11 | Parametrização | Mudar o dano na cabeça e o pente do rifle só no catálogo, testar e restaurar | O server, o contador e o HUD seguem os novos valores sem outra alteração |
| 12 | Mobile | Emulador e celular real: atirar segurando, mirar com outro dedo, trocar de item | Botões e contador não cobrem a barra de itens; o tiro para ao soltar |

## Critérios de aceite

- [x] O jogador nasce com rifle, pistola, pá e bloco, nessa ordem, com o rifle na mão.
- [x] As duas armas seguem os valores da tabela.
- [x] Cada arma tem pente, cadência, recarga e saque próprios.
- [x] O server decide a arma, o dano, a munição e a cadência.
- [x] Todos os valores de cada arma (inclusive dano no corpo, na cabeça e em bloco) são editados só na entrada dela no catálogo, sem `if` por nome de arma na lógica.
- [x] Os outros jogadores veem a arma certa na mão, em qualquer modo de câmera.
- [x] Pá, bloco, killfeed, câmera de morte e 3ª pessoa continuam funcionando.
- [x] Funciona no Mobile, sem erros no Output.

## Checklist

### Implementação

- [x] Catálogo de armas
- [x] Consulta da arma na mão
- [x] `Tool` das duas armas
- [x] Entrega ordenada dos quatro itens
- [x] Pente, cadência, recarga e saque por arma no server
- [x] Dano, alcance e id por arma
- [x] Aviso de munição com a arma
- [x] Gatilho, contador e mira no client
- [x] Rifle no ViewModel, mãos vazias e pose de mira
- [x] Rifle no killfeed
- [x] `docs/game-design.md` atualizado

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-24: análise de código (sem Studio). Resultado incompleto: nenhum bug comprovado; cenários 1, 9 (arma e pose) e 12 dependem de teste em jogo.
- Suspeitas a conferir no Studio: botões `View` e `Reload` sobre a barra de itens em telas estreitas; ordem da barra; arma visível no corpo morto ao equipar depois de morrer; tiros do rifle recusados em rede ruim.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- A task mexe no sistema de tiro inteiro e altera arquivos da pá e da colocação de blocos. Retestar essas features junto.
- [coleta-e-colocacao-de-blocos/001](../coleta-e-colocacao-de-blocos/001-coleta-e-colocacao-de-blocos.md) está como Done com o checklist desmarcado; um defeito nela pode aparecer nestes testes.
- Na criação desta task havia alterações não commitadas em `src/client/` (entre elas `src/client/Input/` e `WeaponHud.luau`). Implementar sobre elas, sem descartá-las.
- Com as armas como `Tool`, a animação padrão do Roblox para item na mão pode conflitar com a pose de mira. Conferir no Studio.
- Os valores são iniciais e podem ser ajustados no catálogo durante os testes.
