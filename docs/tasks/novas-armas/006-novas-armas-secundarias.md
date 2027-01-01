# 006 - Novas armas secundárias

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-30

## Descrição

### Demanda original
"Novas armas secundárias, começando pela Glock 18". Item do backlog (Release 1.0.0):

> **Novas armas secundárias:** sete armas para o slot da pistola, cada uma com um papel próprio, liberadas pelo nível: Glock 18 (3), M1911 (6), Mauser C96 (9), MK23 com silenciador (11), Revólver .357 (12), Escopeta de cano serrado (14) e Desert Eagle (15). A pistola atual continua livre e já marcada, e, como toda secundária, nenhuma delas cai no chão na morte. **Cada arma é entregue completa:** modelo low-poly próprio em `Part`s (até 15), no estilo do guia `docs/refs/3d/armas-3d-ref.md`, com a receita em `docs/3d/models/`; 1ª pessoa com mira pela arma, recuo, recarga e, menos no revólver e no cano serrado, ferrolho que recua a cada tiro; item visto pelos outros jogadores; catálogo, tela de loadout (atributos com barras), barra de itens, killfeed, estatísticas por arma, sons de saque, tiro e recarga e Game Pass próprio para liberar antes do nível. Todas andam a 12 mirando, e os valores abaixo são iniciais. **Glock 18:** automática, para emergência de perto; 6,5 de dano no corpo e 13 na cabeça, 6 em bloco, 10 tiros/s, pente de 20, recarga de 1,5 s, saque de 0,25 s, 100% do dano até 30 studs caindo até 50% a partir de 80 e campo de visão 58 mirando. Modelo moderno, só com os dois metais, ferrolho retangular reto e carregador estendido saindo por baixo do punho, com cerca de 1,05 stud. **M1911:** poucos tiros fortes, que premiam a pontaria; 18 no corpo e 36 na cabeça, 15 em bloco, 3 tiros/s, pente de 7, recarga de 1,3 s, saque de 0,25 s, sem queda de dano e campo de visão 58. Modelo clássico, com ferrolho longo e fino, placas de madeira no punho e cão aparente, com cerca de 1,1 stud. **Mauser C96:** média distância, com mais zoom na mira em troca de saque e recarga mais lentos; 15 no corpo e 30 na cabeça, 15 em bloco, 3,5 tiros/s, pente de 10, recarga de 1,8 s que enche o pente de uma vez por um clipe inserido por cima, saque de 0,35 s, sem queda de dano e campo de visão 50. Modelo clássico, com cano fino e comprido, carregador fixo em caixa à frente do gatilho e cabo de madeira de "vassoura", com cerca de 1,3 stud. **MK23 com silenciador:** furtiva; o som do tiro só é ouvido de perto (60 studs, contra 250 das outras armas) e os outros jogadores não veem o clarão nem o rastro, que quem atira continua vendo; o impacto e o som dele, o arco de direção do dano, o killfeed e a câmera de morte não mudam; 12 no corpo e 24 na cabeça, 15 em bloco, 4,5 tiros/s, pente de 12, recarga de 1,4 s, saque de 0,3 s, sem queda de dano e campo de visão 58. O silenciador é fixo, sem relação com o sistema de attachments, e o alcance do som e os efeitos de tiro, hoje iguais para todas, passam a poder variar por arma, em config. Modelo moderno, só com os dois metais, ferrolho alto e robusto e silenciador octogonal grosso, com as miras acima dele, com cerca de 1,7 stud. **Revólver .357:** lento e muito forte; sem escudo, o inimigo cai com 2 tiros na cabeça ou 3 no corpo; 45 no corpo e 90 na cabeça, 30 em bloco, 1,1 tiro/s, tambor de 6, recarga bala por bala de 0,45 s com as regras de interrupção da Kar98k, saque de 0,35 s, 100% do dano até 80 studs caindo até 60% a partir de 200 e campo de visão 55. Modelo clássico, com cano longo e grosso, tambor saliente de 6 a 8 lados, cão aparente e punho curvo de madeira, com cerca de 1,3 stud; o tambor gira um sexto de volta a cada tiro e abre para o lado na recarga, só na 1ª pessoa. **Escopeta de cano serrado:** dois tiros muito fortes em túnel e trincheira, sem tomar o lugar da M870, com os projéteis em padrão fixo, o número de dano somado e a regra de headshot dela; 8 projéteis de 6 no corpo (48) e 9 na cabeça (72), 5 em bloco por projétil, anel a 6 graus, 1,5 tiro/s, 2 cartuchos, recarga de 1,8 s que repõe os dois de uma vez, saque de 0,35 s, alcance de 60 studs, 100% do dano até 12 studs caindo até 20% a partir de 35 e campo de visão 60; os dois tiros no corpo (96) não eliminam sozinhos quem está com a vida cheia. Modelo clássico, com dois canos curtos e grossos lado a lado, guarda-mão e punho curvo de madeira, sem coronha, com cerca de 1,5 stud; os canos dobram para baixo na recarga, só na 1ª pessoa. **Desert Eagle:** a mais forte entre as de carregador, com menos dano por tiro que o revólver, cadência maior, recarga do pente de uma vez e recuo visual mais forte; sem escudo, o inimigo cai com 2 tiros na cabeça ou 3 no corpo, e, com o escudo cheio, com 3 ou 5 (no revólver, 2 ou 4); 34 no corpo e 68 na cabeça, 25 em bloco, 1,7 tiro/s, pente de 7, recarga de 1,7 s, saque de 0,35 s, 100% do dano até 60 studs caindo até 60% a partir de 150 e campo de visão 55. Modelo moderno, com ferrolho grande e pesado, cano grosso de topo chanfrado e punho largo, com cerca de 1,3 stud, em metal claro. O tom desse metal claro, que não existe na paleta do guia: a definir. _(Dificuldade: Média · Custo: G)_

### Objetivo
Hoje a pistola é a única secundária. A task entrega sete armas para o slot 2, cada uma com um papel próprio, e preenche os níveis 3, 6, 9, 11, 12, 14 e 15, que não liberam nada.

### Escopo
Cada arma completa:
- Modelo em até 15 `Part`s, com receita.
- 1ª pessoa: mira, recuo, recarga e ferrolho onde houver.
- Item visto pelos outros jogadores.
- Catálogo, loadout, barra de itens, killfeed, estatísticas e nomes dos sons.
- Nível e Game Pass (ID 0 por enquanto).

Também entram as atualizações do GDD e do guia 3D.

### Fora de escopo
- Som e ferrolho da pistola atual.
- Ferrolho, tambor, canos e clipe vistos pelos outros.
- Ícones de killfeed, desvio de precisão (desligado no jogo) e attachments.
- Criação dos passes e dos áudios.
- Correção dos tiros sem bala no fim do pente com ping alto.

### Regras e decisões

**Decisões do usuário**
- As sete armas em uma só task, começando pela Glock 18, sem pausa para conferência no meio.
- Desert Eagle em aço médio `#7A7E82` (RGB 122, 126, 130), `SmoothPlastic`; punho e miras em metal escuro.
- Mauser C96 com clipe animado, levado pela mão esquerda, na 1ª pessoa.
- Tiros sem bala no fim do pente com ping alto: só observar no teste.

**Valores iniciais** (`*` = não estava no backlog; preenchido pelo padrão do projeto e aprovado no plano)

| Valor | Glock 18 | M1911 | Mauser C96 | MK23 | Revólver | Cano serrado | Desert Eagle |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `Id` e `SoundName` * | `Glock18` | `M1911` | `MauserC96` | `MK23` | `Revolver` | `SawedOff` | `DesertEagle` |
| Nome na tela * | Glock 18 | M1911 | Mauser C96 | MK23 | Revolver | Sawed-Off | Desert Eagle |
| `MenuOrder` * | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
| Nível | 3 | 6 | 9 | 11 | 12 | 14 | 15 |
| Corpo / cabeça | 6,5 / 13 | 18 / 36 | 15 / 30 | 12 / 24 | 45 / 90 | 8 x 6 / 8 x 9 | 34 / 68 |
| Dano em bloco | 6 | 15 | 15 | 15 | 30 | 8 x 5 | 25 |
| Tiros por segundo | 10 | 3 | 3,5 | 4,5 | 1,1 | 1,5 | 1,7 |
| Pente | 20 | 7 | 10 | 12 | 6 | 2 | 7 |
| Recarga (s) | 1,5 | 1,3 | 1,8 | 1,4 | 0,45 por bala | 1,8 | 1,7 |
| Saque (s) | 0,25 | 0,25 | 0,35 | 0,3 | 0,35 | 0,35 | 0,35 |
| Alcance (studs) | 1800 * | 1800 * | 1800 * | 1800 * | 1800 * | 60 | 1800 * |
| Queda de dano (studs) | 30 a 80, até 50% | não | não | não | 80 a 200, até 60% | 12 a 35, até 20% | 60 a 150, até 60% |
| Campo de visão mirando | 58 | 58 | 50 | 58 | 55 | 60 | 55 |

- Todas andam a 12 mirando. A pistola continua livre e já marcada. Nenhuma secundária cai no chão.
- Cano serrado: 1 projétil no centro e 7 em anel a 6 graus, com o dano somado e a regra de headshot da M870. Os 2 cartuchos entram juntos no fim da recarga.
- Revólver: as regras de interrupção são as da Kar98k (as balas inseridas ficam, e o gatilho com 1 bala ou mais interrompe e atira).
- MK23: tiro ouvido até 60 studs; só quem atira vê o clarão e o rastro. Impacto e som dele, arco de dano, killfeed e câmera de morte não mudam.
- Desert Eagle: recuo visual 1,5 vez o normal *.
- Desvio de precisão: A definir. Os campos obrigatórios recebem os valores da pistola como provisórios, sem efeito com `Spread.IsEnabled = false`.
- Os `Id` são a chave das kills por arma salvas: não podem mudar depois de publicados.

**Tiros para eliminar** (vida 100, escudo 50, dentro do dano cheio)

| Arma | Corpo: sem / com escudo | Cabeça: sem / com escudo |
| --- | --- | --- |
| Glock 18 | 16 / 24 | 8 / 12 |
| M1911 | 6 / 9 | 3 / 5 |
| Mauser C96 | 7 / 10 | 4 / 5 |
| MK23 | 9 / 13 | 5 / 7 |
| Revólver | 3 / 4 | 2 / 2 |
| Cano serrado (todos os projéteis) | 3 / 4 | 2 / 3 |
| Desert Eagle | 3 / 5 | 2 / 3 |

**Modelos** (clássico: madeira e os dois metais; moderno: só os dois metais)

| Arma | Estilo | Forma | Comprimento |
| --- | --- | --- | --- |
| Glock 18 | Moderno | Ferrolho retangular reto; carregador estendido abaixo do punho | 1,05 stud |
| M1911 | Clássico | Ferrolho longo e fino; placas de madeira no punho; cão aparente | 1,1 stud |
| Mauser C96 | Clássico | Cano fino e comprido; carregador fixo em caixa à frente do gatilho; cabo de "vassoura" | 1,3 stud |
| MK23 | Moderno | Ferrolho alto e robusto; silenciador octogonal grosso; miras acima dele | 1,7 stud |
| Revólver | Clássico | Cano longo e grosso; tambor saliente de 6 lados; cão aparente; punho curvo | 1,3 stud |
| Cano serrado | Clássico | Dois canos curtos e grossos lado a lado; guarda-mão e punho curvo de madeira; sem coronha | 1,5 stud |
| Desert Eagle | Moderno, em metal claro | Ferrolho grande; cano grosso de topo chanfrado; punho largo | 1,3 stud |

**Casos de borda**
- Trocar de item ou morrer descarta a animação, e a arma volta em repouso.
- Recarga cancelada (corrida) ou interrompida (gatilho no revólver): tambor, canos e clipe voltam ao repouso, sem peça solta na tela.
- Na última bala, a recarga automática começa na hora, e o ferrolho termina por cima da pose de recarga.
- O movimento do ferrolho e do tambor termina antes do tiro seguinte e não desalinha a mira.

## Plano de execução

Sem Remote, dado salvo nem regra nova no server. Cada arma entra de uma vez, para o jogo funcionar ao fim de cada passo: uma arma no catálogo sem item no `ViewModelConfig` derruba a criação das Tools no server (`src/server/Weapon/WeaponToolFactory.luau:49`).

**Em toda arma**

| Arquivo | O que entra |
| --- | --- |
| `src/shared/Modules/<Nome>ModelModule.luau` (novo) | Peças e `MuzzlePoint`, no padrão do `Mp5ModelModule`; `Grip`, `FrontSight`, `RearSightLeft` e `RearSightRight` obrigatórias |
| `docs/3d/models/<nome>/README.md` (novo) | Receita |
| `src/shared/ViewModelConfig.luau` (`ITEMS`, linha 1100) | Item da 1ª pessoa, a partir do da pistola (linha 134) |
| `src/shared/HeldPoseConfig.luau:83` | Pose `WEAPON` |
| `src/shared/KillFeedConfig.luau:51` | `IconId = ""` |
| `src/shared/WeaponConfig.luau:214` | Entrada no catálogo |
| `src/shared/UnlockConfig.luau:5` e `:19` | Nível e passe 0 |
| `docs/game-design.md` | Valores da arma |

**Já deriva do catálogo, sem mudança:** slot 2 (`InventoryConfig.luau:63`), cards do loadout (`LoadoutCatalog.luau:32`), Tools (`StarterToolService.luau:62`), pentes (`WeaponService.luau:174`), validação do slot, do nível e do passe (`LoadoutService.luau:23-62`), queda de dano (`ShotResolver.luau:56`), `Best Weapon` (`ProfileService.luau:36`), efeitos de tiro (`ShotEffectConfig.luau:54`) e aviso de item liberado. Armas no chão filtram por `Primary`.

1. **Glock 18:** as quatro peças de cima (`Slide` e miras) recuam pelo `Pump` que já existe, sem braço na lista, com `Delay` 0 e `Duration` de até 0,08 s, porque o intervalo entre tiros é 0,1 s. Atualizar os comentários do `Pump`, que citam só armas de bomba (`src/shared/ViewModelConfig.luau:76`, `src/client/ViewModel/ViewModelPump.luau`). O server aguenta a cadência: a tolerância soma ao horário previsto e não aumenta a média (`src/server/Weapon/WeaponService.luau:303-316`).
2. **M1911:** ferrolho pelo `Pump`. A cor da madeira passa para `src/shared/Modules/WeaponPartModule.luau` e deixa de se repetir em `Kar98kModelModule.luau:11` e `ViewModelConfig.luau:426`.
3. **Desert Eagle:** ferrolho pelo `Pump`. Metal claro no `WeaponPartModule` e na paleta de `docs/refs/3d/armas-3d-ref.md`. Campo opcional `RecoilImpulseScale` no item (1,5), aplicado aos impulsos em `ViewModel.recoil` (`src/client/ViewModel/ViewModel.luau:121`), porque hoje o recuo é global (`ViewModelConfig.luau:1170`).
4. **MK23:** ferrolho pelo `Pump`, com as miras altas incluídas. Dois campos opcionais no tipo `Weapon` (`src/shared/WeaponConfig.luau`); sem eles, as outras armas não mudam:
   - Alcance do som do tiro (60), usado no lugar do global (`WeaponSoundConfig.luau:16`) ao criar as cópias em `src/client/WeaponSound/WeaponSounds.luau:84`.
   - Clarão e rastro ocultos para os outros: `ShotEffects.playShot` (`src/client/ShotEffects/ShotEffects.luau:87`) pula os dois quando o atirador não é o jogador local, e mantém impacto e som dele.
   - A origem do tiro continua sendo enviada. O evento já leva o atirador, a posição dos personagens é replicada e o aviso de som vai para todos (`src/server/Weapon/WeaponController.server.luau:31-43`): omiti-la mudaria o Remote sem esconder ninguém de um client modificado.
5. **Revólver:** `ReloadsPerShell`, com um solavanco por bala que caiba em 0,45 s. Novo `src/client/ViewModel/ViewModelHinge.luau`, configurado por um campo opcional do item e ligado em `ViewModel.luau` (tiro, começo, cancelamento e atualização depois do `PivotTo`):
   - Abre peças em torno de um eixo no começo da recarga e as fecha no fim ou na interrupção. Uma bala nova não reabre o que já está aberto.
   - Gira o tambor 60 graus por tiro. O giro fica neste módulo, porque o `ViewModelPump` só desloca no eixo Z (linha 56) e dois módulos movendo a mesma peça se anulariam. Com 6 lados, voltar a zero depois do giro é imperceptível.
   - Tambor em 3 blocos cruzados.
6. **Cano serrado:** `Pellets` com `Count` 8 e `RingAngle` 6, que já são por arma (`src/shared/Modules/ShotPatternModule.luau:15`), sem `ReloadsPerShell`. Canos, guarda-mão e massa dobram para baixo pelo `ViewModelHinge` e fecham antes do fim da recarga.
7. **Mauser C96:** ferrolho pelo `Pump`. Novo `src/client/ViewModel/ViewModelClip.luau`, ligado em `ViewModel.luau`: o clipe fica escondido dentro da caixa da arma e, na recarga, aparece por cima e desce, com a mão esquerda junto (braço, manga e faixa têm o mesmo nome; o cotovelo fica fixo, como no `ViewModelBolt`). O clipe é `IsViewModelOnly`, para não ir para a Tool.
8. **Fechamento:** regras gerais do GDD, `stylua`, `selene src`, `rojo build`, code review e QA. No GDD:
   - Lista de secundárias, tabelas de armas e de níveis, itens com Game Pass e desvio "A definir".
   - Queda de dano, hoje "só na MP5 e na M870".
   - Clarão, rastro e alcance do som, com a exceção da MK23.
   - Trechos que dizem "pistola" onde vale qualquer secundária (Lean, item no personagem, slot 2).
   - Animações da 1ª pessoa: ferrolho, tambor, canos, clipe e recuo da Desert Eagle.

## Plano de testes

Para testar sem o nível, baixar temporariamente os `RequiredLevels`: secundárias não caem no chão.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Jogador novo ou sem dados | Entrar, abrir `Secondary` e dar `Deploy` | Nasce com a pistola; as sete bloqueadas no nível certo |
| 2 | Loadout | Ver os 8 cards em 667x375 e em tela grande | Ordem por nível; o último é alcançado rolando; barras corretas |
| 3 | Subida de nível | Chegar a cada nível, e a dois de uma vez | Card destrava sem equipar; `LEVEL UP!` mostra os nomes sem cortar |
| 4 | Uso de cada arma | Atirar, mirar e recarregar no PC e no toque | Cadência, pente, recarga, saque, campo de visão e velocidade da tabela; mira alinhada |
| 5 | Dano | Atingir com e sem escudo, perto e longe; atingir blocos e construções | Tiros conforme a tabela; queda só em personagens |
| 6 | Ferrolho | Atirar com as cinco armas que o têm, parado e mirando | Recua e volta antes do tiro seguinte, sem desalinhar |
| 7 | MK23 com outro jogador | Atirar a 40 e a 100 studs dele | Ouve só a 40; não vê clarão nem rastro; vê o impacto; quem atira vê tudo |
| 8 | Revólver | Atirar, recarregar e interromper com o gatilho | Tambor gira, abre e fecha; as balas inseridas ficam |
| 9 | Cano serrado | Dar 2 tiros no corpo e recarregar | 96 de dano não elimina com a vida cheia; canos dobram e fecham; os 2 cartuchos entram juntos |
| 10 | Mauser C96 | Recarregar até o fim e cancelar correndo | Clipe desce com a mão esquerda e não fica solto |
| 11 | Interrupções | Trocar de item, correr, morrer e usar o Self-revive na recarga de cada arma | Nada fica preso; o revive devolve a arma e o pente |
| 12 | Visto por outro jogador | Segurar e atirar com cada arma na frente dele | Nas duas mãos, sem atravessar o corpo |
| 13 | Morte e estatísticas | Eliminar e morrer com cada arma | Só a primária cai; killfeed e `Best Weapon` corretos |
| 14 | Pedido inválido | Pedir `Deploy` com arma bloqueada; repetir tiro e recarga acima do ritmo | `Item is locked`; server mantém cadência e pente |
| 15 | Regressão | Usar pistola, M870, Kar98k e AWM | Iguais a antes |

## Critérios de aceite

- [ ] As sete seguem a tabela, com nível ou passe validado no server.
- [ ] A pistola continua livre e marcada por padrão.
- [ ] Cada modelo tem até 15 peças e silhueta reconhecível no celular.
- [ ] Recuo, ferrolho, tambor, canos e clipe funcionam sem desalinhar a mira.
- [ ] Os outros não veem o clarão nem o rastro da MK23 e só ouvem o tiro de perto.
- [ ] Nenhuma secundária cai no chão, e as armas atuais não mudam.

## Checklist

### Implementação
- [x] Glock 18
- [x] M1911 e cor da madeira no `WeaponPartModule`
- [x] Desert Eagle, metal claro e `RecoilImpulseScale`
- [x] MK23, alcance do som e efeitos ocultos por arma
- [x] Revólver e `ViewModelHinge`
- [x] Cano serrado
- [x] Mauser C96 e `ViewModelClip`
- [x] Fechamento: regras gerais do GDD

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

**31/12/2026 - código e Studio: incompleto, sem bugs.** Testado em um lugar local com o código atual e um mapa mínimo, não no mapa do jogo.

- **Passou no Studio:** valores no server, cadência e recarga, mira alinhada, ferrolhos, tambor, canos e clipe, recarga interrompida por troca de item, corrida, morte e Self-revive (cada caso em parte das armas), dano e queda por distância, tiros para eliminar (revólver, Desert Eagle e cano serrado), dano em construção, bloqueio no `Deploy` e no `Confirm`, loadout com 8 cards, `LEVEL UP!` com Sawed-Off e Desert Eagle, pedidos inválidos, MK23 vista por outro jogador, pose vista de fora, killfeed, `Best Weapon`, só a primária cai, e regressão da pistola, M870, Kar98k e AWM.
- **Só no código:** dano em bloco de terra e velocidade mirando das armas além do revólver.
- **Não testado:** uso por toque em celular real, sons reais e sincronia da recarga, compra com Game Pass e as armas no mapa real.

- **2027-01-01, código e Studio:** **passou, sem bugs**. Cadência, pente e recarga da Glock 18, MK23, revólver, Desert Eagle e Mauser C96 e o dano em construção das sete conferem com a tabela. Falta: os sons da arma, que não existem em `ReplicatedStorage.Sounds`, e medir a recarga do cano serrado. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

**Ações do usuário**
- **Sons (Studio):** em `ReplicatedStorage.Sounds`, uma pasta por arma. Sem eles, as armas funcionam em silêncio, com aviso no console.

| Pasta | Sons |
| --- | --- |
| `Glock18` | `Glock18Equip`, `Glock18Shoot`, `Glock18Reload` |
| `M1911` | `M1911Equip`, `M1911Shoot`, `M1911Reload` |
| `MauserC96` | `MauserC96Equip`, `MauserC96Shoot`, `MauserC96Reload` |
| `MK23` | `MK23Equip`, `MK23Shoot`, `MK23Reload` |
| `Revolver` | `RevolverEquip`, `RevolverShoot`, `RevolverReload` (o som de uma bala) |
| `SawedOff` | `SawedOffEquip`, `SawedOffShoot`, `SawedOffReload` |
| `DesertEagle` | `DesertEagleEquip`, `DesertEagleShoot`, `DesertEagleReload` |

- O `Glock18Shoot` deve ter até 0,5 s: são 5 cópias por personagem, e a 10 tiros/s um som maior é cortado.
- Informar a duração audível de cada `Reload`, para o `ReloadSoundLength`.
- **Passes (Creator Hub, pode ficar para depois):** um Game Pass por arma, à venda e sem teste grátis, com o ID em `PassIds` de `src/shared/UnlockConfig.luau`: `Glock18`, `M1911`, `MauserC96`, `MK23`, `Revolver`, `SawedOff` e `DesertEagle`. Até lá, o botão `BUY` não aparece.
- **Git:** há mudanças não commitadas do Self-revive e do mapa, inclusive em `docs/game-design.md`. Convém commitá-las antes de implementar.

**Pontos a observar**
- Com ping alto, 1 ou 2 tiros sem bala podem mostrar clarão e som no fim do pente, porque o client não desconta a bala na hora. Já acontece com todas as armas e fica mais visível na Glock 18.
- Sem escudo e até cerca de 64 studs, a Desert Eagle elimina no corpo em 1,18 s, contra 1,29 s da MP5. O valor fica como pedido.
- Com os IDs cadastrados, as consultas de passe na entrada vão de 9 para 16 por jogador (`src/server/Player/PlayerPremiumItemsService.luau:79`). Conferir o limite do Roblox antes de cadastrá-los.
- `DESERT EAGLE` é o nome com mais risco de ser cortado no cartão de 80 px do `LEVEL UP!`.

**Ajustes depois do code review (escolhidos pelo usuário)**
- `ViewModelPump` passou a usar o `ViewModelParts`, e o `ViewModelClip` só muda o alvo da mola na troca de fase.
- O tambor do revólver não reabre mais com o aviso de bala atrasado, depois do tiro que interrompe a recarga (`WeaponServiceClientController`, prazo de 0,5 s). Vale também para a M870 e a Kar98k. Com ping acima de 500 ms, ainda pode reabrir por um instante. Revisado e retestado com 204 ms.

**Observações do QA**
- Na recarga da Mauser C96, a mão esquerda cobre boa parte da área logo abaixo da mira. É só estética, para o usuário avaliar.
