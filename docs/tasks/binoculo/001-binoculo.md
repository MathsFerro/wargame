# 001 - Binóculo

- **Status:** Test Done (studio)
- **Criada em:** 2026-12-29

## Descrição

### Demanda original
"Binóculo: gadget liberado desde o nível 1, usado como item na mão: o jogador olha por ele com zoom e, ao apertar o botão de atirar (clique ou Fire) sobre um inimigo visível, o marca por 5 s com um pequeno losango sobre ele, visto pelo time através de paredes, para quem ainda não atira bem também ajudar. Só dá para marcar um inimigo que está à vista (nunca através de paredes, blocos, cenário ou fumaça), e nunca um aliado. Quem marca ganha 15 de XP; marcar de novo o mesmo inimigo não dá XP até passar 1 minuto desde a última vez que aquele jogador ganhou XP com ele. Marcação, alvo, tempo e XP são decididos e validados no server, com os valores em config, e a tela precisa funcionar bem no Mobile. Muda a regra do GDD de que, sobre os personagens, além do losango dos aliados só aparece o número de dano. Zoom, alcance da marcação, cor do losango e até que distância ele aparece, recarga, quantos inimigos cada jogador marca ao mesmo tempo, se os 15 também contam como pontos no Scoreboard, se marcar dá assistência, se vale em bonecos de teste, se o marcado percebe e se ele já vem equipado para quem é novo: a definir."

Decisões posteriores do usuário, que prevalecem sobre o texto acima:
- O Binóculo já vem equipado por padrão no nível 1.
- "Não deve marcar instantaneamente, deve aparecer uma progressbar abaixo do centro em branca, jogador precisa pressionar até enche-la; Quando ficar full, ai sim marca o inimigo e reseta essa barra podendo usar novamente."
- "O inimigo não precisa estar precisamente na mira do binoculo, pode adicionar uma folga maior; Diminua um pouco o tamanho da visão; Faça com que seja possível marcar o inimigo lá longe; Botão direito faz uma animação de Zoom (vai servir como toggle, apertou da Zoom in, apertou Zoom out)". Com isso: folga de 6 graus, alcance e losango de 900 studs, moldura menor e zoom alternado pelo botão direito (no toque, botão `Zoom`), sem zoom ao sacar. Onde o texto abaixo disser o contrário, vale o GDD.
- "Só deve ser possível marcar o inimigo quando estiver no zoom; Não deve ficar resetando a progressbar quando muda de target ou move a camera; A progressbar vai enxer enquanto o player estiver segurando o botão, se soltar, reseta rapidamente; Se caso completar a progressbar e não tiver ngm, não marca ngm; Se tiver alguem, pode marcar até 2 inimigos". A escolha dos alvos fica só no server (`src/server/Binoculars/BinocularsTargets.luau`), no lugar do módulo compartilhado.

### Objetivo
Dar a quem ainda não atira bem um jeito de ajudar o time, apontando onde estão os inimigos.

### Escopo
- Novo gadget `Binoculars`, do nível 1, já equipado por padrão.
- Zoom ao sacar, com moldura de binóculo.
- Barra de progresso ao segurar `Fire`/clique e marcação do inimigo.
- Losango sobre o inimigo marcado, para o time.
- 15 pontos e XP por marcação, com espera por inimigo.
- Atualização do GDD.

### Fora de escopo
- Game Pass (o item é livre).
- Marcação em mapa ou minimapa.
- Estatísticas de marcação salvas e assistência por marcação.
- Som ou aviso próprio de marcação.
- 3ª pessoa (desativada).

### Regras e decisões

**Loadout**
- Liberado no nível 1, sem entrada em `UnlockConfig`, e marcado no `DefaultLoadout`. Contas sem dados carregados também o recebem.
- Deixa de valer a regra "o gadget começa vazio". Como não há card para desequipar, não dá para voltar a ficar sem gadget; o server continua aceitando o valor vazio.
- A escolha continua valendo só para a sessão. Quem troca de gadget precisa tocar em `Equip`, inclusive ao desbloquear outro.
- Ordem na seção Gadgets: Binóculo, Dirt Box, Med Kit, Shield Box. No celular, a lista rola.
- Slot 4 e tecla `4`. O jogador continua nascendo com a primária na mão.

**Zoom**
- Liga sozinho quando o Binóculo aparece na mão. Campo de visão 20 (normal: 70), sensibilidade do controle `Aim Speed`, velocidade de andar normal.
- Correr é permitido e tira o zoom até a corrida parar.
- Guardar o item, morrer ou abrir um menu que bloqueia ações desliga o zoom. Fechado o menu, com o item ainda na mão, o zoom volta.
- Visível aos outros: o item na mão, segurado com as duas mãos.

**Segurar e barra**
- Segurar `Fire` (toque) ou o botão esquerdo (mouse) sobre um inimigo enche uma barra branca em **1 s**. Cheia, marca, zera e, com o botão ainda pressionado, volta a encher. Não há recarga de gadget e o item fica na mão.
- Alvo válido: o inimigo vivo e visível mais próximo do centro, dentro de cerca de 3 graus, a até 300 studs.
- Nunca através de parede, bloco, construção, cenário ou fumaça. Personagens, caixas e arame farpado não tampam. Nunca um aliado.
- Alvo perdido (saiu do cone, do alcance ou se escondeu) com o botão pressionado: a barra esvazia em 1 s, no mesmo ritmo em que enche. Se o mesmo alvo voltar, continua de onde está.
- O progresso é de um alvo só. Se outro inimigo virar o alvo, começa do zero.
- Soltar o botão, guardar o item, morrer ou abrir um menu zera.
- Não enche durante o saque (0,25 s). Nada enche sem alvo.
- Segurar o botão interrompe a corrida.
- Barra: centralizada, topo a 30 px abaixo do centro da tela, 80 x 8 px, branca com contorno escuro. Só aparece com progresso maior que zero. Fica sobre a moldura do zoom. Não coincide com a barra de recarga nem com a de pente, que só existem com arma na mão; as caveiras ficam a 80 px.

**Marca**
- Losango sobre a cabeça, na cor forte do time do inimigo, um pouco maior que o dos aliados, de tamanho fixo na tela, visto através de paredes e fumaça pelo time de quem marcou, até 300 studs da câmera, por 5 s.
- Quem marcou pode ter várias marcas ao mesmo tempo (limitadas só pelo tempo de 1 s para cada uma).
- Há uma marca por inimigo por time: marcar de novo renova os 5 s.
- Segurar sobre um inimigo já marcado enche normalmente e, ao completar, renova. Um inimigo não marcado dentro do cone tem prioridade sobre um já marcado.
- A marca some se o alvo morrer ou trocar de time. Continua se quem marcou morrer, trocar de time ou sair, para o time que a recebeu.
- O marcado não percebe. Marcar não cancela a proteção ao nascer, e um inimigo protegido pode ser marcado.

**Pontos e XP**
- Cada marcação concluída dá **15 pontos no Scoreboard e 15 de XP**, pela mesma regra de `XpPerPoint`.
- Quem marca não ganha de novo com o mesmo inimigo antes de 1 minuto desde a última vez que ganhou com ele. Vale por dupla (quem marcou, quem foi marcado), mesmo após morte, troca de time ou reconexão no mesmo servidor. A marca acontece normalmente nesse intervalo.
- Não conta como assistência.
- Bonecos de teste inimigos podem ser marcados. Dão XP quando `DoDummiesGiveXp` estiver ligado, sem pontos no Scoreboard, com a mesma espera de 1 minuto.
- Sem dados carregados, o XP segue a regra atual e os pontos contam normalmente.

## Plano de execução

Nomes internos: Id `Binoculars`, `DisplayName` `Binoculars`, descrição `Mark enemies for your team.` Implementar depois da task [caixa-de-terra/001](../caixa-de-terra/001-caixa-de-terra.md).

1. **Gadget sem recarga nem uso por toque.** Ajustar `src/shared/GadgetConfig.luau` e `src/server/Gadget/GadgetService.luau` para aceitar um gadget com essa característica declarada no catálogo (sem `if` pelo nome): `UseGadget` é recusado para ele, o item nunca é escondido e não há recarga na barra. `src/client/Gadget/GadgetServiceClientController.client.luau` ignora o `Tool.Activated` dele (no toque, o `Activated` dispara com qualquer toque na tela). Criar `src/server/Gadget/Behaviors/Binoculars.luau` se o contrato continuar exigindo um módulo por Id. Med Kit, Shield Box e Dirt Box não mudam de comportamento.
2. **Catálogos e loadout.** Incluir o gadget em `GadgetConfig` (`MenuOrder` 1, reordenando os demais), item na mão em `src/shared/ViewModelConfig.luau`, pose em `src/shared/HeldPoseConfig.luau`, miniatura em `src/shared/InventoryConfig.luau` e `Gadget` no `DefaultLoadout` de `src/shared/LoadoutConfig.luau`.
3. **Zoom.** Nova fonte em `src/client/Camera/FieldOfView.luau` (hoje só `Aim` e `Sprint`), `Aim Speed` durante o zoom em `src/client/Settings/CameraSensitivity.luau`, ViewModel escondido e moldura desenhada por código em `src/client/Binoculars/`.
4. **Regra compartilhada.** `src/shared/BinocularsConfig.luau` (tempo de encher e esvaziar, ângulo, alcance, duração da marca, pontos, espera, tolerâncias, medidas e cores) e um módulo em `src/shared/Modules/` com a fórmula do progresso e a escolha do alvo, usados pelo server e pelo client. Visão: `SmokeVolumeModule.isSegmentBlocked` e a mesma regra de cenário e blocos usada pelas caixas (`DeployableBoxService.isVisible`), movida para um lugar comum se necessário.
5. **Remotes** (`default.project.json`):
   - client para server: início e fim do aperto (`RemoteEvent`) e direção da mira cerca de 10 vezes por segundo enquanto segura (`UnreliableRemoteEvent`);
   - server para client: marcação concluída (para quem marcou) e inimigo marcado (só para o time).
6. **Server** (`src/server/Binoculars/`): Controller valida tipos (booleano; vetor finito e unitário) e aplica rate limit; o Service calcula o **próprio progresso**, pelo relógio do server:
   - a cada passo confere jogador vivo, Binóculo na mão e sacado, uma só Tool, alvo vivo e inimigo, dentro do ângulo medido a partir da cabeça no server, no alcance e visível;
   - enche se valer, esvazia se não; direção parada há mais de 0,3 s conta como alvo perdido;
   - só o server marca. Ao soltar, um progresso a até 0,1 s de completar é aceito, para cobrir a variação da rede;
   - o client nunca envia alvo, progresso ou resultado.
7. **Pontos e XP.** Função pública em `src/server/Scoreboard/ScoreService.luau` para premiar (o `ProgressionService` já converte pontos em XP) e função pública em `src/server/Progression/ProgressionService.luau` para os bonecos, que dão só XP. A espera de 1 minuto fica em memória no server.
8. **Corrida.** O começo do aperto interrompe a corrida no `src/server/Sprint/SprintService.luau` (hoje o gadget só interrompe por `GadgetService.observeUse`) e no `SprintState` do client.
9. **Client** (`src/client/Binoculars/`): botão `Fire` para o Binóculo na posição do atual (o do `WeaponHud` some sem arma na mão), clique esquerdo com mouse, barra de progresso como previsão (se encher antes do server, fica cheia esperando a confirmação) e losango, reaproveitando `src/client/Team/AllyMarker.luau` com tamanho, cor e distância configuráveis. Menus bloqueiam pelo `ActionLock`.
10. **GDD** (`docs/game-design.md`): seção do Binóculo em Gadgets; Loadout (gadget padrão, fim do `NONE` inicial); a regra do que aparece sobre os personagens (seção Times); botões de toque e Pontos do Scoreboard e XP.

## Plano de testes

Usar pelo menos 2 jogadores em times opostos e 1 aliado, mais os bonecos de teste.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Loadout padrão | Entrar com conta nova e dar `Deploy` | Binóculo no slot 4, card `Equipped` |
| 2 | Caminho principal | Sacar, mirar um inimigo e segurar 1 s | Zoom ao sacar; barra enche, marca, zera; aliado vê o losango por 5 s |
| 3 | Pontos e espera | Marcar o mesmo inimigo duas vezes em menos de 1 min e depois de 1 min | +15 pontos e XP na primeira; nada na segunda; +15 após 1 min |
| 4 | Alvo perdido | Encher até a metade e sair do alvo; voltar; soltar | Esvazia aos poucos, retoma de onde está e zera ao soltar |
| 5 | Troca de alvo | Passar de um inimigo para outro segurando | A barra recomeça do zero |
| 6 | Visão | Tentar marcar atrás de parede, bloco, construção, cenário e fumaça, e com a fumaça abrindo no meio do aperto | Não marca; a barra esvazia |
| 7 | Aliado e alcance | Mirar um aliado e um inimigo além de 300 studs | A barra não enche |
| 8 | Já marcado | Segurar sobre um marcado, com e sem outro inimigo no cone | Renova os 5 s; o não marcado tem prioridade |
| 9 | Interrupções | Guardar, morrer, abrir Settings e loadout enquanto segura; correr | Barra zera; correr tira o zoom até parar |
| 10 | Boneco | Marcar um boneco inimigo | Losango e XP, sem pontos |
| 11 | Fim da marca | Matar o marcado; matar quem marcou | Some com o alvo; continua sem quem marcou |
| 12 | Toque em 667x375 | Segurar `Fire` e girar a câmera com outro dedo | Funciona sem cobrir a mira; tocar fora do botão não marca |
| 13 | Pedido inválido | Enviar início sem o Binóculo, direção com `NaN` ou não unitária, spam de início e fim, direção através de parede | Server ignora; nenhuma marca, ponto ou XP |
| 14 | Atraso de rede | Testar com latência simulada | A marca depende do server; a barra cheia espera a confirmação |
| 15 | Outros gadgets | Usar Med Kit, Shield Box e Dirt Box | Comportamento e recarga inalterados |

## Critérios de aceite

- [ ] Jogador novo nasce com o Binóculo no slot 4.
- [ ] O zoom liga ao sacar e desliga ao guardar, morrer, correr ou abrir menu.
- [ ] Só segurar por 1 s sobre um inimigo visível marca; o server mede o tempo e valida o alvo.
- [ ] Não se marca aliado nem através de parede, bloco, cenário ou fumaça.
- [ ] A barra branca enche, esvazia e zera conforme as regras, sem colidir com outros elementos em 667x375.
- [ ] O losango aparece por 5 s só para o time.
- [ ] 15 pontos e XP, com espera de 1 minuto por inimigo; boneco dá só XP.
- [ ] Os outros gadgets não mudam.
- [ ] GDD atualizado.

## Checklist

### Implementação
- [x] Gadget sem recarga nem uso por toque
- [x] Catálogos, item na mão e loadout padrão
- [x] Zoom, sensibilidade e moldura
- [x] Config e módulo compartilhado de progresso e alvo
- [x] Remotes
- [x] Validação e marcação no server
- [x] Pontos, XP e espera
- [x] Interrupção da corrida
- [x] Botão `Fire`, barra e losango
- [x] GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- **2027-01-01, código e Studio:** **passou, sem bugs**. Testado pelas regras atuais do GDD, que mudaram desde a criação desta task (gadget inicial, liga e desliga do zoom, a barra não depende do alvo, 900 studs). Conferidos: zoom, barra, até 2 alvos com prioridade para os não marcados, aliado, parede e fumaça bloqueiam, arame não; +15 de XP e espera de 60 s; pedidos inválidos; corrida, Settings e guardar; toque em 667x375; marca vista só pelo time; some com a morte do marcado e continua com a de quem marcou; com 200 ms de ping, 0,7 s não marca e 1,05 s marca. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Balanceamento a observar no teste: sem recarga, marcando inimigos diferentes dá para juntar até 225 de XP por minuto com 15 inimigos, sem combater.
- A validação garante o tempo segurado e a visão, mas não impede um aimbot, como também não impede no tiro.
- A marca é enviada no momento em que acontece: quem entra no time durante os 5 s não a recebe.
- Conferir no Studio se o losango aparece em um inimigo distante caso o mapa use `StreamingEnabled`.
- A estrutura de gadgets e a de XP ainda não têm o teste no Studio concluído.
