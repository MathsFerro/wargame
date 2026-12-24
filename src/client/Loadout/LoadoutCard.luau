--!strict
-- Cartão provisório de um item do loadout: nome e linhas de atributos.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local CARD_COLOR = Color3.fromRGB(45, 45, 50)
local SELECTED_COLOR = Color3.fromRGB(255, 200, 40)
local TEXT_COLOR = Color3.new(1, 1, 1)
local LOCKED_TEXT_TRANSPARENCY = 0.5
local TITLE_SIZE = 18
local LINE_SIZE = 13
local PADDING = 6
local SELECTED_THICKNESS = 3

local LoadoutCard = {}

local function createLine(text: string, textSize: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
	-- As linhas aparecem na ordem em que foram criadas
	label.LayoutOrder = #parent:GetChildren()
	label.Size = UDim2.new(1, 0, 0, textSize + 2)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = TEXT_COLOR
	label.TextSize = textSize
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = parent

	return label
end

local function createFrame(name: string, parent: Instance): TextButton
	local card = Instance.new("TextButton")
	card.Name = name
	card.Size = UDim2.fromScale(1, 0)
	card.AutomaticSize = Enum.AutomaticSize.Y
	card.BackgroundColor3 = CARD_COLOR
	card.Text = ""
	card.Parent = parent

	Instance.new("UICorner").Parent = card
	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = card

	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, PADDING)
	padding.PaddingBottom = UDim.new(0, PADDING)
	padding.Parent = card

	return card
end

local function describe(weapon: WeaponConfig.Weapon): { string }
	return {
		`Damage: {weapon.BodyDamage} (head {weapon.HeadDamage})`,
		`Block damage: {weapon.BlockDamage}`,
		`Fire rate: {weapon.FireRate}/s`,
		`Magazine: {weapon.MagazineSize}`,
		`Reload: {weapon.ReloadDuration}s`,
		`Range: {weapon.Range} studs`,
	}
end

function LoadoutCard.createWeapon(weapon: WeaponConfig.Weapon, parent: Instance): TextButton
	local card = createFrame(weapon.Id, parent)
	createLine(weapon.DisplayName, TITLE_SIZE, card)
	for _, text in describe(weapon) do
		createLine(text, LINE_SIZE, card)
	end

	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = SELECTED_COLOR
	stroke.Thickness = SELECTED_THICKNESS
	stroke.Enabled = false
	stroke.Parent = card

	return card
end

function LoadoutCard.createLocked(name: string, text: string, parent: Instance)
	local card = createFrame(name, parent)
	card.Active = false
	card.AutoButtonColor = false
	createLine(text, TITLE_SIZE, card).TextTransparency = LOCKED_TEXT_TRANSPARENCY
end

function LoadoutCard.setSelected(card: TextButton, isSelected: boolean)
	local stroke = card:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Enabled = isSelected
	end
end

return table.freeze(LoadoutCard)
