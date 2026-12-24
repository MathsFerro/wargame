# Implementação de uma task

Fluxo usado pelas skills `new-feature` e `implement-backlog`, para **uma task por vez**.

## 1. Implementar

1. Mude o status da task para `em andamento` e mova a linha dela para `## Em andamento` no `docs/task-status.md`.
2. Acione o agente `roblox-developer` (ferramenta `Agent`) informando o caminho da task e os itens do checklist ainda desmarcados. Peça que implemente somente o escopo dela e reporte o que foi feito, os arquivos alterados, o que foi verificado e o que ficou pendente.
3. Ao receber o relatório, marque logo no checklist os itens de implementação que ele comprova, para que a task possa ser retomada se o fluxo for interrompido.

## 2. Revisar

1. Acione o agente `code-reviewer` informando o caminho da task e os arquivos alterados.
2. Se o resultado for `precisa de ajustes`, envie os problemas obrigatórios ao `roblox-developer` e revise de novo.
3. Faça no máximo duas rodadas de correção. Se ainda houver problema obrigatório, registre na seção de pendências da task e avise o usuário antes da validação.

Sugestões do revisor não são aplicadas sozinhas: mostre ao usuário e deixe a escolha com ele.

## 3. Entregar

1. Atualize o checklist da task. Marque apenas o que os relatórios comprovam; o que depende de teste no Studio continua desmarcado.
2. Mostre ao usuário o resultado da implementação e da revisão e os passos de teste no Studio.

## 4. QA

Leia `.claude/skills/qa/SKILL.md` e siga o fluxo para a task. Ele começa perguntando se o usuário quer acionar o QA.

## 5. Validação do usuário

Pergunte se a implementação foi bem-sucedida e espere a resposta.

- **Confirmou:** mova a linha da task para `## Concluídas` no `docs/task-status.md`, marque na task os critérios de aceite e testes que o usuário validou e mude o status da task para `concluído`.
- **Não confirmou:** a task continua `em andamento`, na mesma seção. Registre o problema na seção de pendências da task e pergunte se ele quer corrigir. Se sim, repita este fluxo a partir da etapa 1.

Sem resposta clara de sucesso, nunca marque como concluído.

## 6. Commit e push

Ao final de cada task, depois da resposta do usuário na validação e das atualizações da task e do `docs/task-status.md`, pergunte com `AskUserQuestion` se ele quer que você faça o commit e o push na `master`. Se ele pedir correção, pergunte só quando o fluxo terminar. A resposta de uma task anterior não vale para esta.

- Na própria pergunta, diga quais arquivos vão no commit e a mensagem proposta. Se a validação não foi confirmada, avise que o código vai sem validação.
- Inclua somente os arquivos desta task. Se houver outras alterações pendentes no repositório, ou um arquivo misturar mudanças desta task com outras, mostre isso e pergunte se entram junto.
- **Sim:** confira a branch atual. Se não for a `master`, avise e pergunte como seguir. Faça o commit e o `git push origin master`. Se o push falhar, mostre o erro e não force.
- **Não:** siga sem commit nem push.
