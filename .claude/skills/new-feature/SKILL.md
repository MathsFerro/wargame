---
name: new-feature
description: Entende uma nova demanda em Plan mode com o agente product-owner, cria a task em docs/tasks/, registra em docs/task-status.md e, se o usuário quiser, implementa com o agente roblox-developer.
argument-hint: "[item de trabalho]"
disable-model-invocation: true
---

# Nova feature

Item de trabalho: $ARGUMENTS

Se o item estiver vazio, peça ao usuário que o descreva e espere a resposta.

Siga as etapas na ordem. Não pule nenhuma confirmação. Fale com o usuário em português.

## 1. Entrar em Plan mode

Chame `EnterPlanMode` (carregue com `ToolSearch` se necessário). Se a sessão já estiver em Plan mode, siga. Se o usuário recusar, pare e avise que a skill depende do Plan mode.

## 2. Análise com o product-owner

Acione o agente `product-owner` (ferramenta `Agent`, `subagent_type: "product-owner"`) passando o item de trabalho na íntegra e pedindo:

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

Use o identificador `NNN-nome-da-feature`, em que `NNN` é o próximo número livre em `docs/tasks/`, começando em `001`.

Peça ao `product-owner` que crie `docs/tasks/NNN-nome-da-feature.md`, seguindo [template_task.md](template_task.md) (`.claude/skills/new-feature/template_task.md`), com o que foi aprovado, todas as seções preenchidas e sem textos de exemplo.

## 6. Registrar o status

Adicione uma linha ao fim da seção `## Pendentes` de `docs/task-status.md`:

```markdown
- [NNN - Nome da feature](tasks/NNN-nome-da-feature.md)
```

Não edite `docs/backlog.md`: ele é a lista de ideias do usuário.

## 7. Confirmar e implementar

Mostre o link da task e um resumo curto e pergunte com `AskUserQuestion`: implementar agora, ajustar a task ou deixar pendente.

- **Ajustar:** altere a task e pergunte de novo.
- **Deixar pendente:** encerre. A task pode ser retomada com `/implement-backlog`.
- **Implementar:** somente neste caso, leia `.claude/skills/implement-backlog/implementation.md` e siga o fluxo (implementação, code review, QA e validação).
