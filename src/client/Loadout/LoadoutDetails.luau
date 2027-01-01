--!strict
-- Painel da direita: preview parado, nome, atributos (ou descrição) e o botão "Equip" do item
-- visto, com o de compra ao lado quando ele está bloqueado e à venda.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutStats = require(script.Parent.LoadoutStats)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local config = LoadoutConfig.Screen

local MAX_PREVIEW_SIZE = 150
local NAME_SIZE = 22
local NAME_INSET = 8
local EQUIP_TEXT = "EQUIP"
local EQUIPPED_TEXT = "\u{2714} EQUIPPED"
local LOCKED_TEXT = "Reach level {level}"
local PACK_TEXT = "In {pack}"
local BUY_TEXT = "BUY\n{price} ROBUX"
local BUY_TEXT_SIZE = 14
local SHARED_TEXT_SIZE = 12 -- máximo do texto de bloqueio quando divide a linha com a compra
local DESCRIPTION_TEXT_SIZE = 15
local EQUIP_TEXT_SIZE = 22
local INNER_GAP = 6
local SHARED_WIDTH = (config.DetailColumnWidth - INNER_GAP) / 2 -- de cada botão dessa linha

type State = {
	_preview: Frame,
	_icon: ItemIcon.ItemIcon?,
	_itemId: string?,
	_nameLabel: TextLabel,
	_statsFrame: Frame,
	_stats: LoadoutStats.LoadoutStats,
	_description: TextLabel,
	_equipButton: TextButton,
	_equipStroke: UIStroke,
	_equipPulse: Tween,
	_buyButton: TextButton,
	_price: number?, -- com ele, o item bloqueado pode ser comprado
	_isEquipped: boolean,
	_isLocked: boolean,
	_requiredLevel: number,
	_packName: string?, -- com ele, o item bloqueado não depende do nível
	_isDeploying: boolean,
	_connections: { RBXScriptConnection },
}

local LoadoutDetails = {}
LoadoutDetails.__index = LoadoutDetails

export type LoadoutDetails = typeof(setmetatable({} :: State, LoadoutDetails))

-- O preview ocupa a altura que sobra acima dos atributos e do botão. O nome fica por cima dele,
-- para a arma ter mais altura no celular. Devolve onde entra a miniatura e o nome
local function createPreview(heightBelow: number, parent: Instance): (Frame, TextLabel)
	local background = SettingsElements.createFrame(ui.PreviewColor, 0, parent)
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
	nameLabel.TextStrokeTransparency = 0.4
	nameLabel.ZIndex = 2

	return holder, nameLabel
end

-- Preso ao pé da coluna, a uma distância dada
local function placeAtBottom(object: GuiObject, offset: number, height: number)
	object.AnchorPoint = Vector2.new(0, 1)
	object.Position = UDim2.new(0, 0, 1, -offset)
	object.Size = UDim2.new(1, 0, 0, height)
end

-- Ancorado no meio, para pulsar sem sair do lugar
local function createEquipButton(parent: Instance): TextButton
	local button = LoadoutElements.createCardButton("Equip", parent)
	button.AnchorPoint = Vector2.one / 2
	button.Position = UDim2.new(0.5, 0, 1, -config.EquipHeight / 2)
	button.Size = UDim2.new(1, 0, 0, config.EquipHeight)
	button.FontFace = menu.TitleFont
	button.TextSize = EQUIP_TEXT_SIZE

	return button
end

local function createPulse(button: GuiObject): Tween
	local scale = Instance.new("UIScale")
	scale.Parent = button

	local info = TweenInfo.new(
		config.EquipPulseDuration,
		Enum.EasingStyle.Sine,
		Enum.EasingDirection.InOut,
		-1,
		true
	)

	return TweenService:Create(scale, info, { Scale = config.EquipPulseScale })
end

-- Na metade direita da linha do "Equip", para o preview não perder altura no celular
local function createBuyButton(parent: Instance): TextButton
	local button = LoadoutElements.createCardButton("Buy", parent)
	button.AnchorPoint = Vector2.one
	button.Position = UDim2.fromScale(1, 1)
	button.Size = UDim2.new(0.5, -INNER_GAP / 2, 0, config.EquipHeight)
	button.BackgroundColor3 = ui.DeployColor
	button.BackgroundTransparency = 0
	button.FontFace = menu.TitleFont
	button.TextSize = BUY_TEXT_SIZE
	button.ZIndex = 2
	button.TextColor3 = menu.TextColor
	button.Visible = false

	return button
end

-- Ocupa o lugar dos atributos nos itens sem eles
local function createDescription(offset: number, height: number, parent: Instance): TextLabel
	local label = SettingsElements.createLabel("", DESCRIPTION_TEXT_SIZE, parent)
	label.Name = "Description"
	label.TextColor3 = ui.MutedTextColor
	label.TextWrapped = true
	label.TextYAlignment = Enum.TextYAlignment.Top
	placeAtBottom(label, offset, height)

	return label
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

	local equipButton = createEquipButton(parent)

	return setmetatable({
		_preview = preview,
		_nameLabel = nameLabel,
		_statsFrame = statsFrame,
		_stats = LoadoutStats.new(statsFrame),
		_description = createDescription(statsOffset, statsHeight, parent),
		_equipButton = equipButton,
		_equipStroke = SettingsElements.addBorder(ui.BorderColor, equipButton),
		_equipPulse = createPulse(equipButton),
		_buyButton = createBuyButton(parent),
		_price = nil :: number?,
		_isEquipped = false,
		_isLocked = false,
		_requiredLevel = 0,
		_packName = nil :: string?,
		_isDeploying = false,
		_connections = {} :: { RBXScriptConnection },
	}, LoadoutDetails) :: LoadoutDetails
end

local function showItem(self: LoadoutDetails, item: LoadoutCatalog.Item)
	if self._itemId == item.Id then
		return
	end

	if self._icon then
		self._icon:Destroy()
	end
	self._itemId = item.Id
	self._icon = ItemIcon.new(item.Id, ViewModelConfig.Items[item.Id], self._preview)
	self._nameLabel.Text = string.upper(item.DisplayName)

	local weapon = item.Weapon
	self._statsFrame.Visible = weapon ~= nil
	self._description.Visible = weapon == nil
	self._description.Text = item.Description or ""
	if weapon then
		self._stats:show(weapon)
	end
end

local function getButtonText(self: LoadoutDetails): string
	if self._isEquipped then
		return EQUIPPED_TEXT
	end
	if self._isLocked and self._packName then
		return (string.gsub(PACK_TEXT, "{pack}", self._packName))
	end
	if self._isLocked then
		return (string.gsub(LOCKED_TEXT, "{level}", tostring(self._requiredLevel)))
	end

	return EQUIP_TEXT
end

-- Sem compra durante o "Deploy", como o "Equip"
local function refreshBuyButton(self: LoadoutDetails)
	local price = if self._isLocked then self._price else nil
	local isShared = price ~= nil
	local equipButton = self._equipButton

	equipButton.Position = UDim2.new(
		if isShared then 0.25 else 0.5,
		if isShared then -INNER_GAP / 4 else 0,
		1,
		-config.EquipHeight / 2
	)
	equipButton.Size = UDim2.new(
		if isShared then 0.5 else 1,
		if isShared then -INNER_GAP / 2 else 0,
		0,
		config.EquipHeight
	)
	equipButton.TextSize = SettingsElements.getFittingTextSize(
		getButtonText(self),
		if isShared then SHARED_TEXT_SIZE else EQUIP_TEXT_SIZE,
		if isShared then SHARED_WIDTH else config.DetailColumnWidth
	)

	self._buyButton.Visible = isShared
	self._buyButton.Active = not self._isDeploying
	self._buyButton.AutoButtonColor = not self._isDeploying
	if price then
		self._buyButton.Text = (string.gsub(BUY_TEXT, "{price}", tostring(price)))
	end
end

-- Disponível, o "Equip" ganha contorno claro e pulsa
local function setHighlighted(self: LoadoutDetails, isHighlighted: boolean, borderColor: Color3)
	self._equipStroke.Color = borderColor
	self._equipStroke.Thickness = if isHighlighted
		then config.ViewedBorderThickness
		else menu.BorderThickness

	if isHighlighted then
		self._equipPulse:Play()
		return
	end

	self._equipPulse:Cancel()
	local scale = self._equipButton:FindFirstChildOfClass("UIScale") :: UIScale
	scale.Scale = 1
end

local function refreshButtons(self: LoadoutDetails)
	refreshBuyButton(self)

	local button = self._equipButton
	local isEquipped = self._isEquipped
	local isLocked = self._isLocked
	local isEnabled = not isEquipped and not isLocked and not self._isDeploying

	button.Active = isEnabled
	button.AutoButtonColor = isEnabled
	button.Text = getButtonText(self)

	if isEquipped then
		button.BackgroundColor3 = ui.CardColor
		button.TextColor3 = menu.TextColor
		setHighlighted(self, false, config.EquippedMarkColor)
		return
	end

	if isEnabled then
		button.BackgroundColor3 = ui.HighlightButtonColor
		button.TextColor3 = ui.DarkTextColor
		setHighlighted(self, true, config.EquipBorderColor)
		return
	end

	button.BackgroundColor3 = ui.DisabledButtonColor
	button.TextColor3 = menu.TextColor
	setHighlighted(self, false, if isLocked then config.LockedColor else ui.BorderColor)
end

function LoadoutDetails.show(
	self: LoadoutDetails,
	item: LoadoutCatalog.Item,
	isEquipped: boolean,
	isLocked: boolean,
	price: number?
)
	showItem(self, item)
	self._isEquipped = isEquipped
	self._isLocked = isLocked
	self._requiredLevel = item.RequiredLevel
	self._packName = item.PackName
	self._price = price
	refreshButtons(self)
end

function LoadoutDetails.setDeploying(self: LoadoutDetails, isDeploying: boolean)
	self._isDeploying = isDeploying
	refreshButtons(self)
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

function LoadoutDetails.onBuyPressed(self: LoadoutDetails, callback: () -> ())
	table.insert(
		self._connections,
		self._buyButton.Activated:Connect(function()
			if self._buyButton.Active then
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
	self._equipPulse:Cancel()
	if self._icon then
		self._icon:Destroy()
		self._icon = nil
	end
end

return LoadoutDetails
