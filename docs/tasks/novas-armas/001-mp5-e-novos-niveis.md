# 001 - MP5 e novos níveis das primárias

- **Status:** Test Pending (studio)
- **Criada em:** 2026-12-29

## Descrição

### Demanda original
"Implemente todas as armas pendentes do backlog". Item **Arma MP5 e novos níveis das primárias**: submetralhadora liberada no nível 1, que passa a ser a primária já marcada para quem é novo, com cadência alta, boa de perto e fraca de longe. Entrega a arma completa (modelo, 1ª pessoa, item visto pelos outros, catálogo, loadout, barra de itens, killfeed, estatísticas, armas no chão e sons). Junto, os níveis das primárias passam a ser MP5 1, M4A1 3, M870 4, AK47 7, M249 10 e AWM 13, e a M4A1 ganha um Game Pass próprio.

### Objetivo
Dar ao jogador novo uma arma fácil de curta distância e criar uma progressão de primárias por nível.

### Escopo
- MP5 completa e marcada como primária padrão.
- Níveis: M4A1 3 e AK47 7.
- Game Pass da M4A1 (`PassIds.Rifle`, ID 0 por enquanto).
- Nome mostrado do rifle: `M4A1`.
- Queda de dano por distância (mecânica nova, reaproveitada pela task 003).
- Novos limites das barras de atributo.

### Fora de escopo
- M249, M870 e AWM (tasks 002 a 004).
- Criação e venda dos passes no Creator Hub.
- Attachments, skins, ícones de killfeed, ligar o desvio de precisão e rebalancear as armas atuais.

### Regras e decisões
- Valores iniciais da MP5: dano 8,55 no corpo e 17,1 na cabeça, 10 em bloco; 8,5 tiros/s; pente 30; recarga 1,6 s; alcance 1800 studs; saque 0,3 s; velocidade 12 mirando; campo de visão 55 mirando.
- Queda da MP5: 100% até 60 studs, linear até 50% em 150 studs, e 50% além. Vale só para personagens, não para blocos, construções nem caixas. É calculada no server pela distância do tiro.
- O `Id` interno do rifle continua `Rifle`, para não perder estatísticas salvas, e a pasta de sons continua `M4A1`.
- Quem não tem o nível perde o acesso à M4A1 e à AK47, salvo quem comprou o passe.
- A primária padrão precisa ser a MP5 (`DefaultWeapons.Primary`): o server usa o loadout padrão sem checar nível.
- A MP5 é de nível 1 e não tem Game Pass.
- Desvio de precisão da MP5: A definir. Os campos obrigatórios do catálogo recebem os valores do rifle como provisórios, sem efeito com `Spread.IsEnabled = false`.
- Bonecos de teste podem deixar qualquer primária existente no catálogo.
- Barras: dano 0 a 100, recarga 6 a 0 s, pente 0 a 100.

## Plano de execução

1. Campos opcionais de queda de dano no tipo `Weapon` (início, fim e fração mínima) (`src/shared/WeaponConfig.luau`).
2. O server aplica a queda pela distância entre a origem validada e o ponto atingido, só em personagens (`src/server/Weapon/ShotResolver.luau`).
3. Entrada da MP5 no catálogo, com `SoundName = "MP5"`; `MenuOrder` das primárias: MP5 1, Rifle 2, AK47 4 (3, 5 e 6 ficam para M870, M249 e AWM) (`src/shared/WeaponConfig.luau`).
4. Modelo low-poly em `Part`s seguindo `docs/refs/3d/armas-3d-ref.md` (caixa curta, cano quase sem sobra, até 15 peças, com `Grip` e peças de mira): peças em módulo próprio em `src/shared/Modules/`, item em `src/shared/ViewModelConfig.luau` e receita em `docs/3d/models/`.
5. Pose dos braços (`src/shared/HeldPoseConfig.luau`) e entrada no killfeed (`src/shared/KillFeedConfig.luau`).
6. `DefaultWeapons.Primary` = MP5 (`src/shared/WeaponConfig.luau`).
7. `RequiredLevels`: Rifle 3 e AK47 7; `PassIds.Rifle = 0` (`src/shared/UnlockConfig.luau`).
8. `DisplayName` do rifle = `M4A1` (`src/shared/WeaponConfig.luau`).
9. Limites das barras (`src/shared/LoadoutConfig.luau`).
10. `ClientPoolSize` de 6 para 4, porque serão seis primárias pré-aquecidas (`src/shared/DroppedWeaponConfig.luau`).

Sem Remote novo nem mudança de dados. Barra de itens, seção do loadout, armas no chão, bonecos, estatísticas, `Best Weapon` e IDs de efeitos derivam do catálogo; conferir no Studio.

**No Studio (usuário):** subir `MP5Equip`, `MP5Shoot` e `MP5Reload` em `ReplicatedStorage.Sounds.MP5` e ajustar o `ReloadSoundLength` ao áudio.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | Jogador novo ou sem dados carregados | Entrar e dar `Deploy` | Nasce com a MP5, marcada no loadout |
| 2 | Uso da arma | Equipar, atirar, mirar e recarregar no PC e no toque | Valores da tabela, animações e sons certos |
| 3 | Visto por outro jogador | Segurar e atirar na frente dele | Sem atravessar o corpo; clarão, rastro e som |
| 4 | Morte e arma no chão | Matar, morrer e pegar a arma | Killfeed, estatística por arma e pente preservado |
| 5 | Queda de dano | Atirar em boneco a menos de 60 e a mais de 150 studs | 8,55 e 4,275 no corpo |
| 6 | Níveis | Abrir o loadout no nível 1 e entre 3 e 6, em 667x375 e tela grande | Cards bloqueados com o nível certo; no 3, M4A1 liberada e AK47 bloqueada; sem `BUY` |
| 7 | Pedido inválido | Pedir `Deploy` com arma bloqueada; repetir tiro e recarga em sequência | `Item is locked`; server mantém cadência e pente |
| 8 | Estatísticas antigas | Abrir o Profile de quem já tinha kills de rifle | Kills preservadas, `M4A1` em `Best Weapon` se for o caso |

## Critérios de aceite

- [ ] MP5 marcada por padrão e jogável do loadout ao killfeed.
- [ ] `M4A1` aparece no loadout, killfeed, arma no chão e Profile.
- [ ] M4A1 exige nível 3 e AK47 nível 7, validados no server.
- [ ] Queda de dano conforme os valores, sem afetar blocos e caixas.
- [ ] Barras de atributo com os novos limites.

## Checklist

### Implementação
- [x] Campos de queda de dano no catálogo
- [x] Queda aplicada no server
- [x] MP5 no catálogo
- [x] Modelo, item na 1ª pessoa e receita
- [x] Pose e killfeed
- [x] MP5 como primária padrão
- [x] Níveis e passe da M4A1
- [x] Nome `M4A1`
- [x] Limites das barras
- [x] `ClientPoolSize` das armas no chão

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [x] `rojo build` sem erros
- [x] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

- 2026-12-30, Studio (1 a 3 clients e emulador de celular): resultado **incompleto**. Passou: marcada por padrão, dano e queda por distância, cadência, recarga, mira alinhada, toque (atirar, mirar, recarregar), níveis e `Deploy` bloqueado. Falta: a arma vista por outro jogador e os sons, que ainda não existem no place.
- 2026-12-30, Studio (3 a 5 clients locais): resultado **incompleto**. Passou também: a arma nas duas mãos do personagem, vista por outro jogador. Ainda falta: os sons, que não existem no place.

- **2027-01-01, código e Studio:** **passou, sem bugs**. A MP5 funcionou contra jogadores, bots e construções, inclusive pega do chão. Falta: os sons da arma, que não existem em `ReplicatedStorage.Sounds`. `stylua`, `selene` e `rojo build` passaram.

## Bugs encontrados

- Nenhum.

## Pendências e observações

- Fazer antes das tasks 002, 003 e 004, que dependem desta.
- Há mudanças não commitadas (Profile e responsividade) em arquivos que esta task altera; convém commitá-las antes.
- Para testar sem nível, pegar a arma deixada por um boneco ou baixar temporariamente o nível em `UnlockConfig`.
