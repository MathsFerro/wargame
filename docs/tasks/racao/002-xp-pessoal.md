# 002 - 2x XP pessoal

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-31

## Descrição

Item **2x XP pessoal** do backlog (Release 1.0.0). Developer Product repetível de 15 minutos de 2x XP só para o comprador (19 Robux), ao lado do 2x XP do time (Ração, agora 89 Robux). A loja deixa a diferença explícita. Regras no GDD (Loja, XP e nível, Monetização).

## Checklist

- [x] Produto `XpBoost`, crédito somado ao boost pessoal e Starter Pack sem sobrescrever o tempo comprado
- [x] Loja em três linhas, com `MY 2x XP` e `TEAM 2x XP`
- [x] GDD
- [ ] ID dos produtos no `ProductConfig`
- [ ] Code review
- [ ] Testes no Studio confirmados pelo usuário
- [ ] Compra real confirmada no jogo publicado

## Testes no Studio

- Loja em 667x375 e tela grande: títulos e textos sem corte, Starter Pack na largura toda, rolagem.
- Com o crédito simulado: comprar vivo, no loadout e no intervalo; comprar duas vezes (30 min); com a Ração ativa (o pessoal pausa).
- Starter Pack entregue com tempo comprado correndo: os tempos somam.

## QA

- **2027-01-01, código e Studio:** **passou, sem bugs**, com o crédito simulado. Conferidos: 2x XP no crédito e no fim da partida, pausa enquanto a Ração vale e retomada do mesmo tempo, com a explicação na tela; loja em 667x375 e no PC. Falta a compra real, que depende do ID do produto. `stylua`, `selene` e `rojo build` passaram.
