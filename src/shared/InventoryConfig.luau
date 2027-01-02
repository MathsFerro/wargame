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

-- Enquadramento de uma miniatura. A vista do item já vem na imagem (tools/models/lib/icons.js)
export type Framing = {
	Roll: number, -- inclinação na tela, em radianos; positivo levanta a ponta da direita
	Zoom: number, -- 1 faz o item, já inclinado, ocupar o lugar inteiro
}

local MARGIN_BOTTOM = 8
local EQUIPPED_SIZE = 60
-- Acima do ícone inclinado, que passa um pouco da borda do slot equipado
local NAME_GAP = 6
local NAME_HEIGHT = 18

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

-- As armas vêm deitadas na imagem, com o cano para a direita
local WEAPON_FRAMING: Framing = {
	Roll = math.rad(20),
	Zoom = 1,
}

-- Quase reta, para a arma encher um painel largo, como o do loadout
local WIDE_WEAPON_FRAMING: Framing = table.freeze({
	Roll = math.rad(6),
	Zoom = 0.92,
})

-- Os demais itens já vêm inclinados na imagem
local BOX_FRAMING: Framing = table.freeze({ Roll = 0, Zoom = 0.8 })
local THROWABLE_FRAMING: Framing = table.freeze({ Roll = 0, Zoom = 0.8 })
local TOOL_FRAMING: Framing = table.freeze({ Roll = 0, Zoom = 0.9 })

local FRAMINGS: { [string]: Framing } = {
	[GadgetConfig.Gadgets.Binoculars.Id] = BOX_FRAMING,
	[ShovelConfig.ToolName] = TOOL_FRAMING,
	[BlockPlacementConfig.ToolName] = TOOL_FRAMING,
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
	-- Barra inteira em tela de celular, no lugar do fator do HUD
	PhoneScale = 0.83,
	MinTextSize = 13, -- em pixels da tela
	SizeSpring = table.freeze({ Frequency = 5, DampingRatio = 0.7 }),

	BackgroundColor = Color3.fromRGB(12, 12, 16),
	BackgroundTransparency = 0.45,
	BorderColor = Color3.fromRGB(255, 255, 255),
	BorderThickness = 1,
	BorderTransparency = 0.7,
	EquippedBorderThickness = 3,

	-- Selo com o número da tecla
	Badge = table.freeze({
		Size = 18,
		Offset = -4, -- quanto sai do canto do slot
		TextSize = 13,
		Color = Color3.fromRGB(30, 30, 36),
		TextColor = Color3.fromRGB(255, 255, 255),
		EquippedColor = Color3.fromRGB(255, 205, 50),
		EquippedTextColor = Color3.fromRGB(20, 20, 20),
	}),

	TextColor = Color3.fromRGB(255, 255, 255),
	TextStrokeTransparency = 0.4,
	Name = table.freeze({ Gap = NAME_GAP, Height = NAME_HEIGHT, TextSize = 16 }),
	CountTextSize = 16,
	CountPadding = Vector2.new(4, 3), -- do canto inferior direito do slot
	-- Item sem unidades
	DimmedIconTransparency = 0.7,
	-- Slot sem item
	EmptyBackgroundTransparency = 0.7,
	EmptyBorderTransparency = 0.9,

	Icon = table.freeze({
		-- Tamanho em relação ao slot; acima de 1, passa da borda
		Scale = 1,
		EquippedScale = 1.2,
		EquippedRoll = math.rad(15), -- soma à inclinação do item
		DefaultFraming = table.freeze(WEAPON_FRAMING),
		WideWeaponFraming = WIDE_WEAPON_FRAMING,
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
		TextSize = 16,
	}),
}

-- Largura da barra com um slot equipado, que é sempre no máximo um
InventoryConfig.BarWidth = (#SLOTS - 1) * (InventoryConfig.SlotSize + InventoryConfig.SlotGap)
	+ EQUIPPED_SIZE

return table.freeze(InventoryConfig)
