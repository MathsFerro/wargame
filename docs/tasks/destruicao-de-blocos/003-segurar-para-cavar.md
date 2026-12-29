# 003 - Segurar para cavar

- **Status:** Done
- **Criada em:** 2026-12-29
- **Release:** 1.0.0

## Descrição

### Demanda original
"vamos implementar "segurar para cavar" com a pá"

### Objetivo
Cavar sem precisar de um toque por golpe, o que cansa principalmente no celular.

### Escopo
- Segurar o botão esquerdo ou o dedo repete o golpe da pá, em qualquer alvo.

### Fora de escopo
- Mudar alcance, dano ou cadência.

### Regras e decisões
- Soltar, guardar a pá, morrer, abrir um menu ou perder o foco para os golpes.
- A cadência continua validada no server.

## Plano de execução

1. Repetição no client (`src/client/Shovel/ShovelServiceClientController.client.luau`).
2. Remote `ShovelSwing` a cada golpe, no lugar da ativação da `Tool`, para os outros ouvirem todos (`default.project.json`, `ShovelServiceClient`, `ShovelController`, `StarterToolService`).

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Mouse | Segurar o clique no monte e soltar | Golpes a cada 0,25 s; param ao soltar |
| 2 | Toque | Emulador de celular: segurar o dedo, soltar, girar a câmera | Cava enquanto segura; nunca fica cavando sozinho |
| 3 | Interrupções | Segurando: trocar de item, abrir o menu, morrer, alt-tab | Para na hora |
| 4 | Outros | Test > Start Server com 2 jogadores | O outro ouve cada golpe |
| 5 | Pedido inválido | Disparar `ShovelSwing` em laço pelo console do client | O som não passa da cadência |

## Critérios de aceite

- [x] Segurando, cava na cadência da pá, no mouse e no toque.
- [x] Nenhuma interrupção deixa a pá cavando sozinha.
- [x] Os outros ouvem cada golpe.

## Checklist

### Implementação
- [x] Repetição no client
- [x] Remote `ShovelSwing`

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Concluída por decisão do usuário, sem code review.
- O toque segurado depende de como o Roblox dispara `Activated` e `Deactivated` no celular: conferir no cenário 2.
- Reiniciar o `rojo serve` se o Remote `ShovelSwing` não aparecer no Studio.
