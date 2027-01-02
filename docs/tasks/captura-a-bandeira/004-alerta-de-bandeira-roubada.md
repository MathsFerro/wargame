# 004 - Alerta de bandeira roubada

- **Status:** Test Pending (studio)
- **Criada em:** 2027-01-01
- **Release:** 1.0.0
- **Novidade para o jogador:** `Siren and red alert when your flag is taken`

## Descrição

### Demanda original
Pedido do usuário:

> Quando inimigo coletar a bandeira do seu time, deve aparecer um alerta na tela e tocar um som de sirene para o time que teve a bandeira roubada (AlertSound, deve tocar umas 8x); Deve rodar um vignette bem suave vermelho de alerta

Vem do item **Alerta de bandeira roubada** do `docs/backlog.md` (Release 1.0.0).

**Task anterior relacionada:** [001 - Bandeira e capturas](001-bandeira-e-capturas.md), que criou a bandeira, os estados dela e o marcador do portador.

### Objetivo
Hoje o time só percebe o roubo se olhar para o ícone sobre o portador. O alerta avisa o time dono no momento da pegada, para dar tempo de reagir.

### Escopo
- Aviso em texto na tela.
- Sirene `ReplicatedStorage.Sounds.AlertSound` repetida 8 vezes.
- Vinheta vermelha suave nas bordas da tela.
- Trecho do alerta no `docs/game-design.md`.

### Fora de escopo
- Alerta ao time que pegou a bandeira.
- Avisos de devolução, captura ou retorno da bandeira.
- Mudança nas regras da bandeira.
- Ajuste novo no menu de Settings.
- Mudança no server ou nos bots, Remote novo e dado salvo.

### Regras e decisões

**Quando dispara**
- Em toda pegada da bandeira do próprio time, na base ou caída, feita por jogador ou bot.
- Uma nova pegada com o alerta ativo recomeça o alerta do zero (8 repetições), sem sobrepor sirenes.
- Só o time dono da bandeira vê e ouve.
- Quem entra no time, ou no servidor, com a bandeira já carregada não recebe o alerta: não houve pegada para ele.

**O que aparece**
- Texto `YOUR FLAG WAS STOLEN!`, no centro, logo abaixo do placar, enquanto a sirene toca.
- A sirene tem 0,84 s (conferido no Studio). As 8 repetições somam cerca de 7 s, uma após a outra, e seguem o volume de `Sounds` do Settings.
- A vinheta é vermelha, suave, pulsa a cada toque da sirene e dura só enquanto ela toca. Não cobre o centro nem a mira e não captura toques.
- No gráfico `Low`, o alerta é igual ao do `High`.
- O número de repetições, o texto, as posições, as cores e a força da vinheta ficam em config.
- Durante o `LEVEL UP!`, o texto ocupa o lugar do placar, que fica escondido.

**Quando para antes**
- A bandeira volta à base: devolvida, capturada ou por retorno automático. Texto, sirene e vinheta somem juntos.
- Se a bandeira só cair, o alerta continua.
- No intervalo e na troca de mapa.
- Quando o jogador troca de time ou fica sem time.

**Morto e tela de loadout**
- Quem está morto recebe tudo, com o texto abaixo da mira, sem cobrir os botões da tela de morte (`Revive` e `Edit Loadout`). Ao renascer com o alerta ativo, o texto volta para baixo do placar.
- Com a tela de loadout aberta, só há a sirene e a vinheta, sem o texto, esteja o jogador vivo ou morto. Fechada a tela com o alerta ativo, o texto aparece.

**Casos de borda**
- Morrer ou renascer não reinicia nem encerra o alerta.
- Sem o `AlertSound` no Studio, o console mostra um aviso, e o texto e a vinheta aparecem por um tempo fixo definido em config.

**Ajuste pedido em 2027-01-01** (vale sobre o que estiver diferente acima e nos testes e critérios abaixo)
- O texto fica na tela enquanto o inimigo carrega a bandeira, e não só enquanto a sirene toca.
- O portador ganha um contorno na cor do time dele, visto só pelo time dono; o ícone da bandeira continua.
- A sirene e a vinheta duram 10 s (`AlarmDuration`), no lugar das 8 repetições.
- A queda ou a morte do portador encerra texto, contorno, sirene e vinheta.
- Quem entra no time com a bandeira já carregada vê o texto e o contorno, sem sirene.

## Plano de execução

Não há Remote nem mudança no server. O `FlagService` já grava o atributo `State` (`FlagConfig.StateAttribute`) no modelo da bandeira, que é `Persistent` e por isso chega ao client a qualquer distância. Uma pegada é a passagem desse atributo para `Carried`, vinda de `Base` ou de `Dropped`, e a volta à base é a passagem para `Base`. O alerta é só visual e sonoro, e o server continua decidindo a pegada.

1. Criar a config do alerta (`src/shared/FlagAlertConfig.luau`).
   - Nome do som (`AlertSound`), repetições (8), texto, duração sem o som, posição do texto com o jogador vivo e morto, fonte (do `UiConfig`), cores, `DisplayOrder` e vinheta.
   - Valores iniciais da vinheta, a calibrar no Studio: borda de 0,16 da tela e transparência mínima de 0,65.
2. Criar o efeito (`src/client/Flag/FlagAlert.luau`).
   - API: `start` (recomeça se já estiver ativo), `stop`, troca da posição e da visibilidade do texto, e `Destroy`.
   - Texto em uma `ScreenGui` com `DeviceSafeInsets`, com a escala de `ScreenScaleModule.createRoot`, abaixo do Settings e do Scoreboard.
   - Vinheta em outra `ScreenGui`, com `ScreenInsets` `None`, usando `src/client/CombatFeedback/createScreenEdges.luau` e o `SpringModule` no pulso. Precisa aparecer por cima da tela de loadout (`DisplayOrder` acima de 10 e abaixo do `Choose a Team`, 12).
   - Um único `Sound`, obtido com `StudioSounds.find` e `StudioSounds.clone` (que o põe no grupo `SFX`) e reiniciado a cada repetição. `StudioSounds.playPersonal` não serve, porque não conta repetições nem permite parar.
   - `stop` interrompe o som, a contagem de repetições e a vinheta, sem deixar repetição agendada.
3. Criar o script de entrada (`src/client/Flag/FlagAlertController.client.luau`).
   - Observa as bandeiras pela tag `FlagConfig.Tag` e só reage à do time do jogador (`FlagConfig.TeamAttribute`).
   - Dispara na passagem para `Carried`; o estado já existente quando a bandeira chega ao client não dispara.
   - Para na passagem para `Base`, quando o modelo é removido (troca de mapa), no intervalo (`MatchConfig.StateAttribute`) e na troca ou perda de time.
   - Ajusta o texto conforme o jogador está vivo ou morto e conforme `LoadoutScreenState`.
   - Desconecta as ligações de cada bandeira removida.
4. Atualizar a seção Captura a Bandeira do `docs/game-design.md`, só com o trecho do alerta.
5. Rodar `stylua src`, `selene src`, o build e o sourcemap do Rojo.

**Convivência com [redesign-dos-menus/001](../redesign-dos-menus/001-menus-no-modelo-14.md) (em Dev Doing, sem commit):** não tocar em `src/client/Flag/FlagServiceClientController.client.luau`, `src/shared/FlagConfig.luau` nem `src/shared/NotificationConfig.luau`. No GDD, editar só o trecho do alerta. O commit desta task é separado.

## Plano de testes

Não há Remote novo, então não há cenário de pedido inválido vindo do client.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Um inimigo (bot ou jogador) pega a sua bandeira na base | Texto abaixo do placar, 8 toques da sirene e vinheta pulsando a cada toque; somem juntos após cerca de 7 s |
| 2 | Time que pegou | Com 2 clientes, olhar o do time que pegou | Não vê nem ouve nada |
| 3 | Nova pegada | Com o alerta ativo, o portador cai e outro inimigo pega a bandeira | O alerta recomeça do zero, sem duas sirenes |
| 4 | Queda | O portador morre durante o alerta | O alerta continua até o fim |
| 5 | Volta à base | Durante o alerta: devolver a bandeira, deixar o inimigo capturar e, em outra vez, esperar o retorno automático (reduzir `ReturnDelay` para o teste e restaurar depois) | Texto, sirene e vinheta param na hora |
| 6 | Morto | Roubarem a bandeira com o jogador morto e renascer durante o alerta | Texto abaixo da mira, sem cobrir `Revive` nem `Edit Loadout`; ao renascer, o texto vai para baixo do placar |
| 7 | Tela de loadout | Roubarem a bandeira com a tela aberta e fechá-la durante o alerta | Só sirene e vinheta; ao fechar, o texto aparece |
| 8 | Fim de partida e mapa novo | Encerrar a partida com o alerta ativo e jogar a partida seguinte em outro mapa | O alerta para no intervalo e volta a funcionar no mapa novo |
| 9 | Entrada atrasada | Escolher o time com a bandeira dele já carregada | Sem alerta |
| 10 | Volume e gráfico | `Sounds` em 0% e em 50%; repetir no gráfico `Low` | A sirene segue o volume; texto e vinheta não mudam |
| 11 | Telas | 667x375 no toque e tela grande, com eliminações no killfeed, um aviso de erro e uma subida de nível durante o alerta | Nada cobre o placar, a mira, o killfeed, os avisos nem os botões; o texto cabe |
| 12 | Distância | Estar no lado oposto do mapa | O alerta chega igual |

## Critérios de aceite

- [ ] Toda pegada da própria bandeira, na base ou caída, alerta todo o time dono, e só ele.
- [ ] A sirene toca 8 vezes (valor da config), sem sobreposição, no volume de `Sounds`.
- [ ] A vinheta pulsa a cada toque, dura só enquanto a sirene toca e não cobre o centro nem a mira.
- [ ] O texto `YOUR FLAG WAS STOLEN!` cabe em 667x375, sem cobrir o placar nem os controles.
- [ ] A volta da bandeira à base encerra o alerta na hora; a queda não.
- [ ] O alerta não sobra no intervalo nem depois da troca de time.
- [ ] Morto e tela de loadout seguem as regras desta task.
- [ ] Nenhuma regra da bandeira nem código do server muda.

## Checklist

### Implementação
- [x] Passo 1: `FlagAlertConfig`
- [x] Passo 2: `FlagAlert`
- [x] Passo 3: `FlagAlertController`
- [x] Passo 4: trecho do alerta no GDD
- [x] Passo 5: formatação, lint, build e sourcemap

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Studio:** o código espera o `Sound` `ReplicatedStorage.Sounds.AlertSound`, já conferido (0,84 s).
- **Comportamento em jogo:** só pode ser validado no Studio.
- **Build:** a árvore tem outra task em andamento; uma falha de build pode vir dela, e não desta.
