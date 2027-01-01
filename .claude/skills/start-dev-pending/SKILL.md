---
name: start-dev-pending
description: Lista as tasks pendentes e em andamento do docs/task-status.md, pergunta qual iniciar ou retomar e segue o fluxo de desenvolvimento com o agente roblox-developer, code review, QA opcional e validação do usuário.
argument-hint: "[feature/número da task]"
disable-model-invocation: true
---

# Iniciar ou retomar uma task

Task pedida: $ARGUMENTS

Fale com o usuário em português.

## 1. Ler o quadro

Faça isso em todo acionamento, mesmo que o quadro já tenha sido lido antes na conversa. O `docs/backlog.md` são ideias ainda não refinadas: não implemente nada a partir dele.

1. Leia `docs/task-status.md`.
2. Para cada task fora da coluna `## Done`, leia **somente a seção `## Checklist`** do arquivo `.md` dela.

Nesta etapa, **não leia o código** nem confira a implementação: o checklist é a fonte sobre o que já foi feito.

Se não houver task fora de `## Done`, avise, sugira `/new-feature` e encerre.

## 2. Perguntar qual iniciar

- Se o usuário informou uma task (`<feature>/NNN`, ou só a feature, que vale a primeira não concluída dela), use essa, sem perguntar. Um número sozinho que exista em mais de uma feature é ambíguo: pergunte qual. Se ela não existir ou já estiver concluída, avise, mostre as que faltam e encerre.
- Sem task informada, liste todas as que estão fora de `## Done`, em dois grupos, cada uma com a coluna, a release e um resumo do que falta no checklist:
  - **Em andamento:** da coluna mais adiantada para a menos (`Test Done (studio)`, `Test Pending (studio)`, `Test Doing (code)`, `Test Pending (code)`, `Dev Done` e `Dev Doing`).
  - **Pendentes:** coluna `Pending`.

  Dentro da coluna, vale a ordem do arquivo. Depois, pergunte com `AskUserQuestion` qual iniciar ou retomar. Pergunte mesmo que só haja uma, oferecendo também não iniciar. A ferramenta aceita até 4 opções: ofereça as 2 primeiras de cada grupo, completando com o outro grupo se um tiver menos de 2; as demais, já listadas, o usuário informa em "Other".

Não escolha pelo usuário. Se ele não quiser iniciar nenhuma, encerre.

Task fora de `## Done` com o checklist todo marcado é uma inconsistência: avise e pergunte se o usuário já validou a task.

## 3. Desenvolver

Leia [implementation.md](implementation.md) (`.claude/skills/start-dev-pending/implementation.md`) e siga o fluxo para a task escolhida, a partir da etapa que corresponde à coluna dela e dos itens ainda desmarcados.

- Toda implementação ou correção é feita pelo agente `roblox-developer` (ferramenta `Agent`, `subagent_type: "roblox-developer"`). Não escreva o código você mesmo. A única exceção são os textos de `src/shared/UpdatesConfig.luau`, na etapa 5 do fluxo.
- Não peça para refazer o que já está marcado.
- Task em `Test Pending (studio)` ou `Test Done (studio)`: não acione o desenvolvedor. Mostre como testar, vá para a etapa 4 do fluxo (QA) e siga para a validação.

Ao final do fluxo, se o usuário validou a task e ainda houver tasks fora de `## Done`, pergunte se ele quer iniciar outra, voltando à etapa 1. Se ele não validar ou quiser parar, encerre.
