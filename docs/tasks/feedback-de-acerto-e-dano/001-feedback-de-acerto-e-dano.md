# 001 - Feedback de acerto e dano

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

Item do backlog (Release 1.0.0), pedido pelo usuário como "Feedback de acerto e dano":

> **Feedback de acerto e dano:** melhorar a UI e os sons do combate em quatro situações. Ao acertar um inimigo: marcador de acerto melhor, diferente na cabeça, com som, e um número de dano em um billboard sobre o inimigo atingido, visível só para quem está atirando nele, como em Rivals. O número acumula o dano a cada novo acerto; depois de cerca de 2 s sem acertar, o billboard some com uma animação em que gira caindo para baixo. Ao eliminar: confirmação na tela com som próprio. Ao ser atingido: vignette vermelho na tela de quem toma o hit, indicador da direção do tiro e som de dano. Reação no atingido, vista por todos (piscada ou partículas). O server confirma acerto, dano e eliminação, e o número mostrado vem do dano aplicado por ele. Acertar bloco continua sem marcador de acerto nem número de dano. O que acontece com o billboard quando o inimigo morre ou fica atrás de uma parede, se o número muda no acerto na cabeça e o visual de cada efeito: a definir. _(Dificuldade: Média · Custo: M)_

### Objetivo

Deixar claro, principalmente no celular, quando o jogador acerta, elimina e é atingido.

Já existe no código e é reaproveitado: marcador de acerto em X (branco no corpo, amarelo na cabeça, vermelho na eliminação), `HitmarkerSound`, caveiras, `+50 Coins`, anel, brilho nas bordas e killfeed.

### Escopo

- Destaque do marcador de acerto na cabeça.
- Número de dano acumulado sobre o inimigo atingido.
- Sons de acerto na cabeça, de eliminação e de dano recebido.
- Vinheta vermelha e arco de direção para quem é atingido.
- Retirada do texto de dano dos bonecos de teste.

### Fora de escopo

- HUD de vida e regeneração.
- Mudanças no killfeed, nas caveiras, nas moedas, no anel e no brilho de eliminação.
- Vibração no celular e tremor de câmera.
- Imagens e texturas novas (tudo é desenhado por código).
- Partículas ou outra reação visual no atingido (decisão do usuário em 2026-12-26, que retira as partículas coloridas já implementadas).

### Regras e decisões

Confirmadas com o usuário. Os valores numéricos são iniciais e ficam em `src/shared/CombatFeedbackConfig.luau`.

**Marcador de acerto**
- Na cabeça, os traços ficam maiores e mais grossos, além de amarelos. A eliminação continua vermelha, inclusive na cabeça, e mantém o formato maior nesse caso.

**Número de dano**
- Visto só por quem causou o dano. Cada jogador vê apenas a soma do próprio dano.
- Soma o dano que o server aplicou (no golpe final, só a vida que restava). O total é arredondado somente na tela.
- Branco se o último acerto foi no corpo, amarelo e um pouco maior se foi na cabeça, vermelho na eliminação.
- Parede, bloco ou cenário o escondem.
- Após cerca de 2 s sem novo acerto, some com uma animação em que gira caindo para baixo. Um acerto depois disso começa do zero.
- Quando o inimigo morre, o número fica parado no lugar da morte por 0,3 s e então cai (decisão do usuário em 2026-12-26; antes, 2 s).
- Se outro jogador eliminar quem você feriu, o número mantém a cor e também para no lugar da morte por 0,3 s.
- Ao renascer, o inimigo começa com a contagem zerada.
- Há um número por alvo, e vários podem estar na tela ao mesmo tempo.
- A queda é rápida e com bastante giro (decisão do usuário em 2026-12-26): 0,35 s e 540 graus.

**Sons**
- Cada acerto toca um só, nesta prioridade: `EliminationSound`, `HeadshotSound`, `HitmarkerSound`. A eliminação na cabeça toca só o `EliminationSound`.
- A pá usa `HitmarkerSound` ou `EliminationSound` (não tem acerto na cabeça).
- Os três sons de acerto são ouvidos só por quem atacou e seguem o atraso atual do `HitmarkerSound` (0,08 s após o disparo).
- `DamageSound` é ouvido só por quem foi atingido.
- Todos entram no volume `SFX`.

**Quem é atingido**
- Vinheta vermelha rápida nas bordas, mais forte com mais dano, sem cobrir o centro.
- Arco vermelho em volta da mira apontando o atacante por cerca de 1 s. Acompanha o giro da câmera. Há um arco por atacante, e um novo acerto do mesmo atacante renova o dele.
- A posição do atacante é a do momento do acerto, enviada pelo server.
- Queda, reset e troca de time não geram vinheta, arco nem som de dano.

**Geral**
- O server confirma acerto, dano e eliminação. O client só desenha.
- Bloco, aliado e inimigo com proteção ao nascer não geram marcador, número, som, vinheta nem arco.
- Armas, pá e bonecos de teste contam. Boneco não é jogador, então não há aviso de dano recebido para ele.
- Ao morrer, o jogador tem os próprios números, a vinheta e os arcos limpos. O som do golpe fatal que ele deu ou recebeu ainda toca.
- Bonecos de teste: saem as linhas `Damage` e `Total` do texto, que sobreporiam o número novo. O mortal mostra só `HP`, o imortal só o nome, e a vida continua restaurando como hoje.

## Plano de execução

1. Criar a config com os valores de marcador na cabeça, número, vinheta e arco (`src/shared/CombatFeedbackConfig.luau`). Declarar em `ReplicatedStorage.Events` o Remote `DamageTaken` (`RemoteEvent`) (`default.project.json`), só do server para o client.
2. Fazer o acerto em personagem devolver o alvo, o ponto atingido e o dano aplicado, a partir do valor que `CharacterDamageModule.apply` já retorna (`src/server/Weapon/ShotResolver.luau`, `src/server/Weapon/WeaponService.luau`, `src/server/Shovel/ShovelService.luau`). Na pá, a posição vem da peça atingida no server, não do ponto enviado pelo client.
3. Criar um service que envie os avisos de um acerto do mesmo jeito para arma e pá (`src/server/CombatFeedback/CombatFeedbackService.luau`): `HitConfirmed` para o atacante (alvo, posição, dano, cabeça, eliminação), `DamageTaken` para o atingido, se for jogador (dano e posição do atacante). Usá-lo nos controllers (`src/server/Weapon/WeaponController.server.luau`, `src/server/Shovel/ShovelController.server.luau`).
4. Dar o formato maior ao marcador na cabeça (`src/client/Weapon/HitMarker.luau`) e ajustar a leitura do `HitConfirmed` (`src/client/Weapon/WeaponServiceClient.luau`, `src/client/Weapon/WeaponServiceClientController.client.luau`).
5. Escolher um único som por acerto conforme a prioridade, usando o `HitConfirmed` e não o `EliminationConfirmed`, para não duplicar (`src/shared/WeaponSoundConfig.luau`, `src/client/WeaponSound/WeaponSounds.luau`). Som ausente no Studio gera aviso, sem erro, como hoje.
6. Criar o número de dano em billboard que não aparece através de paredes, preso a uma posição que sobreviva ao corpo sumir na morte, com `ObjectPoolModule` e `SpringModule` (`src/client/CombatFeedback/`).
7. Criar a vinheta, o arco e o som de dano, em tela própria (a tela da mira é desligada na morte), desenhados por código como em `KillImpact.luau` (`src/client/CombatFeedback/`).
8. Partículas: retiradas do escopo por decisão do usuário em 2026-12-26. Nada a criar.
9. Retirar o texto de dano dos bonecos (`src/server/TestDummy/TestDummyService.luau`).
10. Registrar as regras desta task no GDD (`docs/game-design.md`): Combate (sons), Controles e interface (marcador, número, vinheta e arco), a exceção do número à regra de não haver informação acima dos personagens, e o que o `Low` desliga.
11. Atualizar o sourcemap, formatar, lintar e gerar o build (`rojo sourcemap`, `stylua src`, `selene src`, `rojo build`).

**Ação no Studio (usuário):** colocar os sons `HeadshotSound`, `EliminationSound` e `DamageSound` em `ReplicatedStorage.Sounds`, ao lado do `HitmarkerSound`.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Acerto no corpo | Atirar no corpo de um boneco | Marcador branco normal, número branco somando, `HitmarkerSound` |
| 2 | Acerto na cabeça | Atirar na cabeça | Marcador amarelo maior e mais grosso, número amarelo e maior, só `HeadshotSound` |
| 3 | Eliminação no corpo e na cabeça | Eliminar o boneco mortal das duas formas | Marcador e número vermelhos, só `EliminationSound`; número parado 0,3 s e depois cai girando |
| 4 | Expiração | Acertar, esperar mais de 2 s e acertar de novo | O número gira e cai; o novo começa do zero |
| 5 | Golpe final e arredondamento | Zerar o boneco mortal com o rifle | O total é 100, sem casas decimais nem sobra de dano |
| 6 | Vários alvos e rajada | Disparar em vários bonecos em sequência | Um número por alvo, sem travamentos nem objetos acumulando |
| 7 | Pá | Golpear boneco e outro jogador | Número e som corretos; o atingido recebe vinheta, arco e som |
| 8 | Ser atingido | Com 2 jogadores, atirar de frente, lado e costas e girar a câmera | Vinheta mais forte com mais dano, arco apontando o atacante, `DamageSound` |
| 9 | Visibilidade | Com 2 jogadores, comparar as duas telas | Só o atacante vê o número |
| 10 | Parede | Acertar e fazer o alvo passar atrás de parede ou bloco | O número fica escondido |
| 11 | Dois atacantes e aliado | 3 jogadores (ou 2 e um boneco) | Cada atacante vê só o próprio total; dois arcos no atingido; aliado sem nenhum efeito |
| 12 | Sem efeito | Acertar bloco e inimigo sob proteção; cair e resetar | Nenhum dos efeitos novos |
| 13 | Morte | Morrer com número, vinheta e arco na tela | Tudo é limpo; o som do golpe fatal toca |
| 14 | Settings | Repetir com `Low` e com `SFX` em 0% | Número, vinheta e arco continuam no `Low`; sem som em 0% |
| 15 | Celular | Testar em aparelho ou emulador 667x375 | Número e marcador legíveis; vinheta e arco não cobrem os botões nem a mira |
| 16 | Client disparando os Remotes novos | Chamar `DamageTaken` com `FireServer` | Nada acontece: o server não escuta esse Remote |

## Critérios de aceite

- [x] O acerto na cabeça se distingue do corpo pelo formato do marcador, não só pela cor.
- [x] O número bate com a vida tirada, inclusive no golpe final, e cada jogador vê só o próprio dano.
- [x] O número fica escondido atrás de parede, cai após cerca de 2 s e, na morte, espera 0,3 s no lugar.
- [x] Cada acerto toca um único som, conforme a prioridade.
- [x] O atingido recebe vinheta, arco apontando para o atacante e som de dano.
- [x] O atingido não mostra partículas coloridas, na tela de ninguém.
- [x] Bloco, aliado e inimigo sob proteção não geram nenhum feedback.
- [x] Dano, alvo e posições vêm do server.
- [x] Os objetos visuais são reaproveitados e têm teto, sem crescer com o número de tiros.
- [x] Os bonecos de teste não mostram mais o texto de dano.

## Checklist

### Implementação
- [x] 1. Config e Remote (sem `HitReaction`, retirado em 2026-12-26)
- [x] 2. Alvo, ponto e dano devolvidos pelo server
- [x] 3. `CombatFeedbackService` usado por arma e pá
- [x] 4. Marcador na cabeça
- [x] 5. Sons por prioridade
- [x] 6. Número de dano
- [x] 7. Vinheta, arco e som de dano
- [x] 8. Partículas: retiradas por decisão do usuário (2026-12-26)
- [x] 9. Texto dos bonecos de teste
- [x] 10. GDD atualizado
- [x] 11. Sourcemap e build

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-26, somente código (Studio não usado): **erro**, 1 bug. Os demais cenários estão corretos no código, mas nenhum foi comprovado em execução. O cenário 15 (celular) não foi testado. O QA não rodou `stylua` nem `selene`.

## Bugs encontrados

- [x] BUG-1 (média): o número de dano pode aparecer acima de uma parede que esconde o inimigo por inteiro. Reproduzir: acertar um boneco a 20 a 100 studs e pôr uma parede de 2 blocos na frente antes de 2 s. O número fica 2 studs acima da cabeça e sobe mais 40 px na tela, o que a longa distância passa muito da parede (`src/client/CombatFeedback/DamageNumber.luau`, `src/shared/CombatFeedbackConfig.luau`). Encontrado por cálculo, não visto em jogo. Situação: corrigido em 2026-12-26 (checagem de linha de visão, `LineOfSight.luau`), validado pelo usuário na conclusão da task.

## Pendências e observações

- Os sons `HeadshotSound`, `EliminationSound` e `DamageSound` serão fornecidos pelo usuário e colocados no Studio. Sem eles, os testes de som não podem ser concluídos.
- Os testes de direção, visibilidade e aliado precisam de 2 ou 3 jogadores no Studio.
