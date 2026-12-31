# Glock 18

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 11 |
| Comprimento (Z) | 1,05 stud, de -0,75 (boca) a 0,3 (traseira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente. A peça `Grip` vira o `Handle` da Tool. A ponta do cano fica em 0 · 0,16 · -0,75.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Slide | 0,24 · 0,22 · 1 | 0 · 0,16 · -0,2 | - | Metal |
| Barrel | 0,1 · 0,1 · 0,4 | 0 · 0,16 · -0,55 | - | Metal escuro |
| Frame | 0,22 · 0,12 · 0,88 | 0 · 0 · -0,23 | - | Metal escuro |
| Grip | 0,21 · 0,5 · 0,28 | 0 · -0,25 · 0,12 | X -10° | Metal escuro |
| Magazine | 0,15 · 0,3 · 0,2 | 0 · -0,62 · 0,18 | X -10° | Metal |
| Trigger | 0,05 · 0,13 · 0,05 | 0 · -0,11 · -0,1 | - | Metal |
| TriggerGuard | 0,07 · 0,04 · 0,28 | 0 · -0,2 · -0,13 | - | Metal escuro |
| TriggerGuardFront | 0,07 · 0,17 · 0,04 | 0 · -0,135 · -0,28 | - | Metal escuro |
| FrontSight | 0,045 · 0,08 · 0,06 | 0 · 0,305 · -0,64 | - | Metal escuro |
| RearSightLeft | 0,05 · 0,08 · 0,06 | -0,065 · 0,305 · 0,24 | - | Metal escuro |
| RearSightRight | 0,05 · 0,08 · 0,06 | 0,065 · 0,305 · 0,24 | - | Metal escuro |

O que dá a identidade: ferrolho retangular reto, sem cão, e carregador estendido que sobra abaixo do punho. Os topos da massa e da alça ficam na mesma altura (Y 0,345), que é a linha de mira.

## Ferrolho

A cada tiro, `Slide` e as três miras recuam 0,14 stud e voltam em 0,08 s, antes do tiro seguinte (0,1 s), pelo `Pump` da tabela `GLOCK18`. O `Barrel`, por dentro, fica parado e aparece na boca. Só na 1ª pessoa.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/Glock18ModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira, peças móveis e animações: tabela `GLOCK18` em `src/shared/ViewModelConfig.luau`.
- Movimento: `src/client/ViewModel/ViewModelPump.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, as duas mãos no punho, nada cobrindo a mira.
- [ ] Mirando: massa no centro, entre os postes da alça, em 667x375 e em tela grande.
- [ ] Ferrolho recua e volta a cada tiro da rajada, sem travar atrás.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem atravessar o corpo.
- [ ] Miniatura no loadout e na barra de itens.
