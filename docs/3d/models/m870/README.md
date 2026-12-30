# M870

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 14 |
| Comprimento (Z) | 3,03 studs, de -2,00 (boca) a 1,03 (soleira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro só em X, positivo sobe a ponta da frente. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro X | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,24 · 0,3 · 0,74 | 0 · 0,11 · -0,14 | 0° | Metal |
| Grip | 0,2 · 0,4 · 0,22 | 0 · -0,13 · 0,14 | -20° | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,24 | 0 · -0,12 · -0,07 | 0° | Metal |
| StockNeck | 0,18 · 0,18 · 0,36 | 0 · 0,07 · 0,4 | 8° | Metal escuro |
| Stock | 0,2 · 0,3 · 0,44 | 0 · 0 · 0,76 | 0° | Metal escuro |
| ButtPad | 0,22 · 0,32 · 0,06 | 0 · 0 · 1 | 0° | Metal |
| Barrel | 0,12 · 0,12 · 1,5 | 0 · 0,17 · -1,25 | 0° | Metal |
| MagazineTube | 0,1 · 0,1 · 1,16 | 0 · 0,04 · -1,09 | 0° | Metal escuro |
| BarrelClamp | 0,14 · 0,24 · 0,08 | 0 · 0,105 · -1,63 | 0° | Metal escuro |
| Pump | 0,24 · 0,2 · 0,44 | 0 · 0,03 · -1 | 0° | Metal escuro |
| FrontSight | 0,05 · 0,19 · 0,06 | 0 · 0,305 · -1,9 | 0° | Metal escuro |
| RearSightBase | 0,18 · 0,06 · 0,1 | 0 · 0,29 · 0,1 | 0° | Metal |
| RearSightLeft | 0,05 · 0,08 · 0,08 | -0,06 · 0,36 · 0,1 | 0° | Metal escuro |
| RearSightRight | 0,05 · 0,08 · 0,08 | 0,06 · 0,36 · 0,1 | 0° | Metal escuro |

O que dá a identidade: cano longo sobre o tubo do carregador, bomba grossa e nenhum carregador sob a arma. Os topos da massa e da alça ficam na mesma altura (Y 0,40), que é a linha de mira.

## Bomba

Depois de cada tiro, a peça `Pump` e o braço esquerdo recuam e voltam (`Pump` na tabela `M870` do `ViewModelConfig`). Só na 1ª pessoa.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/M870ModelModule.luau` (cores e formato em `WeaponPartModule.luau`).
- Posição na tela, braços, mira, bomba e animações: tabela `M870` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e na bomba, nada cobrindo a mira.
- [ ] Bomba recua e volta depois do tiro, sem atravessar o receptor nem a tela.
- [ ] Mirando: massa no centro, entre os postes da alça.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
