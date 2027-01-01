# Kar98k

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos e uma esfera), montadas por código. Sem malha e sem textura |
| Peças | 21 (acima das 15 do guia: exceção aceita pelo aro da massa) |
| Comprimento (Z) | 3,01 studs, de -2,05 (boca) a 0,96 (soleira) |
| Cores | Madeira `#56483F` (86, 72, 63), Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,22 · 0,18 · 0,56 | 0 · 0,14 · -0,12 | - | Metal |
| Forestock | 0,2 · 0,16 · 1,6 | 0 · 0,04 · -0,7 | - | Madeira |
| Grip | 0,17 · 0,3 · 0,24 | 0 · -0,05 · 0,24 | X -35° | Madeira |
| Stock | 0,18 · 0,26 · 0,6 | 0 · -0,03 · 0,66 | X 6° | Madeira |
| TriggerGuard | 0,08 · 0,05 · 0,24 | 0 · -0,09 · -0,02 | - | Metal escuro |
| Barrel | 0,1 · 0,1 · 1,66 | 0 · 0,14 · -1,21 | - | Metal |
| Bolt | 0,1 · 0,1 · 0,34 | 0 · 0,17 · 0,17 | - | Metal |
| BoltHandle | 0,14 · 0,035 · 0,035 | 0,098 · 0,101 · 0,13 | Z -35° | Metal escuro |
| BoltKnob (esfera) | 0,07 | 0,164 · 0,055 · 0,13 | Z -35° | Metal escuro |
| RearSightBase | 0,16 · 0,08 · 0,1 | 0 · 0,27 · -0,36 | - | Metal |
| RearSightLeft | 0,045 · 0,09 · 0,04 | -0,065 · 0,331 · -0,36 | Z 50° | Metal escuro |
| RearSightRight | 0,045 · 0,09 · 0,04 | 0,065 · 0,331 · -0,36 | Z -50° | Metal escuro |
| FrontSightBase | 0,079 · 0,095 · 0,04 | 0 · 0,238 · -1,93 | - | Metal escuro |
| FrontSight | 0,022 · 0,075 · 0,03 | 0 · 0,323 · -1,93 | - | Metal escuro |
| FrontSightRing1 a 7 | 0,079 · 0,02 · 0,04 | em volta de 0 · 0,36 · -1,93, raio 0,085 | Z de 45° em 45° | Metal escuro |

## Mira

A linha de mira fica em `Y = 0,36`: ponta da massa (`FrontSight`), centro do aro e topo das abas da alça. O aro é um octógono (raios 0,075 e 0,095) cujo lado de baixo é a `FrontSightBase`. As duas abas tombadas formam o V.

O que dá a identidade: coronha inteiriça de madeira até perto da boca, cano longo sem carregador aparente, alavanca do ferrolho dobrada e o aro da massa.

## Onde fica no código

- Peças, ponta do cano e eixo do ferrolho: `src/shared/Modules/Kar98kModelModule.luau`.
- Posição na tela, braços, mira, ferrolho e animações: tabela `KAR98K` em `src/shared/ViewModelConfig.luau`.
- Ciclo do ferrolho: `src/client/ViewModel/ViewModelBolt.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no guarda-mão.
- [ ] Mirando: a massa no centro do aro, alinhada ao V, em 667x375 e em tela grande.
- [ ] Ferrolho: a mão acompanha a alavanca, e a arma volta ao repouso antes do tiro seguinte.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
