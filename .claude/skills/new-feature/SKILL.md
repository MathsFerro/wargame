---
name: new-feature
description: Lê o item no docs/backlog.md (se houver), entende a demanda em Plan mode com o agente product-owner, cria a task em docs/tasks/, registra em docs/task-status.md e, se o usuário quiser, implementa com o agente roblox-developer.
argument-hint: "[item de trabalho ou título do backlog]"
disable-model-invocation: true
---

# Nova feature

Item de trabalho: $ARGUMENTS

Siga as etapas na ordem. Não pule nenhuma confirmação. Fale com o usuário em português.

## 0. Ler o backlog

Leia `docs/backlog.md` em todo acionamento, mesmo que ele já esteja no contexto, pois o usuário pode tê-lo editado.

- **O pedido corresponde a um item** (pelo título ou pelo assunto): use a linha inteira como item de trabalho, somada ao que o usuário escreveu agora. Se os dois se contradisserem, não escolha por conta própria: mostre a diferença, pergunte qual vale e espere a resposta antes de seguir.
- **Mais de um item pode corresponder:** pergunte qual.
- **Nenhum item corresponde:** siga com o texto do usuário.
- **Pedido vazio:** mostre os itens desmarcados, com dificuldade e custo, pergunte qual executar (ou se é outra demanda) e espere a resposta.

O texto do item é o ponto de partida, não a especificação: o que estiver "a definir" é perguntado na etapa 3. Se o item depender de algo que ainda não existe no código, avise antes de seguir.

## 1. Entrar em Plan mode

Chame `EnterPlanMode` (carregue com `ToolSearch` se necessário). Se a sessão já estiver em Plan mode, siga. Se o usuário recusar, pare e avise que a skill depende do Plan mode.

## 2. Análise com o product-owner

Acione o agente `product-owner` (ferramenta `Agent`, `subagent_type: "product-owner"`) passando o item de trabalho na íntegra (com a linha do backlog, se houver) e pedindo:

- que **não crie nem edite arquivos** nesta etapa;
- o entendimento da demanda: objetivo, escopo, fora de escopo, regras e impacto no código atual;
- as dúvidas que mudam o plano, em ordem de importância, cada uma com opções e uma recomendação.

Todo trabalho de produto desta skill é feito pelo `product-owner`. Para continuar com o mesmo agente nas próximas etapas, use `SendMessage`; se não for possível, acione um novo passando todo o contexto já decidido.

## 3. Perguntas

O agente não fala com o usuário: **você** faz as perguntas, com `AskUserQuestion`.

- Na primeira rodada, faça de 1 a 3 perguntas, as mais importantes. Mesmo que a demanda pareça clara, confirme pelo menos o ponto mais arriscado.
- Envie as respostas ao `product-owner` para atualizar o entendimento.
- Só faça novas perguntas se uma resposta deixar o entendimento travado ou abrir uma dúvida que impeça o plano. Não pergunte o que o código, os documentos ou um padrão óbvio já respondem.

Só avance quando não restar dúvida que mude o escopo, as regras ou os critérios de aceite.

## 4. Confirmação do entendimento

Chame `ExitPlanMode` com o resumo do que vai para a task: objetivo, escopo, fora de escopo, decisões tomadas nas perguntas, plano de execução, plano de testes e critérios de aceite.

Se o usuário rejeitar ou pedir ajustes, atualize o entendimento (voltando à etapa 2 ou 3 se preciso) e apresente de novo.

A aprovação aqui confirma o entendimento e autoriza **apenas criar a task**. Não implemente nada.

## 5. Criar a task

Cada acionamento da skill cria **um arquivo novo**, mesmo que já exista uma task sobre o assunto. Nesse caso, cite a anterior na nova.

Cada feature tem uma pasta em `docs/tasks/`, com o nome dela em kebab-case e sem número (`docs/tasks/sistema-de-tiro/`), e as tasks ficam dentro.

- **Task relacionada a uma feature que já tem pasta** (continua, corrige ou amplia o mesmo sistema): salve na mesma pasta.
- **Feature nova:** crie a pasta. Só usar ou depender de outra feature (um módulo compartilhado, por exemplo) não é relação.
- **Na dúvida:** pergunte ao usuário com `AskUserQuestion`.

Use o identificador `NNN-nome-da-task`, em que `NNN` é o próximo número livre dentro da pasta da feature: cada feature começa em `001`. Como o número se repete entre features, cite uma task sempre como `<feature>/NNN`.

Peça ao `product-owner` que crie `docs/tasks/<feature>/NNN-nome-da-task.md`, seguindo [template_task.md](template_task.md) (`.claude/skills/new-feature/template_task.md`), com o que foi aprovado, todas as seções preenchidas e sem textos de exemplo.

## 6. Registrar o status

Adicione uma linha ao fim da coluna `## Pending` de `docs/task-status.md`:

```markdown
- [NNN - Nome da task](tasks/<feature>/NNN-nome-da-task.md) · Release X.Y.Z
```

A release é a seção do `docs/backlog.md` em que está o item que originou a task. Se a demanda não vier do backlog, pergunte a release com `AskUserQuestion`.

Não edite `docs/backlog.md`: ele é a lista de ideias do usuário.

## 7. Confirmar e implementar

Mostre o link da task e um resumo curto e pergunte com `AskUserQuestion`: implementar agora, ajustar a task ou deixar em Pending.

- **Ajustar:** altere a task e pergunte de novo.
- **Deixar em Pending:** encerre. A task pode ser retomada com `/implement-backlog`.
- **Implementar:** somente neste caso, leia `.claude/skills/implement-backlog/implementation.md` e siga o fluxo (implementação, code review, QA, validação e pergunta de commit e push).
