# Modelos low poly dos itens

Padrão visual e fluxo de produção dos modelos 3D que o jogador segura ou solta: armas, caixas, arremessáveis, pá, martelo e binóculo. Vale para todo item novo. Substitui, para esses itens, o estilo em blocos do [armas-3d-ref.md](armas-3d-ref.md) e as receitas de `docs/3d/models/`, que continuam valendo só para o que ainda é feito em `Part`s (miras e construções).

## Estilo

- **Silhueta primeiro.** O item é reconhecido pelo contorno lateral, em tamanho de ícone. Exagere o que identifica a arma (carregador curvo da AK47, cano triangular da Desert Eagle, tambor do revólver) e corte o resto.
- **Perfis chanfrados, não blocos.** Cada volume é um polígono lateral extrudado na largura do item, com um chanfro de um segmento nas bordas. Nada de superfície curva suave: tubos têm 8 lados.
- **Sombreamento plano.** Cada face tem a própria normal. Sem textura, sem normal map, sem gradiente.
- **Cor por peça, poucas cores.** De 3 a 5 cores por item, da paleta de `tools/models/lib/palette.js`. O metal principal é azulado (`gun`), o escuro (`dark`) marca punhos, miras e bocas, e uma cor quente (`wood`, `sand`) ou clara (`silver`) dá a identidade do item.
- **Detalhe em relevo, dos dois lados.** Janelas de ejeção, frisos de carregador, rasgos do guarda-mão e pinos são placas finas (0,02 stud) repetidas nas duas laterais. Nunca um detalhe menor que 0,03 stud: some no celular.
- **Proporção de brinquedo.** Um pouco mais grosso e curto que a arma real, como o resto do jogo. Um rifle tem cerca de 2,9 studs, uma pistola de 1 a 1,3.
- **Sem marcas.** Nenhum logotipo, texto ou emblema real. Na Caixa médica, um `+` branco, nunca uma cruz vermelha.

## Orçamento

| Limite | Valor |
| --- | --- |
| Triângulos por item | 500 a 1.300; teto de 1.600 (Minigun: 2.000) |
| Malhas por item | 1 (`Body`), mais 1 por peça que se move sozinha |
| Cores por item | 3 a 5 |
| Largura (espessura) de um rifle | 0,26 a 0,3 stud |

Peça que se move sozinha é a que uma animação do `ViewModelConfig` mexe pelo nome: ferrolho (`Slide`, `Pump`, `Bolt`, `BoltKnob`), tambor (`Cylinder`), canos basculantes e feixe de canos (`Barrels`), clipe (`Clip`) e ocular da luneta (`ScopeEyepiece`).

## Eixos e pontos fixos

Na definição do modelo (autoria), em studs, com a origem na empunhadura:

| Eixo | Sentido |
| --- | --- |
| `x` | frente (cano) |
| `y` | cima |
| `z` | direita de quem segura |

No Roblox a frente é `-Z`: o gerador converte `(x, y, z)` em `(z, y, -x)`.

O modelo novo de um item que já existe **não pode mover** o que o jogo já usa:

- a ponta do cano (`MuzzlePoint`), de onde saem o clarão e o rastro;
- a linha de mira: o topo da massa e da alça, o centro do retículo ou da ocular;
- a altura do topo onde a mira é montada;
- a posição das mãos (`Arms`) e o eixo das peças móveis (ferrolho, dobradiça, giro).

As caixas soltas no chão (Caixa médica, de Shields e de Terra) usam o casco comum de `tools/models/lib/crate.js`: 1,6 x 0,84 x 1,08 studs, com a origem no centro da base. Nada passa desse volume, porque a malha também é a área de acerto da caixa.

## O que é malha e o que continua em `Part`

| Continua em `Part` | Por quê |
| --- | --- |
| Ponto de pega (`Grip`; `Handle` na pá, no martelo e nos gadgets) | É o `Handle` da `Tool` e define a pose na mão dos outros jogadores |
| Alça e massa (`FrontSight`, `RearSightLeft`, `RearSightRight`) | A mira pela arma é calculada pelo tamanho e pela posição delas |
| Aros e janelas de mira (`IronSightModule`, `HolographicSightModule`, red dot) | Já são finos e ajustados para não tampar o alvo |
| Pontos de luz (`Neon`) | A malha usa um material só |

Todo o resto do item é malha. A mira óptica que o jogo monta em `Part`s entra na definição como peça `iconOnly`, para aparecer nos ícones sem virar malha.

### Ponto de pega

O ponto de pega é um bloco **opaco** de 0,02 stud, criado por `ItemMeshModule.grip(nome, offset)`, e precisa ficar **inteiro dentro da malha `Body`**, para não aparecer. Ele não pode ser transparente: a transparência do `Handle` é o sinal de item sumido da mão (`HeldItemModule` desliga a pose dos braços, e o gadget em recarga usa a transparência para sumir).

Para conferir, com o `offset` do módulo do item (coordenadas do Roblox):

```sh
node tools/models/build.js inside M870 0 -0.13 0.14
```

Se a resposta for `FORA da malha`, mude o desenho (engrosse o punho naquele ponto), não a pega: o `offset` define onde a mão fica.

## Cores no jogo

A iluminação do place (luz ambiente arroxeada e correção de cor com mais saturação) muda as cores: uma peça com a cor da paleta aparece mais roxa e mais viva que no desenho. Por isso:

- **As malhas levam a cor compensada.** O gerador troca cada cor da paleta pela cor que, no jogo, é mostrada como a desenhada (`tools/models/lib/gamecolor.js`, com a tabela medida em `game-lut.json`). Não escreva cor compensada à mão em um modelo: use sempre a paleta.
- **As `Part`s que acompanham a malha** (miras e ponto de pega) usam as cores já compensadas de `src/shared/Modules/WeaponPartModule.luau`, para não destoar dela.
- **Os ícones usam a cor do desenho**, sem compensação, porque são imagens de interface.
- **Se a iluminação do place mudar**, a tabela precisa ser medida de novo: uma grade de blocos `SmoothPlastic` com as 125 cores de `levels` (5 níveis por canal) sob a luz do mapa, lida em capturas do Studio nas faces ao sol, de lado e à sombra; `shown` guarda a média de cada cor, na ordem `r`, `g`, `b`. Depois, exporte e publique as malhas de novo.

## Como o jogo usa as malhas

- Cada malha é uma `MeshPart` em `ReplicatedStorage.Models.Items.<Item>.<Peça>`, com as cores gravadas nos vértices, `Color` branca e `SmoothPlastic`. O modelo de cada item fica montado ali, na pose de repouso.
- `src/shared/ItemMeshConfig.luau` (gerado, fora do StyLua pelo `.styluaignore`) guarda o tamanho, o centro e o `MeshId` de cada peça, com a chave `"<Item>/<Peça>"`.
- `src/shared/Modules/ItemMeshModule.luau` é o único lugar que transforma uma peça (`PartSpec`) em instância:

  | Função | Uso |
  | --- | --- |
  | `ItemMeshModule.spec(chave, { Name?, Origin?, Scale? })` | A peça de malha, com o tamanho e a posição que ela tem no item |
  | `ItemMeshModule.grip(nome, offset)` | O ponto de pega |
  | `ItemMeshModule.create(spec)` | A instância: clona a `MeshPart` ou, se ela não estiver no place, cria um bloco do mesmo tamanho |

- Um `PartSpec` com `Mesh = "<Item>/<Peça>"` vale na 1ª pessoa, na `Tool` vista pelos outros, na arma no chão e no arremessável no ar.
- As armas descrevem as peças no módulo delas (`src/shared/Modules/<Item>ModelModule.luau`) ou em `src/shared/ViewModelConfig.luau`; a pá e o martelo apontam a malha por `MeshKey` (`ShovelConfig`, `BlockPlacementConfig`); as caixas soltas são um `Model` com uma peça `Body` (`src/server/DeployableBox/DeployableBoxPool.luau`).
- As malhas ficam só no place (como os sons e o `Models.Sandbag`): o `rojo build` não as leva. Sem elas, o jogo roda com blocos no lugar e avisa no console.

## Fluxo para criar ou alterar um modelo

Ferramentas em `tools/models/` (Node, sem dependências).

1. **Definir** o modelo em `tools/models/models/<Item>.js`, com as formas do kit (`tools/models/lib/kit.js`):

   | Forma | Uso |
   | --- | --- |
   | `side(cor, pontos, largura, { bevel, z, hole })` | Perfil lateral `(x, y)` extrudado na largura. A forma principal |
   | `both(cor, pontos, z, largura)` | O mesmo detalhe fino nas duas laterais |
   | `front(cor, pontos, x0, x1)` | Seção frontal `(z, y)` estendida no comprimento (canos facetados, janelas) |
   | `top(cor, pontos, y0, y1)` | Planta `(x, z)` estendida na altura (lâminas, tampas) |
   | `tube(cor, x0, x1, y, raio, { r1, bore, sides })` | Cano de 8 lados; `bore` abre a boca |
   | `lathe(cor, perfil, { axis, at, sides })` | Sólido de revolução (granada, lata, lente) |
   | `ring(cor, x, y, interno, externo, profundidade)` | Aro vazado |
   | `box(cor, centro, tamanho)` | Caixa chanfrada |

   `rot` e `move` nas opções giram e deslocam a forma. Uma peça móvel é outra `m.piece("Nome")`. Item que não é arma define a vista do ícone em `m.meta.icon = { yaw, pitch, roll }`.
2. **Conferir** com `node tools/models/build.js preview <Item>` (seis vistas do item) ou `overview` (todos os itens em uma folha). As folhas saem em `tools/models/out/`, que fica fora do Git.
3. **Exportar** com `node tools/models/build.js export --studio`: grava o `.obj` de referência em `assets/models/items/`, a config do jogo e os dados de publicação em `src/shared/MeshBuild/` (temporários).
4. **Publicar** no Studio, em modo Edit e com o Rojo conectado: copiar `tools/models/studio/PublishMeshes.luau` para `src/shared/MeshPublishTemp.luau` e rodar, na barra de comandos, `print(require(game.ReplicatedStorage.Shared.MeshPublishTemp:Clone()))`. Ele publica só as malhas que mudaram (12 por execução: repita até não sobrar nenhuma), monta os modelos em `ReplicatedStorage.Models.Items` e devolve as linhas de `tools/models/mesh-ids.json`.
5. **Fechar:** gravar as linhas em `mesh-ids.json`, rodar `node tools/models/build.js export` de novo (grava os `MeshId` na config), apagar `src/shared/MeshBuild/` e `src/shared/MeshPublishTemp.luau` e salvar o place.
6. **Ligar ao jogo:** no módulo do item, usar `ItemMeshModule.spec("<Item>/<Peça>")` nas peças e `ItemMeshModule.grip` no ponto de pega, manter as peças de mira e conferir a pega com o `inside`.
7. **Ícones:** gerar e publicar as miniaturas e a arte dos passes (ver abaixo).

Cada malha publicada é um asset permanente na conta do criador. Publicar de novo uma peça cria outro asset; o antigo fica sem uso.

## Ícones

Gerados do próprio modelo, para o ícone nunca divergir do item: o "adesivo", com contorno grosso `#1a1d2a` por fora e linhas finas entre as peças.

### Miniatura do jogo

Usada na barra de itens, na tela de loadout (mosaico, trilha e painel), no `NEXT UNLOCK`, no aviso de `LEVEL UP!` e no prompt de arma no chão.

- `node tools/models/build.js icons` grava `assets/images/icons/<Item>.png`, sem fundo: as armas quase de lado, com o cano para a direita (512 px no lado maior), e os demais itens na vista de `meta.icon` (320 px). A folha `tools/models/out/_icons.png` serve de conferência.
- Os IDs das imagens publicadas ficam em `tools/models/icon-ids.json`, e o jogo os lê de `src/shared/ItemIconConfig.luau` (gerado: imagem e proporção de cada item).
- `src/client/Inventory/ItemIcon.luau` mostra a imagem, sem esticar, inclinada e no maior tamanho que cabe no lugar dela. A inclinação e o zoom de cada tipo de item ficam em `Icon.Framings`, em `src/shared/InventoryConfig.luau`; a arma equipada inclina mais (`EquippedRoll`). As imagens são pré-carregadas quando o client inicia.
- O killfeed mostra o nome da arma, sem ícone.

Para publicar uma miniatura nova ou alterada:

1. `node tools/models/build.js icons --studio`: além dos PNG, deixa em `src/shared/IconBuild/` os pixels das miniaturas ainda não publicadas.
2. No Studio, em modo Edit e com o Rojo conectado: copiar `tools/models/studio/PublishIcons.luau` para `src/shared/IconPublishTemp.luau` e rodar `print(require(game.ReplicatedStorage.Shared.IconPublishTemp:Clone()))`. Ele publica até 15 imagens por execução e devolve as linhas de `icon-ids.json`.
3. Gravar as linhas em `icon-ids.json` e repetir os passos 1 e 2 até não sobrar nenhuma.
4. Rodar `node tools/models/build.js icons` (grava os IDs no `ItemIconConfig.luau`) e apagar `src/shared/IconBuild/` e `src/shared/IconPublishTemp.luau`.

Toda imagem publicada passa pela moderação do Roblox e é um asset permanente na conta do criador.

### Ícone de Game Pass

- `node tools/models/build.js icons` também grava a arte de cada item em `assets/images/passes/art/<Item>.png`: as armas em três quartos, inclinadas, com o contorno mais grosso.
- `assets/images/passes/generate_passes.ps1` monta os ícones de 512x512 em `assets/images/passes/`: o fundo radial da categoria, a arte do modelo (do maior tamanho que cabe no recorte circular do Roblox) e o nome em branco contornado. Um passe de item novo é uma linha `New-ModelIcon "<arquivo>" "<categoria>" "<NOME>" "<Item>"`.
- O envio é manual: no Creator Hub, em cada passe, trocar a imagem pelo PNG gerado.

## Checklist de um modelo novo

- [ ] A silhueta lateral é reconhecível em 64 px?
- [ ] De 3 a 5 cores, todas da paleta?
- [ ] Dentro do orçamento de triângulos e de malhas?
- [ ] Ponta do cano, linha de mira, mãos e eixos das peças móveis no lugar?
- [ ] Nenhuma face faltando nas seis vistas da folha de conferência?
- [ ] O ponto de pega fica dentro da malha (`build.js inside`)?
- [ ] Miniatura publicada e `ItemIconConfig.luau` atualizado? Arte do Game Pass gerada, se o item tem passe?
- [ ] Testado no Studio: 1ª pessoa, mira, recarga, arma na mão de outro jogador, no chão e na miniatura?
