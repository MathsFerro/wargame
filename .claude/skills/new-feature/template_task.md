# NNN - <Nome da task>

- **Status:** Pending (nome da coluna em `docs/task-status.md`)
- **Criada em:** AAAA-MM-DD
- **Novidade para o jogador:** a linha em inglês para a aba `UPDATES` (até 60 letras), "nenhuma" se ele não percebe a mudança, ou "já coberta pelo resumo da 1.0.0"

## Descrição

### Demanda original
O item de trabalho, como o usuário escreveu.

### Objetivo
O problema e o valor para o jogador.

### Escopo
- O que entra.

### Fora de escopo
- O que não entra.

### Regras e decisões
- Comportamentos, valores, casos de borda e decisões confirmadas com o usuário.

## Plano de execução

Passos em ordem, cada um pequeno e testável, com os arquivos afetados (server, client, shared), Remotes, dados e validações no server.

1. <Passo> (`caminho/do/arquivo`)

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Caminho principal | | |
| 2 | Caso de borda | | |
| 3 | Pedido inválido vindo do client (se houver Remote) | | |

## Critérios de aceite

- [ ] Critério observável e verificável.

## Checklist

### Implementação
- [ ] Um item para cada passo do plano de execução

### Verificação
- [ ] `stylua` nos arquivos alterados
- [ ] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Nenhuma.
