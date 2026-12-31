# FAMAS

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15, mais 11 de mira que só existem na 1ª pessoa |
| Comprimento (Z) | 2,3 studs, de -1,13 (boca) a 1,17 (soleira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,22 · 0,18 · 1 | 0 · 0,12 · -0,25 | - | Metal |
| Handguard | 0,2 · 0,09 · 0,62 | 0 · 0 · -0,42 | - | Metal escuro |
| Stock | 0,21 · 0,26 · 0,62 | 0 · 0,1 · 0,55 | - | Metal |
| StockButt | 0,24 · 0,38 · 0,28 | 0 · 0,07 · 0,99 | - | Metal |
| ButtPad | 0,22 · 0,36 · 0,05 | 0 · 0,07 · 1,145 | - | Metal escuro |
| Magazine | 0,15 · 0,44 · 0,24 | 0 · -0,2 · 0,52 | X 3° | Metal escuro |
| Grip | 0,2 · 0,4 · 0,2 | 0 · -0,15 · 0,12 | X -15° | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,28 | 0 · -0,11 · -0,08 | - | Metal escuro |
| HandleRear | 0,13 · 0,26 · 0,13 | 0 · 0,29 · 0,19 | - | Metal |
| HandleFront | 0,13 · 0,26 · 0,13 | 0 · 0,29 · -0,68 | - | Metal |
| HandleTop | 0,14 · 0,08 · 1 | 0 · 0,42 · -0,245 | - | Metal |
| Barrel | 0,1 · 0,1 · 0,3 | 0 · 0,12 · -0,88 | - | Metal escuro |
| Muzzle | 0,14 · 0,14 · 0,14 | 0 · 0,12 · -1,06 | - | Metal |
| RearSightBase | 0,1 · 0,06 · 0,1 | 0 · 0,49 · 0,2 | - | Metal escuro |
| FrontSightBase | 0,13 · 0,04 · 0,1 | 0 · 0,48 · -0,66 | - | Metal escuro |

### Só na 1ª pessoa

Ficam fora da arma vista pelos outros e da que cai no chão, para o limite de 15 peças.

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| FrontSight | 0,018 · 0,08 · 0,04 | 0 · 0,54 · -0,66 | - | Metal escuro |
| FrontSightEarLeft | 0,02 · 0,11 · 0,06 | -0,05 · 0,555 · -0,66 | - | Metal escuro |
| FrontSightEarRight | 0,02 · 0,11 · 0,06 | 0,05 · 0,555 · -0,66 | - | Metal escuro |

Mais o aro da alça: 8 segmentos (`RearSightLeft`, `RearSightRight` e `RearSightRing0` a `7`, sem o 2 e o 6), em volta de 0 · 0,58 · 0,2, raios 0,05 e 0,068, 0,04 de profundidade, Metal escuro.

## Mira

A linha de mira fica em `Y = 0,58`, acima da alça de transporte (topo em 0,46): o centro do aro e a ponta da massa (`FrontSight`), entre duas abas, com o olho a 0,62 stud do aro. Na arma real a massa e a abertura ficam dentro da alça; aqui elas sobem um pouco, para ela não tapar o alvo.

O que dá a identidade: carregador atrás do punho, alça de transporte alta e comprida e coronha cheia.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/FamasModelModule.luau`.
- Aro, massa e abas: `src/shared/Modules/IronSightModule.luau`.
- Posição na tela, braços, mira e animações: tabela `FAMAS` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no apoio da frente.
- [ ] Mirando: a ponta da massa no centro do aro, com a alça de transporte abaixo do alvo, em 667x375 e em tela grande.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
