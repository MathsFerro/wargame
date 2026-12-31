# Mauser C96

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15 |
| Comprimento (Z) | 1,3 stud, de -0,95 (boca) a 0,35 (traseira) |
| Cores | Madeira `#56483F` (86, 72, 63), Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente. A peça `Grip` vira o `Handle` da Tool. A ponta do cano fica em 0 · 0,2 · -0,95.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Clip | 0,07 · 0,2 · 0,16 | 0 · -0,02 · -0,3 | - | Metal |
| Barrel | 0,1 · 0,1 · 0,58 | 0 · 0,2 · -0,66 | - | Metal |
| BarrelExtension | 0,16 · 0,16 · 0,62 | 0 · 0,2 · -0,11 | - | Metal |
| Frame | 0,18 · 0,18 · 0,54 | 0 · 0,05 · -0,02 | - | Metal escuro |
| MagazineBox | 0,17 · 0,36 · 0,24 | 0 · -0,05 · -0,3 | - | Metal escuro |
| Bolt | 0,1 · 0,09 · 0,34 | 0 · 0,215 · 0,11 | - | Metal escuro |
| Hammer | 0,07 · 0,13 · 0,06 | 0 · 0,12 · 0,27 | X 20° | Metal escuro |
| Grip | 0,16 · 0,44 · 0,19 | 0 · -0,23 · 0,15 | X -14° | Madeira |
| GripButt | 0,2 · 0,13 · 0,25 | 0 · -0,45 · 0,21 | X -14° | Madeira |
| Trigger | 0,05 · 0,11 · 0,05 | 0 · -0,08 · -0,05 | - | Metal |
| TriggerGuard | 0,07 · 0,04 · 0,24 | 0 · -0,15 · -0,08 | - | Metal escuro |
| RearSightBase | 0,14 · 0,05 · 0,08 | 0 · 0,295 · 0,06 | - | Metal |
| FrontSight | 0,045 · 0,14 · 0,06 | 0 · 0,3 · -0,9 | - | Metal escuro |
| RearSightLeft | 0,045 · 0,08 · 0,06 | -0,06 · 0,33 · 0,06 | - | Metal escuro |
| RearSightRight | 0,045 · 0,08 · 0,06 | 0,06 · 0,33 · 0,06 | - | Metal escuro |

O que dá a identidade: cano fino e comprido, carregador fixo em caixa à frente do gatilho e cabo de madeira de "vassoura", fino em cima e largo embaixo. Os topos da massa e da alça ficam na mesma altura (Y 0,37), que é a linha de mira.

## Ferrolho e clipe

Só na 1ª pessoa:

- **Tiro:** a peça `Bolt` recua 0,16 stud e volta em 0,12 s (`Pump` da tabela `MAUSER_C96`), por baixo da alça.
- **Recarga:** o `Clip` é `IsViewModelOnly` (não vai para a Tool) e fica escondido dentro da `MagazineBox`. A mão esquerda sai da tela, volta com ele 0,55 stud acima da caixa, empurra para baixo e o solta lá dentro (`Clip` da mesma tabela). No cancelamento, ele volta para dentro na hora.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/MauserC96ModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira, peças móveis e animações: tabela `MAUSER_C96` em `src/shared/ViewModelConfig.luau`.
- Movimento: `src/client/ViewModel/ViewModelPump.luau` (ferrolho) e `src/client/ViewModel/ViewModelClip.luau` (clipe).

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, as duas mãos no punho, nada cobrindo a mira.
- [ ] Mirando: massa no centro, entre os postes da alça, em 667x375 e em tela grande.
- [ ] Ferrolho recua e volta a cada tiro.
- [ ] Recarga: o clipe entra por cima com a mão esquerda; cancelando com a corrida, ele não fica solto na tela.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem atravessar o corpo.
- [ ] Miniatura no loadout e na barra de itens.
