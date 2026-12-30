# AWM

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15 |
| Comprimento (Z) | 2,84 studs, de -1,96 (boca) a 0,88 (soleira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro só em X, positivo sobe a ponta da frente. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro X | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,22 · 0,22 · 0,7 | 0 · 0,12 · -0,12 | 0° | Metal |
| Grip | 0,2 · 0,4 · 0,22 | 0 · -0,13 · 0,15 | -20° | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,24 | 0 · -0,12 · -0,05 | 0° | Metal escuro |
| Magazine | 0,16 · 0,24 · 0,22 | 0 · -0,1 · -0,3 | 0° | Metal escuro |
| Stock | 0,2 · 0,2 · 0,55 | 0 · 0,1 · 0,5 | 0° | Metal |
| CheekRest | 0,16 · 0,08 · 0,34 | 0 · 0,22 · 0,52 | 0° | Metal escuro |
| StockButt | 0,2 · 0,38 · 0,12 | 0 · 0,04 · 0,82 | 0° | Metal escuro |
| Handguard | 0,24 · 0,18 · 0,6 | 0 · 0,09 · -0,77 | 0° | Metal escuro |
| Barrel | 0,1 · 0,1 · 0,75 | 0 · 0,14 · -1,44 | 0° | Metal |
| MuzzleBrake | 0,14 · 0,14 · 0,16 | 0 · 0,14 · -1,88 | 0° | Metal escuro |
| ScopeMountRear | 0,08 · 0,12 · 0,1 | 0 · 0,28 · 0 | 0° | Metal escuro |
| ScopeMountFront | 0,08 · 0,12 · 0,1 | 0 · 0,28 · -0,34 | 0° | Metal escuro |
| ScopeTube | 0,14 · 0,14 · 0,62 | 0 · 0,4 · -0,17 | 0° | Metal |
| ScopeObjective | 0,22 · 0,22 · 0,22 | 0 · 0,4 · -0,57 | 0° | Metal escuro |
| ScopeEyepiece | 0,19 · 0,19 · 0,16 | 0 · 0,4 · 0,2 | 0° | Metal escuro |

O que dá a identidade: cano longo e fino com freio de boca, luneta grossa nas pontas sobre dois suportes e coronha cheia com apoio de rosto.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/AwmModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira e animações: tabela `AWM` em `src/shared/ViewModelConfig.luau`.
- Tela de luneta: `src/client/Weapon/ScopeOverlay.luau`, valores em `CombatHudConfig.Scope`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no guarda-mão.
- [ ] Mirando: a arma vai ao centro pela ocular e dá lugar à luneta.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
