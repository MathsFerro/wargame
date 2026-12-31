# VSS

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15 |
| Comprimento (Z) | 2,55 studs, de -1,545 (boca) a 1,01 (soleira) |
| Cores | Madeira `#56483F` (86, 72, 63), Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,2 · 0,26 · 0,6 | 0 · 0,11 · -0,1 | - | Metal |
| Handguard | 0,22 · 0,21 · 0,3 | 0 · 0,12 · -0,53 | - | Metal escuro |
| Magazine | 0,15 · 0,28 · 0,24 | 0 · -0,12 · -0,28 | X 8° | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,22 | 0 · -0,1 · -0,03 | - | Metal escuro |
| Grip | 0,18 · 0,4 · 0,17 | 0 · -0,08 · 0,2 | X -12° | Madeira |
| StockTop | 0,17 · 0,12 · 0,74 | 0 · 0,06 · 0,58 | X 4° | Madeira |
| StockBottom | 0,17 · 0,1 · 0,72 | 0 · -0,26 · 0,6 | - | Madeira |
| StockButt | 0,18 · 0,42 · 0,13 | 0 · -0,1 · 0,945 | - | Madeira |
| ScopeMount | 0,08 · 0,14 · 0,3 | 0 · 0,29 · -0,12 | - | Metal escuro |
| ScopeTube | 0,13 · 0,13 · 0,5 | 0 · 0,4 · -0,13 | - | Metal |
| ScopeObjective | 0,17 · 0,17 · 0,2 | 0 · 0,4 · -0,45 | - | Metal escuro |
| ScopeEyepiece | 0,17 · 0,17 · 0,26 | 0 · 0,4 · 0,24 | - | Metal escuro |
| Suppressor1 | 0,11 · 0,19 · 0,9 | 0 · 0,14 · -1,095 | - | Metal |
| Suppressor2 | 0,11 · 0,19 · 0,9 | 0 · 0,14 · -1,095 | Z 60° | Metal |
| Suppressor3 | 0,11 · 0,19 · 0,9 | 0 · 0,14 · -1,095 | Z 120° | Metal |

O silenciador é um prisma de 6 lados (`createPrism`), com 3 blocos cruzados e 0,095 do centro até cada face.

## Mira

A ocular (`ScopeEyepiece`, em `Y = 0,4`) é o ponto de alinhamento. Completada a mira, a arma sai da tela e entra a luneta, com campo de visão 30, sem zoom ajustável.

O retículo segue o PSO-1: a seta central vermelha tem a ponta no centro exato da tela; embaixo dela ficam três setas pretas, só de enfeite, e, nos lados, a escala com tracinhos. O telêmetro, embaixo à esquerda, é simplificado, sem números.

O que dá a identidade: silenciador grosso no cano inteiro, luneta pequena e coronha de madeira vazada.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/VssModelModule.luau`.
- Desenho do retículo: `src/client/Weapon/Pso1Reticle.luau`, com as medidas em `Scope.Pso1` de `src/shared/CombatHudConfig.luau`.
- Posição na tela, braços, mira e animações: tabela `VSS` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no apoio da frente.
- [ ] Mirando: a luneta com o retículo próprio e a ponta da seta vermelha no ponto atingido, em 667x375 e em tela grande.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
