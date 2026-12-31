# Revólver .357

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15 |
| Comprimento (Z) | 1,3 stud, de -0,9 (boca) a 0,4 (traseira) |
| Cores | Madeira `#56483F` (86, 72, 63), Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool. A ponta do cano fica em 0 · 0,24 · -0,9.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Barrel | 0,15 · 0,31 · 0,62 | 0 · 0,19 · -0,59 | - | Metal |
| TopStrap | 0,13 · 0,06 · 0,4 | 0 · 0,315 · -0,11 | - | Metal |
| FrameRear | 0,18 · 0,36 · 0,2 | 0 · 0,155 · 0,14 | - | Metal |
| FrameLower | 0,14 · 0,12 · 0,52 | 0 · -0,03 · -0,12 | - | Metal |
| Grip | 0,17 · 0,34 · 0,24 | 0 · -0,12 · 0,19 | X -22° | Madeira |
| GripButt | 0,19 · 0,26 · 0,25 | 0 · -0,35 · 0,265 | X -6° | Madeira |
| Hammer | 0,06 · 0,16 · 0,06 | 0 · 0,26 · 0,27 | X 30° | Metal escuro |
| Trigger | 0,05 · 0,12 · 0,05 | 0 · -0,14 · -0,06 | - | Metal escuro |
| TriggerGuard | 0,07 · 0,04 · 0,3 | 0 · -0,2 · -0,08 | - | Metal |
| FrontSight | 0,05 · 0,1 · 0,12 | 0 · 0,38 · -0,8 | - | Metal escuro |
| RearSightLeft | 0,05 · 0,1 · 0,07 | -0,06 · 0,38 · 0,17 | - | Metal escuro |
| RearSightRight | 0,05 · 0,1 · 0,07 | 0,06 · 0,38 · 0,17 | - | Metal escuro |
| Cylinder1 | 0,179 · 0,31 · 0,3 | 0 · 0,15 · -0,11 | - | Metal escuro |
| Cylinder2 | 0,179 · 0,31 · 0,3 | 0 · 0,15 · -0,11 | Z 60° | Metal escuro |
| Cylinder3 | 0,179 · 0,31 · 0,3 | 0 · 0,15 · -0,11 | Z 120° | Metal escuro |

O que dá a identidade: cano longo e grosso, tambor de 6 lados mais largo que a armação, cão aparente e punho curvo de madeira. Os topos da massa e da alça ficam na mesma altura (Y 0,43), que é a linha de mira.

## Tambor

Três blocos cruzados formam o tambor de 6 lados. Na 1ª pessoa, pelo `Hinge` da tabela `REVOLVER`:

- **Tiro:** gira 60 graus em 0,15 s em volta do próprio eixo (Y 0,15). Uma face inteira: voltar a zero não aparece.
- **Recarga:** abre 105 graus para a esquerda em volta de X -0,09 e Y -0,04 e fica aberto até a recarga terminar ou ser interrompida. Aberto, sai inteiro da armação.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/RevolverModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira, peças móveis e animações: tabela `REVOLVER` em `src/shared/ViewModelConfig.luau`.
- Movimento: `src/client/ViewModel/ViewModelHinge.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, as duas mãos no punho, nada cobrindo a mira.
- [ ] Mirando: massa no centro, entre os postes da alça, em 667x375 e em tela grande.
- [ ] Tambor gira a cada tiro, abre na recarga, fica aberto entre as balas e fecha no fim e na interrupção.
- [ ] Um solavanco por bala na recarga.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem atravessar o corpo.
- [ ] Miniatura no loadout e na barra de itens.
