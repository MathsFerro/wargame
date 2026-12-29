# 003 - Túneis abertos no monte

- **Status:** Done
- **Criada em:** 2026-12-29
- **Release:** 1.0.0

## Descrição

### Demanda original
"Registre os túneis no backlog, com 9x9 e o meio fechado (...) e após isso implementar esses tuneis"

### Objetivo
Dar um caminho a quem nasce e encurtar o tempo até o primeiro combate.

### Escopo
- 4 túneis abertos no nível do chão, 2 voltados para cada base.

### Fora de escopo
- Atravessar o monte, iluminação, decoração ou escoras nos túneis.

### Regras e decisões
- 9 x 9 studs, 60 studs de profundidade, alinhados entre os times; 30 studs fechados no meio.
- Posição na largura (escolha inicial, ajustável): colunas de 57 a 66 studs de cada lado do centro.
- A restauração do monte traz os túneis abertos.
- Abrir os túneis não solta blocos, não dá terra e não conta estatística.

## Plano de execução

1. Medidas em `BlockConfig.Mound.Tunnels` (`src/shared/BlockConfig.luau`).
2. Abrir os túneis em `DirtMoundService.init`, antes da cópia usada na restauração. O place não muda.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Túneis | Nascer em cada time e entrar | 2 entradas por face, 9 x 9 x 60 studs, chão liso |
| 2 | Meio | Cavar do fim de um túnel até o outro | 30 studs de terra; o túnel oposto está alinhado |
| 3 | Bordas | Atirar, cavar e construir nas paredes e no teto do túnel | Como no resto do monte |
| 4 | Restauração | Cavar e esperar a partida reiniciar | Monte de volta, com os túneis |

## Critérios de aceite

- [x] Os 4 túneis existem quando o server sobe, sem vãos ou sobras.
- [x] A restauração mantém os túneis.
- [x] Sem erros novos no Output.

## Checklist

### Implementação
- [x] Config dos túneis
- [x] Abertura no início do server

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Concluída por decisão do usuário, sem code review.
- Os túneis são abertos pelo código, então não aparecem no Studio fora do jogo.
- Observar no teste: escuridão no celular e força da granada e do arame.
