--!strict
-- Barra de itens: conteúdo dos slots, teclas, medidas, cores e miniaturas. Tudo aqui é só
-- visual e de controle; o server continua decidindo o que cada item faz. Medidas em pixels.

local BlockPlacementConfig = require(script.Parent.BlockPlacementConfig)
local GadgetConfig = require(script.Parent.GadgetConfig)
local ShovelConfig = require(script.Parent.ShovelConfig)
local ThrowableConfig = require(script.Parent.ThrowableConfig)
local WeaponConfig = require(script.Parent.WeaponConfig)

export type Slot = {
	Key: Enum.KeyCode,
	KeyLabel: string, -- texto do selo no canto do slot
	ToolNames: { string }, -- Tools que podem ocupar o slot
	IsOptional: boolean?, -- há nascimento sem item nele
}

-- Enquadramento de uma miniatura. Ângulos em radianos
export type Framing = {
	Yaw: number, -- de que lado a câmera olha
	Pitch: number, -- negativo olha de cima
	Roll: number, -- inclinação na tela; positivo gira no sentido horário
	Zoom: number, -- 1 faz o item ocupar o slot inteiro
}

local MARGIN_BOTTOM = 8
local EQUIPPED_SIZE = 60
-- Acima do ícone inclinado, que passa um pouco da borda do slot equipado
local NAME_GAP = 6
local NAME_HEIGHT = 16

local function findWeaponIds(slot: WeaponConfig.Slot): { string }
	local ids = {}
	for id, weapon in WeaponConfig.Weapons do
		if weapon.Slot == slot then
			table.insert(ids, id)
		end
	end

	return ids
end

local function findGadgetIds(): { string }
	local ids = {}
	for id in GadgetConfig.Gadgets do
		table.insert(ids, id)
	end

	return ids
end

local function findThrowableIds(): { string }
	local ids = {}
	for id in ThrowableConfig.Throwables do
		table.insert(ids, id)
	end

	return ids
end

local SLOTS: { Slot } = {
	{ Key = Enum.KeyCode.One, KeyLabel = "1", ToolNames = findWeaponIds("Primary") },
	{ Key = Enum.KeyCode.Two, KeyLabel = "2", ToolNames = findWeaponIds("Secondary") },
	{ Key = Enum.KeyCode.Three, KeyLabel = "3", ToolNames = { ShovelConfig.ToolName } },
	{ Key = Enum.KeyCode.Four, KeyLabel = "4", ToolNames = findGadgetIds(), IsOptional = true },
	{ Key = Enum.KeyCode.Five, KeyLabel = "5", ToolNames = findThrowableIds() },
	{ Key = Enum.KeyCode.B, KeyLabel = "B", ToolNames = { BlockPlacementConfig.ToolName } },
}

local WEAPON_FRAMING: Framing = {
	Yaw = math.rad(-90),
	Pitch = math.rad(-10),
	Roll = math.rad(20),
	Zoom = 1,
}

local BOX_FRAMING: Framing = {
	Yaw = math.rad(-25),
	Pitch = math.rad(-40),
	Roll = 0,
	Zoom = 0.75,
}

local THROWABLE_FRAMING: Framing = table.freeze({
	Yaw = math.rad(-90),
	Pitch = math.rad(-15),
	Roll = math.rad(15),
	Zoom = 0.7,
})

local BINOCULARS_FRAMING: Framing = table.freeze({
	Yaw = math.rad(-40),
	Pitch = math.rad(-30),
	Roll = 0,
	Zoom = 0.85,
})

local FRAMINGS: { [string]: Framing } = {
	[GadgetConfig.Gadgets.Binoculars.Id] = BINOCULARS_FRAMING,
	-- Vista mais de cima, para a lâmina não aparecer só de perfil
	[ShovelConfig.ToolName] = {
		Yaw = math.rad(-90),
		Pitch = math.rad(-45),
		Roll = math.rad(30),
		Zoom = 1,
	},
	[BlockPlacementConfig.ToolName] = {
		Yaw = math.rad(-90),
		Pitch = math.rad(-10),
		Roll = math.rad(30),
		Zoom = 0.8,
	},
	-- De trás e de cima, para o "+" aparecer
	[GadgetConfig.Gadgets.MedKit.Id] = BOX_FRAMING,
	[GadgetConfig.Gadgets.ShieldBox.Id] = BOX_FRAMING,
	[GadgetConfig.Gadgets.DirtBox.Id] = BOX_FRAMING,
	[ThrowableConfig.Throwables.Grenade.Id] = THROWABLE_FRAMING,
	[ThrowableConfig.Throwables.Smoke.Id] = THROWABLE_FRAMING,
}

-- Nome dos itens que não são armas; o das armas vem do WeaponConfig
local DISPLAY_NAMES: { [string]: string } = {
	[ShovelConfig.ToolName] = "Shovel",
	[BlockPlacementConfig.ToolName] = "Hammer",
}

for id, gadget in GadgetConfig.Gadgets do
	DISPLAY_NAMES[id] = gadget.DisplayName
end

for id, throwable in ThrowableConfig.Throwables do
	DISPLAY_NAMES[id] = throwable.DisplayName
end

local InventoryConfig = {
	Slots = table.freeze(SLOTS),
	DisplayNames = table.freeze(DISPLAY_NAMES),

	SlotSize = 48,
	EquippedSize = EQUIPPED_SIZE,
	SlotGap = 10,
	MarginBottom = MARGIN_BOTTOM,
	CornerRadius = 8,
	SizeSpring = table.freeze({ Frequency = 5, DampingRatio = 0.7 }),

	BackgroundColor = Color3.fromRGB(12, 12, 16),
	BackgroundTransparency = 0.45,
	BorderColor = Color3.fromRGB(255, 255, 255),
	BorderThickness = 1,
	BorderTransparency = 0.7,
	EquippedBorderThickness = 3,

	-- Selo com o número da tecla
	Badge = table.freeze({
		Size = 16,
		Offset = -4, -- quanto sai do canto do slot
		TextSize = 11,
		Color = Color3.fromRGB(30, 30, 36),
		TextColor = Color3.fromRGB(255, 255, 255),
		EquippedColor = Color3.fromRGB(255, 205, 50),
		EquippedTextColor = Color3.fromRGB(20, 20, 20),
	}),

	TextColor = Color3.fromRGB(255, 255, 255),
	TextStrokeTransparency = 0.4,
	Name = table.freeze({ Gap = NAME_GAP, Height = NAME_HEIGHT, TextSize = 14 }),
	CountTextSize = 14,
	CountPadding = Vector2.new(4, 3), -- do canto inferior direito do slot
	-- Item sem unidades
	DimmedIconTransparency = 0.7,
	-- Slot sem item
	EmptyBackgroundTransparency = 0.7,
	EmptyBorderTransparency = 0.9,

	Icon = table.freeze({
		FieldOfView = 20,
		-- Tamanho em relação ao slot; acima de 1, passa da borda
		Scale = 1,
		EquippedScale = 1.2,
		EquippedRoll = math.rad(15), -- soma à inclinação do item
		Ambient = Color3.fromRGB(170, 170, 170),
		LightColor = Color3.fromRGB(255, 255, 255),
		LightDirection = Vector3.new(1, -1, -0.5),
		DefaultFraming = table.freeze(WEAPON_FRAMING),
		Framings = table.freeze(FRAMINGS),
	}),

	-- Anel de recarga, feito de tracinhos para não depender de imagem
	Cooldown = table.freeze({
		Diameter = 36,
		Thickness = 4,
		Segments = 36,
		Color = Color3.fromRGB(255, 255, 255),
		DimColor = Color3.fromRGB(0, 0, 0),
		DimTransparency = 0.4,
		TextSize = 14,
	}),

	-- No celular os botões de toque têm posições próprias, para não cobrir a mira, a barra, a
	-- munição nem o pulo. O limite do menor lado da tela é o mesmo do botão de pulo do Roblox
	TouchButtons = table.freeze({
		PhoneMaxAxis = 500,
		-- Quanto o pulo do Roblox ocupa em tela grande, a partir da borda direita, e a folga até ele
		JumpReach = 170,
		JumpGap = 10,
		-- "Fire" da arma e do Binóculo no tablet, a partir do canto inferior direito
		FireSize = 80,
		FirePosition = UDim2.new(1, -110, 1, -8),
		-- Os de inclinar no tablet: empilhados na coluna do "View", acima do "Crouch"
		LeanLeftPosition = UDim2.new(1, -274, 1, -144),
		LeanRightPosition = UDim2.new(1, -274, 1, -212),
		-- Pelo nome do botão, a partir do canto inferior direito
		PhonePositions = table.freeze({
			Fire = UDim2.new(1, -97, 1, -80),
			Reload = UDim2.new(1, -22, 1, -98),
			Aim = UDim2.new(1, -22, 1, -166),
			Zoom = UDim2.new(1, -22, 1, -166), -- o do Binóculo, no lugar do "Aim"
			Sprint = UDim2.new(1, -100, 1, -166),
			Crouch = UDim2.new(1, -185, 1, -122),
			View = UDim2.new(1, -185, 1, -190),
			["◀ Lean"] = UDim2.new(1, -185, 1, -190), -- na vaga do "View"
			["Lean ▶"] = UDim2.new(1, -185, 1, -258),
		}),
	}),
}

-- Largura da barra com um slot equipado, que é sempre no máximo um
InventoryConfig.BarWidth = (#SLOTS - 1) * (InventoryConfig.SlotSize + InventoryConfig.SlotGap)
	+ EQUIPPED_SIZE

return table.freeze(InventoryConfig)
