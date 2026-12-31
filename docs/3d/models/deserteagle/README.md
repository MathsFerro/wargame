# Desert Eagle

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 14 |
| Comprimento (Z) | 1,31 stud, de -0,92 (boca) a 0,39 (traseira) |
| Cores | Metal claro `#7A7E82` (122, 126, 130), Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool. A ponta do cano fica em 0 · 0,18 · -0,92.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Slide | 0,3 · 0,3 · 0,52 | 0 · 0,18 · 0,09 | - | Metal claro |
| BarrelBody | 0,26 · 0,18 · 0,8 | 0 · 0,15 · -0,52 | - | Metal claro |
| BarrelTop | 0,14 · 0,24 · 0,8 | 0 · 0,18 · -0,52 | - | Metal claro |
| Frame | 0,27 · 0,14 · 1,06 | 0 · 0 · -0,3 | - | Metal |
| Grip | 0,26 · 0,54 · 0,33 | 0 · -0,27 · 0,13 | X -12° | Metal escuro |
| Hammer | 0,07 · 0,14 · 0,05 | 0 · 0,2 · 0,34 | X 25° | Metal escuro |
| Trigger | 0,05 · 0,13 · 0,05 | 0 · -0,12 · -0,13 | - | Metal escuro |
| TriggerGuard | 0,08 · 0,04 · 0,32 | 0 · -0,21 · -0,15 | - | Metal |
| TriggerGuardFront | 0,08 · 0,17 · 0,04 | 0 · -0,145 · -0,32 | - | Metal |
| FrontSight | 0,05 · 0,1 · 0,07 | 0 · 0,34 · -0,85 | - | Metal escuro |
| RearSightLeft | 0,055 · 0,08 · 0,07 | -0,07 · 0,35 · 0,28 | - | Metal escuro |
| RearSightRight | 0,055 · 0,08 · 0,07 | 0,07 · 0,35 · 0,28 | - | Metal escuro |
| BarrelChamferLeft | 0,085 · 0,05 · 0,8 | -0,082 · 0,252 · -0,52 | Z 45° | Metal claro |
| BarrelChamferRight | 0,085 · 0,05 · 0,8 | 0,082 · 0,252 · -0,52 | Z -45° | Metal claro |

O que dá a identidade: ferrolho grande atrás de um cano grosso de topo chanfrado, punho largo e o metal claro. Os topos da massa e da alça ficam na mesma altura (Y 0,39), que é a linha de mira.

## Ferrolho e recuo

O cano é fixo. A cada tiro, `Slide` e as duas peças da alça recuam 0,18 stud e voltam em 0,16 s (`Pump` da tabela `DESERT_EAGLE`), e a massa fica parada. O recuo visual é 1,5 vez o das outras armas (`RecoilImpulseScale`). Só na 1ª pessoa.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/DesertEagleModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira, peças móveis e animações: tabela `DESERT_EAGLE` em `src/shared/ViewModelConfig.luau`.
- Movimento: `src/client/ViewModel/ViewModelPump.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, as duas mãos no punho, nada cobrindo a mira.
- [ ] Mirando: massa no centro, entre os postes da alça, em 667x375 e em tela grande.
- [ ] Ferrolho recua e volta a cada tiro; o cano e a massa ficam parados.
- [ ] Recuo mais forte que o das outras, sem a arma atravessar a câmera.
- [ ] O metal claro não estoura no mapa claro nem no gráfico `Low`.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem atravessar o corpo.
- [ ] Miniatura no loadout e na barra de itens.
