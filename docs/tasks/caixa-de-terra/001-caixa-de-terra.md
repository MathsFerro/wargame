# 001 - Caixa de Terra

- **Status:** Done
- **Criada em:** 2026-12-29

## Descrição

### Demanda original
"Caixa de Terra (Dirt Box): gadget liberado desde o nível 1: uma caixa cheia de terra que o jogador solta no chão para o time reabastecer longe da base. Funciona como uma pilha de terra portátil: cada golpe de pá na caixa dá 1 de terra, até o máximo carregado, gastando o estoque dela, o que mantém a regra de que só a pá repõe blocos; quando o estoque acaba, a caixa é destruída. Só o dono e os aliados pegam terra. Segue as regras das outras caixas (soltar, colisão, uma por jogador, duração, recarga por tempo, destruição por inimigos e remoção quando o dono troca de time ou sai), e estoque, golpe e terra são validados no server, com os valores em config. Depende da estrutura de gadgets, das caixas e da pilha de terra, que já existem. Estoque (sugestão inicial: 60), recarga (sugestão: 90 s), vida, visual, ícone para os aliados, se os golpes contam nas estatísticas e se ela já vem equipada para quem é novo: a definir."

Decisões posteriores do usuário, que prevalecem sobre o texto acima: a caixa é liberada no **nível 2** (não no 1) e tem **Game Pass** para liberar antes.

### Objetivo
Permitir que o time reabasteça terra longe da base, para continuar construindo na linha de frente.

### Escopo
- Novo gadget `Dirt Box`, na seção Gadgets do loadout e no slot 4.
- Caixa solta no chão com estoque de terra, cavada com a pá pelo dono e pelos aliados.
- Contorno ao alcance da pá e ícone de terra, só para o time do dono.
- Desbloqueio no nível 2 e Game Pass (ID 0 até ser criado).
- Atualização do GDD.

### Fora de escopo
- XP ou pontos para o dono quando alguém pega terra.
- Mudanças na pilha de terra da base.
- Terra por tiro.
- Equipar a caixa por padrão (o gadget padrão é o Binóculo, na task [binoculo/001](../binoculo/001-binoculo.md)).

### Regras e decisões

**Confirmadas pelo usuário**
- Nível 2 para liberar. Game Pass com ID `0` até o passe existir; com ID 0 o botão `BUY` não aparece e nada é consultado no Roblox.
- Cada golpe de pá aceito do dono ou de um aliado dá 1 de terra, até o máximo carregado (60), e gasta 1 do estoque da caixa. No 0, a caixa é destruída.
- Estoque: 150. Recarga do gadget: 120 s (alterados pelo usuário em 2026-12-29; antes, 60 e 90 s).
- Regras das outras caixas: soltar a 4 studs à frente, sempre em pé, sem atravessar parede; cai até o apoio, inclusive quando cavam embaixo; sem apoio, some; uma caixa por jogador, de qualquer tipo (a nova substitui a anterior); duração de 3 minutos com o anel do tempo; 5 acertos de tiro ou pá de inimigos, ou uma explosão de granada inimiga sem cobertura, destroem; barra de vida vista pelos dois times; some quando o dono troca de time ou sai; continua quando o dono morre.
- Com o estoque de terra do jogador cheio, o golpe mantém o efeito e o som, mas a caixa **não gasta**.
- Golpes na caixa não contam nas estatísticas e não cancelam a proteção ao nascer.
- Mesmos efeitos e sons da pilha de terra: a caixa balança com mola na tela de quem bate, pedacinhos de terra (vistos por todos a até 100 studs; somem no gráfico `Low`) e som de `ReplicatedStorage.Sounds.Dirt` (até 60 studs). O `ShovelSound` continua tocando em todo golpe.
- Contorno quando a pá está ao alcance, só para o time do dono.
- Ícone pequeno de terra sobre a caixa, só para o time do dono, de tamanho fixo na tela, escondido por paredes e blocos.
- Alterado pelo usuário em 2026-12-29: o estoque restante (`150/150`) aparece sobre o cubo, só para o time do dono, e o cubo, o estoque e a barra de vida da Caixa de Terra somem a mais de 50 studs.
- Visual em `Part`s: marrom, com terra no topo, do mesmo tamanho das outras caixas.

**Casos de borda**
- Golpe de inimigo na caixa: causa dano (e cancela a proteção ao nascer de quem golpeia, como nas outras caixas) e não dá terra.
- Tiro de aliado ou do dono: para na caixa, sem dano e sem terra.
- Sons de soltar (`DeployEquipmentSound`) e de destruir (`CrackSound`) como nas outras caixas. O `CrackSound` também toca quando o estoque zera. Sumir por tempo ou substituição não tem som.
- O estoque é da caixa, não do jogador: vários aliados dividem os mesmos 150, e cada caixa nova começa cheia.
- A recarga não zera quando a caixa some ou é destruída.
- O golpe na caixa segue o alcance, a cadência, o saque e a interrupção de corrida da pá.

## Plano de execução

Nomes internos: Id `DirtBox`, `DisplayName` `Dirt Box`, descrição `Dirt for you and your team.`

1. **Config e catálogos.** Criar `src/shared/DirtBoxConfig.luau` com o que as outras configs de caixa têm (`Tag`, `FolderName`, `ModelName`, `StockAttribute`, `Stock = 60`, dirt por golpe e ícone). Incluir `DirtBox` em `src/shared/GadgetConfig.luau` (`Cooldown = 90`, `MenuOrder` depois do que já existe; a task do Binóculo reordena para Binóculo, Terra, Médica, Shields) e em `src/shared/UnlockConfig.luau` (`RequiredLevels.DirtBox = 2`, `PassIds.DirtBox = 0`).
2. **Visual.** Criar `src/shared/Models/DirtBox.model.json` (mesmo volume de `DeployableBoxConfig.Size`) e a entrada de item na mão em `src/shared/ViewModelConfig.luau` (com a peça `Grip`), a pose em `src/shared/HeldPoseConfig.luau` e o enquadramento da miniatura em `src/shared/InventoryConfig.luau`, iguais aos das outras caixas.
3. **Soltar a caixa.** Criar `src/server/Gadget/Behaviors/DirtBox.luau` e `src/server/DirtBox/DirtBoxService.luau` (soltar com o estoque cheio, pelo `DeployableBoxService.drop`). Incluir o tipo em `DeployableBoxService.init` no `src/server/init.server.luau`.
4. **Cavar.**
   - `src/server/BlockPlacement/BlockInventoryService.luau`: expor se o estoque do jogador está cheio.
   - `src/server/Shovel/ShovelService.luau`: `hitBox` hoje recusa a caixa do próprio time. Para a Dirt Box do próprio time, validar pá na mão e sacada, alcance, visão e cadência, e delegar ao `DirtBoxService`. Outras caixas aliadas continuam recusadas.
   - `DirtBoxService`: entre conferir e gastar o estoque não pode haver pausa; só gasta se o jogador tiver espaço; no 0, `DeployableBoxService.destroy`. Não chamar `StatsService` nem `endSpawnProtection`.
5. **Efeitos.** Avisar o golpe aceito e reaproveitar os pedacinhos, o som e a mola da pilha (`src/client/DirtPile/`, `DirtPileDug`). Se a mola depender de atributo exclusivo da pilha, generalizar sem duplicar a matemática.
6. **Client.** `src/client/Shovel/ShovelTargeting.luau`: contorno na caixa inteira, só a Dirt Box do próprio time. Criar em `src/client/DirtBox/` o ícone de terra sobre a caixa (mesmo padrão de `ShieldBoxView` e `DirtPileIcon`).
7. **Compra.** Conferir que `PlayerPremiumItemsService`, a tela de loadout e o aviso de `LEVEL UP!` tratam o item novo só pelas entradas de `UnlockConfig`, sem código próprio.
8. **GDD** (`docs/game-design.md`): seção da Caixa de Terra em Gadgets, linha na tabela de desbloqueio (nível 2), inclusão na lista de itens com Game Pass e na lista de liberação dos gadgets.

Não há Remote novo para o golpe: ele usa o `ShovelHit`, já validado no server.

## Plano de testes

Usar 3 jogadores locais (dois no mesmo time e um no outro). Para testar o desbloqueio, ajustar o nível mínimo ou usar uma conta abaixo do nível 2.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Nível 2, equipar `Dirt Box`, soltar, gastar terra e golpear a caixa | +1 de terra por golpe, com balanço, pedacinhos e som |
| 2 | Aliado | Um aliado golpeia a caixa | Recebe terra do mesmo estoque |
| 3 | Estoque cheio | Golpear com 60 de terra | Efeito e som, sem ganhar terra e sem gastar a caixa |
| 4 | Esgotar | Retirar 150 de terra (dois jogadores, gastando para não encher) | Caixa destruída com `CrackSound`; recarga não muda |
| 5 | Inimigo | Inimigo golpeia e atira na caixa | Sem terra; 5 acertos destroem |
| 6 | Granada | Explodir granada inimiga e depois aliada | A inimiga destrói; a aliada não afeta |
| 7 | Regras de caixa | Substituir por outra caixa, esperar 3 min, cavar embaixo, trocar de time, sair | Mesmo comportamento das outras caixas |
| 8 | Bloqueio | Conta no nível 1 tenta equipar e dar `Deploy` | Card bloqueado com `LEVEL 2`, sem botão `BUY`; server recusa |
| 9 | Ícone e contorno | Ver como aliado e como inimigo, atrás de parede | Só o time vê; parede esconde o ícone |
| 10 | Pedido inválido | Disparar `ShovelHit` na caixa de longe, sem a pá, rápido demais ou como inimigo | Server recusa a terra e o estoque não muda |
| 11 | Estatísticas e proteção | Golpear logo após nascer e conferir as estatísticas | Proteção continua; nada é contado |

## Critérios de aceite

- [ ] A Dirt Box aparece no loadout, bloqueada até o nível 2, e é recusada pelo server antes disso.
- [ ] Sem ID de passe, não há botão `BUY`; o item está em `UnlockConfig.PassIds` com 0.
- [ ] Cada golpe aceito do time dá 1 de terra e gasta 1 do estoque; com o jogador cheio, não gasta.
- [ ] No estoque 0 a caixa é destruída.
- [ ] Inimigos não pegam terra e conseguem destruir a caixa.
- [ ] A caixa segue as regras de soltar, colisão, unidade, duração, recarga e remoção das outras.
- [ ] Ícone e contorno só para o time.
- [ ] GDD atualizado.

## Checklist

### Implementação
- [x] `DirtBoxConfig` e entradas em `GadgetConfig` e `UnlockConfig`
- [x] Modelo, item na mão, pose e miniatura
- [x] Comportamento do gadget, `DirtBoxService` e registro do tipo de caixa
- [x] Golpe de pá aliado com estoque e estoque cheio
- [x] Efeitos e sons
- [x] Contorno e ícone para o time
- [x] Compra e aviso de desbloqueio conferidos
- [x] GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-29: QA só por código (Studio não autorizado). Resultado `incompleto`: cenários conferidos no código sem bugs; visual, efeitos, toque, vários jogadores e compra não testados.
- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: soltar, estoque de 200, +1 por golpe, cheio não gasta, estoque 0 destrói, recarga de 120 s com aviso, limpeza no fim da partida. Falta: aliado golpeando, inimigo destruindo e granada.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **passou**. Passou o que faltava: 4 golpes do aliado dão 4 de terra e gastam 4 do estoque; aliado cheio não gasta; tiro e granada aliados não danificam; 5 golpes do inimigo destroem sem dar terra; a recarga continua após a morte; trocar de time remove a caixa.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Ação do usuário: criar o Game Pass da Dirt Box no Creator Hub, com teste grátis desligado, e informar o ID para `src/shared/UnlockConfig.luau`. A compra só pode ser testada depois disso.
- Implementar antes do Binóculo: as duas tasks mexem nos mesmos catálogos.
- A estrutura de gadgets, as caixas, a pilha de terra e o desbloqueio ainda não têm o teste no Studio concluído.
- Dúvida de regra (QA): a caixa pode ser solta dentro de um arame farpado, e aí a pá acerta o arame antes da caixa (vale para as três caixas). Aguarda o usuário.
