# P90

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15, mais 13 de mira que só existem na 1ª pessoa |
| Comprimento (Z) | 1,75 stud, de -0,625 (boca) a 1,125 (soleira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36); retículo vermelho |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro em X, positivo sobe a ponta da frente; giro em Z, positivo tomba o topo para a esquerda. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro | Cor |
| --- | --- | --- | --- | --- |
| Frame | 0,2 · 0,17 · 1 | 0 · 0,095 · 0,05 | - | Metal |
| Magazine | 0,16 · 0,09 · 1 | 0 · 0,22 · 0,07 | - | Metal escuro |
| Stock | 0,22 · 0,42 · 0,56 | 0 · 0,03 · 0,8 | - | Metal |
| ButtPad | 0,23 · 0,44 · 0,05 | 0 · 0,03 · 1,1 | - | Metal escuro |
| Grip | 0,19 · 0,3 · 0,19 | 0 · -0,1 · 0,1 | X -10° | Metal escuro |
| GripBridge | 0,18 · 0,09 · 0,5 | 0 · -0,21 · 0,34 | X -8° | Metal |
| ForeGrip | 0,19 · 0,24 · 0,14 | 0 · -0,08 · -0,32 | X 12° | Metal |
| ForeGripBase | 0,18 · 0,08 · 0,3 | 0 · -0,22 · -0,18 | - | Metal |
| Barrel | 0,1 · 0,1 · 0,22 | 0 · 0,1 · -0,515 | - | Metal escuro |
| OpticLegRear | 0,21 · 0,26 · 0,09 | 0 · 0,21 · 0,02 | X -24° | Metal |
| OpticLegFront | 0,21 · 0,28 · 0,12 | 0 · 0,2 · -0,42 | - | Metal |
| OpticBase | 0,21 · 0,05 · 0,42 | 0 · 0,335 · -0,25 | - | Metal escuro |
| OpticLeft | 0,018 · 0,14 · 0,12 | -0,095 · 0,43 · -0,24 | - | Metal escuro |
| OpticRight | 0,018 · 0,14 · 0,12 | 0,095 · 0,43 · -0,24 | - | Metal escuro |
| OpticTop | 0,208 · 0,018 · 0,12 | 0 · 0,505 · -0,24 | - | Metal escuro |

### Só na 1ª pessoa

Ficam fora da arma vista pelos outros e da que cai no chão, para o limite de 15 peças.

Mais o retículo: `ReticleDot` e o anel de 12 segmentos (`Reticle1` a `12`), em Neon vermelho, criados por `HolographicSightModule.addReticle` em 0 · 0,43 · -0,24, na escala 0,7.

## Mira

A linha de mira fica em `Y = 0,43`, no centro da janela: o `ReticleDot` vai para o centro da tela, com o olho a 0,8 stud. O carregador e a base da mira ficam abaixo dela. O desenho do retículo real não tem fonte confiável: foi reaproveitado o da mira holográfica da AK47.

O que dá a identidade: corpo curto com a coronha cheia, carregador deitado em cima da caixa, os dois apoios de mão vazados e a janela baixa da mira.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/P90ModelModule.luau`.
- Retículo: `src/shared/Modules/HolographicSightModule.luau`.
- Posição na tela, braços, mira e animações: tabela `P90` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no apoio da frente.
- [ ] Mirando: o ponto vermelho no centro da janela, sem o carregador tapar o alvo, em 667x375 e em tela grande.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
