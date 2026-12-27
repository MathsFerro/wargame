# 001 - Capacete por time

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

"Capacetes nos personagens, utilize o capacete modelado na cena;"

Item **Capacetes nos personagens** do [backlog.md](../../backlog.md) (Release 1.0.0): todos os personagens usam um capacete na cor do time, visto pelos outros jogadores, seguindo a ref `docs/refs/3d/helmet/`; um `Accessory` de modelo único e low poly, reaproveitado nos dois times mudando só a cor, sem colisão e sem sombra, que os tiros atravessam; morrer não o destrói nem cria outro (Object Pool com aquecimento em lotes), e ele volta ao pool antes de o corpo ser removido, inclusive quando o jogador sai ou troca de time.

### Objetivo

Dar identidade militar aos personagens e facilitar a leitura de quem é de cada time, sem pesar no celular.

### Escopo

- Capacete já modelado (`Workspace.Helmet`) em todos os jogadores e bonecos de teste, na cor do time.
- Remoção de chapéus e cabelos do avatar.
- Entrega e recolhimento pelo server, com reaproveitamento por `ObjectPoolModule`.

### Fora de escopo

- Qualquer proteção ou mudança de dano.
- Estrela, skins, outros modelos de capacete e escolha no loadout.
- Capacete voando na morte e som de impacto no capacete.

### Regras e decisões

Confirmadas com o usuário:

- **Só visual:** sem proteção; a área de acerto e o headshot não mudam, e os tiros atravessam o capacete.
- **Avatar:** chapéus **e cabelos** são removidos. Óculos, itens de rosto, de costas e os demais ficam.
- **Modelo:** versionado em `src/shared/Models/Helmet.rbxm` (usa `UnionOperation`, que não cabe em `model.json`).
- **Bonecos de teste:** usam capacete vermelho.

Padrão adotado: o próprio jogador não vê o capacete em 1ª pessoa e o vê na 3ª pessoa (desativada hoje).

Regras de implementação:

- Todo personagem vivo tem exatamente um capacete, na cor do time atual (cores de `src/shared/TeamConfig.luau`). A cor é aplicada a cada entrega.
- O capacete volta ao pool antes de o corpo ser ocultado ou destruído: morte, reset, renascimento, troca de time, saída do jogador e destruição do boneco.
- Se for destruído junto do corpo (queda do mapa), o pool o descarta e cria outro quando precisar. Um capacete destruído ou incompleto nunca é entregue de novo, e devolver duas vezes não pode duplicá-lo no pool.
- Sem colisão, `CanQuery`, `CanTouch` nem sombra, e `Massless`. Não muda movimento, tiro, pá, blocos, construção nem o espaço para levantar.
- Sem Remote: o client não pede nem informa nada.

### Modelo atual

`Accessory` `Helmet` (`AccessoryType` `Hat`), com `Handle` transparente de 0,2 stud, **ancorado**, e `HatAttachment` em (0, 0.6, 0). Peças presas ao `Handle` por `WeldConstraint`: `Shell` (união, cor do time, 2124 triângulos), `Rim` (união preta, 1084), `Straps` (união preta, 360) e 2 `Buckle` (cinza). Cerca de 3,6 mil triângulos.

### Ação no Studio antes da implementação (usuário)

1. Fora do playtest, clicar com o botão direito em `Workspace.Helmet` e usar **Save to File** em `src/shared/Models/Helmet.rbxm`, salvando só o `Accessory` `Helmet`.
2. Apagar o `Workspace.Helmet` da cena.

Sem o arquivo, a implementação não começa.

## Plano de execução

1. Conferir o `Helmet.rbxm` sincronizado em `ReplicatedStorage.Shared.Models.Helmet`: classe `Accessory`, todas as peças, propriedades acima e `UsePartColor` ligado no `Shell` (`src/shared/Models/Helmet.rbxm`). Conferir se as uniões aparecem tanto com `rojo serve` quanto no arquivo do `rojo build`.
2. Criar a config com nome do template, cores por time, cor dos bonecos, tamanho do pool e critérios do que é chapéu ou cabelo (`src/shared/HelmetConfig.luau`).
3. Criar o pool, no padrão do `MedKitPool`: aquecido em lotes quando o server sobe, com capacetes para o máximo de jogadores e os bonecos. O `Handle` sai desancorado; na devolução, o capacete sai do personagem e perde a `AccessoryWeld` anterior (`src/server/Helmet/HelmetPool.luau`).
4. Criar o service com "equipar um personagem em uma cor" e "recolher de um personagem", e equipar cada jogador ao nascer; inicializar antes do `TeamService` (`src/server/Helmet/HelmetService.luau`, `src/server/init.server.luau`).
5. Recolher por chamada explícita na morte, antes de o corpo ser ocultado, porque a ordem entre dois `Died` não é garantida (`src/server/Body/BodyService.luau`). Cobrir também `CharacterRemoving` e a saída do jogador (`src/server/Helmet/HelmetService.luau`).
6. Garantir que o capacete continue inteiro depois da morte: o `BreakJointsOnDeath` pode desfazer as `WeldConstraint` antes do recolhimento. Se acontecer, impedir a quebra ou refazer as juntas na devolução (`src/server/Helmet/`).
7. Remover chapéus e cabelos do avatar, inclusive os que carregam depois do `CharacterAdded`, sem remover o capacete do jogo, que também é do tipo `Hat` (`src/server/Appearance/AppearanceService.luau`). Incluir os acessórios antigos sem tipo presos em `HatAttachment` ou `HairAttachment`.
8. Equipar os bonecos de teste com capacete vermelho; o recolhimento na morte vem do passo 5 (`src/server/TestDummy/TestDummyService.luau`).

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | Dois jogadores, um em cada time, fazem `Deploy` | Cada um vê o outro com o capacete na cor do time, bem encaixado; anda, pula e vira sem ele se soltar |
| 2 | Avatar | Entrar com avatar com chapéu, cabelo e óculos | Chapéu e cabelo não aparecem; óculos ficam |
| 3 | Morte e respawn | Morrer e renascer várias vezes; resetar | O capacete some com o corpo e volta inteiro, sem sobrar nem duplicar peça |
| 4 | Queda do mapa | Cair do mapa e renascer, mais de uma vez | Nasce com um capacete inteiro; sem erro no Output |
| 5 | Troca de time | Chamar a troca vivo e morto (botão oculto: usar a barra de comandos no client) | Renasce com a cor nova |
| 6 | Saída | Um jogador sai vivo e depois entra outro | Nenhum capacete solto; o novo recebe um completo |
| 7 | Combate | Atirar na cabeça, na borda e no topo do capacete; golpear com a pá | Headshot como antes na cabeça; fora dela o tiro passa sem dano; a pá atravessa o capacete |
| 8 | Bonecos | Olhar os bonecos e matar o mortal várias vezes | Todos com um capacete vermelho, também depois de renascer |
| 9 | 1ª pessoa e mira | Olhar para os lados, para cima e para baixo, mirando e agachado | O próprio capacete não obstrui a tela |
| 10 | Deitado | Agachar atrás de 1 bloco e passar por um vão de 1 bloco | Passa como antes; registrar quanto o capacete entra no chão ou aparece acima do bloco |
| 11 | Highlights | Ver um aliado e morrer para um inimigo | O contorno do aliado e o do eliminador incluem o capacete |
| 12 | Celular | Testar em aparelho com vários bonecos ou jogadores | Sem queda perceptível de desempenho |

Não há pedido vindo do client, então não há teste de Remote.

## Critérios de aceite

- [ ] Todo jogador e boneco vivo tem exatamente um capacete na cor certa, visto pelos outros.
- [ ] Nenhum chapéu ou cabelo do avatar aparece.
- [ ] Morte, renascimento e saída não deixam capacete solto nem duplicado, e o capacete é reaproveitado (salvo perda na queda do mapa).
- [ ] Movimento, tiro, headshot, pá, blocos, construção e agachar funcionam como antes.
- [ ] O próprio capacete não aparece em 1ª pessoa.

## Checklist

### Implementação
- [x] `Helmet.rbxm` salvo pelo usuário e conferido no jogo
- [x] `HelmetConfig`
- [x] Pool de capacetes
- [x] Service, entrega ao nascer e inicialização
- [x] Recolhimento na morte, no renascimento e na saída
- [x] Capacete inteiro após a morte
- [x] Remoção de chapéus e cabelos
- [x] Capacete nos bonecos de teste

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **QA:** não acionado, por escolha do usuário. As três sugestões do code review foram aplicadas depois da revisão; falta confirmar em um playtest novo que o server sobe sem erro e que os bonecos têm capacete.
- **Área de acerto:** o capacete (cerca de 1,9 stud de largura) é maior que a cabeça, e um tiro na borda ou no topo não causa dano.
- **Deitado:** o capacete pode entrar no chão ou em blocos, ou aparecer acima de uma cobertura de 1 bloco.
- **Desempenho:** 30 capacetes somam cerca de 108 mil triângulos. Se pesar no celular, simplificar o `Shell` com o `modelador-3d`.
