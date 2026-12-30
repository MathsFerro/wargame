# M249

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15 |
| Comprimento (Z) | 3,25 studs, de -2,3 (boca) a 0,95 (soleira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro só em X, positivo sobe a ponta da frente. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro X | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,26 · 0,28 · 0,9 | 0 · 0,13 · -0,17 | 0° | Metal |
| Grip | 0,2 · 0,4 · 0,22 | 0 · -0,14 · 0,14 | -20° | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,26 | 0 · -0,14 · -0,07 | 0° | Metal |
| AmmoBox | 0,34 · 0,4 · 0,38 | 0 · -0,2 · -0,36 | 0° | Metal escuro |
| FeedCover | 0,2 · 0,08 · 0,44 | 0 · 0,3 · -0,24 | 0° | Metal escuro |
| StockNeck | 0,16 · 0,14 · 0,28 | 0 · 0,1 · 0,41 | 0° | Metal |
| Stock | 0,2 · 0,3 · 0,42 | 0 · 0,02 · 0,74 | 0° | Metal escuro |
| Handguard | 0,3 · 0,22 · 0,56 | 0 · 0,07 · -0,9 | 0° | Metal escuro |
| GasTube | 0,08 · 0,08 · 0,6 | 0 · 0,06 · -1,45 | 0° | Metal escuro |
| Barrel | 0,11 · 0,11 · 1,06 | 0 · 0,15 · -1,6 | 0° | Metal |
| Muzzle | 0,15 · 0,15 · 0,2 | 0 · 0,15 · -2,2 | 0° | Metal escuro |
| FrontSight | 0,06 · 0,28 · 0,08 | 0 · 0,3 · -1,9 | 0° | Metal escuro |
| RearSightBase | 0,18 · 0,08 · 0,12 | 0 · 0,3 · 0,06 | 0° | Metal |
| RearSightLeft | 0,05 · 0,1 · 0,08 | -0,06 · 0,39 · 0,06 | 0° | Metal escuro |
| RearSightRight | 0,05 · 0,1 · 0,08 | 0,06 · 0,39 · 0,06 | 0° | Metal escuro |

O que dá a identidade: caixa de munição grande sob a arma, cano longo com tubo de gás e tampa de alimentação sobre a caixa. Os topos da massa e da alça ficam na mesma altura (Y 0,44), que é a linha de mira. A coronha é baixa para não cobrir a tela ao mirar.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/M249ModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira e animações: tabela `M249` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no guarda-mão, nada cortando a tela.
- [ ] Mirando: massa no centro, entre os postes da alça, sem a coronha tampar a tela.
- [ ] Recarga de 5 s: a arma fica inclinada o tempo todo e volta no fim.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
