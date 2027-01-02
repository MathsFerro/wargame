# 001 - Modelos e ícones low poly dos itens

- **Status:** Test Pending (code)
- **Criada em:** 2027-01-01
- **Novidade para o jogador:** "New low-poly models and icons for every weapon and item"

## Descrição

### Demanda original
Depois de aprovar o antes e depois da M4A1, da AK47 e da Desert Eagle: "Ficou ótimo, vamos alterar para todos os modelos; Antes de iniciar, anote o padrão do modelo e guias para implementarmos os futuros novos modelos em um arquivo .md que será usado como referência para os modelos 3D; Crie essa nova versão para todas as armas, caixas, arremessáveis, ferramentas (pá e martelo) do game; Crie também os icones e já os atualize no jogo e no gamepass. Esses modelos já devem ser criados e adicionados em um ReplicatedStorage ou ServerStorage; (ou veja o que for melhor)". Depois: "O KillFeed pode manter o nome da arma".

### Objetivo
Deixar as armas e os demais itens mais estilizados e reconhecíveis, com ícones que saem do próprio modelo.

### Escopo
- Guia do padrão em `docs/refs/3d/modelos-low-poly.md`.
- Malhas low poly dos 30 itens: 20 armas, binóculo, três caixas, granada, fumaça, pá e martelo.
- Miniaturas dos itens na interface e arte dos ícones de Game Pass.

### Fora de escopo
- Ícone de arma no killfeed: ele continua com o nome.
- Construções, capacete, mochila e cenário.
- Regras de jogo: dano, alcance, área de acerto e validações não mudam.
- Envio das imagens aos Game Passes (ver Pendências).

### Regras e decisões

**Decididas pelo usuário**
- O estilo do antes e depois aprovado vale para todos os itens.
- O killfeed mantém o nome da arma.

**Decididas na implementação, sem confirmação específica do usuário**
- As malhas ficam em `ReplicatedStorage.Models.Items.<Item>.<Peça>`, porque o client precisa delas (1ª pessoa, arma no chão e arremessável no ar).
- Uma malha por item (`Body`), mais uma por peça que se move sozinha; as peças de mira continuam em `Part`s, e o ponto de pega é um bloco opaco de 0,02 stud escondido dentro da malha.
- As cores das malhas são compensadas pela iluminação do place, para o jogo mostrar a cor desenhada.
- A miniatura 3D (`ViewportFrame`) deu lugar a uma imagem publicada, em estilo de adesivo.
- As caixas soltas passaram de `*.model.json` para um `Model` com uma peça `Body` de malha, no mesmo volume de 1,6 x 0,84 x 1,08 studs.
- Os ícones do Starter Pack e da terra em dobro passaram a mostrar a Vector e a pá do jogo.

## Plano de execução

1. Guia do padrão (`docs/refs/3d/modelos-low-poly.md`).
2. Gerador das malhas e os 30 modelos (`tools/models/`).
3. Publicação das malhas e montagem em `ReplicatedStorage.Models.Items` (`tools/models/studio/PublishMeshes.luau`, `tools/models/mesh-ids.json`, `src/shared/ItemMeshConfig.luau`).
4. Uso das malhas no jogo (`src/shared/Modules/ItemMeshModule.luau`, os `*ModelModule.luau`, `ViewModelConfig.luau`, `ViewModelBuilder.luau`, `WeaponToolFactory.luau`, `ShovelFactory.luau`, `BlockToolFactory.luau`, `DeployableBoxPool.luau`).
5. Miniaturas: geração, publicação e troca do `ItemIcon` (`tools/models/lib/icons.js`, `tools/models/studio/PublishIcons.luau`, `src/shared/ItemIconConfig.luau`, `src/client/Inventory/ItemIcon.luau`, `src/shared/InventoryConfig.luau`).
6. Ícones dos Game Passes (`assets/images/passes/generate_passes.ps1`).
7. GDD, guia antigo e agente `modelador-3d` atualizados.

## Plano de testes

| # | Cenário | Passos no Studio | Resultado esperado |
| --- | --- | --- | --- |
| 1 | 1ª pessoa de cada arma | Equipar cada primária e secundária, mirar, atirar e recarregar | Modelo novo, mira alinhada no centro, peças móveis no lugar, clarão na ponta do cano |
| 2 | Arma vista pelos outros | Olhar um bot ou outro jogador armado | Arma na mão, braços erguidos, nenhum bloquinho aparecendo |
| 3 | Pá, martelo, binóculo e arremessáveis | Equipar e usar cada um | Modelo novo na mão e, na granada e na fumaça, no ar |
| 4 | Caixas | Soltar a Caixa médica, a de Shields e a de Terra; bater na de Terra com a pá | Caixa nova no chão, com barra, anel, ícone e reação; na recarga, o gadget some da mão |
| 5 | Arma no chão | Eliminar um bot e chegar perto da arma | Modelo novo deitado e prompt com a miniatura |
| 6 | Barra de itens | Trocar entre os 6 slots | Miniaturas nítidas; a equipada maior e mais inclinada |
| 7 | Tela de loadout | Mosaico, trilha dos 4 slots, painel e item bloqueado | Miniaturas sem esticar; a bloqueada escurecida |
| 8 | `LEVEL UP!` | Subir para um nível que libera item | Cartões com a miniatura |
| 9 | Celular | Emulador em 667x375 | Miniaturas legíveis na barra e no loadout |
| 10 | Outro jogador | Servidor publicado, conta que não é a do criador | Malhas e miniaturas aparecem (moderação aprovada) |

## Critérios de aceite

- [ ] Os 30 itens usam o modelo novo na 1ª pessoa, na mão dos outros, no chão e no ar.
- [ ] Mira, ponta do cano, mãos e peças móveis continuam alinhadas em todas as armas.
- [ ] Todas as miniaturas do jogo são as imagens novas, sem distorção.
- [ ] Os ícones dos Game Passes de item estão atualizados no Roblox.
- [ ] Nenhuma regra de jogo mudou.

## Checklist

### Implementação
- [x] Guia do padrão
- [x] Gerador e os 30 modelos
- [x] Malhas publicadas e montadas no place
- [x] Malhas em uso no jogo
- [x] Miniaturas publicadas e em uso
- [x] Ícones dos Game Passes gerados em arquivo
- [x] GDD e docs atualizados

### Verificação
- [x] `stylua` nos arquivos alterados
- [x] `selene src` sem avisos novos
- [ ] Code review do `code-reviewer` aprovado
- [ ] Testes no Studio confirmados pelo usuário

## QA

Conferido no Studio durante a implementação (playtest com bots, conta de nível 6 com todos os passes):

- 1ª pessoa da AK47, da M249 e da Caixa médica com o modelo novo.
- Bot segurando a M14 com os dois braços erguidos, sem bloco aparente.
- Caixa médica solta no chão como malha, com o anel de tempo; gadget em recarga some da mão.
- M14 de um bot no chão com o modelo novo.
- Barra de itens com as seis miniaturas novas; mosaico, trilha das primárias e das secundárias e painel do loadout com as miniaturas, sem distorção.
- Console sem erros novos.

Não conferido: cenários 1 (as demais armas, uma a uma, com mira e recarga), 3, 4 (Shields, Terra e reação), 5 (o prompt), 7 (item bloqueado, porque a conta tem todos os passes), 8, 9 e 10.

## Bugs encontrados

- Nenhum registrado pelo QA. Corrigidos durante a implementação: cores arroxeadas pela iluminação do place (compensação de cor); pose dos braços desligada com o ponto de pega transparente (ponto de pega opaco dentro da malha); ponto de pega da M870 fora da malha (punho redesenhado).

## Pendências e observações

- **Enviar os ícones dos Game Passes (manual).** Os PNG estão prontos em `assets/images/passes/`, mas o envio exige acesso a arquivos locais, que não estava liberado. No Creator Hub, trocar a imagem de cada passe:

  | Arquivo | Passe (`UnlockConfig`) | ID |
  | --- | --- | --- |
  | `m4a1.png` | `Rifle` | 2136676792 |
  | `kar98k.png` | `Kar98k` | 2136754668 |
  | `m870.png` | `M870` | 2136804445 |
  | `p90.png` | `P90` | 2136692893 |
  | `ak47.png` | `AK47` | 2136389533 |
  | `famas.png` | `FAMAS` | 2136385591 |
  | `m249.png` | `M249` | 2136387586 |
  | `awm.png` | `AWM` | 2136619218 |
  | `aa12.png` | `AA12` | 2136429091 |
  | `vss.png` | `VSS` | 2136796479 |
  | `minigun.png` | `Minigun` | 2136311880 |
  | `glock-18.png` | `Glock18` | 2136740962 |
  | `m1911.png` | `M1911` | 2136678914 |
  | `mauser-c96.png` | `MauserC96` | 2136926277 |
  | `mk23.png` | `MK23` | 2136533266 |
  | `revolver.png` | `Revolver` | 2136341538 |
  | `sawed-off.png` | `SawedOff` | 2136541460 |
  | `desert-eagle.png` | `DesertEagle` | 2136341539 |
  | `binoculars.png` | `Binoculars` | 2136776599 |
  | `med-kit.png` | `MedKit` | 2136652781 |
  | `smoke-grenade.png` | `Smoke` | 2136345810 |
  | `shield-box.png` | `ShieldBox` | 2136573075 |
  | `starter-pack.png` | `Vector` (Starter Pack) | 2136902370 |
  | `2x-dirt.png` | `DoubleDirt` | 2136684803 |

- As malhas e as miniaturas ficam só no place e na conta do criador. O place foi salvo no Roblox (versão 26), sem publicar.
- Assets sem uso na conta, criados durante o trabalho: as 44 malhas da primeira publicação (antes da compensação de cor), a `M870/Body` antiga (`91606797066882`) e uma malha de teste (`73212987857880`).
- As receitas de `docs/3d/models/` e o `docs/refs/3d/armas-3d-ref.md` descrevem os modelos antigos em `Part`s e ficaram marcados como substituídos.
- Ideia para depois: usar as miniaturas também no killfeed (`KillFeedConfig.Weapons[...].IconId`).
