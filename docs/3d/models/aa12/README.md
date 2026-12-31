# AA-12

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 14, mais 3 de mira que só existem na 1ª pessoa |
| Comprimento (Z) | 2,6 studs, de -1,65 (boca) a 0,95 (soleira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,26 · 0,29 · 1,3 | 0 · 0,155 · -0,5 | - | Metal |
| Handguard | 0,28 · 0,15 · 0,52 | 0 · 0,15 · -0,78 | - | Metal escuro |
| Stock | 0,24 · 0,24 · 0,76 | 0 · 0,175 · 0,52 | - | Metal |
| StockBelly | 0,22 · 0,17 · 0,6 | 0 · 0,02 · 0,62 | X 12° | Metal |
| ButtPad | 0,25 · 0,4 · 0,07 | 0 · 0,1 · 0,915 | - | Metal escuro |
| Grip | 0,2 · 0,42 · 0,22 | 0 · -0,17 · 0,15 | X -20° | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,3 | 0 · -0,12 · -0,02 | - | Metal escuro |
| Magazine | 0,22 · 0,52 · 0,3 | 0 · -0,2 · -0,32 | X 2° | Metal escuro |
| MagazineBase | 0,24 · 0,06 · 0,32 | 0 · -0,48 · -0,33 | X 2° | Metal |
| Barrel | 0,12 · 0,12 · 0,55 | 0 · 0,17 · -1,375 | - | Metal |
| RearSightBase | 0,18 · 0,14 · 0,1 | 0 · 0,36 · 0,1 | - | Metal escuro |
| RearSightLeft | 0,036 · 0,1 · 0,08 | -0,066 · 0,47 · 0,1 | - | Metal escuro |
| RearSightRight | 0,036 · 0,1 · 0,08 | 0,066 · 0,47 · 0,1 | - | Metal escuro |
| FrontSightBase | 0,14 · 0,14 · 0,1 | 0 · 0,36 · -1,08 | - | Metal escuro |

### Só na 1ª pessoa

Ficam fora da arma vista pelos outros e da que cai no chão, para o limite de 15 peças.

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| FrontSight | 0,028 · 0,09 · 0,04 | 0 · 0,475 · -1,08 | - | Metal escuro |
| FrontSightEarLeft | 0,02 · 0,125 · 0,06 | -0,06 · 0,492 · -1,08 | - | Metal escuro |
| FrontSightEarRight | 0,02 · 0,125 · 0,06 | 0,06 · 0,492 · -1,08 | - | Metal escuro |

## Mira

A linha de mira fica em `Y = 0,52`: a ponta da massa (`FrontSight`) e o topo dos dois postes da alça (`RearSightLeft` e `RearSightRight`), com o olho a 1 stud da alça. As duas ficam em torres altas, como na arma real. As medidas não têm fonte confiável.

O que dá a identidade: caixa reta que segue até a soleira, carregador grande com a base destacada, cano grosso e curto e as torres das miras.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/Aa12ModelModule.luau`.
- Massa e abas: `src/shared/Modules/IronSightModule.luau`.
- Posição na tela, braços, mira e animações: tabela `AA12` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no apoio da frente.
- [ ] Mirando: a ponta da massa entre os dois postes da alça e no centro da tela, em 667x375 e em tela grande.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
