--!strict
-- Peças visuais de um slot. Só constrói; o estado é do InventorySlot.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)

local InventorySlotElements = {}

local function addCorner(parent: Instance, radius: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function createText(textSize: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = ""
	label.TextColor3 = InventoryConfig.TextColor
	label.TextSize = textSize
	label.TextStrokeTransparency = InventoryConfig.TextStrokeTransparency
	label.ZIndex = 4
	label.Parent = parent

	return label
end

-- Mesmo o reservado é um botão, para o toque nele não chegar ao item na mão
function InventorySlotElements.createButton(
	isReserved: boolean,
	order: number,
	parent: Instance
): TextButton
	local button = Instance.new("TextButton")
	button.Name = `Slot{order}`
	button.LayoutOrder = order
	button.Size = UDim2.fromOffset(InventoryConfig.SlotSize, InventoryConfig.SlotSize)
	button.Text = ""
	button.AutoButtonColor = false
	button.BackgroundColor3 = InventoryConfig.BackgroundColor
	button.BackgroundTransparency = if isReserved
		then InventoryConfig.ReservedBackgroundTransparency
		else InventoryConfig.BackgroundTransparency
	button.Parent = parent
	addCorner(button, InventoryConfig.CornerRadius)

	return button
end

function InventorySlotElements.createStroke(isReserved: boolean, parent: Instance): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = InventoryConfig.BorderColor
	stroke.Thickness = InventoryConfig.BorderThickness
	stroke.Transparency = if isReserved
		then InventoryConfig.ReservedBorderTransparency
		else InventoryConfig.BorderTransparency
	stroke.Parent = parent

	return stroke
end

function InventorySlotElements.createBadge(number: number, parent: Instance): TextLabel
	local config = InventoryConfig.Badge
	local badge = createText(config.TextSize, parent)
	badge.Position = UDim2.fromOffset(config.Offset, config.Offset)
	badge.Size = UDim2.fromOffset(config.Size, config.Size)
	badge.BackgroundColor3 = config.Color
	badge.BackgroundTransparency = 0
	badge.TextColor3 = config.TextColor
	badge.TextStrokeTransparency = 1
	badge.Text = tostring(number)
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

function InventorySlotElements.createReservedLabel(text: string, parent: Instance)
	local label = createText(InventoryConfig.ReservedTextSize, parent)
	label.Size = UDim2.fromScale(1, 1)
	label.Text = text
	label.TextTransparency = InventoryConfig.ReservedTextTransparency
	label.TextStrokeTransparency = 1
end

return table.freeze(InventorySlotElements)
