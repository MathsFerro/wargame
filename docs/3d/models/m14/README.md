# M14

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 13, mais 11 de mira que só existem na 1ª pessoa |
| Comprimento (Z) | 3,05 studs, de -2,07 (boca) a 0,98 (soleira) |
| Cores | Madeira `#56483F` (86, 72, 63), Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,19 · 0,16 · 0,62 | 0 · 0,19 · -0,2 | - | Metal |
| Forestock | 0,22 · 0,19 · 1,36 | 0 · 0,045 · -0,6 | - | Madeira |
| Handguard | 0,17 · 0,09 · 0,8 | 0 · 0,18 · -0,9 | - | Metal escuro |
| Grip | 0,17 · 0,24 · 0,36 | 0 · -0,045 · 0,2 | X -28° | Madeira |
| Stock | 0,18 · 0,27 · 0,66 | 0 · -0,05 · 0,62 | X 7° | Madeira |
| ButtPlate | 0,19 · 0,34 · 0,05 | 0 · -0,08 · 0,955 | - | Metal escuro |
| Magazine | 0,15 · 0,32 · 0,24 | 0 · -0,18 · -0,3 | - | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,24 | 0 · -0,1 · -0,05 | - | Metal escuro |
| Barrel | 0,1 · 0,1 · 0,9 | 0 · 0,16 · -1,5 | - | Metal |
| GasCylinder | 0,1 · 0,09 · 0,36 | 0 · 0,07 · -1,44 | - | Metal escuro |
| FlashHider | 0,13 · 0,13 · 0,22 | 0 · 0,16 · -1,96 | - | Metal escuro |
| RearSightBase | 0,17 · 0,05 · 0,13 | 0 · 0,28 · 0,03 | - | Metal |
| FrontSightBase | 0,15 · 0,08 · 0,1 | 0 · 0,24 · -1,84 | - | Metal escuro |

### Só na 1ª pessoa

Ficam fora da arma vista pelos outros e da que cai no chão, para o limite de 15 peças.

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| FrontSight | 0,026 · 0,09 · 0,04 | 0 · 0,325 · -1,84 | - | Metal escuro |
| FrontSightEarLeft | 0,02 · 0,13 · 0,06 | -0,074 · 0,343 · -1,84 | Z 14° | Metal escuro |
| FrontSightEarRight | 0,02 · 0,13 · 0,06 | 0,074 · 0,343 · -1,84 | Z -14° | Metal escuro |

Mais o aro da alça: 8 segmentos (`RearSightLeft`, `RearSightRight` e `RearSightRing0` a `7`, sem o 2 e o 6), em volta de 0 · 0,37 · 0,03, raios 0,058 e 0,078, 0,04 de profundidade, Metal escuro.

## Mira

A linha de mira fica em `Y = 0,37`: o centro do aro e a ponta da massa (`FrontSight`), com o olho a 0,62 stud do aro. As duas abas da massa abrem 14° para fora. O alinhamento usa a média do topo de `RearSightLeft` e `RearSightRight`, que cai no centro do aro.

O que dá a identidade: coronha inteiriça de madeira com o punho em curva, cano longo com quebra-chama, carregador curto e reto e o cilindro de gás debaixo do cano.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/M14ModelModule.luau`.
- Aro, massa e abas: `src/shared/Modules/IronSightModule.luau`.
- Posição na tela, braços, mira e animações: tabela `M14` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no apoio da frente.
- [ ] Mirando: a ponta da massa no centro do aro, entre as duas abas, em 667x375 e em tela grande.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
