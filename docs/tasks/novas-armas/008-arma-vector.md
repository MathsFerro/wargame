# 008 - Arma Vector

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-31

## Descrição

### Demanda original
Item do backlog (Release 1.0.0): "**Arma Vector:** submetralhadora exclusiva do **Starter Pack**: quem comprou o pacote a equipa como arma primária desde o nível 1, e não há como liberá-la por nível. Quem não comprou só a usa ao pegá-la do chão, até morrer. A força fica próxima da MP5, sem ser melhor: muda o estilo, com cadência mais alta que a da MP5 e a da P90 (sugestão inicial: 12 tiros/s, contra 8,5 e 10), dano menor por tiro, pente menor que o da P90 e queda de dano maior com a distância, para ser a arma de curtíssima distância. Entrega a arma completa como a MP5 (modelo low-poly próprio em `Part`s, com a receita em `docs/3d/models/`, 1ª pessoa com mira pela arma, animações e recuo, item visto pelos outros, catálogo, loadout com atributos, barra de itens, killfeed, estatísticas, armas no chão e sons de saque, tiro e recarga). Dano, cadência, pente, recarga, alcance, saque, velocidade mirando e se os bonecos de teste a deixam no chão: a definir. _(Dificuldade: Média · Custo: M)_"

**Relacionadas:** [001 - MP5 e novos níveis](001-mp5-e-novos-niveis.md) (padrão de arma completa e referência de força) e [007 - Novas armas primárias](007-novas-armas-primarias.md) (P90, janela com ponto vermelho e os mesmos arquivos).

### Objetivo
Dar ao Starter Pack uma arma exclusiva de estilo próprio: uma submetralhadora de curtíssima distância, próxima da MP5 e nunca melhor que ela.

### Escopo
- Arma completa: modelo low-poly com receita, 1ª pessoa, mira, recuo e recarga; item visto pelos outros; catálogo, loadout, barra de itens, killfeed, estatísticas, armas no chão e nomes dos sons.
- Bloqueio "só por passe": nenhum nível libera a Vector, e o server valida.
- Card e painel do loadout indicam o Starter Pack no lugar do nível.
- GDD e guia 3D atualizados.

### Fora de escopo
- Na task do Starter Pack: ID e venda do passe, compra no card da aba `Shop`, 2 Self-revive, XP em dobro, registro da entrega e ícone `2x XP`.
- Peças móveis, ícone de killfeed, attachments e definição do desvio de precisão (desligado hoje).
- Mudanças na P90, na AK47, na M4A1 e nas demais armas.

### Regras e decisões

**Decididas pelo usuário**
- 6 de dano no corpo e pente de 30.
- Até o Starter Pack existir, o card fica bloqueado com `STARTER PACK`, sem compra.
- Mira de ponto vermelho.

**Seguem a recomendação, sem confirmação específica do usuário**
- Só o ponto, sem o anel da P90. Para incluir o anel, basta usar `addReticle` no lugar de `addDot`.
- Os bonecos de teste também deixam a Vector no chão.
- O card é o último de `Primary`, depois da Minigun.
- Os demais valores da tabela.

**Valores iniciais**

| Valor | Vector | MP5 | P90 |
| --- | --- | --- | --- |
| Dano no corpo / na cabeça | 6 / 12 | 8,55 / 17,1 | 7,5 / 15 |
| Dano em bloco | 6 | 10 | 8 |
| Tiros por segundo | 12 | 8,5 | 10 |
| Pente | 30 | 30 | 50 |
| Recarga | 1,5 s | 1,6 s | 2,2 s |
| Saque | 0,3 s | 0,3 s | 0,3 s |
| Alcance (studs) | 1800 | 1800 | 1800 |
| Velocidade / campo de visão mirando | 12 / 55 | 12 / 55 | 12 / 55 |
| 100% do dano até (studs) | 25 | 60 | 40 |
| Dano mínimo, a partir de (studs) | 40%, 70 | 50%, 150 | 50%, 100 |

- `Id`, `DisplayName` e `SoundName`: `Vector`. `MenuOrder`: 14.
- O `Id` é a chave das kills e da XP por arma salvas: não pode mudar depois de publicado.
- Desvio de precisão: A definir. Usar os provisórios do rifle, como na P90 (`WalkSpread` 1, `AirSpread` 2, `BloomPerShot` 0,15, `MaxBloom` 1,5), sem efeito enquanto o desvio estiver desligado.

**Conferência da força** (tiros até eliminar e tempo do primeiro ao último, de perto, com todos os acertos)

| Alvo | Vector | MP5 | P90 |
| --- | --- | --- | --- |
| Corpo, sem escudo | 17 tiros, 1,33 s | 12 tiros, 1,29 s | 14 tiros, 1,30 s |
| Corpo, escudo cheio | 25 tiros, 2,00 s | 18 tiros, 2,00 s | 20 tiros, 1,90 s |
| Cabeça, sem escudo | 9 tiros, 0,67 s | 6 tiros, 0,59 s | 7 tiros, 0,60 s |
| Cabeça, escudo cheio | 13 tiros, 1,00 s | 9 tiros, 0,94 s | 10 tiros, 0,90 s |
| Bloco de terra (75 de vida) | 13 tiros, 1,00 s | 8 tiros, 0,82 s | 10 tiros, 0,90 s |
| Dano por pente | 180 | 256,5 | 375 |

- No corpo, sem escudo: a 50 studs a Vector leva 2,00 s (4 de dano); a partir de 70, 42 tiros (2,4 de dano), mais que um pente.
- Com 6,25 de dano ela já passaria a MP5 (1,25 s). Refazer estas contas se algum valor mudar.

**Desbloqueio**
- Nenhum nível libera a Vector, e ela nunca aparece em `UNLOCKED`. Só a posse do passe permite equipá-la.
- Com o passe em 0, ninguém a equipa e o `BUY` não aparece. O pedido é recusado com `Item is locked`, mantendo a escolha anterior.
- Sem dados carregados, quem tem o passe continua com ela, como nos demais itens comprados.
- Quem não tem o passe só a usa ao pegá-la do chão, até morrer. O Self-revive a devolve.
- **O ID do passe não pode ser cadastrado antes de o Starter Pack estar pronto:** `BUY`, preço e posse passariam a funcionar sozinhos, e o comprador receberia só a arma.

**Modelo e mira**
- Só os dois metais, cerca de 1,8 stud e até 15 peças vistas pelos outros: 11 da arma e 4 da janela (base, dois lados e topo).
- Identidade: caixa inferior alta e inclinada, carregador reto à frente do gatilho, cano quase sem sobra e coronha fina.
- Janela pequena, apoiada direto no topo da caixa e separada dela, para não lembrar a da P90, que é integrada por duas pernas.
- Peças da janela com nome `Optic...`. Nomes que começam por `SightRing`, `RedDot`, `SightTopKnob` ou `SightSideKnob` somem da arma no chão. A peça `Grip` é obrigatória.
- O ponto é uma peça a mais, só da 1ª pessoa. Só quem mira o vê; os outros veem a janela vazia.
- Ponto com cerca de 0,01 stud e olho a cerca de 1 stud (valores iniciais). A legibilidade em 667x375 só pode ser confirmada no Studio.
- Recuo visual mais leve por tiro (`RecoilImpulseScale` de cerca de 0,7, valor inicial), pela cadência alta. Não afeta a precisão.

## Plano de execução

Sem Remote, service ou dado salvo novo. As linhas são as de 31/12/2026.

1. **Bloqueio, antes da arma.** Hoje, item sem nível é livre, e a Vector sairia grátis.
   - Criar a tabela de itens só por passe, com o nome do pacote que os libera (`Vector`: Starter Pack), incluir `Vector = 0` em `PASS_IDS` (32) e corrigir o comentário "Item sem entrada é livre". Não incluir a Vector em `REQUIRED_LEVELS` (`src/shared/UnlockConfig.luau`).
   - `isUnlocked` (12) devolve `false` para item só por passe; uma função nova devolve o nome do pacote. `getUnlockedBetween` (28) não muda (`src/shared/Modules/UnlockModule.luau`).
   - Não mudam, porque já aceitam nível ou posse: `src/server/Loadout/LoadoutService.luau`, `src/server/Player/PlayerPremiumItemsService.luau` e `src/client/Loadout/LoadoutScreen.luau`.
2. **Arma, em uma só entrega.** Arma no catálogo sem item na 1ª pessoa quebra a criação das Tools.
   - Função pequena `addDot(parts, center, size)`, que reaproveita `createReticlePart` (129) e `ReticlePartName`, sem alterar `addParts` nem `addReticle` (`src/shared/Modules/HolographicSightModule.luau`).
   - Peças, janela, ponto e ponta do cano, no padrão de `P90ModelModule.luau` (`src/shared/Modules/VectorModelModule.luau`, novo) e a receita, no padrão da P90 (`docs/3d/models/vector/README.md`, novo).
   - Arma em `WEAPONS` (558) (`src/shared/WeaponConfig.luau`).
   - Item em `ITEMS` (1612), a partir do `P90` (1082): braços, recarga, corrida, recuo e `Aim` com `ReticlePart = HolographicSightModule.ReticlePartName` (`src/shared/ViewModelConfig.luau`).
   - Pose em `POSES` (75), com `WEAPON` (`src/shared/HeldPoseConfig.luau`), e entrada do killfeed com `IconId` vazio, como a P90 (54) (`src/shared/KillFeedConfig.luau`).
   - Entram sozinhos pelo catálogo, só conferir: Tools, armas no chão e bonecos, Profile, XP por arma, barra de itens, sons, efeitos de tiro e `Auto Fire`.
3. **Loadout.**
   - Nome do pacote no `Item` (13) e posição no fim da seção em `getSortOrder` (28), com número finito, porque vira `LayoutOrder` (`src/client/Loadout/LoadoutCatalog.luau`).
   - Faixa com `STARTER PACK`, em duas linhas se preciso, no lugar de `LEVEL N`, em `createLevelBand` (125) e `setLocked` (188) (`src/client/Loadout/LoadoutCard.luau`).
   - Botão inativo com `In Starter Pack` no lugar de `Reach level N`, em `getButtonText` (208) (`src/client/Loadout/LoadoutDetails.luau`).
   - Conferir os dois textos na largura disponível: a fonte Press Start 2P é larga. O painel precisa caber também dividindo a linha com o `BUY`, que virá com o passe.
4. **Documentos.**
   - Loadout (primárias, exceção ao desbloqueio por nível e à ordem, card, painel e barra de cadência cheia, que vai até 10), Combate (valores, queda de dano e mira), Armas no chão (de 13 para 14 primárias), sons e Monetização (`docs/game-design.md`).
   - `addDot` na lista "Miras prontas" (89) (`docs/refs/3d/armas-3d-ref.md`).
5. **Validação.** `stylua src`, `selene src`, `rojo build`, code review e QA.

## Plano de testes

Para testar o `Equip` sem o passe, tirar temporariamente a Vector da tabela "só por passe" e desfazer antes da entrega. A compra real fica para o Starter Pack. Os bonecos de teste, que podem deixar a Vector no chão, só existem no Studio.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Bloqueio por nível | Abrir o loadout com uma conta nova e com outra de nível 20 ou mais | Último card de `Primary`, com `STARTER PACK` e `In Starter Pack`, sem `LEVEL` nem `BUY` |
| 2 | Pedido inválido | Forjar `Deploy` e `Confirm` com a Vector | `Item is locked`; a escolha anterior continua |
| 3 | Subida de nível | Subir vários níveis, inclusive com a tela aberta | A Vector não destrava nem aparece em `UNLOCKED` |
| 4 | Tela | Ver card e painel em 667x375 e em tela grande | Textos inteiros, sem cobrir o nome nem a miniatura |
| 5 | Arma do chão | Pegar a Vector do chão, atirar, recarregar e morrer | Funciona até a morte; o jogador renasce com o loadout escolhido |
| 6 | Self-revive | Morrer com a Vector pega do chão e reviver | Volta com ela e com as balas que tinha |
| 7 | Dano | Atirar em boneco a 20, 50 e 80 studs, com e sem escudo, e em bloco | 6, 4 e 2,4 no corpo; o dobro na cabeça; bloco quebra em 13 tiros, sem queda |
| 8 | Mira | Mirar em alvo pequeno e distante sobre grama, terra e céu, no PC e em 667x375 | Ponto legível no centro, tiro nele e janela sem tampar o alvo |
| 9 | Recarga e recuo | Esvaziar o pente mirando e sem mirar; trocar de item na recarga | 1,5 s, com cancelamento normal; o recuo não tira o ponto da vista |
| 10 | `Auto Fire` | No toque, mirar em inimigo a 60 e a 80 studs | Atira só até 70 studs |
| 11 | Cadência forjada | Enviar tiros acima de 12 por segundo | Recusados, sem gastar bala |
| 12 | Dois clients | Um usa a Vector e o outro assiste | Item na mão, clarão, som, killfeed e arma no chão corretos; o outro não vê o ponto |
| 13 | Dados salvos | Eliminar um jogador com ela uma vez no corpo e outra na cabeça, ver o Profile e sair | Conta em `Best Weapon`; `Vector = 125` no log `[WeaponXp]` |
| 14 | Regressão | Conferir itens por nível, `UNLOCKED` e as miras da P90, AK47 e M4A1 | Tudo como antes |

## Critérios de aceite

- [ ] Nenhum nível libera a Vector, e o server recusa pedido forjado.
- [ ] Com o ID do passe em 0, o card e o painel indicam o Starter Pack, sem `LEVEL` nem `BUY`.
- [ ] Em nenhuma distância ela elimina antes da MP5 quem está com a vida cheia, com ou sem escudo. Contra alvo já ferido, uma diferença de centésimos é aceita (decisão do usuário).
- [ ] Ela funciona do chão ao killfeed, às estatísticas e à XP por arma.
- [ ] Mirando, o ponto fica no centro, é legível em 667x375, o tiro vai nele e só quem mira o vê.
- [ ] Até 15 peças na arma vista pelos outros, com silhueta e mira distintas das da P90.
- [ ] As outras armas e os outros bloqueios não mudam.
- [ ] GDD, guia 3D e receita do modelo estão atualizados.

## Checklist

### Implementação
- [x] 1. Bloqueio só por passe
- [x] 2. Arma: `addDot`, modelo, receita, catálogo, 1ª pessoa, pose e killfeed
- [x] 3. Card, painel e ordem no loadout
- [x] 4. GDD e guia 3D
- [x] 5. `stylua src`, `selene src` e `rojo build`

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

**31/12/2026, só código (o Studio não foi usado). Resultado: incompleto, sem bugs.**

- `stylua --check src`, `selene src` e `rojo build` passaram.
- Por leitura de código e contas, passou tudo o que dá para conferir sem o jogo nos cenários 1 a 14. Nada foi comprovado em jogo.
- **Falta no Studio:** card e painel em 667x375 e em tela grande (4); legibilidade do ponto, cerca de 3,6 px em tela de 375 px de altura (8); aparência da recarga e do recuo (9); visão de quem assiste, com dois clients (12); gravação dos dados (13); sons, depois de criados.
- **Antes do teste no Studio:** com os bots ligados (`IsEnabled` em `src/shared/BotConfig.luau`), os bonecos de teste não nascem, e nenhuma Vector aparece no chão. Para testar, desligar os bots e tirar a Vector de `PACK_NAMES` (`src/shared/UnlockConfig.luau`) temporariamente, e desfazer os dois depois.
- **Observações:** no corpo, com escudo cheio e até 25 studs, ela empata com a MP5 (2,00 s). Um client modificado consegue adiantar só o 2º tiro em até 0,1 s, pela tolerância de cadência comum a todas as armas; a média continua 12 por segundo.
- **A confirmar com o usuário:** com a vida cheia e o escudo gasto em parte, a Vector ganha da MP5 por até cerca de 0,05 s em algumas faixas. Foi tratado como o caso do alvo já ferido, que ele aceitou.

- **2027-01-01, código e Studio:** **passou, sem bugs**. Conferidos: `Deploy` só com o passe; dano a 20, 50 e 80 studs; 12 tiros/s com envio forjado; ponto no centro; recarga cancelada mantém as balas; Self-revive com ela pega do chão; killfeed e arma no chão. Falta: os sons da arma, que não existem em `ReplicatedStorage.Sounds`, e um segundo jogador assistindo. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

**Ações do usuário**
- **Sons (Studio):** criar a pasta `ReplicatedStorage.Sounds.Vector` com `VectorEquip`, `VectorShoot` (até 0,4 s, porque há 5 cópias do som por personagem) e `VectorReload`. Informar a duração audível do `VectorReload`, para o `ReloadSoundLength`. Sem eles, a arma funciona em silêncio, com aviso no console.
- **Passe (Creator Hub):** não cadastrar o ID antes de o Starter Pack estar pronto.

**Riscos e observações**
- A [007](007-novas-armas-primarias.md) está em Test Pending (studio), com testes por fazer e mudanças nos mesmos arquivos (`WeaponConfig`, `ViewModelConfig` e `UnlockConfig`). Convém commitá-la antes de implementar esta: uma correção dela pode conflitar.
- Até o Starter Pack existir, ninguém consegue usar a Vector no jogo publicado: não há passe, e os bonecos só existem no Studio.
- A [XP por arma](../xp-e-level/002-xp-por-arma.md) aceita a Vector sem mudança de código, porque confere só se a arma está em `WeaponConfig.Weapons` (`src/server/Progression/ProgressionService.luau:85`).
- Para a task do Starter Pack: a loja mostra só `Vector SMG`, e o backlog pede que o card mostre os três itens do pacote.
