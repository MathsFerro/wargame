# 003 - Reinício do mapa

- **Status:** Done
- **Criada em:** 2026-12-29
- **Release:** 1.0.0

## Descrição

### Demanda original
"Modo Captura a Bandeira"

Do item do backlog, a parte desta task:

"Ao acabar, o mapa inteiro é resetado (blocos, construções e tudo o que foi largado ou colocado nele)."

Sobre o reinício, palavras do usuário: "Quando o jogo acaba, tudo reinicia".

Depende da [002 - Partida e resultado](002-partida-e-resultado.md) e da [Mapa 002 - Monte central escavável](../mapa/002-monte-central-escavavel.md).

### Objetivo
Cada partida começar com o mapa inteiro, como no início do servidor.

### Escopo
- Remover blocos colocados, construções e arames.
- Remover caixas de gadget, armas no chão, granadas no ar, nuvens de fumaça e marcas do Binóculo.
- Zerar as recargas dos gadgets.
- Restaurar o monte escavado.

### Fora de escopo
- Reiniciar o servidor ou trocar de place.
- Teto de Parts, redução ou otimização do monte.
- XP, nível e dados salvos.
- Animação de reconstrução do mapa.

### Regras e decisões
- A limpeza acontece durante o resultado da partida.
- Ela não gera efeito de quebra, som, dano, pontos, estatísticas nem devolução de terra.
- Caixas e armas no chão saem antes dos blocos, para não tentarem cair de novo quando o apoio some.
- Granada no ar é cancelada no fim da partida, sem explodir.
- O monte volta inteiro a cada partida (confirmado). Muda a decisão registrada na `mapa/002`, de que ele só volta ao reiniciar o servidor.
- A pilha de terra não muda: ela é indestrutível.
- Estoque de terra, pentes e arremessáveis já voltam ao padrão no nascimento.

## Plano de execução

1. Dar a cada service uma função pública de limpeza, sem expor o estado interno:
   - `src/server/Throwable/ThrowableService.luau` e `SmokeCloudService.luau` (granadas no ar e nuvens);
   - `src/server/Binoculars/BinocularsService.luau` (marcas, inclusive nos clients);
   - `src/server/DeployableBox/DeployableBoxService.luau` (todas as caixas);
   - `src/server/DroppedWeapon/DroppedWeaponGround.luau` (armas no chão);
   - `src/server/BlockPlacement/BlockPlacementService.luau` (blocos, construções e arames, e o contador do teto);
   - `src/server/Gadget/GadgetService.luau` (recargas, avisando os clients).
2. No service do monte (`src/server/DestructibleBlock/`, criado pela `mapa/002`), guardar uma cópia intacta quando o server sobe e trocar o monte usado por ela no reinício, mantendo as tags e o `ModelStreamingMode`.
3. Chamar as limpezas pelo `MatchService` (`src/server/Match/MatchService.luau`), na ordem: granadas, fumaça e marcas; caixas e armas; blocos e construções; monte; recargas.
4. Atualizar o `docs/game-design.md` (restauração do monte e dos blocos, recarga dos gadgets no reinício) e a task `docs/tasks/mapa/002-monte-central-escavavel.md`.

Não há Remote novo previsto nem dado salvo. Se a limpeza das marcas precisar avisar os clients, reaproveitar os Remotes que já existem.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Construir, cavar, soltar caixas, largar armas, soltar fumaça e marcar; encerrar a partida | A partida nova começa sem nada disso e com o monte inteiro |
| 2 | Objetos ativos | Encerrar com granada no ar, fumaça aberta e caixa apoiada em um bloco | Sem explosão, sem queda de caixa e sem erro |
| 3 | Sem recompensa | Conferir terra, Scoreboard, XP e estatísticas depois da limpeza | A limpeza não soma nada |
| 4 | Teto e recargas | Chegar perto de 600 blocos, encerrar e repetir; usar um gadget e encerrar | O teto volta a zero; o gadget começa pronto |
| 5 | Monte restaurado | Cavar, atirar, explodir e construir no monte novo, por várias partidas | Funciona como no início |
| 6 | Quem entra depois | Entrar com um client novo depois de um reinício | Vê o mesmo mapa |
| 7 | Desempenho | Medir o travamento e a memória ao restaurar, no celular ou no emulador | Números registrados; a memória não cresce a cada partida |

## Critérios de aceite

- [ ] O mapa volta ao estado inicial a cada partida, inclusive o monte.
- [ ] Não sobra caixa, arma, granada, fumaça nem marca.
- [ ] As recargas dos gadgets zeram.
- [ ] A limpeza não dá terra, pontos, XP nem estatísticas.
- [ ] O monte restaurado continua cavável.
- [x] A medição do cenário 7 está registrada nesta task.
- [ ] O GDD registra o reinício.
- [ ] Não há erros nem avisos novos no Output.

## Checklist

### Implementação
- [x] Funções de limpeza nos services
- [x] Cópia e restauração do monte
- [x] Limpeza chamada em ordem pelo `MatchService`
- [x] Medição de desempenho registrada
- [x] `docs/game-design.md` e task `mapa/002` atualizados

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: com 3 jogadores: construções, caixas, armas e fumaça no ar removidas, monte inteiro de volta, recargas zeradas, sem mortes nem pontos, bandeira funcionando no mapa novo. Falta: teto de 600 depois do reinício e a medição de desempenho.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: o teto de construções volta a zero na partida nova (testado com o teto reduzido para 4). Ainda falta: a medição de desempenho.
- 2026-12-30, Studio (1 client local no PC, 5 partidas seguidas no Trenches): resultado **passou**. Pior quadro no fim da partida, com a tela de resultado já aberta: monte intacto, 31 ms no server e 142 ms no client; bem cavado (cerca de 8 mil blocos, 2,3 a 2,6 mil objetos), 237 a 450 ms no server e 164 a 352 ms no client; pior caso artificial (25 mil peças), 1.422 ms no server e 1.217 ms no client. O monte voltou aos 446 objetos em todas. A memória do server ficou em 1.755, 1.789, 1.788, 1.844 e 1.828 MB: subiu na partida das 25 mil peças e não cresceu nas duas partidas cavadas seguidas. Não medido em celular real.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- A dependência `mapa/002` já entrega o monte pré-montado no place; a restauração copia `Workspace.DirtMound` quando o server sobe.
- **Medição do cenário 7:** feita no Studio em 2026-12-30 (ver QA). Em celular real, fica para o item **Teste de Performance** do backlog.
- Como medir: publicar o place (ou usar Test > Start Server com o emulador), baixar `MatchConfig.Duration` só durante o teste e, antes do fim da partida, cavar e explodir o monte. Para simular o pior caso no Studio, sem salvar, rodar na Command Bar do server o script abaixo, que põe 25 mil peças no monte. A restauração só troca o monte se ele foi cavado: cave pelo menos um bloco na mesma partida, para ela remover as peças.
- Anotar, com o monte intacto, com 10 mil e com 25 mil peças: a duração do pico no fim da partida (MicroProfiler, no server e no client), a memória (F9 > Memory) antes e depois, e repetir por 5 partidas para ver se ela cresce.

```lua
for i = 0, 24999 do
	local part = Instance.new("Part")
	part.Size = Vector3.new(3, 3, 3)
	part.Anchored = true
	part.Position = Vector3.new(-148.5 + i % 100 * 3, 109.5 + i // 5000 * 3, -73.5 + i // 100 % 50 * 3)
	part.Parent = workspace.DirtMound
end
```

- A espera de 1 minuto para o Binóculo voltar a pontuar na mesma dupla não zera no reinício: o GDD não diz que zera.
- Os bonecos de teste não são restaurados (fora do escopo): a vida e o renascimento deles seguem a regra atual.
