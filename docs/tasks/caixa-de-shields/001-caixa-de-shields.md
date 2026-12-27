# 001 - Caixa de Shields

- **Status:** Done
- **Criada em:** 2026-12-27

## Descrição

### Demanda original

O usuário pediu `/new-feature Caixa de Shields` (Release 1.0.0):

"Segue a mesma lógica da Caixa Médica (Gadget); a diferença é que a de Shields vai ter um supply de 30 shields; cada 1 Shield adiciona 1 barrinha das 3 que os jogadores possuem; vai ser por prompt, player chega próximo, aperta E para adicionar o Shield; colocar alguma animação simbolizando que ele adicionou o shield; adicionar também um vignette azul com uns ícones de Shield na tela do jogador; quando acabar, a caixinha deve ser destruída; ela deve ter um ícone de shield pequeno para os aliados; apenas aliados podem usufruí-la."

Complementos do usuário:

- "O modelo da caixa pode seguir o mesmo estilo da Caixa Médica, apenas mudando a cor para um azul, e com o simbolo de um escudo;"
- "ShieldEquipSound Adicione esse som cada vez que o player equipar o shield;"
- "Deve ter um delay de 0.2 no uso do prompt"

### Objetivo

Um segundo gadget para o time se proteger: o jogador solta uma caixa que dá escudo ao dono e aos aliados. Com ele, o escudo, hoje só visual e sempre cheio, passa a absorver dano.

### Escopo

- Gadget `ShieldBox` (nome na tela: `Shield Box`), liberado no loadout, no slot 4.
- Escudo real: ganho, absorção antes da vida e barrinhas do HUD com o valor do server.
- Caixa com estoque, prompt de uso, destruição e ícone para os aliados.
- Regra de uma caixa por jogador, valendo também para a Caixa médica.
- Modelo azul com escudo, no chão, na mão e no slot.
- Animação de ganho, vinheta azul com ícones de escudo e som.

### Fora de escopo

- Preço, moedas e compra.
- XP e pontuação por dar escudo.
- Escudo nos bonecos de teste.
- Outros gadgets, explosões e estatísticas novas.

### Regras e decisões

**Dependências e tasks relacionadas**

- [Caixa médica 001](../caixa-medica/001-caixa-medica.md): lógica de soltar, assentar, destruir e remover que esta task reaproveita.
- [Estrutura de gadgets 001](../gadgets/001-estrutura-de-gadgets.md): loadout, slot 4, uso, saque e recarga.
- [Regeneração de vida 001](../regeneracao-de-vida/001-regeneracao-de-vida-e-barra-de-vida.md): regeneração que o dano no escudo reinicia e HUD em que o escudo aparece.

**Escudo (confirmado pelo usuário)**

- Total de 50, em 3 barrinhas de 50/3 cada. Substitui os 20 por barrinha (60 no total) do backlog.
- O jogador nasce sem escudo.
- O escudo é gasto antes da vida, e a sobra do dano vai para a vida.
- Dano absorvido só pelo escudo conta em tudo: reinicia a regeneração, pausa a cura da Caixa médica e gera marcador de acerto, número de dano, sons, vinheta, arco de direção e assistência.

**Caixa**

- Mesma lógica da Caixa médica: solta no chão, destruída por inimigos, removida quando o dono troca de time ou sai do servidor, e mantida quando o dono morre.
- Uma caixa por jogador, de qualquer tipo: soltar uma remove a outra, inclusive a médica. Cada gadget mantém a própria recarga (confirmado pelo usuário).
- Modelo no mesmo estilo e tamanho de `src/shared/Models/MedKit.model.json`, em azul e com um escudo no lugar do `+` (confirmado pelo usuário).
- Estoque de 9 (o usuário reduziu de 30 para 10 e depois para 9). Cada uso aceito gasta 1 e enche 1 barrinha. Ao chegar a 0, a caixa é destruída.
- Só o dono e os aliados veem o prompt e o ícone e conseguem usar.

**Uso**

- Prompt com `E` no teclado e toque no celular.
- É preciso segurar o prompt por 1 s (`HoldDuration = 1`; o usuário pediu 0,2 s, depois 0,5 s, 2 s e, por fim, 1 s).
- O server não aceita rajada: intervalo mínimo de 0,15 s por jogador (`Server.MinUseInterval`), e o client conta um uso por aperto (correção do BUG-1).
- Usar o prompt com o martelo na mão saca a arma primária e não troca a construção. Longe da caixa, `E` funciona como hoje (confirmado pelo usuário).

**Som**

- `ReplicatedStorage.Sounds.ShieldEquipSound` toca a cada uso aceito pelo server, ouvido só por quem recebeu o escudo, no mesmo padrão do `HealSound` (recomeça do início, sem se sobrepor).
- Soltar e destruir a caixa reaproveitam `DeployEquipmentSound` e `CrackSound`, ouvidos por quem está perto.

**Premissas (não confirmadas pelo usuário, ajustáveis)**

- Com uma barrinha gasta em parte, o uso soma 50/3 até o máximo de 50.
- Com o escudo cheio, o prompt some e o estoque não é gasto.
- Recarga de 90 s (confirmado pelo usuário), 5 acertos para destruir, soltar a 4 studs e prompt a 8 studs.
- O ícone é escondido por paredes e tem tamanho fixo na tela e some além de 125 studs (assim como a barra de vida das caixas); o estoque restante aparece no texto do prompt. Textos em inglês.
- O escudo não regenera nem expira, e a Caixa médica não o repõe. Zera na morte.
- Reset, queda e troca de time ignoram o escudo. A proteção ao nascer não o consome.
- Usar o prompt não interrompe a corrida nem a mira e não cancela a proteção ao nascer. Funciona agachado e com qualquer item na mão.
- O menu de Settings e a tela de loadout bloqueiam o prompt.
- A vinheta continua no gráfico `Low`.

**Preço:** a definir. Não bloqueia a task.

**Todos os valores de balanceamento ficam em config.**

### Caminhos de dano em personagem hoje

| Caminho | Onde | O escudo absorve? |
| --- | --- | --- |
| Tiro, corpo e cabeça | `src/server/Weapon/ShotResolver.luau`, por `CharacterDamageModule.apply` | Sim |
| Pá em inimigo | `src/server/Shovel/ShovelService.luau` (`hitEnemy`), pela mesma função | Sim |
| Troca de time | `src/server/Team/TeamService.luau` (`Health = 0`) | Não |
| Reset e queda do mapa | Roblox | Não |

## Plano de execução

1. **Escudo (já implementado fora desta task, não refazer).** `src/server/Shield/ShieldService.luau` (`grant` e `absorb`), `src/shared/Modules/ShieldModule.luau`, `HealthConfig.Shield` (`MaxPoints = 50`, `Segments = 3`) e a absorção em `CharacterDamageModule`. A caixa só concede, chamando `ShieldService.grant(character, MaxPoints / Segments)`; a folga para a soma dos terços fica por conta desta task.
2. **Dano no escudo (já implementado).** Regeneração, pausa da cura, feedback e assistência. Aqui só conferir nos testes.
3. **HUD (já implementado).** As barrinhas já leem o valor real. Falta apenas a animação de ganho (passo 10).
4. **Caixa comum.** Extrair de `src/server/MedKit/` (`MedKitService`, `MedKitPlacement`, `MedKitPool`) a parte comum para `src/server/DeployableBox/`, com um único registro por dono para garantir uma caixa de qualquer tipo. Cura e área continuam na Caixa médica. Conferir que ela não mudou de comportamento.
5. **Reconhecimento no mapa.** Tiro, pá, raio de corpo a corpo e colocação de bloco passam a tratar as duas caixas: `src/server/Weapon/ShotResolver.luau`, `src/server/Shovel/ShovelService.luau`, `src/shared/Modules/MedKitModule.luau` (ou um módulo comum), `MeleeRayModule.luau`, `BlockSpaceModule.luau` e `src/client/Shovel/ShovelTargeting.luau`.
6. **Modelo e gadget.** Criar `src/shared/Models/ShieldBox.model.json` (azul, escudo feito só de blocos, porque o item na mão copia tamanho, posição e cor), `src/shared/ShieldBoxConfig.luau` e a entrada em `src/shared/GadgetConfig.luau`, com `src/server/Gadget/Behaviors/ShieldBox.luau`. Item na mão, miniatura e pose: `ViewModelConfig.luau` (generalizar `buildMedKitParts`), `InventoryConfig.luau` e `HeldPoseConfig.luau`.
7. **Uso e estoque.** Declarar em `default.project.json` o Remote `UseShieldBox` (client para server) e o aviso de escudo recebido (server para client). Em `src/server/ShieldBox/`, validar: argumento é uma Caixa de Shields no mapa; jogador vivo; mesmo time da caixa; distância do próprio personagem até a caixa, com tolerância para latência; visão sem parede no meio; escudo não cheio; estoque maior que 0; rate limit. Entre a checagem e o débito não pode haver pausa da thread. Ao zerar o estoque, remover a caixa.
8. **Prompt e ícone.** Em `src/client/ShieldBox/`, criar o `ProximityPrompt` no client, só em caixas do próprio time e com escudo não cheio (`HoldDuration = 1`, 8 studs, estoque no texto), o ícone de escudo e a barra de vida da caixa (visível aos dois times, como na Caixa médica). Atualizar ao trocar de time e respeitar `ActionLock`.
9. **Martelo e tecla `E`.** Com o prompt visível, `E` não troca a construção, já no primeiro aperto, antes de completar 1 s (`src/client/BlockPlacement/BlockPlacementServiceClientController.client.luau`). Ao disparar o prompt com o martelo na mão, por tecla ou toque, equipar a arma primária pelo caminho do inventário (`src/client/Inventory/`).
10. **Feedback do ganho.** Animação nas barrinhas (`SpringModule`), vinheta azul com ícones de escudo desenhados por código ou símbolo de fonte, e o `ShieldEquipSound` no grupo `SFX`. Só com o aviso do server.
11. **GDD.** Atualizar `docs/game-design.md`: Vida (regras do escudo, que hoje estão "A definir"), Gadgets (Caixa de Shields e uma caixa por jogador), a tecla `E` com o martelo e o gráfico `Low`.

## Plano de testes

Antes do Studio, rodar `stylua src`, `selene src` e `rojo build`. No Studio, usar servidor local com 3 jogadores (dono, aliado e inimigo) e `ShieldEquipSound` presente em `ReplicatedStorage.Sounds`.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Nascer | Nascer e renascer depois de ter escudo | Barrinhas vazias |
| 2 | Caminho principal | Soltar a caixa e usar 3 vezes, segurando o prompt | Escudo vai a 50 em 3 passos, com animação, vinheta e som; o estoque cai 3 |
| 3 | Delay do prompt | Tocar `E` rapidamente; depois segurar; usar várias vezes seguidas com latência simulada | Toque curto não usa; segurando 1 s usa; nenhum uso legítimo é recusado |
| 4 | Escudo cheio | Ficar perto da caixa com 50 | Sem prompt e estoque intacto |
| 5 | Absorção | Tiro no corpo, na cabeça e golpe de pá com escudo, inclusive com dano maior que o escudo restante | Escudo gasto primeiro, sobra na vida; marcador, número, sons, vinheta e arco aparecem |
| 6 | Só no escudo | Levar dano no escudo com a vida incompleta, dentro da área de uma Caixa médica aliada, e fora dela | A cura para por 2 s e a regeneração reinicia; a assistência conta |
| 7 | Eliminação | Eliminar um jogador com escudo | Morte, killfeed e estatísticas como antes, com o dano total certo |
| 8 | Proteção ao nascer e mortes sem tiro | Levar golpe sob `ForceField`; resetar, cair e trocar de time com escudo | Escudo intacto sob proteção; nas mortes o escudo não impede nada |
| 9 | Estoque | Gastar os 9 usos, com dois jogadores no último | A caixa some, só um recebe o último, e a recarga segue |
| 10 | Times | Inimigo perto da caixa; aliado usa | Inimigo sem ícone e sem prompt; aliado recebe |
| 11 | Destruição | Inimigo acerta 5 vezes com tiro e pá; dono e aliado atacam | Só o inimigo destrói, com `CrackSound` |
| 12 | Fim da caixa | Morrer; trocar de time; sair; soltar outra após 90 s | Fica na morte; nos demais casos não sobra a antiga |
| 13 | Uma por jogador | Soltar a médica, trocar de gadget e soltar a de Shields, e o contrário | A anterior some; cada recarga segue separada |
| 14 | Martelo | `E` e toque no prompt com o martelo; `E` e `Q` longe da caixa | Saca a primária sem trocar a construção; longe, `Q` e `E` funcionam como antes |
| 15 | Bloqueios e celular | Menu de Settings e tela de loadout abertos; emular 667x375; gráfico `Low` | Prompt bloqueado; nada coberto; vinheta continua |
| 16 | Pedido inválido vindo do client | Disparar `UseShieldBox` longe, através de parede, morto, como inimigo, com escudo cheio, com instância errada e em rajada | O server recusa ou ignora, sem erro e sem gastar estoque indevido |
| 17 | Regressão | Caixa médica completa, armas, pá, blocos e loadout | Funcionam como antes |
| 18 | Gadget em recarga | Com cada gadget: usar, trocar de item e tentar voltar por toque, clique, tecla `4` e scroll; renascer durante a recarga | Não saca; toque, clique e tecla mostram o aviso com nome e tempo; o scroll pula o slot; ao fim da recarga volta a sacar |

## Critérios de aceite

- [x] A caixa segue o estilo e o tamanho da Caixa médica, em azul e com um escudo, no chão, na mão e no slot.
- [x] Há no máximo uma caixa por jogador, de qualquer tipo.
- [x] Só o dono e os aliados veem o ícone e o prompt, e conseguem usar.
- [x] O prompt exige 1 s segurando, e o server limita o intervalo entre usos sem recusar usos legítimos.
- [x] Cada uso gasta 1 dos 9 e enche uma barrinha; com 0, a caixa some.
- [x] O jogador nasce sem escudo; o escudo vai até 50 e é gasto antes da vida.
- [x] Dano só no escudo conta para regeneração, Caixa médica, feedback e assistência.
- [x] Cada escudo recebido tem animação na barra, vinheta azul com ícones de escudo e o `ShieldEquipSound`.
- [x] Usar com o martelo saca a primária sem trocar a construção.
- [x] Estoque, escudo, absorção e uso são decididos no server.
- [x] Caixa médica, armas, pá, blocos e loadout continuam funcionando.

## Checklist

### Implementação

- [x] Config e service do escudo (feito fora desta task)
- [x] Absorção no dano e aviso à regeneração (feito fora desta task)
- [x] HUD com o valor real do escudo (feito fora desta task)
- [x] Parte comum das caixas extraída, com uma por jogador
- [x] Tiro, pá e blocos reconhecendo as duas caixas
- [x] Modelo, gadget, item na mão, miniatura e pose
- [x] Remotes, validação do uso e estoque no server
- [x] Prompt, ícone e barra da caixa
- [x] Tecla `E` e troca para a primária com o martelo
- [x] Animação, vinheta e som do ganho
- [x] GDD atualizado

### Verificação

- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- [x] BUG-1 (alta): um único uso do prompt gastou 2 do estoque e encheu 2 barrinhas (teste do usuário no Studio). Em `src/client/ShieldBox/ShieldBoxView.luau` e `src/server/ShieldBox/`. Resolvido e validado pelo usuário no Studio. Havia correção no client e no server; o place também tinha instâncias duplicadas, causa provável do uso em dobro.
- [x] BUG-2 (alta): após a correção do BUG-1, usar o prompt não adicionava escudo nem gastava estoque. Causa: instâncias duplicadas no place do Studio (inclusive o Remote `UseShieldBox`), sem defeito no código. Resolvido apagando as duplicatas e reconectando o Rojo; validado pelo usuário.

## Pendências e observações

- **Pedido do usuário (recarga):** "Quando estiver em tempo de recarga, tanto ele quanto a caixa médica, deve aparecer uma notificação informando que o item está em recarga e não deve permitir o usuário trocar pra ele". Vale para todo gadget em recarga (cenário 18).
- Ajustes pedidos pelo usuário após o teste: os ícones de escudo da vinheta vêm de baixo e sobem levemente, e a vinheta fica mais suave.
- **Ação no Studio (usuário):** ter o `Sound` chamado `ShieldEquipSound` em `ReplicatedStorage.Sounds`.
- A Caixa médica, os Gadgets e a Regeneração de vida ainda estão em Test Pending (studio). Convém testá-los e fazer commit antes da extração do passo 4.
- O escudo real foi implementado em outra sessão, ainda sem commit e sem validação no Studio; esta task se apoia nele. Os bonecos de teste nascem com o escudo cheio (decisão dessa outra entrega).
- O dano hoje é detectado pela queda de `Humanoid.Health`; sem o passo 2, o acerto absorvido pelo escudo some.
- A ordem entre o `E` do prompt e o do menu de construção precisa ser validada no Studio.
- As caixas não colidem entre si, e caixas de jogadores diferentes podem ficar sobrepostas, com os prompts no mesmo lugar.
