# Minigun

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15 |
| Comprimento (Z) | 2,6 studs, de -2,05 (boca) a 0,55 (placa traseira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,34 · 0,36 · 0,7 | 0 · 0,12 · -0,2 | - | Metal |
| BarrelHousing | 0,42 · 0,42 · 0,3 | 0 · 0,12 · -0,68 | - | Metal escuro |
| Motor | 0,28 · 0,3 · 0,36 | 0 · 0,12 · 0,32 | - | Metal escuro |
| BackPlate | 0,32 · 0,36 · 0,07 | 0 · 0,12 · 0,515 | - | Metal |
| Grip | 0,18 · 0,42 · 0,2 | 0 · -0,22 · 0,17 | X -20° | Metal escuro |
| AmmoBox | 0,36 · 0,42 · 0,46 | 0 · -0,26 · -0,36 | - | Metal escuro |
| CarryHandlePost | 0,1 · 0,22 · 0,14 | 0 · 0,39 · -0,42 | - | Metal |
| CarryHandle | 0,12 · 0,1 · 0,62 | 0 · 0,53 · -0,24 | - | Metal escuro |
| Barrel1 | 0,1 · 0,1 · 1,25 | 0 · 0,26 · -1,425 | - | Metal |
| Barrel2 | 0,1 · 0,1 · 1,25 | 0,121 · 0,19 · -1,425 | - | Metal escuro |
| Barrel3 | 0,1 · 0,1 · 1,25 | 0,121 · 0,05 · -1,425 | - | Metal |
| Barrel4 | 0,1 · 0,1 · 1,25 | 0 · -0,02 · -1,425 | - | Metal escuro |
| Barrel5 | 0,1 · 0,1 · 1,25 | -0,121 · 0,05 · -1,425 | - | Metal |
| Barrel6 | 0,1 · 0,1 · 1,25 | -0,121 · 0,19 · -1,425 | - | Metal escuro |
| BarrelClamp | 0,36 · 0,36 · 0,09 | 0 · 0,12 · -1,8 | - | Metal escuro |

Os seis canos ficam em volta do eixo `0 · 0,12` (paralelo ao Z), a 0,14 dele e a 60° um do outro, em tons alternados para o giro aparecer. Eles e a `BarrelClamp` giram juntos (`SpinningPartNames`); as demais peças não se mexem. Na arma vista pelos outros, os outros canos e a `BarrelClamp` ficam presos à `Barrel1` (`AttachedTo`), e só ela é girada, em volta do mesmo eixo.

## Mira

Não tem alça nem massa, como a arma real. Mirar é só um zoom leve (`IsHipAim`, campo de visão 60): a arma fica onde está, e os tracinhos continuam na tela.

O que dá a identidade: canos em feixe, caixa de munição embaixo e a alça de transporte alta em cima.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/MinigunModelModule.luau`.
- Posição na tela, braços, mira e animações: tabela `MINIGUN` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no apoio da frente.
- [ ] Zoom: a arma fica parada, os tracinhos continuam e os canos giram, em 667x375 e em tela grande.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
