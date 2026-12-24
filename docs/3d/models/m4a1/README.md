# M4A1 (visual do item Rifle)

Receita para recriar o modelo do zero. Estilo e paleta seguem `docs/refs/3d/armas-3d-ref.md`.

A M4A1 é só o **visual** do item `Rifle`. `Id`, nome, dano, cadência e pente continuam os de `src/shared/WeaponConfig.luau` e não mudam por causa deste modelo.

## Resumo

| Item | Valor |
| --- | --- |
| Formato | Parts (blocos), montadas por código. Sem malha e sem textura |
| Peças | 17 (acima do teto de 15 do guia, pela alça em dois postes), 204 triângulos |
| Comprimento (Z) | 2,9 studs, de -1,87 (boca) a 1,03 (soleira) |
| Altura (Y) | 1,105 studs, de -0,645 (carregador) a 0,46 (mira frontal) |
| Largura (X) | 0,26 stud (guarda-mão) |
| Cores | Metal `#373A3C` (55, 58, 60) e Metal escuro `#202224` (32, 34, 36) |
| Material | `SmoothPlastic` (definido pelo código de montagem) |

## Eixos e pivô

- Frente `-Z`, cima `+Y`, direita `+X`. Medidas em studs.
- A origem (0, 0, 0) é o pivô do ViewModel, na região da empunhadura. Os `Offset` são o centro de cada peça a partir dela.
- Giro só em X: `CFrame.new(x, y, z) * CFrame.Angles(math.rad(graus), 0, 0)`. Positivo sobe a ponta da frente; numa peça vertical, joga a base para a frente.
- Na Tool (3ª pessoa), a peça `Grip` vira o `Handle`, que é o que a mão segura.

## Peças

| Name | Size (X, Y, Z) | Posição (X, Y, Z) | Giro X | Cor |
| --- | --- | --- | --- | --- |
| Receiver | 0,24 · 0,24 · 0,74 | 0 · 0,14 · -0,12 | 0° | Metal |
| MagWell | 0,22 · 0,2 · 0,28 | 0 · -0,05 · -0,33 | 0° | Metal |
| Grip | 0,2 · 0,38 · 0,22 | 0 · -0,12 · 0,14 | -20° | Metal escuro |
| TriggerGuard | 0,08 · 0,05 · 0,26 | 0 · -0,14 · -0,07 | 0° | Metal |
| MagazineTop | 0,18 · 0,3 · 0,24 | 0 · -0,24 · -0,35 | 8° | Metal escuro |
| MagazineBottom | 0,17 · 0,26 · 0,24 | 0 · -0,48 · -0,415 | 22° | Metal escuro |
| BufferTube | 0,14 · 0,14 · 0,46 | 0 · 0,15 · 0,45 | 0° | Metal escuro |
| Stock | 0,2 · 0,32 · 0,38 | 0 · 0,08 · 0,84 | 0° | Metal |
| StockBrace | 0,12 · 0,08 · 0,36 | 0 · 0,03 · 0,58 | 28° | Metal |
| Handguard | 0,26 · 0,22 · 0,6 | 0 · 0,135 · -0,78 | 0° | Metal escuro |
| Barrel | 0,1 · 0,1 · 0,66 | 0 · 0,15 · -1,39 | 0° | Metal |
| Muzzle | 0,14 · 0,14 · 0,18 | 0 · 0,15 · -1,78 | 0° | Metal escuro |
| FrontSight | 0,08 · 0,3 · 0,08 | 0 · 0,31 · -1,3 | 0° | Metal escuro |
| FrontSightBrace | 0,06 · 0,07 · 0,28 | 0 · 0,31 · -1,215 | 58° | Metal escuro |
| RearSight | 0,14 · 0,12 · 0,24 | 0 · 0,31 · 0,08 | 0° | Metal escuro |
| RearSightLeft | 0,04 · 0,09 · 0,06 | -0,05 · 0,415 · 0,08 | 0° | Metal escuro |
| RearSightRight | 0,04 · 0,09 · 0,06 | 0,05 · 0,415 · 0,08 | 0° | Metal escuro |

A alça é uma base (`RearSight`) com dois postes. O topo dos postes fica na altura do topo da massa (0,46), e o vão entre eles deixa a massa visível na mira. A posição da arma na mira é calculada a partir de `FrontSight`, `RearSightLeft` e `RearSightRight`.

O que dá a identidade, e não deve se perder: carregador curvo (dois blocos com giros diferentes), mira frontal triangular (poste e escora), coronha retrátil (tubo fino, base e diagonal) e cano curto depois do guarda-mão.

As larguras diferentes entre peças sobrepostas são de propósito: evitam faces coincidentes piscando. Os nomes precisam ser únicos, porque o ViewModel procura as peças pelo nome.

O cano exposto (cerca de 0,27 do comprimento, com a boca) fica um pouco abaixo da faixa do guia (0,30 a 0,56), por ser uma carabina.

## Braços, posição na tela e animações

| Campo | Valor |
| --- | --- |
| `RestOffset` | (0,65, -0,6, -1,65) |
| Braço direito (punho) | `Hand` (0,05, -0,2, 0,2), `Elbow` (0,2, -0,9, 1,4) |
| Braço esquerdo (guarda-mão) | `Hand` (-0,1, -0,08, -0,82), `Elbow` (-1, -0,95, 0,4) |
| `Equip` | `EQUIP`, compartilhada por todos os itens |
| `Reload.Spring` | `Frequency` 2,5, `DampingRatio` 0,8 |
| `Reload.Offset` | (-0,2, -0,2, 0,15) |
| `Reload.Rotation` | (0,35, 0,4, 0,6) radianos |
| `Reload.ReturnDuration` | 0,3 |
| `Aim.FieldOfView` | 50 |
| `Aim.Spring` | `Frequency` 4, `DampingRatio` 1 |
| `Aim.EyeDistance` | 1 |
| `Aim.RecoilScale` | 0,12 |
| `Aim.SwayScale` | 0,15 |

## Onde fica no código

- `src/shared/ViewModelConfig.luau`: constantes `RIFLE_METAL`, `RIFLE_DARK_METAL` e a tabela `RIFLE`, registrada em `ITEMS`.
- `src/client/ViewModel/ViewModelBuilder.luau` monta a 1ª pessoa.
- `src/server/Weapon/WeaponToolFactory.luau` monta a Tool da 3ª pessoa e exige a peça `Grip`.

Nada precisa ser montado, importado ou enviado no Studio.

## Como recriar

1. Em `src/shared/ViewModelConfig.luau`, cole o trecho abaixo no lugar das definições de `RIFLE_METAL`, `RIFLE_DARK_METAL` e de tudo de `ToolName` até `Arms` dentro de `RIFLE`. Se a tabela não existir mais, crie `local RIFLE: Item = { ... }` com este trecho, `Animations` (tabela acima) e a entrada `[RIFLE.ToolName] = RIFLE` em `ITEMS`.
2. Rode `stylua src` e `selene src`.
3. Sincronize com `rojo serve` e confira no Studio.

```lua
local RIFLE_METAL = Color3.fromRGB(55, 58, 60)
local RIFLE_DARK_METAL = Color3.fromRGB(32, 34, 36)
```

```lua
	ToolName = WeaponConfig.Weapons.Rifle.Id,
	-- Posição na tela: direita, altura e distância
	RestOffset = Vector3.new(0.65, -0.6, -1.65),
	Parts = {
		{
			Name = "Receiver",
			Size = Vector3.new(0.24, 0.24, 0.74),
			Offset = CFrame.new(0, 0.14, -0.12),
			Color = RIFLE_METAL,
		},
		{
			Name = "MagWell",
			Size = Vector3.new(0.22, 0.2, 0.28),
			Offset = CFrame.new(0, -0.05, -0.33),
			Color = RIFLE_METAL,
		},
		{
			Name = "Grip",
			Size = Vector3.new(0.2, 0.38, 0.22),
			Offset = CFrame.new(0, -0.12, 0.14) * CFrame.Angles(math.rad(-20), 0, 0),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "TriggerGuard",
			Size = Vector3.new(0.08, 0.05, 0.26),
			Offset = CFrame.new(0, -0.14, -0.07),
			Color = RIFLE_METAL,
		},
		{
			Name = "MagazineTop",
			Size = Vector3.new(0.18, 0.3, 0.24),
			Offset = CFrame.new(0, -0.24, -0.35) * CFrame.Angles(math.rad(8), 0, 0),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "MagazineBottom",
			Size = Vector3.new(0.17, 0.26, 0.24),
			Offset = CFrame.new(0, -0.48, -0.415) * CFrame.Angles(math.rad(22), 0, 0),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "BufferTube",
			Size = Vector3.new(0.14, 0.14, 0.46),
			Offset = CFrame.new(0, 0.15, 0.45),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "Stock",
			Size = Vector3.new(0.2, 0.32, 0.38),
			Offset = CFrame.new(0, 0.08, 0.84),
			Color = RIFLE_METAL,
		},
		{
			Name = "StockBrace",
			Size = Vector3.new(0.12, 0.08, 0.36),
			Offset = CFrame.new(0, 0.03, 0.58) * CFrame.Angles(math.rad(28), 0, 0),
			Color = RIFLE_METAL,
		},
		{
			Name = "Handguard",
			Size = Vector3.new(0.26, 0.22, 0.6),
			Offset = CFrame.new(0, 0.135, -0.78),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "Barrel",
			Size = Vector3.new(0.1, 0.1, 0.66),
			Offset = CFrame.new(0, 0.15, -1.39),
			Color = RIFLE_METAL,
		},
		{
			Name = "Muzzle",
			Size = Vector3.new(0.14, 0.14, 0.18),
			Offset = CFrame.new(0, 0.15, -1.78),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "FrontSight",
			Size = Vector3.new(0.08, 0.3, 0.08),
			Offset = CFrame.new(0, 0.31, -1.3),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "FrontSightBrace",
			Size = Vector3.new(0.06, 0.07, 0.28),
			Offset = CFrame.new(0, 0.31, -1.215) * CFrame.Angles(math.rad(58), 0, 0),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "RearSight",
			Size = Vector3.new(0.14, 0.12, 0.24),
			Offset = CFrame.new(0, 0.31, 0.08),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "RearSightLeft",
			Size = Vector3.new(0.04, 0.09, 0.06),
			Offset = CFrame.new(-0.05, 0.415, 0.08),
			Color = RIFLE_DARK_METAL,
		},
		{
			Name = "RearSightRight",
			Size = Vector3.new(0.04, 0.09, 0.06),
			Offset = CFrame.new(0.05, 0.415, 0.08),
			Color = RIFLE_DARK_METAL,
		},
	},
	Arms = {
		{
			Limb = "Right Arm",
			Hand = Vector3.new(0.05, -0.2, 0.2),
			Elbow = Vector3.new(0.2, -0.9, 1.4),
		},
		{
			Limb = "Left Arm",
			Hand = Vector3.new(-0.1, -0.08, -0.82),
			Elbow = Vector3.new(-1, -0.95, 0.4),
		},
	},
```

## Como conferir

Sem o Studio:

- 17 entradas em `Parts`, com nomes únicos e uma delas chamada `Grip`.
- Comprimento: borda de trás da `Stock` (0,84 + 0,38 / 2 = 1,03) menos borda da frente da `Muzzle` (-1,78 - 0,18 / 2 = -1,87) = 2,9.
- Nenhuma peça solta: cada uma encosta ou se sobrepõe a outra.

No Studio (obrigatório para aprovar a aparência):

- [ ] 1ª pessoa: silhueta reconhecível, mãos no punho e no guarda-mão, nada cortado pela borda da tela nem cobrindo a mira.
- [ ] Recarga, saque e recuo sem a arma atravessar a câmera.
- [ ] 3ª pessoa: arma na mão certa, apontando para a frente, sem a coronha atravessar demais o corpo.
- [ ] Outro jogador vê o mesmo modelo.
- [ ] Legível em tela de celular (emulador de dispositivo), principalmente miras, guarda-mato e cano.
