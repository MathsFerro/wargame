# 001 - Armas dropadas na morte

- **Status:** Done
- **Criada em:** 2026-12-28

## Descrição

### Demanda original

`/new-feature Armas dropadas na morte`, a partir do item da release 1.0.0 do `docs/backlog.md`:

> **Armas dropadas na morte:** quando um personagem morre (qualquer morte, inclusive reset, queda e bonecos de teste), a arma primária dele fica no chão, no local da morte, e qualquer jogador, dos dois times, pode equipá-la; só um consegue, o primeiro pedido aceito pelo server. Para pegar há um prompt bem pequeno e sutil (`E` no teclado, toque no celular), que não atrapalha o gameplay. Ao pegar, a arma primária atual do jogador cai no lugar da que foi pega e passa a seguir as mesmas regras. O pente continua com as balas que tinha quando a arma caiu. A arma fica no chão por 20 s (valor inicial) e, nos últimos 5 s, pisca de leve pela transparência antes de sumir. A arma pega vale até a morte: o jogador renasce com o loadout escolhido. Queda, posse, pente, alcance e tempo são decididos e validados no server, com os valores em config, e o visual é leve para o Mobile, com as armas reaproveitadas por Object Pool. Duração do aperto no prompt, distância para pegar, prioridade do `E` em relação à Caixa de Shields e ao menu do martelo, se a arma pega é sacada na hora, o que acontece quando não há chão no local da morte (queda do mapa) ou quando o apoio é cavado, se troca de time e saída do servidor também dropam a arma e se há um teto de armas no chão: a definir.

### Objetivo

Deixar o jogador aproveitar a arma de quem caiu (rifle ou AK47) sem voltar à tela de loadout, e dar ao local de um combate algo que vale disputar.

### Escopo

- A arma primária cai no chão em toda morte de jogador ou boneco de teste.
- Prompt pequeno próprio para pegar, no teclado e no toque.
- Troca da primária atual pela arma do chão, com o pente das duas preservado.
- Tempo no chão, pisca nos últimos segundos, teto de armas e Object Pool.
- Registro das regras no `docs/game-design.md`.

### Fora de escopo

- Soltar a arma por vontade própria.
- Dropar pistola, pá, gadget, martelo ou terra.
- Munição de reserva (continua sem limite).
- Salvar a arma pega entre vidas ou sessões.
- Animações de pegar e sons novos.
- Desbloqueio de itens por nível ou Robux.
- Fazer os bonecos de teste segurarem arma.

### Regras e decisões

**Drop**

- Toda morte dropa a primária, uma vez por vida: tiro, pá, arame farpado, reset, queda e troca de time.
- Quem troca de time já morto não dropa de novo. Sair do servidor não dropa; armas que o jogador já tinha deixado no chão continuam até expirar.
- Cai a primária que o jogador **carregava naquela vida**: a entregue no nascimento ou a pega do chão. Não se usa a escolha atual do loadout, que pode ter mudado em vida pela tela da tecla `T`.
- Ela cai mesmo guardada (com pistola, pá, gadget ou martelo na mão). Morte antes da entrega dos itens não dropa nada.
- Morrer recarregando deixa o pente como estava antes da recarga.
- **Bonecos de teste:** deixam rifle ou AK47, sorteado, com pente sorteado de 0 ao máximo da arma, sem mostrar arma na mão.

**No chão**

- A arma assenta no chão no local da morte. Morte no ar: cai até o apoio abaixo.
- Se o apoio for quebrado (bloco cavado ou construção destruída), cai até o próximo apoio. Sem apoio nenhum (queda do mapa), some.
- Não colide, não para tiro nem golpe, não atrapalha a construção nem a queda das caixas, e não toma dano.
- Fica 20 s. Nos últimos 5 s pisca de leve pela transparência, também no gráfico `Low`. Cair de um apoio quebrado não reinicia o tempo.
- Teto de 40 armas no chão; ao passar, a mais antiga some.
- É vista pelos dois times.
- Ao ser largada, cai de uma altura até o chão, sem girar (só visual), e fica deitada em uma direção aleatória, igual para todos (pedidos do usuário em 2026-12-28, depois da entrega).

**Pegar e trocar**

- Qualquer jogador vivo, dos dois times, pega. Só um consegue: o primeiro pedido aceito pelo server.
- Prompt: segurar 0,4 s, a até 5 studs. Texto em inglês, se houver.
- Prompt próprio pequeno (ícone e tecla), com área de toque de pelo menos 44 px, no lugar do visual padrão do Roblox. Não cobre os botões de toque nem a mira em 667x375.
- O prompt some ou fica inativo com o jogador morto, antes do primeiro spawn e com o menu de Settings ou a tela de loadout abertos.
- A primária atual cai no lugar da que foi pega, com 20 s novos, o próprio pente e as mesmas regras.
- Dá para trocar rifle por rifle ou AK47 por AK47: os pentes se trocam.
- A arma pega é **sacada na hora**, qualquer que seja o item na mão, com o tempo de saque normal. Com o pente vazio, a recarga começa no saque, como hoje.
- Pegar não interrompe a corrida e não cancela a proteção ao nascer. Recarga em andamento é cancelada e a mira se desfaz, como em qualquer troca de item.
- A arma pega vale até a morte; o renascimento volta ao loadout escolhido, com o pente cheio. A escolha do loadout não muda.
- Kills com a arma pega contam para ela no killfeed e nas estatísticas.
- Quando o desbloqueio por nível existir, dá para pegar uma arma ainda não desbloqueada e usá-la até morrer.

**Tecla `E`**

- Com um prompt de `E` na tela (arma ou Caixa de Shields), o `E` não troca a construção, mesmo com o martelo na mão. `Q` continua trocando.
- Entre a arma e a Caixa de Shields, aparece o prompt mais próximo.

**Origem das decisões**

- Respondidas pelo usuário: drop dos bonecos, queda até o apoio, prioridade do `E`, 0,4 s e 5 studs, sacar ao pegar, 20 s novos e troca de time sim, saída do servidor não.
- Aprovados junto com o plano: teto de 40, troca entre armas iguais, prompt próprio, bloqueios iguais aos da Caixa de Shields e arma ainda não desbloqueada.

## Plano de execução

1. **Config.** Criar `src/shared/DroppedWeaponConfig.luau` com tempo no chão (20 s), início do pisca (5 s), transparência e ritmo do pisca, teto (40), distância (5), aperto (0,4 s), tecla, tolerância de distância e intervalo mínimo entre pedidos no server, tag, nomes dos atributos e tamanhos do pool. Sugestões iniciais para o que o usuário não definiu: transparência até 0,5 a 2 Hz, tolerância de 4 studs e intervalo de 0,15 s, como na Caixa de Shields.
2. **Pente.** Em `src/server/Weapon/WeaponService.luau` e `Magazine.luau`, expor a leitura das balas de uma arma do jogador e a definição delas (inteiro entre 0 e o máximo), cancelando a recarga e avisando o client pelo `AmmoChanged` já existente. O `refill` do nascimento não muda.
3. **Primária da vida.** Em `src/server/Equipment/StarterToolService.luau`, guardar qual primária foi entregue e oferecer a troca da `Tool` da primária, na mochila ou na mão, sacando a nova. A barra de itens lista o slot 1 por qualquer Id primário (`src/shared/InventoryConfig.luau`), então não precisa de slot novo. Evitar que a mochila fique com duas primárias.
4. **Armas no chão no server.** Criar `src/server/DroppedWeapon/DroppedWeaponService.luau`. Cada drop é um objeto leve replicado (ancorado, invisível e sem colisão), reaproveitado por `ObjectPoolModule`, com tag e atributos de arma e hora de expirar. O pente fica só no server. O service cuida de criar, assentar, cair de novo quando o apoio é destruído, expirar e aplicar o teto. Para o apoio, reaproveitar a lógica de `src/server/DeployableBox/DeployableBoxPlacement.luau` (`findSupport`), que hoje usa o tamanho da caixa: passar o tamanho por parâmetro ou extrair a parte comum, sem duplicar. Seguir o `settle` de `DeployableBoxService.luau`. Iniciar em `src/server/init.server.luau`.
5. **Drop na morte.** O service observa a morte dos jogadores (`Died` e corpo removido sem morte, como em `src/server/Team/TeamService.luau`), uma vez por vida, ignorando quem está saindo do servidor. Usar a posição do `HumanoidRootPart` no momento da morte. Não depender da `Tool` visível: `src/server/Body/BodyService.luau` esconde o corpo no mesmo `Died` e a ordem entre conexões não é garantida.
6. **Bonecos de teste.** Em `src/server/TestDummy/TestDummyService.luau`, na morte, pedir o drop com arma e pente sorteados entre as primárias do `WeaponConfig`.
7. **Pedido de pegar.** Declarar `PickUpWeapon` (`RemoteEvent`) em `default.project.json` e criar `src/server/DroppedWeapon/DroppedWeaponController.server.luau`. Validar: argumento é uma `Instance` que é um drop ativo do service; rate limit (`src/server/Modules/RateLimiterModule.luau`); jogador vivo, com primária nesta vida; distância até o drop (com a tolerância); caminho visível, sem cenário no meio. Retirar o drop antes de qualquer yield, para só um jogador conseguir. Depois, criar o drop da primária atual no mesmo lugar, trocar a `Tool`, definir o pente e sacar. O service retorna `{ Success, Message }`. O client não envia arma, pente nem posição.
8. **Visual no client.** Criar `src/client/DroppedWeapon/` com o script de entrada e a view: montar a arma deitada com as peças do item em `src/shared/ViewModelConfig.luau` (mesma origem de `src/server/Weapon/WeaponToolFactory.luau`), sem colisão, sem sombra e fora dos raios, com um pool por tipo de primária (`ObjectPoolModule`, aquecimento em lotes). Acompanhar os drops pela tag e pisca-los nos últimos 5 s. Ao voltar ao pool, restaurar a transparência original das peças.
9. **Prompt no client.** `ProximityPrompt` de estilo `Custom`, com a UI própria (ícone e tecla) e o toque tratado por ela. Seguir `src/client/ShieldBox/ShieldBoxView.luau` para ligar e desligar (morte e `ActionLock`). Conferir que `src/client/Input/PromptState.luau` faz o martelo ceder o `E` e que o prompt mais próximo entre arma e caixa é o que aparece. Se o guia `docs/refs/ui-guide.md` continuar sem existir, avisar o usuário antes de criar a UI; não há referência de prompt em `docs/refs/ui/`.
10. **Ajustes no client.** Conferir que a barra de itens (`src/client/Inventory/InventoryServiceClientController.client.luau`), o HUD da arma (`src/client/Weapon/WeaponServiceClientController.client.luau`) e a ViewModel mostram a arma e o pente novos, inclusive na troca entre armas do mesmo tipo, e corrigir só o que falhar.
11. **GDD.** Registrar as regras em `docs/game-design.md`, incluindo que a arma pega é exceção temporária a "o `Deploy` usa os itens equipados" e a "os pentes enchem a cada nascimento" (vale só no nascimento), e a regra do `E`.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Eliminar um boneco, chegar a até 5 studs e segurar `E` | Aparece o prompt pequeno; após 0,4 s a arma do chão vai para a mão e a sua cai no lugar |
| 2 | Pente preservado | Gastar balas, trocar pela arma do chão e trocar de volta | Cada arma volta com as balas que tinha |
| 3 | Mesma arma | Pegar um rifle carregando um rifle | Os pentes se trocam; barra de itens e mira mostram o pente novo |
| 4 | Pente vazio | Pegar uma arma com 0 balas | Ela é sacada e recarrega |
| 5 | Expiração | Deixar uma arma no chão por 20 s | Pisca de leve nos últimos 5 s e some; a largada na troca tem 20 s novos |
| 6 | Reset | Resetar com a primária guardada e a pistola na mão | Cai só a primária, uma vez |
| 7 | Queda do mapa | Cair para fora do mapa | Nenhuma arma fica no ar nem no mapa |
| 8 | Apoio cavado | Morrer sobre um monte de blocos e cavar embaixo da arma | Ela cai até o próximo apoio, sem reiniciar o tempo |
| 9 | Renascimento | Pegar uma AK47 com rifle no loadout e morrer | A AK47 cai; renasce com rifle cheio |
| 10 | Loadout trocado em vida | Trocar a primária pela tecla `T` e morrer | Cai a arma que estava carregando, e renasce com a nova |
| 11 | `E` com o martelo | Com o martelo, chegar perto de uma arma e apertar `E`; depois afastar | Perto, pega a arma e a saca; longe, `E` troca a construção |
| 12 | Arma e Caixa de Shields | Deixar as duas próximas | Aparece o prompt do mais próximo, e o `E` age só nele |
| 13 | Menus e morte | Ficar perto da arma com Settings aberto, com o loadout aberto e morto | Não há prompt utilizável |
| 14 | Toque | Emulador em 667x375 | O prompt responde ao toque e não cobre controles nem mira |
| 15 | Disputa (2 jogadores) | Os dois seguram o prompt da mesma arma | Só um consegue; o outro continua com a própria arma |
| 16 | Dois times (2 jogadores) | Um morre, o inimigo pega | O inimigo usa a arma, e a kill conta para ela no killfeed |
| 17 | Troca de time e saída | Trocar de time vivo; depois um jogador sai vivo | A troca dropa; a saída não |
| 18 | Teto | Baixar o teto na config para 3 e matar vários bonecos | A mais antiga some |
| 19 | Pedido inválido | Pela barra de comandos do client, disparar `PickUpWeapon` sem argumento, com outra `Instance`, de longe, atrás de parede, morto e em sequência rápida | Nada muda e o server não gera erro |

## Critérios de aceite

- [x] Toda morte listada deixa exatamente uma primária; a saída do servidor não deixa.
- [x] Os bonecos de teste deixam rifle ou AK47 com pente sorteado.
- [x] Só um jogador consegue cada arma, e o server recusa pedido de quem está morto, longe ou sem visão.
- [x] O pente é preservado nas duas armas da troca, e a arma pega é sacada na hora.
- [x] O jogador nunca fica com duas primárias, e renasce com o loadout escolhido.
- [x] A arma some em 20 s, pisca nos últimos 5 e o total no chão nunca passa do teto.
- [x] Sem apoio, a arma cai até o próximo ou some.
- [x] Funciona no `E` e no toque, sem cobrir os controles no celular.
- [x] O `E` não troca a construção com um prompt na tela.

## Checklist

### Implementação
- [x] 1. Config `DroppedWeaponConfig`
- [x] 2. Leitura e definição do pente
- [x] 3. Primária da vida e troca de `Tool`
- [x] 4. `DroppedWeaponService`
- [x] 5. Drop na morte dos jogadores
- [x] 6. Drop dos bonecos de teste
- [x] 7. Remote `PickUpWeapon` e validações
- [x] 8. Visual no client com Object Pool e pisca
- [x] 9. Prompt próprio e prioridade do `E`
- [x] 10. Barra de itens, HUD e ViewModel conferidos
- [x] 11. GDD atualizado
- [x] 12. Queda até o chão e direção aleatória

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## QA

- **2026-12-28 (somente código):** resultado `erro` pelo BUG-1. `stylua --check`, `selene src` e `rojo build` passaram; os cenários do plano passaram por análise de código, exceto o 14 (toque), que não foi testado. Nada foi testado no Studio.

## Bugs encontrados

- [x] BUG-1 (baixa): no rifle caído, o ponto vermelho e os botões da mira (`RedDot`, `SightTopKnob`, `SightSideKnob`) flutuam, porque o anel que os sustenta é omitido no modelo do chão (`src/shared/DroppedWeaponConfig.luau:23`). Achado por análise de código; corrigido, sem reteste.

## Pendências e observações

- O guia `docs/refs/ui-guide.md` não existe e não há referência de prompt em `docs/refs/ui/`.
- Os valores do pisca, a tolerância de distância e o intervalo entre pedidos são sugestões técnicas, ajustáveis na config.
- O aperto de 0,4 s é do client; o server valida estado, distância e visão, não a duração.
- Os bonecos de teste só existem no Studio.
- Nada precisa ser montado no Studio nem subido como asset.
- Corrigido, a confirmar no Studio: com mouse e teclado o prompt responde só ao `E`, e o clique sobre ele atira.
- A confirmar no Studio (baixa): se o item mais próximo estiver atrás de uma parede, nem a arma nem a Caixa de Shields mostram prompt (`NearestPrompt.luau`).
- Decidido pelo usuário: dá para construir em cima de uma arma caída; ela fica inacessível até cavarem ou o tempo acabar.
- Commit: `StarterToolService.luau` já depende do `ThrowableService` da task Granada, ainda não versionado.
- 2026-12-28: o usuário testou no Studio e confirmou que funcionou (confirmação geral, sem resultado por cenário).
