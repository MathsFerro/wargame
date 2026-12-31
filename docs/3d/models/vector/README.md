# Vector

Receita do modelo. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 15 (11 da arma e 4 da janela), mais o ponto da mira, que só existe na 1ª pessoa |
| Comprimento (Z) | 1,8 stud, de -0,75 (boca) a 1,05 (soleira) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36); ponto vermelho |

## Eixos e pivô

Frente `-Z`, cima `+Y`, direita `+X`, em studs a partir da empunhadura (pivô do ViewModel). Giro só em X, positivo sobe a ponta da frente. A peça `Grip` vira o `Handle` da Tool.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro X | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,2 · 0,17 · 0,98 | 0 · 0,13 · -0,16 | 0° | Metal |
| LowerBody | 0,19 · 0,42 · 0,34 | 0 · -0,09 · -0,4 | -18° | Metal escuro |
| MagazineWell | 0,16 · 0,12 · 0,21 | 0 · -0,3 · -0,3 | 0° | Metal |
| Magazine | 0,12 · 0,36 · 0,15 | 0 · -0,38 · -0,3 | 0° | Metal escuro |
| Grip | 0,19 · 0,36 · 0,2 | 0 · -0,13 · 0,13 | -15° | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,3 | 0 · -0,14 · -0,08 | 0° | Metal |
| Barrel | 0,1 · 0,1 · 0,13 | 0 · 0,1 · -0,685 | 0° | Metal escuro |
| StockHinge | 0,16 · 0,15 · 0,12 | 0 · 0,125 · 0,37 | 0° | Metal escuro |
| StockTube | 0,1 · 0,08 · 0,6 | 0 · 0,12 · 0,71 | 0° | Metal |
| StockStrut | 0,09 · 0,07 · 0,6 | 0 · -0,01 · 0,72 | 18° | Metal |
| ButtPad | 0,14 · 0,32 · 0,06 | 0 · 0 · 1,02 | 0° | Metal escuro |
| OpticBase | 0,17 · 0,05 · 0,2 | 0 · 0,235 · -0,12 | 0° | Metal escuro |
| OpticLeft | 0,016 · 0,14 · 0,07 | -0,07 · 0,32 · -0,12 | 0° | Metal escuro |
| OpticRight | 0,016 · 0,14 · 0,07 | 0,07 · 0,32 · -0,12 | 0° | Metal escuro |
| OpticTop | 0,16 · 0,014 · 0,07 | 0 · 0,387 · -0,12 | 0° | Metal escuro |

### Só na 1ª pessoa

`ReticleDot`, o ponto em Neon vermelho de 0,01 stud, criado por `HolographicSightModule.addDot` em 0 · 0,32 · -0,12. Fica fora da arma vista pelos outros e da que cai no chão.

## Mira

A linha de mira fica em `Y = 0,32`, no centro do vão da janela (0,124 de largura por 0,12 de altura): o `ReticleDot` vai para o centro da tela, com o olho a 1 stud. Só o ponto, sem anel.

O que dá a identidade: caixa inferior alta e inclinada, carregador reto à frente do gatilho, cano quase sem sobra, coronha fina e vazada e a janela pequena, apoiada direto no topo da caixa.

## Onde fica no código

- Peças e ponta do cano: `src/shared/Modules/VectorModelModule.luau`.
- Ponto da mira: `src/shared/Modules/HolographicSightModule.luau`.
- Posição na tela, braços, mira e animações: tabela `VECTOR` em `src/shared/ViewModelConfig.luau`.

## Como conferir no Studio

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e na caixa inferior, sem esconder o carregador.
- [ ] Mirando: o ponto no centro da janela, legível sobre grama, terra e céu, em 667x375 e em tela grande.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, sem atravessar o corpo e sem o ponto vermelho.
- [ ] Miniatura no loadout, na barra de itens e no prompt da arma no chão.
