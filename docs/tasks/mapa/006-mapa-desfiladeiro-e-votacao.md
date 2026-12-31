# 006 - Mapa Desfiladeiro, votação de mapa e tela de loading

- **Status:** Done
- **Criada em:** 2026-12-29
- **Release:** 1.0.0

## Descrição

### Demanda original
"Implemente usando nosso agent roblox-developer o mapa Desfiladeiro que está em ideias-mapa.md. Não deve apagar o mapa atual, deve adicionar esse novo mapa."

Junta os itens do backlog **Múltiplos mapas e tela de loading** e **Votação do próximo mapa**.

### Regras e decisões (confirmadas pelo usuário)
- O Desfiladeiro (ideia 5 do `docs/ideias-mapa.md`) é um segundo mapa. O de trincheiras continua como está.
- Duas encostas altas de terra cavável nas laterais, com 60 studs, e campo aberto no centro, com cobertura fixa. Sem túnel pronto.
- Mesma área jogável (300 x 798), mesmos limites e mesmo sistema de blocos.
- O mapa da primeira partida do servidor é sorteado.
- O das partidas seguintes é escolhido por votação, feita nesta entrega, entre Trincheiras e Desfiladeiro.
- Há tela de loading na troca de mapa e a contagem `Next match starts in N`.
- O intervalo passa de 10 s para 15 s, com o resultado e a votação juntos.
- Dá para trocar o voto até o fim, a contagem aparece ao vivo, e empate ou nenhum voto é sorteado.

### Ajustes pedidos depois
- A tela de loading entre mapas tem uma barra de progresso.
- A votação e a tela de loading usam uma foto do mapa como fundo.
- Só no Canyon: sem construções fixas no meio (só os jogadores constroem), morros laterais mais baixos e um pouco mais largos. Substitui a cobertura fixa e os 60 studs das decisões acima.
- Só no Canyon: os morros têm degraus só nas pontas voltadas para as bases (a face para o campo é um paredão reto), ficam um pouco mais curtos e um pouco mais largos.

### Escolhas iniciais, ajustáveis (não confirmadas)
- Loading de 3 s no mínimo, cobrindo a tela, com o nome do mapa, no padrão de `docs/refs/ui-guide.md`.
- Encostas do Canyon com 45 studs de altura e 99 a 108 studs de largura, até `Z = ±321`, com degraus de 1 bloco só nas pontas.
- Barra de progresso: para em 90% até a terra do mapa novo chegar ao client e completa 0,3 s antes do fim.

## Implementação
- [x] Desfiladeiro montado no place (`ServerStorage.Maps.Canyon`), sem apagar o mapa de trincheiras; backup em `ServerStorage.MapBackupBeforeCanyon`
- [x] Carga e restauração do mapa escolhido no server (não testado em jogo)
- [x] Sorteio do primeiro mapa (não testado em jogo)
- [x] Votação validada no server e UI no client (contagem testada em Edit; UI não vista na tela)
- [x] Contagem e tela de loading (não testado em jogo)
- [x] `docs/game-design.md` atualizado
- [x] `stylua`, `selene` e `rojo build`
- [x] Barra de progresso no loading (módulos conferidos em Edit; não vista na tela)
- [x] Fundo com foto na votação e no loading, com `Image` por mapa no `MapConfig`
- [x] Fotos dos dois mapas capturadas, enviadas e coladas no `MapConfig` (não vistas em jogo)
- [x] Canyon sem cobertura no meio, com morros de 45 studs e mais largos; versão anterior em `ServerStorage.MapBackupCanyon60`
- [x] Canyon com paredões para o campo, morros mais curtos e mais largos; versão anterior em `ServerStorage.MapBackupCanyonStairs`
- [ ] Place salvo e publicado pelo usuário

## Plano de testes
| # | Cenário | Resultado esperado |
| --- | --- | --- |
| 1 | Ligar o servidor várias vezes | Os dois mapas aparecem, cada um completo (terra, spawns, bandeiras, pilhas, limites) |
| 2 | Atravessar o Desfiladeiro pelo campo e por cima das encostas | Nenhum ponto trava |
| 3 | Cavar e explodir as encostas | Quebra em blocos e dá terra na pá |
| 4 | Fim de partida: votar, trocar o voto e não votar | Contagem ao vivo; o mais votado carrega; empate é sorteado |
| 5 | Vencer o mapa atual na votação | Ele volta restaurado |
| 6 | Capturar a bandeira no mapa carregado depois da votação | Funciona nas duas bases |
| 7 | Entrar no servidor durante o intervalo ou o loading | Cai no mapa certo, sem travar |
| 8 | Resultado, votação e loading em 667x375 | Cabem na tela e respondem ao toque |

## Critérios de aceite
- [x] O mapa de trincheiras continua igual.
- [ ] O Desfiladeiro está como o usuário quer.
- [x] Os cenários do plano de testes passam.

## QA

- 2026-12-31, Studio (1 client, emulador 667x375): **passou**. Canyon completo ao iniciar (474 faixas, 20 spawns, 2 bandeiras); campo inteiro e encosta de ponta a ponta a pé, sem travar; pá e granada quebram a encosta, com 1 de terra por golpe de pá; voto por toque, troca de voto, contagem ao vivo, votos inválidos, fora das opções e em excesso recusados; o mais votado carregou, sem voto o mapa foi sorteado, e o mapa atual, votado de novo, voltou inteiro; resultado, votação e loading (2,9 s, com barra e foto) cabem na tela. Entrar no servidor durante o resultado e a bandeira no mapa carregado foram testados em `captura-a-bandeira/002` e `003`. Não testado: entrar durante os 3 s do loading, tablet 4:3, as fotos com outra conta e celular real.

## Bugs encontrados
- As fotos não apareciam: `rbxassetid://` não carregava no client. Trocado pela miniatura (`rbxthumb`, 420 px) no `MapConfig`. Conferido em 2026-12-31: aparecem na votação e no loading em 667x375. Falta ver em tablet 4:3 (podem sobrar faixas lisas) e com outra conta.

## Pendências e observações
- Os mapas vivem só no place, fora do git.
- Conferido em Edit: Canyon com topo em 45 studs, simétrico, sem terra sobre árvores, bases, spawns e pedestais; contagem de votos e módulos das telas sem erro.
- O console dos playtests do usuário com o código novo não mostra erros nem avisos de mapa. Não testado: o visual das telas, o Canyon novo em jogo e o plano de testes.
- Fotos: Trenches `rbxassetid://81481921961102` e Canyon `rbxassetid://127666180072229`. Ao mudar um mapa, refazer a foto dele. Falta conferir se carregam em jogo (moderação).
- `MatchConfig.Duration` já voltou a `45 * 60`.
- Desempenho no celular a medir (Canyon: 474 faixas de terra e cerca de 830 peças).
