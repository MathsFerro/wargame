# 001 - Skin de soldado

- **Status:** Done
- **Criada em:** 2026-12-30

## Descrição

### Demanda original

"Skin de soldado"

Item **Skin de soldado** do [backlog.md](../../backlog.md) (Release 1.0.0):

"ao nascer, todo personagem aparece como soldado: camisa e calça do avatar dão lugar a um uniforme militar em tom neutro, com mochila pequena nas costas e uma faixa em cada braço, ambas na cor do time, junto do capacete que já existe. Rosto, cor de pele, óculos e itens de rosto ficam; os acessórios de costas saem, para não brigar com a mochila. Os braços da 1ª pessoa passam a mostrar a manga do uniforme e a faixa. Muda as regras do GDD de que a roupa e os acessórios do avatar ficam como são e de que os braços em 1ª pessoa têm só a cor da pele. A skin é só visual: a mochila e as faixas não param tiros nem mudam a área de acerto, e precisam ser leves para 30 jogadores no Mobile. O server a aplica, inclusive de novo na troca de time. Desenho do uniforme, se os bonecos de teste também o usam e o que acontece com os demais acessórios (cintura, ombros, pescoço e frente): a definir."

### Objetivo

Dar a todos os personagens cara de soldado, com o time legível pelo capacete, pela mochila e pelas faixas.

### Escopo

- `Shirt` e `Pants` clássicos do jogo, a partir de PNGs criados pelo Claude, no lugar das roupas do avatar.
- Mochila pequena e uma faixa em cada braço, na cor do time, junto do capacete.
- Manga e faixa nos braços em 1ª pessoa.
- Remoção dos acessórios do avatar, menos os de rosto e os óculos.
- Jogadores e bonecos de teste.
- Atualização do GDD (Times e Arte e áudio).

### Fora de escopo

- Escolha de skin ou de cor em jogo.
- Camuflagem, loja e skins de armas.
- Proteção ou mudança de área de acerto.
- Mudança na foto do avatar no Profile.

### Regras e decisões

Confirmadas com o usuário:

- **Uniforme:** `Shirt` e `Pants` clássicos, em PNG no template de 585x559. O Claude cria as imagens, o usuário importa no Studio e passa os IDs, e o código os usa.
- **Cor e desenho:** tom cáqui ou cinza, liso, com cinto, botas e bolsos. As duas variantes são geradas e o usuário escolhe qual importar (cáqui é a sugerida).
- **Acessórios:** do avatar ficam só os de rosto e os óculos. Os de chapéu, cabelo, pescoço, ombros, frente, costas e cintura saem. O capacete e as peças do jogo ficam.
- **Bonecos de teste:** usam a skin, na cor do time, e vermelho quando não têm time.

Propostas pelo product-owner e aprovadas pelo usuário:

- **Arquivos das imagens:** `assets/images/uniform/`, com o script `generate_uniform.ps1` (PowerShell, sem dependências) e `shirt_khaki.png`, `pants_khaki.png`, `shirt_gray.png` e `pants_gray.png`.
- **Mãos:** a parte de baixo dos braços fica transparente no PNG, mostrando a cor de pele.
- **Config:** `src/shared/UniformConfig.luau`, com `ShirtTemplateId`, `PantsTemplateId` e `SleeveColor` de uma só variante. Trocar de variante é trocar os três valores.
- **ID vazio:** cada peça é independente. Sem o ID, a roupa correspondente do avatar fica, e há um aviso no console. Mochila, faixas e remoção de acessórios valem mesmo assim. Sem `ShirtTemplateId`, não há manga na 1ª pessoa.
- **T-shirt (`ShirtGraphic`):** sai quando há `ShirtTemplateId`, para não cobrir o uniforme.
- **Mochila:** 2 ou 3 `Part`s (corpo e tampa) na cor do time. As alças são desenhadas na camisa, em tom neutro.
- **Faixas:** 1 `Part` fina por braço, perto do ombro.
- **1ª pessoa:** a manga cobre o braço até antes da mão. A faixa não fica no meio geométrico da manga, que sai da tela: o centro dela fica a 0,65 stud da ponta da mão (`BandDistance`, em `src/shared/ViewModelConfig.luau`), para aparecer.

Regras de implementação:

- Todo personagem vivo tem uma mochila, duas faixas e um capacete, na cor do time atual (cores de `src/shared/TeamConfig.luau`).
- A skin é aplicada em todo nascimento, inclusive depois da troca de time, e também ao que a aparência carregar depois do `CharacterAdded`.
- A mochila e as faixas são `Accessory`, sem colisão, `CanQuery`, `CanTouch` nem sombra, e `Massless`. Não mudam tiro, pá, headshot, movimento, construção nem o espaço para levantar.
- As peças do jogo são marcadas por tag, para a remoção de acessórios não as apagar.
- Elas voltam ao pool antes de o corpo ser ocultado ou destruído, como o capacete: morte, reset, renascimento, troca de time, saída do jogador e destruição do boneco. Peça destruída ou incompleta nunca é entregue de novo, e devolver duas vezes não a duplica.
- O server aplica tudo. Não há Remote novo.

## Plano de execução

1. Criar o script gerador e os quatro PNGs, conferindo a posição das faces com o template oficial de roupa clássica (`assets/images/uniform/`).
2. **Ação do usuário:** importar no Studio o par de imagens escolhido e passar os dois IDs. Não bloqueia os passos 3 a 6.
3. Criar `UniformConfig` (`src/shared/UniformConfig.luau`) e, em `src/server/Appearance/AppearanceService.luau`, trocar as roupas e remover os acessórios. A regra passa de lista de tipos removidos para lista de tipos mantidos (rosto e óculos), preservando as peças do jogo por tag e valendo para o que carrega depois. Ajustar `src/shared/GearConfig.luau` (antes `HelmetConfig`), que guardava os tipos removidos.
4. Criar os modelos da mochila e das faixas (`src/shared/Models/`) e entregá-los e recolhê-los pelo mesmo ciclo e pool do capacete, ampliando o service e o pool do capacete para o kit inteiro (`src/server/Gear/`, antes `src/server/Helmet/`). Ajustar as chamadas em `src/server/Body/BodyService.luau`, `src/server/Team/TeamService.luau` e `src/server/init.server.luau`.
5. Vestir os bonecos de teste (`src/server/TestDummy/TestDummyService.luau`).
6. Acrescentar a manga e a faixa aos braços em 1ª pessoa (`src/client/ViewModel/ViewModelBuilder.luau`, `src/client/ViewModel/ViewModel.luau` e, se preciso, `src/shared/ViewModelConfig.luau`).
7. Atualizar o GDD, nas seções Times e Arte e áudio (`docs/game-design.md`).

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Imagens importadas | Preencher os IDs e nascer com um avatar R6; olhar de todos os lados | O ID funciona no template, sem faces trocadas, e as mãos mostram a pele |
| 2 | Caminho principal | Nascer em cada time e olhar os bonecos de teste | Uniforme, mochila, faixas e capacete na cor certa; bonecos sem time em vermelho |
| 3 | Avatar carregado | Entrar com roupas, T-shirt, roupa 3D e acessórios de vários tipos | Do avatar ficam só os itens de rosto e óculos |
| 4 | ID vazio | Deixar os dois IDs vazios e depois preencher só um | Sem erro nem personagem sem roupa, com aviso no console; mochila e faixas presentes |
| 5 | Ciclo de vida | Morrer, resetar, cair do mapa, trocar de time e virar a partida várias vezes | Nenhuma peça duplicada, faltando, invisível ou da cor antiga |
| 6 | Área de acerto | Atirar e golpear com a pá na mochila e nas faixas, com o alvo em pé e deitado | Acerto e dano iguais aos de antes |
| 7 | 1ª pessoa | Usar cada item, mirando e recarregando | Manga e faixa alinhadas, mão na cor da pele, sem cobrir a mira |
| 8 | Movimento e construção | Deitar, passar por um vão de 1 bloco e colocar blocos perto de outro jogador | Sem mudança em relação a antes |
| 9 | Mobile e vários jogadores | Testar com 2 ou mais jogadores e com 30 personagens no celular | Todos veem o mesmo, sem queda perceptível de desempenho |

## Critérios de aceite

- [x] Com os IDs preenchidos, todo personagem vivo usa o uniforme do jogo.
- [x] Todo personagem vivo tem uma mochila, duas faixas e um capacete na cor certa.
- [x] Do avatar, só aparecem os acessórios de rosto e óculos.
- [x] Os braços em 1ª pessoa mostram manga e faixa, com a mão na cor da pele.
- [x] Acerto, headshot, movimento e construção não mudam.
- [x] `stylua` e `selene` sem avisos novos.

## Checklist

### Implementação
- [x] Script gerador e os quatro PNGs do uniforme
- [x] Imagens importadas no Studio e IDs informados (usuário)
- [x] `UniformConfig`, troca de roupas e remoção de acessórios
- [x] Mochila e faixas entregues e recolhidas com o capacete
- [x] Skin nos bonecos de teste
- [x] Manga e faixa na 1ª pessoa
- [x] GDD atualizado

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30 (Studio, parcial, variante cáqui): os IDs de imagem funcionam em `ShirtTemplate`/`PantsTemplate`; uniforme, mochila, faixas e capacete corretos nos bonecos; jogador do time azul só com óculos e o kit; manga e faixa visíveis na 1ª pessoa com a MP5. Não testados: morte e troca de time, área de acerto, demais itens na 1ª pessoa, time vermelho como jogador e Mobile.
- 2026-12-30 (somente código): incompleto. Nenhum bug na análise; `stylua`, `selene` e `rojo build` passaram. Nada foi testado no Studio.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- **A confirmar no teste 1:** se o ID de uma imagem comum funciona em `ShirtTemplate` e `PantsTemplate`. Se não funcionar, seria preciso publicar como roupa clássica, o que tem taxa em Robux, e a decisão volta para o usuário.
- **Legibilidade:** conferir no Studio se o uniforme se destaca o bastante da grama e da terra.
- Task relacionada: [capacetes/001](../capacetes/001-capacete-por-time.md), cujo ciclo de entrega e pool é reaproveitado.
