---
name: qa
description: Testa uma feature com o agente qa (código e, se o usuário quiser, Roblox Studio), mostra os resultados e conduz a correção dos bugs com o roblox-developer.
argument-hint: "[feature/número da task]"
disable-model-invocation: true
---

# QA de uma feature

Task pedida: $ARGUMENTS

Fale com o usuário em português. Todas as perguntas são feitas por **você**, com `AskUserQuestion`: os agentes não falam com o usuário.

O número se repete entre features: se o usuário informar só o número e houver mais de uma task com ele, pergunte qual. Sem task informada nem task em andamento na conversa, use a última de `## Em andamento` no `docs/task-status.md` (ou de `## Concluídas`, se não houver) e confirme com o usuário qual é.

## 1. Perguntar

Pule a primeira pergunta se o usuário chamou `/qa`.

1. "Quer que eu acione o QA para testar a feature?" Se não, encerre o QA e volte ao fluxo que o chamou.
2. "Quer que o QA também teste no Roblox Studio?" Avise que o Studio precisa estar aberto, com o lugar do jogo, o Rojo conectado e o servidor MCP ativo.

## 2. Testar

Acione o agente `qa` (ferramenta `Agent`, `subagent_type: "qa"`) informando o caminho da task, os arquivos alterados e se o teste no Studio foi autorizado.

## 3. Mostrar o resultado

Mostre ao usuário, sem omitir falhas nem o que não foi testado:

- o resultado geral: sucesso, erro ou incompleto;
- a tabela de testes, com o método de cada um;
- o que faltou e como testar manualmente;
- os bugs encontrados e as dúvidas sobre regras.

Registre na task, em uma seção `## QA`, a data, o resultado e os bugs, marcando depois os corrigidos.

## 4. Bugs

Sem bugs, vá para a etapa 5.

Pergunte quais bugs resolver: todos, alguns ou nenhum.

- **Nenhum:** deixe-os na seção de pendências da task e vá para a etapa 5.
- **Todos ou alguns:** acione o agente `roblox-developer` com o caminho da task e o relato completo dos bugs escolhidos. Ao terminar, mostre o que foi corrigido e pergunte: "Quer que eu acione o QA para testar a correção?"
  - **Sim:** pergunte de novo sobre o Studio e repita a partir da etapa 2, pedindo também que o QA verifique cada bug corrigido e procure regressões.
  - **Não:** registre que a correção não foi testada e vá para a etapa 5.

Nunca corrija nem reteste sem a resposta do usuário.

## 5. Encerrar

O QA não substitui a validação do usuário: não marque a task como concluída nem a mova no `docs/task-status.md`. Se o QA foi chamado por outro fluxo, volte a ele. Se não, pergunte se o usuário quer validar a task, conforme a etapa 5 de `.claude/skills/implement-backlog/implementation.md`.
