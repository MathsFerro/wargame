# 002 - Monte central escavável

- **Status:** Done
- **Criada em:** 2026-12-29
- **Release:** 1.0.0

## Descrição

### Demanda original
"Falta o monte de terras no meio do mapa com o comprimento de 400."

Ajustes feitos pelo usuário em seguida: "350 de comprimento, o maximo de altura e 300 de largura". Sobre a montagem: "Já deixe-os pré montados no workspace". Sobre a restauração: "O monte só volta quando reiniciar o jogo" e "Não vai restaurar, vamos testar perfomance após".

É a segunda parte do item **Mapa com monte central** do backlog. A primeira é a [001 - Mapa plano](001-mapa-plano-com-barreiras-bases-e-decoracao.md).

### Objetivo
Separar os dois times com um grande monte de terra que dá para cavar, atravessar por túneis e subir construindo, mudando o terreno durante o jogo.

### Escopo
- Monte de terra no centro do mapa, com 300 (X) x 150 (Z) studs e 108 de altura, em formato de caixa (paredes retas), pré-montado no Workspace do place.
- Blocos intactos agrupados em cerca de 750 peças, que se dividem em blocos de 3 studs onde forem atingidas.
- Todo o monte cavável: pá, tiro e granada, inclusive túneis.
- Reconhecimento do monte pré-montado pelo código quando o server sobe.
- Coleta de terra e construção sobre o monte e dentro dele, com as regras atuais.
- Substituição do monte de blocos de teste da origem.
- Remoção das árvores e da decoração que ficariam dentro do monte.

### Fora de escopo
- Restauração periódica do monte ou durante a partida.
- Teto de Parts do monte, redução de tamanho ou outra limitação de desempenho (depende da medição).
- Cavar o chão, embaixo do monte ou em outro lugar.
- Roblox Terrain.
- Desabamento ou gravidade: bloco sem apoio continua flutuando.
- Reagrupar em peças grandes os blocos já divididos.
- Coberturas no campo, bandeira, modos de jogo e proteção contra spawn kill.
- Textura ou material novo.

### Regras e decisões

**Forma** (confirmada pelo usuário)
- 300 de largura (o mapa inteiro, de barreira a barreira), 150 de comprimento e 108 de altura.
- Redução pedida pelo usuário depois da primeira montagem (348 x 174): 75% no comprimento e 50% na altura. O comprimento ficou em 90 (e não 87) para continuar simétrico na grade de 3 studs.
- Depois o usuário pediu mais 25%: 114 de comprimento e 108 de altura, já ajustados à grade. Por fim, o comprimento foi fixado em 150.
- Formato de caixa: paredes retas e topo plano, sem degraus nem rampa. Pedido do usuário: "O monte de terras não deve ser em formato de escada, deve ser quadrado mesmo".
- Na grade: X de -150 a 150 (100 blocos), Z de -75 a 75 (50 blocos) e 36 camadas. O topo é plano, em Y = 108. São 180.000 blocos.

**Peças**
- O monte intacto tem 468 peças: em cada uma das 36 camadas, 13 faixas ao longo de X (12 com 8 blocos de largura e 1 com 4), todas com 1 bloco de altura.
- Camada `k` (0 a 35): a faixa vai de Z = -75 a 75, com o centro em Z = 0 e em Y = 3k + 1,5.
- Ao atingir um bloco de uma faixa, ele vira um bloco normal de 3 studs e a sobra da faixa se divide em até 4 peças (dos dois lados em X e em Z). Para o jogador, tudo se comporta como blocos de 3 studs: só o bloco atingido quebra, fica vermelho ou quica.
- A faixa não tem vida, não fica vermelha e não quica. Ela nunca é danificada inteira.
- O bloco recortado é um bloco destrutível comum (75 de vida, 1 golpe de pá ou 5 tiros). Danificado e não quebrado, continua solto.
- Só se divide uma faixa depois de o server validar e aceitar o golpe, o tiro ou a explosão.

**Dano**
- Pá: como nos outros blocos. O contorno marca só o bloco mirado, nunca a faixa.
- Tiro: como nos outros blocos, inclusive o quique e o vermelho desde o primeiro tiro. A poeira e o `ImpactDirt` valem também nas faixas.
- Granada: como nos outros blocos de terra (quebram os com o centro a até 6,9 studs, sem dar terra), contados pela grade e não pelo centro da faixa.

**Coleta e construção** (regras atuais do GDD)
- A pá dá 1 de terra por bloco quebrado, até 60. Tiro e granada não dão. Com o estoque cheio, o bloco quebra e não soma.
- Blocos e construções do martelo podem ser colocados sobre o monte e dentro dos buracos, inclusive apoiados só na face de uma faixa. A faixa conta como terra para apoio e para a regra de parede ou barricada com terra dos dois lados.
- Limite de altura de 189: acima do cume cabem 27 blocos.
- O teto de 600 blocos colocados não conta o monte.
- Blocos destruídos do monte contam nas estatísticas, como hoje.

**Restauração** (confirmado)
- O monte volta inteiro no fim de cada partida (confirmado na [Captura a Bandeira 003](../captura-a-bandeira/003-reinicio-do-mapa.md), que mudou a decisão anterior de só voltar ao reiniciar o servidor). Não há restauração periódica durante a partida.

**Chão** (confirmado)
- Não é cavável. Túneis vão no máximo até Y = 0.

**Desempenho** (confirmado)
- Sem teto de Parts e sem redução de tamanho por enquanto. O desempenho é testado depois, e o resultado decide o que fazer.
- O monte precisa aparecer inteiro em todos os aparelhos, mesmo com `StreamingEnabled` ligado: fica em um `Model` com `ModelStreamingMode = Persistent`, e as peças recortadas ficam dentro dele.

**O que muda no mapa**
- O monte de teste (8 x 4 x 6 blocos, criado por código na origem) deixa de existir.
- Saem as 2 árvores em Z = 0 (X = ±135) e todos os tufos e flores com Z entre -174 e 174. Ficam as 4 árvores em Z = ±240. O critério "nada de decoração sobre o monte central" já estava na task 001.
- Bonecos de teste (Z de -310 a -290), spawns e marcadores das pilhas (Z = ±360) e áreas da bandeira (Z = ±330) ficam fora do monte e não mudam.
- O monte fica em `Workspace.DirtMound`, fora de `Workspace.Map`, cujo limite de 400 Parts continua valendo para o resto.
- As linhas do limite em X = ±150 ficam cobertas pelo monte no trecho central, sem mudança.

**Efeitos esperados do tamanho** (não são bugs)
- De uma base não se vê a outra.
- As paredes não se escalam pulando: para passar, é preciso cavar ou subir construindo.

## Plano de execução

A entrega é em duas etapas na mesma task. A etapa 1 já é jogável e testável; a etapa 2 só começa depois dela.

### Etapa 1: monte, pá e medição

1. Ajustar a config do monte (`src/shared/BlockConfig.luau`): tag própria das faixas, nome do `Model` e medidas em blocos. `Color` e `Material` continuam (usados por `DirtBlockFactory` e `DirtPileConfig`); `BaseCenter` e `BlockCount` do monte de teste saem.
2. Montar o monte no place. O usuário salva uma cópia antes. Rodar uma vez, no Studio, um script que cria `Workspace.DirtMound` (`Model`, `Persistent`) com as 468 faixas ancoradas, com o mesmo material e cor do bloco de terra, e a tag das faixas (não a tag `DestructibleBlock`). O script não fica no `src`.
3. No Studio, remover as 2 árvores de Z = 0 e os tufos e flores sob o monte.
4. Remover a criação do monte de teste (`src/server/DestructibleBlock/DirtMoundFactory.luau` e a chamada em `src/server/init.server.luau`).
5. Criar o service do monte no server (`src/server/DestructibleBlock/`):
   - no início, reconhecer `Workspace.DirtMound` e conferir as faixas (tag, altura de 3, tamanho e posição alinhados à grade); avisar no Output se o monte não existir ou se houver faixa fora da grade;
   - recortar um bloco de uma faixa, criando o bloco (`DirtBlockFactory`) e as sobras antes de destruir a faixa, para armas e caixas apoiadas não ficarem sem apoio;
   - a célula atingida vem do ponto e da normal do raio do server, nunca de um valor do client.
   - A própria faixa (posição e tamanho) é o registro do que está intacto. Não há tabela com os 672 mil blocos.
6. Pá no server (`src/server/Shovel/ShovelService.luau` e `ShovelController.server.luau`): depois das validações atuais (pá na mão, saque, cadência, alcance e visão), recortar o bloco e aplicar o dano pelo `DestructibleBlockService`. Se outro jogador tiver dividido a faixa entre a mira e o pedido, o golpe não se perde: o server decide pelo ponto, com o próprio raio. Nenhum Remote novo.
7. Contorno da pá no client (`src/client/Shovel/ShovelTargeting.luau` e `ShovelTargetHighlight.luau`): sobre uma faixa, contornar só a célula mirada.
8. Tratar a faixa como terra nas consultas de espaço (`src/shared/Modules/BlockSpaceModule.luau`: apoio lateral e de cima, terra dos dois lados e ocupação da linha) e na superfície do tiro (`src/shared/Modules/ShotRayModule.luau`).
9. Medir o desempenho (cenários 9 e 10) e anotar os números em Pendências e observações.

### Etapa 2: tiro e granada

10. Tiro (`src/server/Weapon/ShotResolver.luau`): recortar o bloco atingido na faixa e aplicar o dano da arma. O client não prevê quique na faixa; conferir que o primeiro tiro em um bloco intacto mostra o quique e o vermelho quando o bloco recortado chega (`src/client/DestructibleBlock/BlockDamageTracker.luau`).
11. Granada (`src/server/Throwable/ExplosionResolver.luau`): achar pela grade os blocos das faixas com o centro dentro do `BlockRadius`, recortar e quebrar dentro do mesmo agrupamento de quebras. A cobertura continua sendo conferida antes de qualquer estrutura quebrar.
12. Atualizar o `docs/game-design.md`: seção Mapa (forma, medidas e pré-montagem), Terreno e escavação (área escavável é o monte, chão não cavável, restauração só ao reiniciar o servidor).
13. O usuário salva e publica o place.

Não há Remote novo, dado salvo nem mudança em `default.project.json`.

## Plano de testes

Antes de testar, rodar `stylua src`, `selene src` e `rojo build -o wargame.rbxl`, e conectar o `rojo serve`. Usar Test > Start Server.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Forma | Dar `Deploy` nos dois times, percorrer as duas paredes até as barreiras e subir ao topo com rampas | Paredes retas, sem vão nem degrau; topo plano em 108 e não se sai do mapa |
| 2 | Pá no monte | Mirar e cavar no meio e na borda de uma faixa | Contorno só no bloco mirado; só ele some, com pop e som; +1 de terra; sem buracos extras |
| 3 | Túnel | Cavar um túnel no nível do chão, em pé e deitado, até o outro lado | Dá para atravessar; o chão não quebra; nada desaba |
| 4 | Dois jogadores na mesma faixa | Cavar blocos vizinhos ao mesmo tempo | Todos os golpes válidos contam; nenhum bloco some ou volta sozinho |
| 5 | Construção | Colocar blocos, parede, rampa, barricada e arame sobre o topo, junto às paredes, dentro de um túnel e apoiados só na face de uma faixa; tentar acima de 189 | Aceita onde há apoio e espaço; recusa acima de 189 e parede com terra dos dois lados |
| 6 | Apoio removido | Soltar uma caixa e morrer com arma sobre uma faixa; cavar o bloco de apoio e depois um bloco vizinho | Sem apoio, caem até o próximo; dividindo só o vizinho, continuam no lugar |
| 7 | Pedido inválido | Disparar `ShovelHit` pelo console do client com ponto longe, ponto atrás de outro bloco e valores não finitos | Recusado; nenhuma faixa se divide |
| 8 | Quem entra depois | Cavar e entrar com um novo client | Vê os mesmos buracos, sem partes faltando |
| 9 | Desempenho intacto | Celular real (ou, na falta, emulador): entrar e andar pelo mapa; anotar FPS, memória e tempo de entrada | Números registrados; monte inteiro visível de qualquer base |
| 10 | Desempenho cavado | Repetir o 9 com cerca de 10 mil e 25 mil peças no monte (geradas por script de teste no Studio, sem salvar) | Números registrados, para decidir os próximos passos |
| 11 | Tiro no monte | Atirar em uma faixa intacta: 1 tiro e depois até 5 | Poeira e `ImpactDirt`; só o bloco atingido quica e fica vermelho; quebra no quinto |
| 12 | Granada no monte | Explodir na superfície, na junção de faixas e dentro de um túnel | Quebram os blocos a até 6,9 studs, sem dar terra; sem vãos extras nem travamento |
| 13 | Restauração | Encerrar a partida, e também parar e iniciar o servidor de novo | Monte inteiro, com 468 faixas |
| 14 | Mapa | Conferir Z entre -75 e 75 e os bonecos, spawns, pilhas e áreas da bandeira | Sem árvore ou decoração atravessando o monte; o resto como antes |

## Critérios de aceite

- [ ] `Workspace.DirtMound` existe no place antes de o jogo rodar, com 468 faixas, 300 x 150 x 108 studs, paredes retas e topo plano.
- [ ] O monte de teste não é mais criado.
- [ ] Pá, tiro e granada afetam só os blocos de 3 studs atingidos, em qualquer ponto do monte, inclusive no interior.
- [ ] A pá no monte dá 1 de terra por bloco, até 60.
- [ ] O contorno da pá marca só o bloco mirado.
- [ ] Dá para atravessar por túnel, e o chão não é cavável.
- [ ] Blocos e construções podem ser colocados sobre o monte e dentro dos buracos, até 189.
- [ ] O server recusa golpe inválido sem dividir faixas.
- [ ] O monte aparece inteiro em todos os clients, inclusive para quem entra depois.
- [ ] Os buracos ficam até o fim da partida.
- [ ] Não há decoração dentro do monte.
- [ ] As medições dos cenários 9 e 10 estão registradas nesta task.
- [ ] O GDD registra o monte, a área escavável e a restauração.
- [ ] Não há erros nem avisos novos no Output.

## Checklist

### Implementação
- [x] Config do monte em `BlockConfig.luau`
- [ ] Cópia do place salva pelo usuário
- [x] `Workspace.DirtMound` pré-montado com 468 faixas
- [x] Árvores e decoração sob o monte removidas
- [x] Monte de teste removido do código
- [x] Service do monte: reconhecimento no início e recorte
- [x] Pá no server
- [x] Contorno da pá no client
- [x] Faixa tratada como terra nas consultas de espaço e no impacto do tiro
- [ ] Medição de desempenho registrada
- [x] Tiro no monte
- [x] Granada no monte
- [x] `docs/game-design.md` atualizado
- [ ] Place salvo e publicado pelo usuário

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-31: encerrada como **substituída** pela [005](005-mapa-de-trincheiras.md), com a aprovação do usuário. Não teve teste próprio no Studio; o que vale hoje foi testado na task que a substituiu. O desempenho em celular real (cenários 9 e 10) continua sem medição.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **Teste de desempenho no celular pendente** (cenários 9 e 10). É o maior risco da task: cada bloco recortado soma até 4 peças de sobra, e cavar expõe peças novas. Não há teto, e o número só volta ao inicial no fim da partida.
- Medição feita só no Studio, em PC (não vale para celular; tempo de entrada não medido; FPS limitado a 60; memória é o total informado pelo Studio):

  | Peças no monte | FPS | Memória no client | Primitivas |
  | --- | --- | --- | --- |
  | 754 (intacto) | 60 | 3.902 MB | 2.090 |
  | 10.000 | 60 | 4.035 MB | 11.372 |
  | 25.000 | 60 | 4.191 MB | 26.400 |

  Um recorte custa cerca de 0,5 ms no server, e os services sobem em 0,12 s (uma medição).
- Riscos no celular: tempo de entrada e memória com o monte `Persistent`, pico de peças e de replicação com várias granadas juntas, e túneis escuros.
- Se o desempenho não fechar, a solução é decidida com o usuário depois da medição.
- O reinício de partida também restaura o monte (`DirtMoundService.restore`, task Captura a Bandeira 003).
- O monte vive só no place: mudanças nele não aparecem no git. A tabela de medidas em Regras e decisões permite recriá-lo.
- O plano foi feito pela leitura do código, sem teste em jogo.
- As medições acima são do monte antigo (754 faixas, 348 x 174).
- A decoração retirada entre Z = -174 e 174 não foi recolocada na área que o monte menor deixou livre.
