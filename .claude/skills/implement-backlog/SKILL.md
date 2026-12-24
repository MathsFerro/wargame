---
name: implement-backlog
description: Lê as últimas features do docs/task-status.md e os checklists das tasks, continua de onde parou e implementa com o agente roblox-developer, code review, QA opcional e validação do usuário.
argument-hint: "[feature/número da task]"
disable-model-invocation: true
---

# Implementar o backlog

Task pedida: $ARGUMENTS

Fale com o usuário em português.

## 1. Entender onde parou

Faça isso em todo acionamento, mesmo que o status já tenha sido lido antes na conversa. O `docs/backlog.md` são ideias ainda não refinadas: não implemente nada a partir dele.

1. Leia `docs/task-status.md`.
2. Para as últimas features implementadas (até 3 linhas de `## Done`, as mais recentes) e para todas as tasks nas outras colunas, leia **somente a seção `## Checklist`** do arquivo `.md` da task.

Nesta etapa, **não leia o código** nem confira a implementação: o checklist é a fonte sobre o que já foi feito.

Se não houver task fora de `## Done`, informe as últimas features implementadas, sugira `/new-feature` e encerre.

## 2. Escolher

- Se o usuário informou uma task (`<feature>/NNN`, ou só a feature, que vale a primeira não concluída dela), use essa. Um número sozinho que exista em mais de uma feature é ambíguo: pergunte qual. Se ela não existir ou já estiver concluída, avise, mostre as que faltam e encerre.
- Sem task informada, termine o que está mais adiantado antes de começar outra: procure nas colunas nesta ordem, `Test Done (studio)`, `Test Pending (studio)`, `Test Doing (code)`, `Test Pending (code)`, `Dev Done`, `Dev Doing` e `Pending`. Dentro da coluna, vale a ordem do arquivo.
- Task fora de `## Done` com o checklist todo marcado é uma inconsistência: avise e pergunte se o usuário já validou a task.

## 3. Informar

Antes de atuar, diga ao usuário:

- quais foram as últimas features implementadas;
- em qual task você vai atuar e em que coluna ela está;
- o que já está marcado e o que falta no checklist dela.

Não é preciso pedir confirmação para começar.

## 4. Atuar

Leia [implementation.md](implementation.md) (`.claude/skills/implement-backlog/implementation.md`) e siga o fluxo para a task escolhida, a partir da etapa que corresponde à coluna dela e dos itens ainda desmarcados.

- Toda implementação ou correção é feita pelo agente `roblox-developer` (ferramenta `Agent`, `subagent_type: "roblox-developer"`). Não escreva o código você mesmo.
- Não peça para refazer o que já está marcado.
- Task em `Test Pending (studio)` ou `Test Done (studio)`: não acione o desenvolvedor. Mostre como testar, vá para a etapa 4 do fluxo (QA) e siga para a validação.

Só passe à próxima task depois que o usuário validar a atual, informando qual será. Se ele não validar ou quiser parar, encerre: o restante continua pendente.
