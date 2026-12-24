---
name: new-backlog
description: Analisa e refina ideias novas e as registra em docs/backlog.md com dificuldade e custo de implementação. Use sempre que o usuário quiser criar, adicionar ou anotar um item no backlog.
argument-hint: "[ideias, uma por linha]"
---

# Novo item no backlog

Ideias: $ARGUMENTS

Se não houver nenhuma ideia (nem aqui, nem na mensagem do usuário), peça que ele as descreva e espere a resposta.

Fale com o usuário em português. Esta skill só registra ideias: não crie tasks, não escreva código e não altere o GDD.

## 1. Entender o projeto

Antes de analisar, leia o que ainda não estiver no contexto:

- `docs/game-design.md`, `docs/architecture.md` e `docs/backlog.md`;
- `docs/task-status.md` e as tasks em `docs/tasks/`;
- o código em `src/`, para saber o que já existe;
- as referências em `docs/refs/`, abrindo as imagens ligadas às ideias.

## 2. Analisar as ideias

Para cada ideia, verifique:

- **Duplicidade:** já existe no backlog, em uma task ou no código? Se sim, proponha ajustar o que existe.
- **Conflito:** contraria alguma decisão do GDD?
- **Escopo:** ela foge do jogo descrito no GDD (FPS simples, foco em Mobile, dois times atacando bases, construção e escavação)? Sinais: gênero ou loop novo, sistema grande que o GDD não prevê, algo ruim de usar no Mobile.
- **Dependências:** o que precisa existir antes, inclusive o que ainda não está no backlog.
- **Tamanho:** se forem várias entregas independentes, proponha dividir.

Se uma ideia fugir muito do escopo ou conflitar com o GDD, **avise antes de registrar**: diga o que foge, o impacto e uma alternativa menor, e pergunte se deve registrar mesmo assim. A decisão é do usuário. As demais ideias seguem normalmente.

## 3. Perguntar

Pergunte somente o que muda a descrição, o escopo ou o custo do item e que o projeto não responde. Junte tudo em uma rodada, com uma recomendação em cada pergunta. Se não houver dúvida, registre direto.

## 4. Estimar

Estime considerando que **você (Claude) vai implementar** e o estado atual do código.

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

Adicione cada ideia ao fim da seção `## Ideias` de `docs/backlog.md`, em uma única linha:

```markdown
- [ ] **Título:** descrição melhorada, com o que entrou nas respostas. _(Dificuldade: Média · Custo: M)_
```

- Acrescente detalhes que deixem a ideia clara, sem inventar regras de jogo: o que não foi decidido fica como "a definir".
- Não marque `[x]` nem remova itens sem o usuário pedir.
- Se uma ideia mudar a estimativa de um item existente, atualize e avise.

## 6. Responder

Mostre em poucas linhas o que foi registrado, o que você acrescentou por conta própria, o motivo das estimativas que não forem óbvias, as dependências que faltam e o que depende do usuário no Studio.
