# Implementação de uma task

Fluxo usado pelas skills `new-feature` e `implement-backlog`, para **uma task por vez**.

## 1. Implementar

1. Mude o status da task para `em andamento`.
2. Acione o agente `roblox-developer` (ferramenta `Agent`) informando o caminho da task. Peça que implemente somente o escopo dela e reporte o que foi feito, os arquivos alterados, o que foi verificado e o que ficou pendente.

## 2. Revisar

1. Acione o agente `code-reviewer` informando o caminho da task e os arquivos alterados.
2. Se o resultado for `precisa de ajustes`, envie os problemas obrigatórios ao `roblox-developer` e revise de novo.
3. Faça no máximo duas rodadas de correção. Se ainda houver problema obrigatório, registre na seção de pendências da task e avise o usuário antes da validação.

Sugestões do revisor não são aplicadas sozinhas: mostre ao usuário e deixe a escolha com ele.

## 3. Entregar

1. Atualize o checklist da task. Marque apenas o que os relatórios comprovam; o que depende de teste no Studio continua desmarcado.
2. Mostre ao usuário o resultado da implementação e da revisão e os passos de teste no Studio.

## 4. Validação do usuário

Pergunte se a implementação foi bem-sucedida e espere a resposta.

- **Confirmou:** marque `[x]` na linha do `docs/backlog.md`, marque na task os critérios de aceite e testes que o usuário validou e mude o status da task para `concluído`.
- **Não confirmou:** o item continua `[ ]` no backlog e a task continua `em andamento`. Registre o problema na seção de pendências da task e pergunte se ele quer corrigir. Se sim, repita este fluxo a partir da etapa 1.

Sem resposta clara de sucesso, nunca marque como concluído.
