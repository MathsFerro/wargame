# 007 - Reparo de construções com o martelo

- **Status:** Done
- **Criada em:** 2026-12-31
- **Release:** 1.0.0

## Descrição

### Demanda original

Item do backlog (Release 1.0.0):

> **Reparo de construções com o martelo:** construções danificadas podem ser consertadas com o martelo, reaproveitando a lógica e o visual da obra. Com o martelo na mão, o jogador vê uma barra de vida sobre as peças danificadas do próprio time: contínua (sem os gomos da obra), a até 40 studs, escondida por paredes e blocos. O reparo é automático, como os hits da obra: basta mirar a peça danificada e estar no alcance, sem segurar botão, e cada hit, um a cada 0,35 s, devolve 2% da vida máxima (valor inicial, em config). Não custa terra. Só o time da peça vê a barra e repara, e os hits de vários jogadores somam. Vale para todas as construções, inclusive o arame farpado. Ao mirar uma peça danificada, o fantasma continua na tela e o toque continua construindo, para dar para empilhar e encaixar nela durante o combate. Reparar não dá XP nem pontos. A regeneração automática continua, mas passa a começar só após 60 s sem dano (hoje são 10 s) e fica bem suave (sugestão inicial: 1 de vida por segundo, contra 3 hoje), para o martelo ser o jeito de consertar durante a partida. Posição, alcance, visão, time, intervalo, cura e regeneração são decididos e validados no server, e a barra precisa ser leve no Mobile. Muda as regras do GDD de que a construção não tem barra de vida e do tempo e da velocidade da regeneração. Valor exato da regeneração, o que o martelo faz quando há uma obra e uma peça danificada ao alcance, se o reparo interrompe a corrida e cancela a proteção ao nascer como na obra, os sons e a animação do hit de reparo: a definir. Depende do item **Construção com hits do martelo**. _(Dificuldade: Média · Custo: M)_

"Regras e decisões" resolve o que estava "a definir".

**Dependência:** [006 - Construção com hits do martelo](006-construcao-com-hits-do-martelo.md), implementada e em Test Pending (studio) na criação desta task.

### Objetivo

Hoje uma construção danificada só se recupera sozinha (10 s sem dano, 3 de vida por segundo), e o jogador não vê quanta vida ela tem. O martelo passa a ser o jeito de manter a defesa em pé durante a partida, sem gastar terra nem segurar botão, e a regeneração vira um apoio lento.

### Escopo

- Reparo automático de todas as construções prontas do próprio time, inclusive o arame farpado.
- Barra de vida contínua sobre as peças danificadas do time.
- Regeneração mais tardia e mais lenta.
- Som e animação do reparo, e atualização do GDD.

### Fora de escopo

- Blocos de terra, caixas e obras.
- Custo, vida máxima e dano das peças.
- Menu do martelo.
- XP, pontos e estatísticas por reparar.
- Bots reparando.

### Regras e decisões

Todas aprovadas pelo usuário em 31/12/2026. Os números são valores iniciais, em config.

**Reparo**

| Ponto | Regra |
| --- | --- |
| Como reparar | Martelo na mão, mira na peça danificada e perto dela. Sem segurar botão. O arame e a escada valem em qualquer ponto do volume, inclusive nos vãos |
| Hit | Um a cada 0,35 s por jogador, devolvendo 2% da vida máxima. O último só completa a vida |
| Custo | Nenhum. Funciona sem terra e com o fantasma vermelho |
| Quem repara | O time gravado na peça. Os hits de vários jogadores somam |
| Troca de time | Quem trocou não repara as peças antigas, nem as que ele mesmo construiu |
| Alcance | O da obra: do ponto mais próximo da peça até a cabeça, 6 studs na horizontal e 10 na vertical |
| Fantasma e toque | Durante o reparo, o fantasma some e o toque não constrói, como na obra. Voltam quando o reparo para (peça cheia, mira desviada, corrida ou pausa após dano). Alterado pelo usuário em 31/12/2026, depois da primeira implementação; substitui a regra do backlog |
| Obra e peça danificada ao alcance | A obra (mirada ou recém-posicionada) recebe os hits primeiro. O ritmo é um só: alternar não acelera |
| Bloqueios | Menu, tela de loadout, escada, saque, troca de item e morte param o reparo, como na obra |
| Proteção ao nascer | Reparar não a cancela |
| Recompensa | Sem XP, pontos nem estatísticas. Conta como atividade para a XP por tempo jogado, como bater na obra |

**Pausa após dano**

- O reparo de uma peça só volta 2 s após o último dano nela, de qualquer origem ou time, para todos que a reparam. As peças vizinhas não são afetadas.
- Na pausa não há hit, martelada nem som, e nada se acumula. Com a mira ainda na peça, o reparo volta sozinho.
- Consequência aceita: um inimigo que acerte a peça a cada 2 s impede o reparo dela.

**Corrida**

- Correndo não se repara. O reparo começa quando a corrida para, e nunca a interrompe nem a impede.

**Regeneração**

- 1 de vida por segundo, após 60 s sem dano. Um novo dano reinicia a espera; reparar não a reinicia. Reparo e regeneração podem somar.

**Barra**

- Contínua, no estilo da barra da obra (com o martelo), sobre as peças com vida abaixo do máximo.
- Vista só pelo time da peça, com o martelo na mão, a até 40 studs. Escondida por paredes e blocos.
- Desce com o dano. Fica cinza durante a pausa e volta à cor quando dá para reparar.
- Correndo, continua visível: só os hits param. Aparece também no gráfico `Low`.
- O vermelho do dano da peça não muda e continua visto por todos.

**Som e animação**

- Cada hit aceito toca `HammerHitSound` e dá um tranco leve na peça, para todos os que estão perto. O arame farpado não tem tranco no reparo (decisão do usuário em 31/12/2026, pelo custo de mover 81 peças no celular); o tranco do dano nele não muda.
- `ConstructionCompleteSound` toca quando um hit de reparo enche a vida. A regeneração não toca nada.

**Segurança**

- O client avisa só qual peça está reparando e quando para. O server conta o intervalo e valida martelo, saque, vida do jogador, time, alcance, visão, pausa e corrida, e decide a cura.
- Como na obra, o server não confere se a mira está na peça.

## Plano de execução

1. **Config** (novo `src/shared/RepairConfig.luau`; `src/shared/ConstructionConfig.luau`)
   - `RepairConfig`: cura por hit (2%), pausa (2 s), medidas e cores da barra, teto de barras, tranco e atributos. O intervalo e os sons continuam os de `ConstructionSiteConfig`, sem cópia.
   - `ConstructionConfig.Regeneration`: `Delay` 60 e `Amount` 1.
2. **Alcance e visão** (`src/shared/Modules/ConstructionSiteReachModule.luau`)
   - Generalizar para o volume de uma peça pronta (`ConstructionModule.findVolume`).
   - A visão aceita quando o primeiro obstáculo é a própria peça (`ConstructionModule.findRoot`). O resultado para a obra não pode mudar.
3. **Ritmo comum** (`src/server/ConstructionSite/ConstructionSiteService.luau`; novo módulo no server)
   - Extrair `nextHitTimes`, para obra e reparo usarem o mesmo intervalo por jogador, com limpeza na saída dele.
4. **Cura** (`src/server/Construction/ConstructionService.luau`)
   - Função que repara a peça até o máximo e informa se ela encheu.
   - Recusar peça fora do `workspace` ou com vida zero, para um hit não reviver o que acabou de ser destruído.
   - `watchDamage` registra o horário do último dano. A cura não conta como dano, e o registro some com a peça.
5. **Regra no server** (novo `src/server/Repair/RepairService.luau`, iniciado em `src/server/init.server.luau`)
   - Um só laço, sem uma thread por jogador ou peça, com começar e parar por jogador.
   - Conferir a cada hit: `Builder.find` e `Builder.hasDrawn`, `BuilderTeam` contra o time do jogador, alcance com `MovementTrail.getDrift`, visão, pausa e `MovementConfig.SprintingAttribute`.
   - **Pausa, corrida, alcance ou visão recusam o hit sem encerrar o reparo:** ele volta sozinho. Morte, martelo guardado, troca de time, peça destruída e peça cheia encerram.
   - Encerrar também na saída do jogador e na limpeza do mapa.
6. **Remote** (`src/server/ConstructionSite/ConstructionSiteController.server.luau`)
   - `SetHammering` aceita também uma construção pronta. Validar classe, tag `Construction` e se está no `workspace`.
   - Começar uma obra encerra o reparo, e vice-versa. O limite continua só no começo, e parar nunca é descartado.
7. **Alvo e ritmo no client** (novo `src/client/Repair/`; `src/client/ConstructionSite/SiteHammer.luau`; `src/client/BlockPlacement/BlockPlacementServiceClientController.client.luau`)
   - Procurar a peça danificada só quando não há obra a bater.
   - Estado separado de `SiteHammer.isHammering()`, que continua valendo só para a obra.
   - Mira por raio (`findRoot` do que foi atingido); no arame, pelo volume (`ConstructionSiteModule.castRay`), sem nada sólido antes dele.
   - Martelada (`ViewModelHands.swing`) só com o reparo valendo: sem pausa e sem corrida (`SprintState.isSprinting()`). O ritmo da martelada também é comum ao da obra.
   - Avisar o server só quando o alvo muda, e de novo se o começo não foi confirmado.
8. **Barras** (`src/client/Repair/`; `src/client/ConstructionSite/SiteProgressBars.luau`)
   - Extrair o visual comum (fundo e martelo) e criar a barra contínua, com `ObjectPoolModule` e teto.
   - Só peças danificadas, próximas e do time, e só com o martelo na mão.
   - A pausa é percebida pela queda da vida replicada, sem Remote nem atributo novo.
9. **Som e animação** (`src/client/Repair/`; `src/client/ConstructionSite/SiteSounds.luau`; `src/client/DestructibleBlock/`)
   - O server incrementa um contador de reparos em atributo da peça, para o client distinguir reparo de regeneração.
   - Som e tranco a cada mudança do contador, e o som de conclusão quando ela chega com a vida cheia. O tranco usa a mola de `BlockReaction`, mais fraca que a do dano.
10. **Tempo jogado** (`src/server/Progression/PlayTimeRewardService.luau`)
    - Hit de reparo aceito conta como atividade. Os arquivos de corrida não mudam.
11. **GDD e ferramentas** (`docs/game-design.md`)
    - Construção (barra de vida, regeneração), Obra (prioridade e ritmo), Arame farpado, Barricada (a nota sobre as granadas cita os 10 s) e XP por tempo jogado.
    - Rodar `stylua` nos arquivos alterados, `selene src` e `rojo build`.

Não há dado salvo novo.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Danificar e reparar cada uma das 8 peças | 2% por hit, até a vida cheia, sem gastar terra |
| 2 | Aliados juntos | Dois aliados na mesma peça | Os hits somam |
| 3 | Inimigo e ex-dono | Inimigo e dono que trocou de time miram a peça | Não veem a barra nem reparam |
| 4 | Fantasma durante o reparo | Mirar uma peça danificada; tocar durante o reparo, na pausa após dano e com a peça cheia | Durante o reparo, sem fantasma e sem construir; na pausa e com a peça cheia, o fantasma volta e o toque constrói |
| 5 | Obra e peça danificada | As duas ao alcance, alternando a mira | A obra vem primeiro, e o ritmo não acelera |
| 6 | Sob ataque | Tiro, pá e granada durante o reparo | Nenhum hit até 2 s após o dano; barra cinza e sem martelada; depois volta sozinho |
| 7 | Arame sob ataque | 3 golpes seguidos de pá com um aliado reparando | O arame cai no terceiro |
| 8 | Pausa por peça | Dano em uma peça com outra danificada ao lado e uma obra ao alcance | A vizinha e a obra seguem recebendo hits |
| 9 | Corrida | `Shift` e, depois, analógico no máximo, passando pela peça e começando a correr durante o reparo | Não freia nem repara; ao parar, o reparo começa |
| 10 | Regeneração | Esperar 60 s; repetir com dano no meio e com reparo durante a espera | Começa aos 60 s, a 1 por segundo; só o dano reinicia |
| 11 | Bloqueios | Menu, loadout, saque, escada, morte e troca de item | O reparo para |
| 12 | Fim do alvo | Peça destruída e fim da partida durante o reparo | Para sem erro, e a peça destruída não volta |
| 13 | Mira | Vão da porta e da janela, arame e rampa por baixo | Só repara mirando a peça |
| 14 | Visão | Peças grossas e empilhadas; peça atrás de parede | A própria peça não impede; a parede impede |
| 15 | Barra | Todas as peças, vários ângulos, de perto, em 667x375 e tela grande | Visível, sem entrar na peça nem atravessar paredes |
| 16 | Pedido inválido | Pelo console do client: peça inimiga, distante, atrás de parede, bloco de terra, em massa | Recusado |
| 17 | Desempenho | Muitas peças danificadas no celular, com arames sendo reparados | Fluido |
| 18 | Latência | Ping de 150 a 250 ms | Sem hits perdidos nem marteladas fora de hora |
| 19 | Som e gráfico `Low` | Reparar até encher; deixar regenerar até encher | Som e tranco por hit, conclusão só no reparo; a barra aparece no `Low` |
| 20 | Regressão da obra | Construir cada peça | 5 hits, fantasma escondido e corrida interrompida enquanto se bate |

## Critérios de aceite

- [x] Só o time da peça vê a barra e repara, com tudo validado no server.
- [x] Com o martelo na mão e a mira na peça ao alcance, o reparo acontece sem botão e sem gastar terra.
- [x] Durante o reparo o fantasma some e o toque não constrói; os dois voltam quando ele para.
- [x] Nenhum hit conta nos 2 s após um dano na peça, nada se acumula, e a barra mostra a pausa.
- [x] O reparo nunca para nem impede a corrida, e correndo não se repara.
- [x] Alternar entre obra e reparo não aumenta o ritmo dos hits.
- [x] A regeneração só começa após 60 s sem dano, a 1 de vida por segundo.
- [x] Reparar não dá XP próprio, pontos nem estatísticas.
- [x] A obra continua se comportando como hoje.
- [x] `stylua`, `selene` e o build do Rojo passam.

## Checklist

### Implementação
- [x] 1. Config
- [x] 2. Alcance e visão
- [x] 3. Ritmo comum
- [x] 4. Cura
- [x] 5. Regra no server
- [x] 6. Remote `SetHammering`
- [x] 7. Alvo e ritmo no client
- [x] 8. Barras
- [x] 9. Som e animação
- [x] 10. Tempo jogado
- [x] 11. GDD e ferramentas

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado (2 rodadas)
- [x] Implementação confirmada pelo usuário em 31/12/2026

## QA

- **31/12/2026, código:** incompleto. Nenhum bug confirmado. 17 dos 20 cenários conferidos só por leitura do código; 15 (barra), 17 (desempenho) e 18 (latência) não foram testados. `stylua`, `selene` e `rojo build` passaram. O teste no Studio foi autorizado, mas não foi feito, porque havia uma sessão de Play em uso.
- **31/12/2026, Studio (um jogador):** incompleto, sem bugs novos; BUG-1 retestado e corrigido. Passaram: 1, 4, 5, 6, 8, 9 (só `Shift`), 11, 13, 14, 16 e 20. Parciais, sem falha no que rodou: 3 (time trocado por script), 10 (falta um segundo dano no meio dos 60 s), 12 (falta o fim da partida) e 15 (barra medida só por propriedades, porque a captura do mundo 3D saiu preta). Não testados: 2, 7, 17, 18 e 19, e o analógico do 9.

## Bugs encontrados

- [x] BUG-1 (baixa, suspeita, não vista em jogo): a escada pode ser difícil de reparar. A mira nela usa raio, e os vãos entre os degraus somam cerca de 42% da face; mirando em um vão, o raio acerta a parede de trás, o reparo para e o toque volta a construir. Reproduzir: danificar só a escada e mirar reto no meio dela, de frente e do chão. `src/client/Repair/RepairTargeting.luau:71-80`. Decisão do usuário (31/12/2026): a escada é reparada mirando em qualquer ponto, inclusive nos vãos. Corrigido (campo `RepairsByVolume`) e retestado no Studio em 31/12/2026.

## Pendências e observações

**Não testado na conclusão**

- O usuário concluiu a task ciente do que faltou: visual da barra (15), dois jogadores (2, 3 e 7), analógico no celular (9), segundo dano durante os 60 s (10), fim da partida durante o reparo (12), desempenho no celular (17), ping alto (18), som e gráfico `Low` (19).

**Antes de começar**

- Convém validar a 006 no Studio antes, porque os arquivos são os mesmos.

**No Studio (usuário)**

- Nada novo a montar, mas `HammerHitSound` e `ConstructionCompleteSound` ainda não existem em `ReplicatedStorage.Sounds` (aviso no console em 31/12/2026; pendência da 006). Sem eles, a obra e o reparo ficam mudos.

**Riscos e detalhes técnicos**

- **`SiteHammer.isHammering()` tem três efeitos:** esconde o fantasma, ignora o toque e para a corrida. O reparo tem os dois primeiros, mas não para a corrida, então precisa de estado próprio. O atributo `IsHammering` também bloqueia a corrida, pelo `SprintBlockModule`, e não pode ser usado.
- **Confirmação do começo:** a obra usa `IsHammering` para saber se o server aceitou e reenviar o aviso. O reparo precisa de um sinal próprio, como outro atributo no personagem, fora da lista do `SprintBlockModule`.
- **A peça tampa a própria visão:** a obra não colide, mas a peça pronta sim. O alcance atual testa o centro e o alto, que ficam dentro ou atrás dela.
- **Arame sem colisão:** os raios com `RespectCanCollide` o atravessam. Por isso ele é mirado pelo volume.
- **Barra dentro da peça:** o `BillboardGui` fica no centro de algo sólido e pode ser escondido por ela. Partir do centro do volume, e não da peça principal (na porta, na janela e na rampa, ela não é o centro), e aproximar da câmera o bastante para sair da peça. Conferir de frente, de lado e de cima.
- **Custo de recolorir o arame:** cada mudança de vida passa por `BlockReaction.setDamage`, que recolore todas as peças da construção, mais de 80 no arame. Medir no teste 17 com vários arames.
- **Custo das barras:** são até 600 construções. Não percorrer todas a cada frame.
- **Pausa no client:** quem recebe a peça já danificada (entrou agora ou pelo streaming) não viu o dano, e a barra pode aparecer colorida por até 2 s. O server continua recusando os hits.
- **Dano e cura juntos:** se um dano e um hit chegarem na mesma atualização, a queda da vida pode ficar menor ou não aparecer. A pausa do server impede quase todos os casos.
