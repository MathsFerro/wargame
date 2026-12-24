---
name: new-backlog
description: Cria e edita itens de docs/backlog.md, analisando e refinando a ideia e estimando dificuldade e custo de implementação. Use sempre que o usuário quiser criar, adicionar, anotar, editar, alterar ou complementar um item do backlog.
argument-hint: "[ideias, uma por linha] ou [editar <nome do item>: nova informação]"
---

# Criar ou editar item no backlog

Pedido: $ARGUMENTS

Se o pedido estiver vazio (nem aqui, nem na mensagem do usuário), peça que ele descreva a ideia ou o item a editar e espere a resposta.

Fale com o usuário em português. Esta skill só mexe no backlog: não crie nem altere tasks, não escreva código e não altere o GDD.

## Criar ou editar?

- **Editar:** o usuário cita o nome de um item existente, ou pede para alterar, complementar ou corrigir um.
- **Criar:** é uma ideia que ainda não está no backlog.

Um mesmo pedido pode ter os dois: trate cada ideia separadamente.

### Encontrar o item a editar

Procure o nome nos títulos de `docs/backlog.md`, ignorando maiúsculas, acentos e pequenas diferenças de escrita ("kill feed" é **KillFeed**).

- **Um item corresponde:** siga com ele.
- **Mais de um pode corresponder:** liste os títulos e pergunte qual.
- **Nenhum corresponde:** avise, liste os títulos existentes e pergunte se é um deles ou um item novo. Não crie sem confirmação.
- **Falta a nova informação:** mostre o item atual e pergunte o que mudar.

As seções abaixo valem para os dois casos; o que muda na edição está indicado.

## 1. Entender o projeto

Antes de analisar, leia o que ainda não estiver no contexto:

- `docs/game-design.md`, `docs/architecture.md` e `docs/backlog.md`;
- `docs/task-status.md` e as tasks em `docs/tasks/`;
- o código em `src/`, para saber o que já existe;
- as referências em `docs/refs/`, abrindo as imagens ligadas às ideias.

## 2. Analisar

Para cada ideia ou alteração, verifique:

- **Duplicidade:** já existe no backlog, em uma task ou no código? Se uma ideia nova já está no backlog, proponha editar o item existente.
- **Conflito:** contraria alguma decisão do GDD?
- **Escopo:** ela foge do jogo descrito no GDD (FPS simples, foco em Mobile, dois times atacando bases, construção e escavação)? Sinais: gênero ou loop novo, sistema grande que o GDD não prevê, algo ruim de usar no Mobile.
- **Dependências:** o que precisa existir antes, inclusive o que ainda não está no backlog.
- **Tamanho:** se forem várias entregas independentes, proponha dividir.

Se fugir muito do escopo ou conflitar com o GDD, **avise antes de registrar**: diga o que foge, o impacto e uma alternativa menor, e pergunte se deve registrar mesmo assim. A decisão é do usuário. O restante do pedido segue normalmente.

## 3. Perguntar

Pergunte somente o que muda a descrição, o escopo ou o custo do item e que o projeto não responde. Junte tudo em uma rodada, com uma recomendação em cada pergunta. Se não houver dúvida, registre direto.

## 4. Estimar

Estime considerando que **você (Claude) vai implementar** e o estado atual do código. Na edição, reavalie a dificuldade e o custo com o item já atualizado.

**Dificuldade** (risco técnico):

| Nível | Quando |
| ----- | ------ |
| Baixa | Padrão conhecido, pouca chance de retrabalho. |
| Média | Envolve client e server, ou exige ajustes finos testados no Studio. |
| Alta | Replicação sensível, dados persistentes, compras ou desempenho no Mobile. |

**Custo** (volume de trabalho e de tokens):

| Nível | Quando |
| ----- | ------ |
| P | Uma task pequena, poucos arquivos, uma sessão curta. |
| M | Uma task com vários arquivos, uma sessão com testes. |
| G | Várias tasks ou sessões; considere dividir o item. |

O custo não inclui o que o usuário precisa fazer no Studio (mapa, modelos, animações, imagens, sons). Informe essas pendências na resposta. Dependências que ainda não existem também não entram no custo do item: cite-as.

## 5. Registrar

Cada item ocupa uma única linha da seção `## Ideias` de `docs/backlog.md`:

```markdown
- [ ] **Título:** descrição melhorada, com o que entrou nas respostas. _(Dificuldade: Média · Custo: M)_
```

**Item novo:** adicione ao fim da seção.

**Edição:** altere a linha do próprio item, sem mudá-la de lugar.

- Incorpore a nova informação à descrição, como um texto único, sem anotar "atualização" ou histórico.
- O que a nova informação contradiz é substituído; todo o resto é mantido.
- Mantenha o título, a não ser que o usuário peça outro ou ele deixe de descrever o item.
- Mantenha a marcação `[ ]` ou `[x]`.
- Se o item já tiver task ou código (ou estiver marcado `[x]`), edite só o backlog e avise que a task e a implementação não mudaram; sugira `/new-feature` para a alteração.

Nos dois casos:

- Acrescente detalhes que deixem a ideia clara, sem inventar regras de jogo: o que não foi decidido fica como "a definir".
- Não marque `[x]` nem remova itens sem o usuário pedir.
- Se a mudança afetar a estimativa de outro item existente, atualize e avise.

## 6. Responder

Mostre em poucas linhas o que foi registrado, o que você acrescentou por conta própria, o motivo das estimativas que não forem óbvias, as dependências que faltam e o que depende do usuário no Studio. Na edição, diga o que mudou em relação ao texto anterior, inclusive o que foi substituído e se a estimativa mudou.
