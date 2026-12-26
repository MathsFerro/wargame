# 001 - UI do Inventário

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

Pedido: "UI do Inventário; Implemente seguindo uma mescla das refs".

Item do backlog (Release 1.0.0):

> **UI do Inventário:** barra de itens própria, no lugar da barra do Roblox, pensada primeiro para Mobile (toque no slot) e com 6 posições fixas: 1 arma primária, 2 arma secundária, 3 pá, 4 granada, 5 blocos e 6 gadget. Os 6 slots aparecem sempre, e os que ainda não têm item ficam visíveis e apagados. O visual segue a referência de inventário a ser adicionada em `docs/refs/ui/Inventario/`. A granada tem aqui apenas o slot reservado; o item em si e suas regras ficam fora deste escopo. Atalhos no teclado, informações em cada slot (ícone, quantidade de blocos, munição) e posição na tela: a definir.

As referências estão em `docs/refs/ui/Inventario/`: `InventoryRef1.png`, `InventoryRef2.png` e `InventoryRef3_ItemCooldown.png`.

### Objetivo

O jogador troca de item com um toque em uma barra feita para o celular, sabe o que está na mão, quantos blocos tem e quanto falta para a recarga terminar.

### Escopo

- Barra própria embaixo, no centro, com 6 slots fixos, no lugar da barra do Roblox.
- Troca de item por toque e teclas 1 a 6 (clique só com o cursor livre).
- Miniatura 3D de cada item, montada com as peças provisórias atuais.
- Nome do item equipado acima da barra.
- Quantidade de blocos no slot 5.
- Anel de recarga no slot da arma equipada.
- Reposicionar a munição e os botões de toque para não se sobreporem à barra.

### Fora de escopo

- Granada e gadget: só os slots ficam reservados.
- Arrastar, reordenar ou soltar itens.
- Gamepad.
- Ícones em imagem 2D.
- Guia `docs/refs/ui-guide.md`.
- Restante da UI do Player (vida, mira, visual dos botões de toque).

### Regras e decisões

**Confirmadas pelo usuário**

| Slot | Conteúdo | Tool |
| --- | --- | --- |
| 1 | Arma primária do loadout | `Rifle` ou `AK47` |
| 2 | Arma secundária | `Pistol` |
| 3 | Pá | `Shovel` |
| 4 | Granada (reservado) | nenhuma |
| 5 | Blocos | `Block` |
| 6 | Gadget (reservado) | nenhuma |

- **Ajuste pedido em 2026-12-26 (substitui a ordem acima):** 1 primária, 2 secundária, 3 pá, 4 gadget (reservado), 5 granada (reservado) e 6 blocos. No PC, o scroll do mouse também troca de item. Regras atuais no [GDD](../../game-design.md).
- A barra fica embaixo, no centro, e os botões de toque ficam acima dela.
- A quantidade de blocos é a única informação dentro de um slot. O texto `Blocks: x / y` deixa de existir.
- As balas no pente aparecem dentro do slot de cada arma, como a quantidade de blocos. Substitui o texto acima da barra (ajuste pedido em 2026-12-26).
- Os ícones são miniaturas 3D (`ViewportFrame`).

**Premissas confirmadas na aprovação do plano**

- Os slots 4 e 6 ficam apagados e não reagem a toque, clique ou tecla.
- O slot 5 sem estoque mostra `0` e continua selecionável.
- Tocar no slot do item equipado guarda o item, como na barra atual. Isso preserva a corrida de mãos vazias.
- O anel aparece só na arma equipada em recarga, e some quando a recarga termina ou é cancelada.
- Os selos numéricos aparecem só para quem usa teclado e mouse.
- A barra fica oculta antes do primeiro spawn, na tela de loadout e com o jogador morto.
- Os botões de toque mudam de lugar só no celular. No tablet ficam onde estão, para o `Fire` não cobrir o pulo.

**Regras atuais que não mudam**

- O jogador nasce com a primária na mão.
- O tempo de saque vale para toda troca de item.
- Trocar de item cancela a recarga e não interrompe a corrida.
- Trocar entre armas com o gatilho apertado mantém o gatilho; o tiro sai depois do saque. Ir para um item que não é arma solta o gatilho.

### Padrão visual (mescla das refs)

Ainda não há `ui-guide.md`, então o padrão desta UI fica registrado aqui. Os números são valores iniciais, ficam em `src/shared/InventoryConfig.luau` e podem ser ajustados no teste.

**Origem de cada elemento**

| Elemento | Referência |
| --- | --- |
| Slots arredondados, escuros e translúcidos, com borda fina e espaço entre eles | Ref 2 |
| Slot equipado maior, com borda branca grossa e ícone inclinado passando um pouco da borda | Ref 2 |
| Nome só do item equipado, acima da barra | Ref 2 |
| Selo numérico no canto superior esquerdo, colorido no slot equipado | Ref 1 |
| Ícone escurecido, anel de progresso e segundos restantes | Ref 3 |

Da Ref 1 ficam de fora a fonte pixelada, a barra colorida por item e o nome sob cada slot.

**Medidas e cores**

| Item | Valor |
| --- | --- |
| Slot normal | 48 x 48 px, cantos de 8 px |
| Slot equipado | 60 x 60 px, alinhado aos demais pela base |
| Espaço entre slots | 10 px (barra com cerca de 350 px) |
| Margem até a base | 8 px, dentro da área segura do aparelho |
| Fundo | quase preto, transparência 0,45 |
| Borda normal | branca, 1 px, transparência 0,7 |
| Borda do equipado | branca, 3 px, opaca |
| Selo | 16 x 16 px; escuro no slot normal, amarelo no equipado; número em GothamBold |
| Nome do item | GothamBold, branco com contorno |
| Quantidade de blocos | canto inferior direito do slot 5, GothamBold, branco com contorno |
| Slot reservado | fundo e borda mais transparentes, com `Grenade` ou `Gadget` esmaecido |
| Anel | branco, sobre o ícone escurecido, com os segundos arredondados para cima (`2s`, `1s`) |

- O texto visível é em inglês. O nome das armas vem de `DisplayName` em `WeaponConfig`; os demais são `Shovel` e `Block`.
- A troca de slot equipado usa o `SpringModule` para a mudança de tamanho.

**Posições acima da barra**

- O nome do item fica logo acima do slot equipado, e a munição (ou `Reloading...`) acima do nome, sem sobreposição.
- No celular, `Fire`, `Reload`, `Aim`, `Sprint`, `Crouch` e `View` têm posições próprias (`PhonePositions`), sem cobrir a mira. Substitui a subida única de 68 px, que causava os BUG-1 e BUG-2.
- Celular é a tela cujo menor lado tem até 500 px, o mesmo critério do botão de pulo do Roblox.

## Plano de execução

1. Criar `src/shared/InventoryConfig.luau`: ordem e conteúdo dos 6 slots, teclas, medidas, cores, enquadramento e rotação de cada miniatura e o deslocamento dos botões no celular.
2. Extrair de `src/client/ViewModel/ViewModelBuilder.luau` uma função que monta só as peças de um `ViewModelConfig.Item`, sem braços e sem exigir o personagem. A `build` atual passa a usá-la, e a 1ª pessoa não muda.
3. Criar em `src/client/Inventory/`:
   - `ItemIcon.luau`: `ViewportFrame` com câmera própria, usando a função do passo 2 e `ViewModelConfig.Items[nomeDaTool]`.
   - `InventorySlot.luau`: estados normal, equipado e reservado, selo, quantidade e toque.
   - `CooldownRing.luau`: anel de progresso com segundos, sem depender de imagem enviada ao Roblox. Não é específico de arma, para servir depois à granada e ao gadget.
   - `InventoryHud.luau`: monta a barra e o nome do item, em `ScreenGui` com `ResetOnSpawn = false`.
4. Criar `src/client/Inventory/InventoryServiceClientController.client.luau`:
   - desligar `Enum.CoreGuiType.Backpack`;
   - acompanhar as Tools da mochila e do personagem de cada vida, inclusive as que chegam depois do spawn (o server as entrega em `StarterToolService`);
   - identificar o slot pelo nome da Tool;
   - equipar com `Humanoid:EquipTool` e guardar com `Humanoid:UnequipTools`;
   - tratar toque, clique e teclas 1 a 6, ignorando entrada já processada (chat);
   - esconder a barra sem personagem vivo;
   - mostrar os selos conforme `PreferredInput` (mesmo critério de `src/client/Input/TouchInput.luau`);
   - desconectar as conexões a cada morte.
5. Mostrar os blocos no slot 5 com `BlockPlacementServiceClient.onCountChanged`, apagar `src/client/BlockPlacement/BlockCounterHud.luau` e remover o uso dele em `BlockPlacementServiceClientController.client.luau`. Garantir que a primeira quantidade enviada pelo server não se perca por haver dois ouvintes conectando em momentos diferentes.
6. Ligar o anel com `WeaponServiceClient.onAmmoChanged` e `ReloadDuration` de `src/shared/WeaponConfig.luau`, reiniciando o progresso a cada recarga.
7. Em `src/client/Loadout/LoadoutServiceClientController.client.luau`, remover o esconde e religa da barra do Roblox e a referência ao `StarterGui` que sobrar.
8. Reposicionar a munição e os botões em `src/client/Weapon/WeaponHud.luau`, `src/client/Sprint/SprintButton.luau`, `src/client/Camera/CameraModeButton.luau` e `src/client/Crouch/CrouchServiceClientController.client.luau`, com a regra de celular em um único lugar para os quatro usarem.
9. Atualizar `docs/game-design.md`: a regra "Troca de item" passa a citar a barra própria, os 6 slots, o toque no slot equipado e as teclas 1 a 6.

Não há Remote novo nem mudança no server: equipar continua sendo a troca de Tool que o server já acompanha (saque em `DrawService`, recarga em `WeaponService`).

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Dar `Deploy` com rifle e, em outra vida, com AK47 | 6 slots; a arma escolhida no slot 1, já destacada e com o nome acima; sem barra do Roblox |
| 2 | Troca por toque e tecla | Selecionar os slots 1, 2, 3 e 5 por toque e por tecla | Equipa o item com o saque normal; o destaque e o nome acompanham |
| 3 | Guardar e slots reservados | Tocar no slot equipado; tocar nos slots 4 e 6 e apertar `4` e `6` | O item é guardado; 4 e 6 não fazem nada |
| 4 | Estoque de blocos | Nascer, colocar blocos até zerar e coletar com a pá | O slot 5 começa com 10, acompanha o estoque, mostra `0` e continua selecionável |
| 5 | Anel de recarga | Recarregar cada arma, inclusive pela recarga automática | O anel dura o tempo de recarga da arma e some no fim |
| 6 | Recarga cancelada | Trocar de item no meio da recarga; correr durante a recarga; recarregar de novo | O anel some no cancelamento e recomeça do zero |
| 7 | Morte e nova vida | Morrer, usar `Edit Loadout`, trocar a primária e dar `Deploy`; depois renascer sozinho | A barra some na morte e na tela de loadout, e volta com os itens novos, sem duplicar |
| 8 | Celular | Emulador em 667x375 e 844x390, e um celular real | A barra e os textos não cobrem botões, pulo, analógico nem killfeed |
| 9 | Tablet | Emulador de tablet, com todos os botões visíveis | Os botões ficam na posição atual; `Fire` e pulo continuam livres |
| 10 | Toque na barra durante ação | Segurar `Fire` e tocar em outro slot; tocar na barra com o bloco e com a pá na mão | Nenhum bloco colocado nem golpe pelo toque na barra; o gatilho segue as regras atuais |
| 11 | Teclado e toque | Alternar entre toque e teclado/mouse; digitar números no chat | Os selos aparecem e somem; digitar no chat não troca de item |
| 12 | Mãos vazias | Guardar o item e correr | A corrida funciona; sem munição na tela |

## Critérios de aceite

- [x] A barra de itens do Roblox não aparece em nenhum momento.
- [x] Os 6 slots aparecem na ordem definida, com 4 e 6 apagados e sem reação.
- [x] Os itens equipam por toque e teclas 1 a 6, com destaque e nome no equipado.
- [x] Tocar no slot equipado guarda o item.
- [x] As miniaturas correspondem à arma do loadout, à pistola, à pá e ao bloco.
- [x] O slot 5 mostra o estoque, e o texto `Blocks: x / y` não existe mais.
- [x] Cada slot de arma mostra as balas no pente, sem texto de munição acima da barra.
- [x] O anel acompanha a recarga da arma equipada e some ao terminar ou cancelar.
- [x] A barra fica oculta antes do primeiro spawn, na tela de loadout e com o jogador morto.
- [x] Nada se sobrepõe nas resoluções testadas.

## Checklist

### Implementação
- [x] 1. `InventoryConfig.luau`
- [x] 2. Montagem das peças extraída do `ViewModelBuilder`
- [x] 3. `ItemIcon`, `InventorySlot`, `CooldownRing` e `InventoryHud`
- [x] 4. Controlador do inventário
- [x] 5. Blocos no slot 5 e remoção do `BlockCounterHud`
- [x] 6. Anel de recarga
- [x] 7. Loadout sem o controle da barra do Roblox
- [x] 8. Munição e botões de toque reposicionados
- [x] 9. GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado (ajuste obrigatório aplicado; a correção de uma linha foi conferida sem nova rodada)
- [x] Testes no Studio confirmados pelo usuário (aprovação geral, 2026-12-26)

## QA

- 2026-12-26, somente código (Studio não autorizado): resultado `erro`. `selene` e build sem falhas; `stylua` não rodou no QA. Nada foi executado em jogo.

- 2026-12-26, reteste somente código: BUG-1 e BUG-2 passam no cálculo, sem bug novo; resultado `incompleto`, nada visto em jogo.

## Bugs encontrados

- [x] BUG-1 (alta): no celular pequeno, o botão `Crouch`, 68 px mais alto, cobre a mira (640x360 e 568x320; encosta nela em 667x375). Reproduzir com toque, após o `Deploy`, olhando o centro da tela. `InventoryConfig.luau` (`PhoneLift`), `TouchButtonLayout.luau`, `CrouchServiceClientController.client.luau`. Corrigido com posições próprias dos botões no celular (`PhonePositions`); retestado pelo QA só no código (cálculo); falta ver no Studio.
- [x] BUG-2 (média): em celular estreito (640x360 e 568x320; no limite em 667x375), a munição se sobrepõe ao botão `Reload`. `WeaponHud.luau`, `InventoryConfig.luau` (`AmmoBottomOffset`). Corrigido com posições próprias dos botões no celular (`PhonePositions`); retestado pelo QA só no código (cálculo); falta ver no Studio.

## Pendências e observações

- A task [Agachar](../agachar/001-agachar.md) está em Test Doing (code), com mudanças sem commit, e o passo 8 altera o botão `Crouch`. Implementar depois dela ou coordenar.
- Em celular baixo (375 px de altura), o `Sprint` sobe para perto do killfeed. Conferir no cenário 8; se sobrepor, levar ao usuário antes de mudar o arranjo dos botões.
- Os modelos dos itens são provisórios. Quando mudarem, o enquadramento das miniaturas em `InventoryConfig` pode precisar de ajuste.
- Ao criar os arquivos novos, atualizar o sourcemap (`rojo sourcemap -o sourcemap.json`).
- Com mouse em 1ª pessoa o cursor fica preso no centro (`LockFirstPerson`), então os slots não recebem clique no PC. Limitação aceita pelo usuário: no PC troca-se pelas teclas 1 a 6.
- As miniaturas 3D não apareceram na captura do playtest (a cena 3D também saiu preta). Conferir na tela do Studio.
