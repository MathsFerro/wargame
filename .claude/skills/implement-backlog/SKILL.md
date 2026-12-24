---
name: implement-backlog
description: Lê os itens pendentes de docs/backlog.md e implementa as tasks, uma por vez, com implementação, code review e validação do usuário.
argument-hint: "[número da task]"
disable-model-invocation: true
---

# Implementar o backlog

Task pedida: $ARGUMENTS

Fale com o usuário em português.

## 1. Ler o backlog

Leia `docs/backlog.md`. Os itens pendentes são as linhas `- [ ]`. Leia a task apontada por cada um, para saber o status e as pendências.

Se não houver item pendente, avise, sugira `/new-feature` e encerre.

## 2. Escolher

- Se o usuário informou um número, use essa task. Se ela não existir ou já estiver `[x]`, avise e mostre os pendentes.
- Sem número, mostre os pendentes na ordem do backlog, com o status de cada um, e pergunte com `AskUserQuestion` se ele quer implementar todos em ordem ou um específico.

## 3. Conferir antes de implementar

- Task `em andamento` pode já ter código pronto, esperando teste ou correção. Leia as pendências, confira o código e pergunte se ele quer validar o que existe (vá para a etapa 4 do fluxo) ou corrigir e continuar.
- Se a task estiver desatualizada em relação ao código ou aos documentos, explique a diferença e confirme com o usuário antes de continuar.

## 4. Implementar

Leia [implementation.md](implementation.md) (`.claude/skills/implement-backlog/implementation.md`) e siga o fluxo para a task escolhida.

Ao implementar vários itens, só passe ao próximo depois que o usuário validar o atual. Se ele não validar ou quiser parar, encerre: o restante continua pendente.
