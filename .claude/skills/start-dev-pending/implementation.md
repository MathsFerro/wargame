# Implementação de uma task

Fluxo usado pelas skills `new-feature` e `start-dev-pending`, para **uma task por vez**.

As colunas e as regras do quadro estão em `docs/task-status.md`. "Mover" é mudar a linha da task de coluna e atualizar o campo **Status** dela.

## 1. Implementar

1. Mova a task para **Dev Doing**.
2. Acione o agente `roblox-developer` (ferramenta `Agent`) informando o caminho da task e os itens do checklist ainda desmarcados. Peça que implemente somente o escopo dela e reporte o que foi feito, os arquivos alterados, o que foi verificado e o que ficou pendente.
3. Ao receber o relatório, mova a task para **Dev Done** e marque logo no checklist os itens de implementação que ele comprova, para que a task possa ser retomada se o fluxo for interrompido.
4. Com a implementação completa, mova a task para **Test Pending (code)**. Se faltar algo, ela volta para **Dev Doing**.

## 2. Revisar

1. Mova a task para **Test Doing (code)** e acione o agente `code-reviewer` informando o caminho da task e os arquivos alterados.
2. Se o resultado for `precisa de ajustes`, mova a task para **Dev Doing**, envie os problemas obrigatórios ao `roblox-developer` e, depois da correção, passe de novo por **Dev Done** e **Test Pending (code)** antes de revisar.
3. Faça no máximo duas rodadas de correção. Se ainda houver problema obrigatório, registre na seção de pendências da task, siga o fluxo e avise o usuário antes da validação.

Sugestões do revisor não são aplicadas sozinhas: mostre ao usuário e deixe a escolha com ele.

## 3. Entregar

1. Atualize o checklist da task. Marque apenas o que os relatórios comprovam; o que depende de teste no Studio continua desmarcado.
2. Mostre ao usuário o resultado da implementação e da revisão e os passos de teste no Studio.

## 4. QA

Leia `.claude/skills/qa/SKILL.md` e siga o fluxo para a task. Ele começa perguntando se o usuário quer acionar o QA.

Terminados os testes de código (code review e, se o usuário quiser, o QA), mova a task para **Test Pending (studio)**. Se o QA testar no Studio e tudo passar, mova para **Test Done (studio)**.

## 5. Validação do usuário

Pergunte se a implementação foi bem-sucedida e espere a resposta.

- **Confirmou:** mova a task para **Test Done (studio)**, se ainda não estiver, e então para **Done**. Marque na task os critérios de aceite e testes que o usuário validou. Em seguida, registre a novidade (abaixo).
- **Não confirmou:** registre o problema na seção de pendências da task e pergunte se ele quer corrigir. Se sim, repita este fluxo a partir da etapa 1. Se não, a task volta para **Test Pending (studio)**.

Sem resposta clara de sucesso, nunca mova para **Done**.

### Registrar a novidade

Logo depois de mover para **Done** e antes da etapa 6, para ir no mesmo commit. A aba `UPDATES` do jogo mostra o que está em `src/shared/UpdatesConfig.luau`, e a versão do topo é a em andamento.

Siga os passos na ordem. Até o passo 5, não altere a config. O resultado vai no campo **Novidade para o jogador** da task (crie-o no cabeçalho se ela não tiver).

1. **O jogador percebe a mudança?** Mudança interna, otimização sem efeito visível e documentação não contam. Se não percebe, escreva "nenhuma" no campo e vá para a etapa 6.
2. **Já está coberta?** A `1.0.0` é um resumo do jogo. Se ela for a do topo e o texto dela já descrever a mudança, escreva "já coberta pelo resumo da 1.0.0" no campo e vá para a etapa 6. Task concluída de novo (voltou de **Done**) não para aqui: segue para o passo 3.
3. **A versão do topo já foi publicada?** Pergunte com `AskUserQuestion`. Se não, a linha vai nela. Se sim, vai em uma versão nova, com o número confirmado pelo usuário (formato `X.Y.Z`, maior que o anterior).
4. **Linha:** proponha o texto ao usuário e espere a aprovação: em inglês, curto, fácil para crianças e com no máximo 60 letras. Parta do que já estiver no campo da task. Se ele não quiser a linha, não grave nada nem abra versão, escreva "nenhuma" no campo e vá para a etapa 6.
5. **Gravar:** só agora altere a config. A versão nova entra no topo da lista já com a primeira linha dela. Escreva o texto final no campo da task.

Regras:

- **Nunca deixe uma versão sem linhas:** no topo, ela acenderia o selo `NEW` sem novidade.
- **Task concluída de novo:** depende de a versão em que está a linha dela, ou o resumo que a cobre, já ter sido publicada. Toda versão abaixo do topo já foi.
  - **Não publicada:** revise a linha que já existe, se o texto precisar mudar, sem duplicar. Se não precisar, ou se o usuário recusar a revisão, a linha e o campo da task ficam como estão.
  - **Publicada:** a linha antiga fica como está. Se o jogador percebe a correção, entra uma linha nova na versão em andamento, pelos passos 3 a 5. Se ele não percebe, ou se o usuário recusar a linha, nada é gravado, e o campo da task mantém o texto antigo.
- **Enquanto a `1.0.0` estiver em andamento:** ela tem no máximo 15 linhas. Com o resumo cheio, troque ou junte linhas.
- **Depois da `1.0.0`:** a versão pode ser uma lista simples (uma seção sem `Title`) ou ter categorias.
- **Quem grava:** você mesmo, sem acionar o `roblox-developer`, mas só os textos e as versões dessa config. Rode `stylua src/shared/UpdatesConfig.luau` e `selene src` depois. Qualquer outra mudança de código continua sendo do `roblox-developer`.

## 6. Commit e push

Ao final de cada task, depois da resposta do usuário na validação e das atualizações da task e do `docs/task-status.md`, pergunte com `AskUserQuestion` se ele quer que você faça o commit e o push na `master`. Se ele pedir correção, pergunte só quando o fluxo terminar. A resposta de uma task anterior não vale para esta.

- Na própria pergunta, diga quais arquivos vão no commit e a mensagem proposta. Se a validação não foi confirmada, avise que o código vai sem validação.
- Inclua somente os arquivos desta task. Se houver outras alterações pendentes no repositório, ou um arquivo misturar mudanças desta task com outras, mostre isso e pergunte se entram junto.
- **Sim:** confira a branch atual. Se não for a `master`, avise e pergunte como seguir. Faça o commit e o `git push origin master`. Se o push falhar, mostre o erro e não force.
- **Não:** siga sem commit nem push.
