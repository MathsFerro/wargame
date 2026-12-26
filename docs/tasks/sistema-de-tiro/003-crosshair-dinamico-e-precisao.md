# 003 - Crosshair dinâmico e precisão das armas

- **Status:** Done
- **Criada em:** 2026-12-26

## Descrição

### Demanda original

Item da Release 1.0.0 do `docs/backlog.md`:

> **Crosshair dinâmico e precisão das armas:** andar e segurar o disparo diminuem de leve a precisão do rifle, da AK47 e da pistola, sem nada agressivo, pensando em um público infantil. Parado, o primeiro tiro continua exato no centro; andando, o tiro ganha um pequeno desvio; segurando o disparo, o desvio cresce aos poucos, de forma muito suave, e a precisão volta quando o jogador solta. Mirar pela arma deixa o tiro mais preciso, e o desvio de andar quase some. O `+` atual vira quatro tracinhos que se afastam quando a precisão cai e fecham quando ela volta, e continuam escondidos ao mirar. O server calcula e aplica o desvio a partir do próprio estado do jogador, o client só o representa, e os valores de cada arma ficam em config. Muda a regra do GDD de que mirar não altera a precisão. Pá e bloco não são afetados. Intensidade dos desvios, limite do desvio ao segurar, tempo para a precisão voltar, efeito de pular ou estar no ar e visual dos tracinhos: a definir.

Os pontos "a definir" foram decididos pelo usuário (ver Regras e decisões).

Amplia o sistema de tiro das tasks [001 - Sistema de tiro](001-sistema-de-tiro.md) e [002 - Rifle e troca de armas](002-rifle-e-troca-de-armas.md).

### Objetivo

Dar um custo leve a atirar andando, pulando ou em rajada, mostrado no crosshair, sem frustrar o público infantil.

### Escopo

- Desvio do tiro no rifle, na AK47 e na pistola, calculado e aplicado pelo server.
- Crosshair de quatro tracinhos com as armas e ponto pequeno com pá, bloco ou mãos vazias.
- Valores por arma em config.
- Atualização do GDD.

### Fora de escopo

- Recuo que desloque a câmera.
- Rastro, clarão e impacto de bala.
- Agachar.
- Attachments, loja e HUD completo.
- Mudança em dano, cadência, alcance, munição, pá e bloco.

### Regras e decisões

Ângulos em graus, como raio máximo do cone em volta da direção pedida.

| Valor (graus) | Rifle | AK47 | Pistola |
| --- | --- | --- | --- |
| Andando | 1,0 | 1,2 | 0,8 |
| No ar | 2,0 | 2,4 | 1,6 |
| Soma por tiro em rajada | 0,15 | 0,25 | 0,3 |
| Máximo da rajada | 1,5 | 2,0 | 1,2 |

- **Primeiro tiro:** parado, no chão e com a precisão recuperada, sai exatamente no centro.
- **Rajada:** cada tiro usa o desvio acumulado até ali e só depois soma o seu, até o máximo da arma.
- **Soma:** o desvio do movimento (andando ou no ar) se soma ao da rajada.
- **No ar:** substitui o desvio de andar, sem somar os dois.
- **Andar:** é ligado ou desligado, sem variar com a velocidade. Vale para andar e correr.
- **Saindo da corrida:** o primeiro tiro leva o desvio de andar.
- **Mira:** o desvio de andar fica em 15% e o da rajada em 50%. No ar, a mira reduz o desvio do ar pela metade.
- **Limite:** o total nunca passa de 3 graus.
- **Recuperação:** começa 0,05 s depois do intervalo entre tiros da arma (`1 / FireRate + 0,05`, contado do último tiro) e vai do máximo da rajada a zero em 0,4 s.
- **Zera o desvio da rajada:** morrer (e renascer) e trocar de arma.
- **Tracinhos:** quatro, brancos, 2 x 8 px, com contorno escuro, sem ponto central. O vão, do centro até cada tracinho, é de 5 px (mínimo, sem desvio) mais o raio real do desvio em pixels, suavizado com o `SpringModule`; somar, em vez de usar o maior dos dois, deixa a abertura visível no celular. Somem ao mirar.
- **Ponto:** com pá, bloco ou mãos vazias, um ponto pequeno no centro. Some com o jogador morto e antes do primeiro spawn, como a mira atual.
- **Visual:** provisório, sem referência em `docs/refs/ui/` e sem `docs/refs/ui-guide.md`.
- **Server:** é a fonte da verdade do desvio. O client não envia nenhum valor de precisão, e `FireWeapon` continua com os mesmos argumentos (origem e direção).
- **Marcador de acerto:** não muda e continua visível ao mirar.
- **Correndo** (pedido do usuário): os tracinhos e o ponto somem, inclusive com pá, bloco e mãos vazias. Vale a corrida de fato (a mesma que abaixa o item e abre o campo de visão), e não o `Shift` segurado ou o `Sprint` ligado sem correr. Ao parar, inclusive por um tiro, voltam na hora já na abertura atual.

## Plano de execução

1. Atualizar o `docs/game-design.md`: registrar os valores e regras acima em Combate, substituir "Dano, precisão, cadência e alcance não mudam" (mirar passa a mudar a precisão) e descrever os tracinhos e o ponto em Controles e interface. (`docs/game-design.md`)
2. Acrescentar ao catálogo os valores de cada arma (andando, no ar, por tiro, máximo) e, fora deles, os comuns (multiplicadores da mira, limite de 3 graus, atraso de 0,05 s, recuperação de 0,4 s e velocidade mínima para contar como andando). (`src/shared/WeaponConfig.luau`)
3. Criar o cálculo do desvio em um módulo puro, sem ler o mundo nem guardar estado global: desvio da rajada ao longo do tempo, soma com movimento e mira, e limite. Server e client usam o mesmo. (`src/shared/Modules/`, nome terminado em `Module`)
4. No server, ler o estado do jogador: velocidade horizontal do `HumanoidRootPart` para "andando" e apoio sob o personagem para "no ar". (`src/server/Weapon/` ou `src/server/Modules/CharacterModule.luau`)
5. No server, disponibilizar ao tiro se o jogador está mirando. O `AimDownSightsService` já depende do `WeaponService`, então o `WeaponService` não pode exigir o módulo de volta: registrar a consulta por fora (como os observers já fazem) ou mover o estado. (`src/server/AimDownSights/AimDownSightsService.luau`, `src/server/Weapon/WeaponService.luau`, `src/server/init.server.luau`)
6. Em `WeaponService.fire`, depois das validações atuais, guardar o desvio da rajada por arma do jogador, sortear a direção final dentro do cone e passá-la ao `ShotResolver`, que não muda. Ler o estado de mira **antes** de `magazine:consume()`: o último tiro do pente inicia a recarga automática, que desfaz a mira. (`src/server/Weapon/WeaponService.luau`)
7. No client, criar o crosshair em módulo próprio (tracinhos e ponto) e retirar o `+` do `WeaponHud`, mantendo o marcador de acerto e o comportamento de vivo ou morto. (`src/client/Weapon/`, `src/client/Weapon/WeaponHud.luau`)
8. No client, atualizar a abertura a cada frame com o mesmo cálculo, o próprio movimento, a mira (`AimDownSightsState`) e os tiros disparados. Converter o ângulo em pixels pelo campo de visão e pela altura da tela atuais, somar o vão mínimo, e suavizar com o `SpringModule`. (`src/client/Weapon/WeaponServiceClientController.client.luau`)
9. Rodar `stylua`, `selene src` e o build do Rojo.

Remotes: nenhum novo. Dados persistentes: nenhum.

## Plano de testes

Para medir a dispersão, atirar em uma parede ou pilha de blocos a distância fixa. A 100 studs, 1 grau equivale a cerca de 1,7 stud. Como os tiros não deixam marca, usar blocos (o que reage mostra onde acertou) ou uma visualização temporária do raio no server, removida antes de concluir.

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Primeiro tiro parado | Com cada arma, parado e no chão, dar tiros espaçados em um alvo pequeno, sem e com mira | Todos acertam exatamente o centro |
| 2 | Andando | Atirar andando para os lados, com cada arma | Desvio pequeno, dentro do valor da arma; tracinhos abertos |
| 3 | Rajada | Segurar o disparo até quase esvaziar o pente, parado | O desvio cresce aos poucos e para no máximo da arma |
| 4 | Recuperação | Soltar o gatilho depois da rajada e atirar de novo após 1 s | Tracinhos fecham suavemente; o tiro volta ao centro |
| 5 | No ar | Pular e atirar; cair de um bloco atirando | Desvio maior que o de andar; ao pousar, volta ao normal |
| 6 | Mira | Mirar e repetir os cenários 2, 3 e 5 | Tracinhos somem; andar quase não desvia; rajada e pulo desviam menos |
| 7 | Saindo da corrida | Correr e atirar | O primeiro tiro leva o desvio de andar; o tiro interrompe a corrida como antes |
| 8 | Último tiro mirando | Mirar e atirar até o pente acabar | O último tiro usa o desvio de mira, mesmo com a recarga automática |
| 9 | Troca, recarga, morte | Trocar de arma e voltar rápido, recarregar, morrer e renascer após uma rajada | Desvio zerado na troca e no respawn; nenhum tracinho ou ponto enquanto morto |
| 10 | Sem arma | Equipar pá, bloco e ficar de mãos vazias | Só o ponto; golpe e colocação funcionam como antes |
| 11 | Parado junto a obstáculos | Atirar parado em cima de bloco, na beira de um bloco e encostado em parede | Não conta como andando nem como no ar |
| 12 | Toque e telas | Emulador de celular e de tablet, além do PC | Tracinhos centralizados, legíveis e coerentes com o desvio |
| 13 | Latência | Simular atraso de rede no Studio e repetir 2, 3 e 4 | Crosshair continua fluido e próximo do resultado do server |
| 14 | Pedido inválido | Enviar `FireWeapon` com argumentos errados ou extras pelo client | Argumentos inválidos são ignorados; extras não afetam o desvio |
| 15 | Crosshair na corrida | Correr com arma, pá, bloco e mãos vazias; segurar o `Shift` parado, de lado e de costas; atirar correndo; soltar o `Shift`; repetir com o botão `Sprint` | Some só enquanto corre de fato; volta na hora ao parar, já na abertura certa; o marcador de acerto não muda |

## Critérios de aceite

- [x] O primeiro tiro parado, no chão e recuperado acerta o centro, mirando ou não.
- [x] Andar, pular e segurar o disparo espalham os tiros dentro dos valores da tabela e nunca além de 3 graus.
- [x] Mirando, o desvio de andar é quase imperceptível.
- [x] A precisão volta depois de soltar o disparo, do máximo a zero em 0,4 s.
- [x] Os tracinhos abrem e fecham com o desvio e somem ao mirar.
- [x] Pá, bloco e mãos vazias mostram só o ponto.
- [x] Correndo de fato, não há tracinhos nem ponto; ao parar, voltam na hora.
- [x] O desvio é calculado e sorteado no server, e o client não envia nenhum valor de precisão.
- [x] Dano, cadência, alcance, munição, pá e bloco continuam iguais.
- [x] O GDD registra as novas regras.

## Checklist

### Implementação
- [x] GDD atualizado
- [x] Valores de precisão no `WeaponConfig`
- [x] Módulo compartilhado de cálculo do desvio
- [x] Leitura de andando e no ar no server
- [x] Consulta de mira sem dependência circular
- [x] Desvio aplicado em `WeaponService.fire`
- [x] Crosshair (tracinhos e ponto) em módulo próprio
- [x] Abertura dos tracinhos atualizada a cada frame
- [x] Build do Rojo sem erros

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] Code review do `code-reviewer` aprovado
- [x] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-26 (só código): incompleto. Nenhum bug encontrado; `selene` e build sem erros. Faltam os testes no Studio. Observar: tiro logo após parar ou pousar com latência; mira reaberta em menos de 0,1 s; correr contra parede também esconde o crosshair (confirmar se é o desejado).

## Bugs encontrados

- Nenhum.

## Pendências e observações

- 2026-12-26: a pedido do usuário, o desvio foi desligado (`Spread.IsEnabled = false`): tracinhos fixos e todo tiro no centro. Os testes e critérios de dispersão só valem com a flag em `true`.

- A task 001 do sistema de tiro está em Test Pending (studio), e há mudanças não commitadas do Sprint, da mira e de outros arquivos. Recomenda-se commitar antes de implementar.
- A posição e a velocidade do personagem vêm da física do client, então um exploiter pode falsear "parado" ou "no chão". Limite aceito para esta entrega.
- A forma de detectar "no ar" no server precisa ser validada no Studio.
- Detalhes técnicos sugeridos, ajustáveis na implementação: sorteio uniforme dentro do cone e velocidade mínima de 2 studs/s para contar como andando.
- Se o server recusar um tiro que o client contou, o crosshair pode ficar um pouco mais aberto que o desvio real até a recuperação.
- O visual dos tracinhos e do ponto é provisório até existir uma referência em `docs/refs/ui/`.
