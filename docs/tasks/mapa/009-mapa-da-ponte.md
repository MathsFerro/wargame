# 009 - Mapa da ponte

- **Status:** Dev Doing
- **Criada em:** 2027-01-01
- **Novidade para o jogador:** "New map: Bridge! Dig it, build on it, don't fall off"

## Descrição

### Demanda original
"Vamos implementar um mapa que vai ser uma ponte de blocos caváveis (não apenas a ponte); Essa ponte vai ficar lisa, sem nenhum obstaculo; Se o player cair da ponte, ele cai no limbo;"

### Objetivo
Um quarto mapa, com o combate concentrado em uma ponte sobre o vazio, em que cavar, construir e derrubar o inimigo importam mais que a cobertura pronta.

### Escopo
- Mapa `Bridge` no place, com ponte e bases de blocos caváveis.
- Entrada dele na votação e as faixas dos bots.
- Bots não pulam para o vazio ao tentar se soltar.

### Fora de escopo
- Cavar o chão dos outros mapas (`mapa/008`, da qual esta depende).
- Paredões ou cenário em volta.

### Regras e decisões
Confirmadas com o usuário:
- **Cavável:** a ponte e as bases, menos a área do spawn e um pequeno espaço da bandeira.
- **Largura da ponte:** 120 studs (40 blocos). Era 90 e foi aumentada a pedido do usuário, depois do primeiro teste.
- **Espessura:** 10 blocos (30 studs), com uma camada escura indestrutível embaixo. Cavar não leva ao vazio.
- **Comprimento:** bases e bandeiras nas mesmas distâncias dos outros mapas.
- **Ponte lisa:** nenhum obstáculo, cobertura nem decoração.
- **Queda:** cai no vazio e morre. Valem as regras atuais de queda do mapa.

Escolhas iniciais, ajustáveis (não confirmadas):
- Id e nome `Bridge`.
- Usa o chão cavável da `mapa/008`, com as mesmas regras: tiros não cavam, a granada abre pouco e os bots evitam os buracos.
- Ponte de `Z = -282` a `282`; bases de 300 studs de largura, até `Z = ±411`, também cercadas pelo vazio.
- Protegido: o piso do spawn e 15 x 15 studs em volta da bandeira, pela regra da `mapa/008`.
- Quatro estandartes do time atrás de cada spawn, só visuais.

## Plano de execução

1. Montar `ServerStorage.Maps.Bridge` no place, sem mudar os outros mapas. O `Ground` é um `Model` com 3 peças.
2. `Bridge` em `src/shared/MapConfig.luau`.
3. Faixas dos bots (`src/shared/BotNavigationConfig.luau`).
4. O desvio de um bot travado só vai para onde há chão (`src/server/Bot/BotRecovery.luau`).
5. Bedrock só embaixo do chão, e a lateral do chão fixo com aparência de terra (`src/server/DestructibleBlock/DirtFloorBuilder.luau`).
6. Atualizar o GDD.

Sem Remotes nem dados salvos novos.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Carregar | Ligar o servidor com o Bridge | Mapa completo, sem avisos `[Map]`, `[DirtMound]` nem `[Bot]` |
| 2 | Cavar | Pá na ponte e na base até o fundo | 10 blocos, dá terra, e a camada escura não quebra |
| 3 | Áreas protegidas | Pá e granada no spawn e na bandeira | Nada quebra |
| 4 | Queda | Andar para fora da ponte | Morre, com a tela de morte sem o `Revive` |
| 5 | Queda com a bandeira | Cair carregando a bandeira inimiga | Ela volta à base na hora |
| 6 | Bots | Assistir a alguns minutos de partida | Atravessam a ponte, e quase nenhum cai |
| 7 | Construir | Parede, rampa e chão na ponte e na borda | Funcionam como nos outros mapas |
| 8 | Fim de partida | Cavar e trocar de mapa | A terra volta inteira; o Bridge aparece na votação |
| 9 | Peso | Jogar no celular | Sem travamento |

## Critérios de aceite

- [ ] O mapa está como o usuário quer.
- [ ] Ponte e bases são caváveis até a camada escura, menos spawn e bandeira.
- [ ] Quem cai da ponte morre.
- [ ] Os bots jogam no mapa sem cair com frequência.

## Checklist

### Implementação
- [x] Mapa montado no place
- [x] `MapConfig`
- [x] Faixas dos bots
- [x] Desvio do bot só onde há chão
- [x] Bedrock só embaixo do chão
- [x] GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Foto do mapa para a votação e o loading (`Image` no `MapConfig`). Sem ela, o fundo fica liso.
- O mapa vive só no place, fora do git. Falta salvar o place.
- Para os testes, a primeira partida no Studio é sempre no Bridge (`StudioMapId` em `src/shared/MapConfig.luau`; `nil` volta ao sorteio). Não vale no jogo publicado. Decidir ao concluir se fica.
- Conferido em Play (01/01/2027): o mapa carrega sem avisos dos sistemas dele, há vazio fora da ponte e das bases, a bedrock fica só embaixo do chão, e o chão sob a bandeira e os spawns é o fixo. A pá abre buracos. Os demais cenários do plano ainda não foram testados.
- Ao concluir, o resumo da 1.0.0 em `UpdatesConfig` precisa passar de "3 maps" para 4.
