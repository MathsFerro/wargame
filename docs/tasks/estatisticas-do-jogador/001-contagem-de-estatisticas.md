# 001 - Contagem de estatísticas

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original
"Tela de Profile". A tela depende de números que ainda não são contados, e o usuário decidiu separar em duas tasks: esta (contagem) vem antes da [tela-de-profile/001](../tela-de-profile/001-aba-de-profile-no-loadout.md).

Item relacionado do backlog: **Estatísticas do jogador**. Esta task cobre só a parte listada no escopo.

### Objetivo
O server contar e salvar os números que o Profile vai mostrar. O `DataSchema` já tem os campos em `Stats`, mas hoje só o primeiro e o último login são gravados.

### Escopo
- Kills, mortes, assistências, headshots e melhor sequência de kills.
- Kills por arma, base da "melhor arma" do Profile.
- Blocos colocados e destruídos.
- Tempo de jogo.

### Fora de escopo
- Qualquer UI ou Remote.
- Vitórias, derrotas, empates e bandeiras capturadas (não há modos de jogo).
- Ranking.

### Regras e decisões

**Confirmadas pelo usuário**
- Headshot é a eliminação cujo tiro final foi na cabeça. Tiro na cabeça que não elimina não conta.
- Assistência: causar pelo menos 25 de dano na vítima nos 10 s antes da morte dela, sem ser quem a eliminou.
- Bonecos de teste não contam para kills, mortes, assistências e headshots.

**Do plano aprovado**
- Só o server conta. Nada é recebido do client.
- Queda do mapa e reset contam como morte e zeram a sequência.
- Troca de time não conta como morte, mas zera a sequência.
- A pá conta como arma, em kills e na melhor arma. Ela não tem headshot.
- A assistência só existe quando outro jogador elimina a vítima. O dano acumulado nela zera no renascimento.
- Bloco destruído é qualquer bloco quebrado pelo jogador, por pá ou tiro, inclusive os colocados.
- Tempo de jogo é todo o tempo conectado, inclusive na tela de loadout.
- K/D não é salva: é calculada na exibição.

**Detalhamento**
- A sequência vale enquanto o jogador está vivo no servidor e não é salva. Só a melhor é salva.
- Conta o dano que de fato entrou: bloqueado pela proteção ao nascer não conta, e o que passa da vida restante também não.
- O dano de várias armas do mesmo jogador se soma para a assistência.
- Quem ajudou e saiu do servidor antes da morte não recebe a assistência.
- Sem sessão de dados, os valores ficam só em memória e nada salvo é sobrescrito.

## Plano de execução

1. Em `src/server/Data/DataService.luau`, criar a atualização de `Stats` (somar contadores, somar kills por arma, registrar a melhor sequência). O que acontecer durante o carregamento fica pendente e é **somado** ao registro salvo, não o substitui (na melhor sequência, vale o maior). Incluir `Stats` na validação de leitura (`isReadable`).
2. No mesmo arquivo, somar o tempo de jogo desde a entrada, nas gravações periódicas, na saída e no desligamento do servidor, sem somar o mesmo intervalo duas vezes. Conferir os sinais de gravação na versão instalada do ProfileStore.
3. Criar `src/shared/StatsConfig.luau` (dano mínimo 25, janela de 10 s).
4. Criar `src/server/Stats/StatsService.luau`, com as regras de kill, morte, assistência, headshot, sequência e blocos, ignorando vítimas que não são jogadores.
5. Registrar o dano por vítima nos dois pontos em que ele é aplicado (`src/server/Weapon/ShotResolver.luau` e `src/server/Shovel/ShovelService.luau`) e zerar no renascimento, não na morte: o `Died` pode disparar antes de a kill ser registrada.
6. Registrar a kill, a arma e o headshot em `src/server/Weapon/WeaponService.luau` e `src/server/Shovel/ShovelService.luau`, junto de onde o killfeed é avisado.
7. Em `src/server/Team/TeamService.luau`, registrar a morte no `onDeath` (que já evita contar a mesma morte duas vezes). Em `switchTeam`, avisar antes de zerar a vida, para zerar a sequência sem contar a morte.
8. Blocos destruídos: `DestructibleBlockService.applyDamage` passa a informar se o bloco quebrou, e quem causou o dano (tiro ou pá) registra. Blocos colocados: usar `BlockPlacementService.observeBuild`, que já aceita mais de um observador.
9. Inicializar o `StatsService` em `src/server/init.server.luau`, antes do `TeamService`. Se algum observador necessário aceitar um só ouvinte, passar a aceitar mais de um.
10. Para conferir sem a tela, escrever os valores no Output quando o jogador sai, só no Studio (`RunService:IsStudio()`).

## Plano de testes

No Studio, com 3 jogadores (teste local), dependências instaladas (`wally install`) e acesso à API de DataStore ligado.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Kill e morte | A elimina B com rifle, AK47, pistola e pá | A: +1 kill por vez, contada na arma certa; B: +1 morte |
| 2 | Headshot | Eliminar com o tiro final na cabeça; depois acertar a cabeça e eliminar no corpo | Só o primeiro caso soma headshot |
| 3 | Assistência | C causa 25 ou mais em B e A elimina | C: +1 assistência; A não recebe assistência |
| 4 | Assistência insuficiente | C causa menos de 25, ou causa o dano e A elimina mais de 10 s depois | Sem assistência |
| 5 | Dano de outra vida | C fere B, B morre por reset, renasce e A o elimina | Sem assistência para C |
| 6 | Sequência | A faz 3 kills, morre e faz 1 | Melhor sequência 3 |
| 7 | Queda e reset | B reseta e depois cai do mapa | +1 morte em cada; sequência zerada |
| 8 | Troca de time | Trocar vivo e morto (o botão está oculto: acionar `SwitchTeam` pelo console) | Nenhuma morte a mais; sequência zerada |
| 9 | Boneco de teste | Eliminar um boneco com tiro na cabeça e com a pá | Nenhuma estatística de combate muda |
| 10 | Blocos | Colocar blocos; quebrar com pá e com tiros, do monte e colocados; tentar um pedido recusado | Cada bloco soma uma vez; pedido recusado não soma |
| 11 | Persistência | Sair, entrar de novo e comparar; encerrar o servidor com jogador dentro | Valores mantidos; tempo de jogo somado sem duplicar |
| 12 | Sem sessão | Desligar o acesso à API e jogar | Aviso do próprio ProfileStore no Output (modo simulado); o jogo funciona e o salvo não muda |

## Critérios de aceite

- [ ] Cada evento soma uma única vez, na estatística certa.
- [ ] Os valores persistem entre sessões.
- [ ] Sem sessão de dados, nada salvo é sobrescrito.
- [ ] Nenhum valor é recebido do client e nenhum Remote novo é criado.
- [ ] Bonecos de teste não mudam kills, mortes, assistências nem headshots.

## Checklist

### Implementação
- [x] 1. Atualização de `Stats` no `DataService`
- [x] 2. Tempo de jogo
- [x] 3. `StatsConfig`
- [x] 4. `StatsService`
- [x] 5. Registro de dano
- [x] 6. Kills, arma e headshot
- [x] 7. Mortes e troca de time
- [x] 8. Blocos colocados e destruídos
- [x] 9. Inicialização
- [x] 10. Log no Studio

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: kills por arma (AWM e arame), headshot, sequência, mortes, vitória, derrota, empate, bandeiras capturadas. Falta: assistência abaixo do mínimo ou fora do tempo, sair e voltar, e sem sessão de dados.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **passou**. Passou o que faltava: 22,95 de dano e dano de mais de 10 s antes não dão assistência; XP, estatísticas e settings voltam iguais ao liberar e reabrir a sessão (DataStore simulado); sem sessão, o jogo continua e o perfil fica indisponível.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- A verificação com várias pessoas é obrigatória, porque bonecos não contam.
