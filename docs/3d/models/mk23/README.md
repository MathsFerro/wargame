# MK23

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15 |
| Comprimento (Z) | 1,7 stud, de -1,36 (boca) a 0,34 (traseira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool. A ponta do cano fica em 0 · 0,17 · -1,36.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Slide | 0,26 · 0,28 · 0,94 | 0 · 0,17 · -0,13 | - | Metal |
| Barrel | 0,12 · 0,12 · 0,4 | 0 · 0,17 · -0,55 | - | Metal |
| Frame | 0,24 · 0,13 · 0,84 | 0 · -0,02 · -0,17 | - | Metal escuro |
| Grip | 0,23 · 0,54 · 0,3 | 0 · -0,28 · 0,13 | X -10° | Metal escuro |
| MagazineBase | 0,21 · 0,06 · 0,28 | 0 · -0,575 · 0,18 | X -10° | Metal |
| Trigger | 0,05 · 0,13 · 0,05 | 0 · -0,14 · -0,11 | - | Metal |
| TriggerGuard | 0,08 · 0,04 · 0,3 | 0 · -0,23 · -0,14 | - | Metal escuro |
| TriggerGuardFront | 0,08 · 0,18 · 0,04 | 0 · -0,16 · -0,3 | - | Metal escuro |
| FrontSight | 0,05 · 0,16 · 0,06 | 0 · 0,37 · -0,53 | - | Metal escuro |
| RearSightLeft | 0,05 · 0,16 · 0,07 | -0,065 · 0,37 · 0,27 | - | Metal escuro |
| RearSightRight | 0,05 · 0,16 · 0,07 | 0,065 · 0,37 · 0,27 | - | Metal escuro |
| Suppressor1 | 0,12 · 0,29 · 0,74 | 0 · 0,17 · -0,99 | - | Metal escuro |
| Suppressor2 | 0,12 · 0,29 · 0,74 | 0 · 0,17 · -0,99 | Z 45° | Metal escuro |
| Suppressor3 | 0,12 · 0,29 · 0,74 | 0 · 0,17 · -0,99 | Z 90° | Metal escuro |
| Suppressor4 | 0,12 · 0,29 · 0,74 | 0 · 0,17 · -0,99 | Z 135° | Metal escuro |

O que dá a identidade: silenciador octogonal grosso, quase metade da arma, ferrolho alto e miras altas, que passam por cima do silenciador. Os topos da massa e da alça ficam na mesma altura (Y 0,45), que é a linha de mira.

## Ferrolho

A cada tiro, `Slide` e as três miras recuam 0,15 stud e voltam em 0,12 s, pelo `Pump` da tabela `MK23`. O silenciador não se move. Só na 1ª pessoa.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/Mk23ModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira, peças móveis e animações: tabela `MK23` em `src/shared/ViewModelConfig.luau`.
- Movimento: `src/client/ViewModel/ViewModelPump.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, as duas mãos no punho, nada cobrindo a mira.
- [ ] Mirando: massa no centro, entre os postes da alça, em 667x375 e em tela grande.
- [ ] Ferrolho recua e volta a cada tiro, com o silenciador parado.
- [ ] Mirando, o silenciador fica abaixo da massa.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem atravessar o corpo.
- [ ] Miniatura no loadout e na barra de itens.
