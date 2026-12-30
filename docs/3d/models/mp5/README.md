# MP5

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 14 |
| Comprimento (Z) | 1,96 stud, de -1,14 (boca) a 0,82 (soleira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro só em X, positivo sobe a ponta da frente. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro X | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,22 · 0,24 · 0,72 | 0 · 0,13 · -0,14 | 0° | Metal |
| Grip | 0,2 · 0,4 · 0,22 | 0 · -0,13 · 0,13 | -20° | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,24 | 0 · -0,12 · -0,07 | 0° | Metal escuro |
| MagazineTop | 0,15 · 0,3 · 0,18 | 0 · -0,11 · -0,34 | 8° | Metal escuro |
| MagazineBottom | 0,14 · 0,28 · 0,18 | 0 · -0,36 · -0,405 | 22° | Metal escuro |
| StockRail | 0,14 · 0,08 · 0,5 | 0 · 0,14 · 0,47 | 0° | Metal escuro |
| Stock | 0,18 · 0,34 · 0,12 | 0 · 0,07 · 0,76 | 0° | Metal |
| Handguard | 0,26 · 0,22 · 0,44 | 0 · 0,11 · -0,72 | 0° | Metal escuro |
| CockingTube | 0,12 · 0,12 · 0,56 | 0 · 0,25 · -0,78 | 0° | Metal |
| Barrel | 0,1 · 0,1 · 0,22 | 0 · 0,13 · -1,03 | 0° | Metal |
| FrontSight | 0,05 · 0,12 · 0,06 | 0 · 0,36 · -1 | 0° | Metal escuro |
| RearSightBase | 0,18 · 0,08 · 0,12 | 0 · 0,28 · 0,12 | 0° | Metal |
| RearSightLeft | 0,05 · 0,1 · 0,08 | -0,06 · 0,37 · 0,12 | 0° | Metal escuro |
| RearSightRight | 0,05 · 0,1 · 0,08 | 0,06 · 0,37 · 0,12 | 0° | Metal escuro |

O que dá a identidade: caixa curta, carregador fino e curvo, tubo de manejo sobre o guarda-mão, coronha retrátil e cano quase sem sobra. Os topos da massa e da alça ficam na mesma altura (Y 0,42), que é a linha de mira.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/Mp5ModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira e animações: tabela `MP5` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no guarda-mão, nada cobrindo a mira.
- [ ] Mirando: massa no centro, entre os postes da alça, sem a coronha tampar a tela.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
