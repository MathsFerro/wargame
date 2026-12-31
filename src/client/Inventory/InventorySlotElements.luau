--!strict
-- Peças visuais de um slot. Só constrói; o estado é do InventorySlot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)

local InventorySlotElements = {}

local function addCorner(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function createText(textSize: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.FontFace = UiConfig.Font
	label.Text = ""
	label.TextColor3 = InventoryConfig.TextColor
	label.TextSize = textSize
	label.TextStrokeTransparency = InventoryConfig.TextStrokeTransparency
	label.ZIndex = 4
	label.Parent = parent

	return label
end

-- É um botão mesmo vazio, para o toque nele não chegar ao item na mão
function InventorySlotElements.createButton(order: number, parent: Instance): TextButton
	local button = Instance.new("TextButton")
	button.Name = `Slot{order}`
	button.LayoutOrder = order
	button.Size = UDim2.fromOffset(InventoryConfig.SlotSize, InventoryConfig.SlotSize)
	button.Text = ""
	button.AutoButtonColor = false
	button.BackgroundColor3 = InventoryConfig.BackgroundColor
	button.BackgroundTransparency = InventoryConfig.BackgroundTransparency
	button.Parent = parent
	addCorner(button, InventoryConfig.CornerRadius)

	return button
end

-- Botão invisível sobre o slot, para o alvo de toque continuar grande quando o desenho encolhe
function InventorySlotElements.createHitArea(parent: Instance): (TextButton, UISizeConstraint)
	local hitArea = Instance.new("TextButton")
	hitArea.Name = "HitArea"
	hitArea.AnchorPoint = Vector2.one / 2
	hitArea.Position = UDim2.fromScale(0.5, 0.5)
	hitArea.Size = UDim2.fromScale(1, 1)
	hitArea.BackgroundTransparency = 1
	hitArea.Text = ""
	hitArea.Parent = parent

	local constraint = Instance.new("UISizeConstraint")
	constraint.Parent = hitArea

	return hitArea, constraint
end

function InventorySlotElements.createStroke(parent: Instance): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = InventoryConfig.BorderColor
	stroke.Thickness = InventoryConfig.BorderThickness
	stroke.Transparency = InventoryConfig.BorderTransparency
	stroke.Parent = parent

	return stroke
end

function InventorySlotElements.createBadge(keyLabel: string, parent: Instance): TextLabel
	local config = InventoryConfig.Badge
	local badge = createText(config.TextSize, parent)
	badge.Position = UDim2.fromOffset(config.Offset, config.Offset)
	badge.Size = UDim2.fromOffset(config.Size, config.Size)
	badge.BackgroundColor3 = config.Color
	badge.BackgroundTransparency = 0
	badge.TextColor3 = config.TextColor
	badge.TextStrokeTransparency = 1
	badge.Text = keyLabel
	badge.ZIndex = 5
	addCorner(badge, InventoryConfig.CornerRadius / 2)

	return badge
end

function InventorySlotElements.createNameLabel(parent: Instance): TextLabel
	local config = InventoryConfig.Name
	local label = createText(config.TextSize, parent)
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.Position = UDim2.new(0.5, 0, 0, -config.Gap)
	label.Size = UDim2.new(2, 0, 0, config.Height)
	label.Visible = false

	return label
end

function InventorySlotElements.createCountLabel(parent: Instance): TextLabel
	local label = createText(InventoryConfig.CountTextSize, parent)
	label.AnchorPoint = Vector2.one
	label.Position =
		UDim2.new(1, -InventoryConfig.CountPadding.X, 1, -InventoryConfig.CountPadding.Y)
	label.Size = UDim2.new(1, 0, 0, InventoryConfig.CountTextSize)
	label.TextXAlignment = Enum.TextXAlignment.Right

	return label
end

return table.freeze(InventorySlotElements)
