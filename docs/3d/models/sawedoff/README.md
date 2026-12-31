# Escopeta de cano serrado

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15 |
| Comprimento (Z) | 1,5 stud, de -1,1 (boca) a 0,4 (traseira) |
| Cores | Madeira `#56483F` (86, 72, 63), Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente. A peça `Grip` vira o `Handle` da Tool. A ponta do cano fica em 0 · 0,15 · -1,1.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| BarrelLeft | 0,15 · 0,16 · 0,98 | -0,077 · 0,15 · -0,61 | - | Metal |
| BarrelRight | 0,15 · 0,16 · 0,98 | 0,077 · 0,15 · -0,61 | - | Metal |
| BarrelRib | 0,05 · 0,04 · 0,96 | 0 · 0,225 · -0,61 | - | Metal escuro |
| Forend | 0,27 · 0,13 · 0,46 | 0 · 0,025 · -0,5 | - | Madeira |
| Receiver | 0,26 · 0,26 · 0,36 | 0 · 0,1 · -0,02 | - | Metal escuro |
| Grip | 0,18 · 0,36 · 0,24 | 0 · -0,1 · 0,18 | X -32° | Madeira |
| GripButt | 0,19 · 0,24 · 0,23 | 0 · -0,31 · 0,27 | X -10° | Madeira |
| HammerLeft | 0,05 · 0,14 · 0,06 | -0,08 · 0,22 · 0,15 | X 30° | Metal escuro |
| HammerRight | 0,05 · 0,14 · 0,06 | 0,08 · 0,22 · 0,15 | X 30° | Metal escuro |
| Trigger | 0,05 · 0,12 · 0,05 | 0 · -0,08 · -0,04 | - | Metal |
| TriggerGuard | 0,07 · 0,04 · 0,28 | 0 · -0,15 · -0,03 | - | Metal |
| TriggerGuardFront | 0,07 · 0,13 · 0,04 | 0 · -0,09 · -0,17 | - | Metal |
| FrontSight | 0,045 · 0,13 · 0,05 | 0 · 0,305 · -1,05 | - | Metal escuro |
| RearSightLeft | 0,045 · 0,15 · 0,06 | -0,06 · 0,295 · 0 | - | Metal escuro |
| RearSightRight | 0,045 · 0,15 · 0,06 | 0,06 · 0,295 · 0 | - | Metal escuro |

O que dá a identidade: dois canos curtos e grossos lado a lado, dois cães, guarda-mão e punho curvo de madeira, sem coronha. Os topos da massa e da alça ficam na mesma altura (Y 0,37), que é a linha de mira.

## Canos

Na recarga, os dois canos, a `BarrelRib`, o `Forend` e a massa dobram 35 graus para baixo em volta de Z -0,17 (embaixo da caixa), com a mão esquerda no guarda-mão, e começam a fechar 0,4 s antes do fim (`Hinge` da tabela `SAWED_OFF`). Só na 1ª pessoa. Não há peça que recue no tiro.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/SawedOffModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira, peças móveis e animações: tabela `SAWED_OFF` em `src/shared/ViewModelConfig.luau`.
- Movimento: `src/client/ViewModel/ViewModelHinge.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no guarda-mão, nada cobrindo a mira.
- [ ] Mirando: massa no centro, entre os postes da alça, em 667x375 e em tela grande.
- [ ] Canos dobram na recarga, com a mão esquerda junto, e fecham antes do fim dela ou no cancelamento.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem atravessar o corpo.
- [ ] Miniatura no loadout e na barra de itens.
