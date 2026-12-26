--!strict
-- Painel da direita: preview parado, nome, atributos e o botão "Equip" da arma vista.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutStats = require(script.Parent.LoadoutStats)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local MAX_PREVIEW_SIZE = 130
local NAME_SIZE = 22
local NAME_INSET = 8
local EQUIP_TEXT = "EQUIP"
local EQUIPPED_TEXT = "EQUIPPED"
local EQUIP_TEXT_SIZE = 18
local INNER_GAP = 4

type State = {
	_preview: Frame,
	_icon: ItemIcon.ItemIcon?,
	_weaponId: string?,
	_nameLabel: TextLabel,
	_stats: LoadoutStats.LoadoutStats,
	_equipButton: TextButton,
	_isEquipped: boolean,
	_isDeploying: boolean,
	_connections: { RBXScriptConnection },
}

local LoadoutDetails = {}
LoadoutDetails.__index = LoadoutDetails

export type LoadoutDetails = typeof(setmetatable({} :: State, LoadoutDetails))

-- O preview ocupa a altura que sobra acima dos atributos e do botão. O nome fica por cima dele,
-- para a arma ter mais altura no celular. Devolve onde entra a miniatura e o nome
local function createPreview(heightBelow: number, parent: Instance): (Frame, TextLabel)
	local background = SettingsElements.createFrame(menu.HeaderColor, menu.CardTransparency, parent)
	background.Name = "Preview"
	background.Size = UDim2.new(1, 0, 1, -heightBelow)
	background.ClipsDescendants = true
	SettingsElements.addCorner(background)

	-- Quadrado, como o enquadramento do ItemIcon espera, e da altura do preview para não cortar a
	-- arma no celular
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.one / 2
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromScale(1, 1)
	holder.SizeConstraint = Enum.SizeConstraint.RelativeYY
	holder.BackgroundTransparency = 1
	holder.Parent = background

	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.one * MAX_PREVIEW_SIZE
	constraint.Parent = holder

	local nameLabel = SettingsElements.createLabel("", NAME_SIZE, background)
	nameLabel.FontFace = menu.TitleFont
	nameLabel.Position = UDim2.fromOffset(NAME_INSET, 0)
	nameLabel.Size = UDim2.new(1, -NAME_INSET * 2, 0, config.NameHeight)
	nameLabel.ZIndex = 2

	return holder, nameLabel
end

-- Preso ao pé da coluna, a uma distância dada
local function placeAtBottom(object: GuiObject, offset: number, height: number)
	object.AnchorPoint = Vector2.new(0, 1)
	object.Position = UDim2.new(0, 0, 1, -offset)
	object.Size = UDim2.new(1, 0, 0, height)
end

local function createEquipButton(parent: Instance): TextButton
	local button = LoadoutElements.createCardButton("Equip", parent)
	placeAtBottom(button, 0, config.EquipHeight)
	button.FontFace = menu.TitleFont
	button.TextSize = EQUIP_TEXT_SIZE

	return button
end

function LoadoutDetails.new(parent: Instance): LoadoutDetails
	local statsHeight = #LoadoutConfig.Stats * config.StatRowHeight
	local statsOffset = config.EquipHeight + INNER_GAP
	local preview, nameLabel = createPreview(statsOffset + statsHeight + INNER_GAP, parent)

	local statsFrame = Instance.new("Frame")
	statsFrame.Name = "Stats"
	statsFrame.BackgroundTransparency = 1
	placeAtBottom(statsFrame, statsOffset, statsHeight)
	statsFrame.Parent = parent

	return setmetatable({
		_preview = preview,
		_nameLabel = nameLabel,
		_stats = LoadoutStats.new(statsFrame),
		_equipButton = createEquipButton(parent),
		_isEquipped = false,
		_isDeploying = false,
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutDetails) :: LoadoutDetails
end

local function showWeapon(self: LoadoutDetails, weapon: WeaponConfig.Weapon)
	if self._weaponId == weapon.Id then
		return
	end

	if self._icon then
		self._icon:Destroy()
	end
	self._weaponId = weapon.Id
	self._icon = ItemIcon.new(weapon.Id, ViewModelConfig.Items[weapon.Id], self._preview)
	self._nameLabel.Text = string.upper(weapon.DisplayName)
	self._stats:show(weapon)
end

local function refreshEquipButton(self: LoadoutDetails)
	local button = self._equipButton
	local isEquipped = self._isEquipped
	local isEnabled = not isEquipped and not self._isDeploying

	button.Active = isEnabled
	button.AutoButtonColor = isEnabled
	button.Text = if isEquipped then EQUIPPED_TEXT else EQUIP_TEXT

	if isEquipped then
		button.BackgroundColor3 = menu.CardColor
		button.TextColor3 = menu.AccentColor
		return
	end

	button.BackgroundColor3 = if isEnabled then menu.AccentColor else config.DisabledButtonColor
	button.TextColor3 = if isEnabled then config.DarkTextColor else menu.MutedTextColor
end

function LoadoutDetails.show(self: LoadoutDetails, weapon: WeaponConfig.Weapon, isEquipped: boolean)
	showWeapon(self, weapon)
	self._isEquipped = isEquipped
	refreshEquipButton(self)
end

function LoadoutDetails.setDeploying(self: LoadoutDetails, isDeploying: boolean)
	self._isDeploying = isDeploying
	refreshEquipButton(self)
end

function LoadoutDetails.onEquipPressed(self: LoadoutDetails, callback: () -> ())
	table.insert(
		self._connections,
		self._equipButton.Activated:Connect(function()
			if self._equipButton.Active then
				callback()
			end
		end)
	)
end

function LoadoutDetails.Destroy(self: LoadoutDetails)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	if self._icon then
		self._icon:Destroy()
		self._icon = nil
	end
end

return LoadoutDetails
