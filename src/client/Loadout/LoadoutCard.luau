--!strict
-- Cartão de uma arma: miniatura, nome, marca de equipada, destaque do cartão visto e o estado
-- bloqueado com preço.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local ICON_SIZE = 80
local NAME_HEIGHT = 24
local NAME_SIZE = 16
local TEXT_INSET = 8
local MARK_TEXT = "EQUIPPED"
local MARK_SIZE = Vector2.new(60, 16)
local MARK_TEXT_SIZE = 11
local LOCK_BODY_SIZE = Vector2.new(22, 17)
local LOCK_SHACKLE_SIZE = 14
local LOCK_SHACKLE_THICKNESS = 3
local PRICE_SIZE = Vector2.new(64, 20)
local PRICE_TEXT_SIZE = 14

type State = {
	_button: TextButton,
	_stroke: UIStroke,
	_mark: TextLabel,
	_icon: ItemIcon.ItemIcon,
	_connections: { RBXScriptConnection },
}

local LoadoutCard = {}
LoadoutCard.__index = LoadoutCard

export type LoadoutCard = typeof(setmetatable({} :: State, LoadoutCard))

local function createIconHolder(parent: Instance): Frame
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.one / 2
	holder.Position = UDim2.new(0.5, 0, 0.5, -NAME_HEIGHT / 3)
	holder.Size = UDim2.fromOffset(ICON_SIZE, ICON_SIZE)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	return holder
end

local function createName(text: string, parent: Instance)
	local label = SettingsElements.createLabel(text, NAME_SIZE, parent)
	label.Position = UDim2.new(0, TEXT_INSET, 1, -NAME_HEIGHT)
	label.Size = UDim2.new(1, -TEXT_INSET * 2, 0, NAME_HEIGHT)
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.ZIndex = 2
end

local function createEquippedMark(parent: Instance): TextLabel
	local mark = SettingsElements.createLabel(MARK_TEXT, MARK_TEXT_SIZE, parent)
	mark.Position = UDim2.fromOffset(TEXT_INSET / 2, TEXT_INSET / 2)
	mark.Size = UDim2.fromOffset(MARK_SIZE.X, MARK_SIZE.Y)
	mark.BackgroundColor3 = config.EquippedMarkColor
	mark.BackgroundTransparency = 0
	mark.TextXAlignment = Enum.TextXAlignment.Center
	mark.Visible = false
	mark.ZIndex = 2
	SettingsElements.addCorner(mark)

	return mark
end

-- Cadeado desenhado por código, para não depender de imagem
local function createLock(parent: Instance)
	local body = SettingsElements.createFrame(menu.AccentColor, 0, parent)
	body.AnchorPoint = Vector2.new(0.5, 0)
	body.Position = UDim2.new(0.5, 0, 0.5, -NAME_HEIGHT / 3)
	body.Size = UDim2.fromOffset(LOCK_BODY_SIZE.X, LOCK_BODY_SIZE.Y)
	body.ZIndex = 4
	SettingsElements.addCorner(body)

	-- Só o contorno redondo aparece; a metade de baixo fica atrás do corpo
	local shackle = SettingsElements.createFrame(menu.AccentColor, 1, parent)
	shackle.AnchorPoint = Vector2.one / 2
	shackle.Position = body.Position
	shackle.Size = UDim2.fromOffset(LOCK_SHACKLE_SIZE, LOCK_SHACKLE_SIZE)
	shackle.ZIndex = 3

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = shackle
	local stroke = Instance.new("UIStroke")
	stroke.Color = menu.AccentColor
	stroke.Thickness = LOCK_SHACKLE_THICKNESS
	stroke.Parent = shackle
end

function LoadoutCard.new(weapon: WeaponConfig.Weapon, parent: Instance): LoadoutCard
	local button = LoadoutElements.createCardButton(weapon.Id, parent)
	button.LayoutOrder = weapon.MenuOrder
	local stroke = SettingsElements.addBorder(menu.BorderColor, button)
	createName(string.upper(weapon.DisplayName), button)
	local item = ViewModelConfig.Items[weapon.Id]

	return setmetatable({
		_button = button,
		_stroke = stroke,
		_mark = createEquippedMark(button),
		_icon = ItemIcon.new(weapon.Id, item, createIconHolder(button)),
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutCard)
end

function LoadoutCard.onPressed(self: LoadoutCard, callback: () -> ())
	table.insert(
		self._connections,
		self._button.Activated:Connect(function()
			callback()
		end)
	)
end

function LoadoutCard.setVisible(self: LoadoutCard, isVisible: boolean)
	self._button.Visible = isVisible
end

function LoadoutCard.setViewed(self: LoadoutCard, isViewed: boolean)
	self._stroke.Color = if isViewed then menu.AccentColor else menu.BorderColor
	self._button.BackgroundColor3 = if isViewed then menu.SelectedCardColor else menu.CardColor
end

function LoadoutCard.setEquipped(self: LoadoutCard, isEquipped: boolean)
	self._mark.Visible = isEquipped
end

-- Cadeado e preço. Nenhuma arma usa até existir a compra
function LoadoutCard.setLocked(self: LoadoutCard, price: number)
	createLock(self._button)

	local tag = LoadoutElements.createCoinAmount(price, PRICE_TEXT_SIZE, self._button)
	tag.Name = "Price"
	tag.AnchorPoint = Vector2.new(1, 0)
	tag.Position = UDim2.new(1, -TEXT_INSET / 2, 0, TEXT_INSET / 2)
	tag.Size = UDim2.fromOffset(PRICE_SIZE.X, PRICE_SIZE.Y)
	tag.ZIndex = 3
end

function LoadoutCard.Destroy(self: LoadoutCard)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._icon:Destroy()
	self._button:Destroy()
end

return LoadoutCard
