# M1911

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 14 |
| Comprimento (Z) | 1,1 stud, de -0,76 (boca) a 0,34 (traseira) |
| Cores | Madeira `#56483F` (86, 72, 63), Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente. A peça `Grip` vira o `Handle` da Tool. A ponta do cano fica em 0 · 0,16 · -0,76.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Slide | 0,19 · 0,2 · 1,02 | 0 · 0,16 · -0,22 | - | Metal |
| Barrel | 0,11 · 0,11 · 0,4 | 0 · 0,16 · -0,56 | - | Metal escuro |
| Frame | 0,18 · 0,13 · 0,78 | 0 · 0 · -0,14 | - | Metal escuro |
| Beavertail | 0,12 · 0,04 · 0,12 | 0 · 0,02 · 0,27 | - | Metal escuro |
| Grip | 0,17 · 0,5 · 0,26 | 0 · -0,26 · 0,14 | X -12° | Metal escuro |
| GripPanelLeft | 0,04 · 0,4 · 0,2 | -0,095 · -0,26 · 0,14 | X -12° | Madeira |
| GripPanelRight | 0,04 · 0,4 · 0,2 | 0,095 · -0,26 · 0,14 | X -12° | Madeira |
| Hammer | 0,06 · 0,14 · 0,05 | 0 · 0,17 · 0,28 | X 30° | Metal escuro |
| Trigger | 0,05 · 0,12 · 0,05 | 0 · -0,11 · -0,09 | - | Metal |
| TriggerGuard | 0,07 · 0,04 · 0,26 | 0 · -0,19 · -0,11 | - | Metal escuro |
| TriggerGuardFront | 0,07 · 0,16 · 0,04 | 0 · -0,13 · -0,25 | - | Metal escuro |
| FrontSight | 0,045 · 0,08 · 0,06 | 0 · 0,295 · -0,66 | - | Metal escuro |
| RearSightLeft | 0,045 · 0,08 · 0,06 | -0,06 · 0,295 · 0,22 | - | Metal escuro |
| RearSightRight | 0,045 · 0,08 · 0,06 | 0,06 · 0,295 · 0,22 | - | Metal escuro |

O que dá a identidade: ferrolho longo e fino, placas de madeira nos dois lados do punho e cão aparente atrás. Os topos da massa e da alça ficam na mesma altura (Y 0,335), que é a linha de mira.

## Ferrolho

A cada tiro, `Slide` e as três miras recuam 0,16 stud e voltam em 0,12 s, pelo `Pump` da tabela `M1911`. O cão não se move. Só na 1ª pessoa.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/M1911ModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira, peças móveis e animações: tabela `M1911` em `src/shared/ViewModelConfig.luau`.
- Movimento: `src/client/ViewModel/ViewModelPump.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, as duas mãos no punho, nada cobrindo a mira.
- [ ] Mirando: massa no centro, entre os postes da alça, em 667x375 e em tela grande.
- [ ] Ferrolho recua e volta a cada tiro, passando por cima do cão sem chamar atenção.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem atravessar o corpo.
- [ ] Miniatura no loadout e na barra de itens.
