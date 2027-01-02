# Guia 3D: armas e modelos

> **Substituído para os itens.** Armas, caixas, arremessáveis, pá, martelo e binóculo passaram a ser malhas low poly no padrão do [modelos-low-poly.md](modelos-low-poly.md). Este guia continua valendo só para o que ainda é montado em `Part`s (miras e construções).

Regras para criar modelos novos no estilo das referências de `docs/refs/3d/lowpoly/`. Siga este guia sem reabrir as imagens. Os modelos do jogo são próprios: nada de copiar uma arma das referências.

Os valores vêm de renders (não há modelo 3D de referência) e de propostas ainda não validadas no Studio. Trate as medidas como ponto de partida.

## Estilo

- Cor chapada por peça, sombreamento plano, **sem textura** e sem brilho.
- O desenho está na **silhueta lateral**: cada peça é um perfil extrudado, com largura quase constante.
- **Um chanfro de 1 segmento** só nas peças grandes. Nada de arredondamento suave.
- Cilindros com **8 lados**; 6 nas peças finas.
- Curvas viram segmentos retos (2 a 5).
- Proporção realista, com canos e peças compridas. Vale para qualquer modelo, inclusive ferramentas e construções.

## Paleta

No máximo 3 cores por modelo.

| Nome | Hex | RGB | Uso |
| --- | --- | --- | --- |
| Madeira | `#56483F` | 86, 72, 63 | coronha, punho, guarda-mão, cabos |
| Metal | `#373A3C` | 55, 58, 60 | corpo, cano |
| Metal escuro | `#202224` | 32, 34, 36 | carregador, soleira, miras, detalhes |
| Metal claro | `#7A7E82` | 122, 126, 130 | ferrolho e cano da Desert Eagle, no lugar do metal como cor principal |

- Visual clássico: madeira + os dois metais.
- Visual moderno: só os dois metais, alternando o tom entre peças vizinhas para o formato não sumir.

## Armas longas

Frações do comprimento total `L`, da soleira à boca.

| Bloco | Comprimento | Como construir |
| --- | --- | --- |
| Coronha | 0,20 a 0,27 | Alarga para trás, soleira com altura de ~0,11. Clássica: maciça, com um degrau no dorso. Moderna: tubo curto + base em diagonal. |
| Punho | 0,07 a 0,10 | Inclinado de 18° a 25° para trás, desce ~0,11. |
| Guarda-mato | ~0,06 | Aro reto logo à frente do punho. |
| Caixa | 0,17 a 0,27 | Bloco com um canto traseiro chanfrado, altura ~0,08, largura ~0,045. |
| Carregador | 0,08 de profundidade | Desce 0,16 (curto) a 0,23 (longo), curvando para a frente. |
| Guarda-mão ou bomba | 0,15 a 0,23 | Prisma chanfrado (madeira) ou octógono com anéis (metal). |
| Cano exposto | 0,30 a 0,56 | Diâmetro 0,02 a 0,03. Tubo paralelo opcional, do mesmo diâmetro ou menor. |
| Boca | ~0,07 | Colar um pouco mais grosso que o cano (0,03 a 0,035). |
| Mira frontal | ~0,05 | Perto da boca: lâmina baixa ou armação triangular alta (até 0,09 acima do cano). |
| Mira traseira | 0,07 a 0,10 | Bloco baixo ou trapezoidal sobre a caixa. |

Altura total / comprimento: ~0,32 com carregador aparente, ~0,15 sem ele.

**Identidade por tipo:** escolha 2 ou 3 blocos para exagerar de leve. Fuzil: carregador e mira. Espingarda: dois tubos e bomba, sem carregador. Precisão: cano longo e luneta. Submetralhadora: caixa curta, cano quase sem sobra. Pistola e outras armas curtas não têm referência: use só o estilo e a paleta.

## Escala em Roblox

| Modelo | Comprimento |
| --- | --- |
| Rifle | 2,9 studs |
| Pistola | 1,05 studs |

- Larguras laterais de 0,18 a 0,3 stud e diâmetro mínimo de 0,1 stud, para nada sumir na tela do celular.
- Outras armas: escalar a partir do rifle.

## Geometria ou cor

- **Geometria (muda a silhueta):** coronha, punho, carregador, caixa, cano, guarda-mão, miras.
- **Só cor:** soleira, janela de ejeção, braçadeiras, gatilho (em Parts).
- **Ignorar:** dentes, pinos, parafusos, furo da boca, linhas do carregador, chanfro em peça fina.

## Orçamento

| Modelo | Triângulos (alvo / teto) | Parts (máximo) |
| --- | --- | --- |
| Arma longa | 500 a 900 / 1.500 | 15 |
| Arma curta ou ferramenta | 200 a 500 / 1.500 | 15 |
| Construção grande | até 3.000 | 30 |
| Cenário repetido | até 300 | 5 |

Custo: bloco 12 triângulos; cilindro de `n` lados `4n - 4`; perfil extrudado de `k` pontos `4k - 4` (com chanfro, `8k - 4`). Remova tampas encostadas em outras peças.

## Como implementar uma arma

1. Desenhe o perfil lateral e confira se é reconhecível em silhueta preta.
2. Modele simétrico, separando só o que se mexe (carregador, gatilho, bomba).
3. **Em Parts (padrão atual):** nova entrada em `Items` de `src/shared/ViewModelConfig.luau`, com a chave igual ao `Id` do `WeaponConfig`.
   - Peça: `Name`, `Size`, `Offset` (a partir da mão), `Color`. Só blocos; cunha ou cilindro exige mudar o código. As cores da paleta estão em `src/shared/Modules/WeaponPartModule.luau`.
   - Prisma de 6 ou 8 lados (tambor, silenciador): `createPrism`, do mesmo módulo, com blocos cruzados (3 ou 4 peças).
   - Aro (alça de abertura, proteção da massa): `createRingSegment`, do mesmo módulo, com um bloco por segmento (8 lados).
   - A peça `Grip` é obrigatória (vira o `Handle` da Tool).
   - O limite de 15 peças vale para a arma vista pelos outros. O que passar disso só pode ser detalhe de mira ou de recarga, com `IsViewModelOnly = true`: existe só na 1ª pessoa, fora da Tool e da arma no chão.
   - Peças que se movem juntas na arma vista pelos outros (como os canos da Minigun): dê a elas `AttachedTo` com o `Name` de uma delas, e o código move só essa. Sem o campo, a peça fica presa ao `Handle`. A peça indicada precisa ir para a Tool (sem `IsViewModelOnly`), ou a criação da arma dá erro. O `Offset` continua a partir da mão, e a 1ª pessoa ignora o campo.
   - Miras prontas, também só da 1ª pessoa: `src/shared/Modules/IronSightModule.luau` (`addAperture`, o aro perto do olho, e `addGuardedPost`, a massa entre duas abas) e, para uma arma com a própria janela, `src/shared/Modules/HolographicSightModule.luau` (`addReticle`, anel e ponto vermelhos, e `addDot`, só o ponto). A base da mira é da arma.
   - Não comece o nome de uma peça por `SightRing`, `RedDot`, `SightTopKnob` ou `SightSideKnob`: ela sumiria da arma no chão (`src/shared/DroppedWeaponConfig.luau`).
   - Frente `-Z`, cima `+Y`, direita `+X`.
   - Ajuste também `Arms`, `RestOffset` e as animações.
4. **Em malha `.obj`:** pivô na empunhadura, frente `-Z`, arquivos em `docs/3d/models/<nome>/`. O código atual não monta armas com malha, e o arquivo precisa ser importado no Studio.

Arma nova no jogo (dano, cadência, nome) é decisão do GDD: este guia cobre só o visual.

## Referências já analisadas

Não reabrir se o hash for o mesmo.

| Arquivo em `lowpoly/` | sha256 |
| --- | --- |
| `LowPolyRef1.png` | `8ddd242bec3f14f9814d9a62534d926950c53ece38bdf602917677106110aacc` |
| `LowPolyRef2.png` | `23a761700f38a7fe056986f3d6d4afaf04cad2e1513e62a79a45c066ed0d9ae8` |
| `LowPolyRef3.png` | `95f5272b8638e486755c67717b6eaa9f4e922d273a78ede5aca346709cedd12f` |
| `LowPolyRef4.png` | `53df77c10c5b924c5b527d2f5b153b0cb088d5f2c1ce05a014101ab14b1c8254` |
| `LowPolyRef5.png` | `f571b995d4b4cc5246b46f67b7c8f804b8527a19ac7bd55b538db8dcf450694d` |
