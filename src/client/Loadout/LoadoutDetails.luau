--!strict
-- Painel da direita, no formato de lista e palco: em cima, o palco com o item visto; abaixo dele, o
-- nome com a classe, os atributos (ou a descrição) na largura toda e, no pé, a linha dos botões.
-- Bloqueado, o item escurece sobre uma faixa do que o libera, e o botão de compra entra ao lado do
-- de bloqueio quando ele está à venda.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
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

local NAME_SIZE = 18
local EQUIP_TEXT = "EQUIP"
local EQUIPPED_TEXT = "\u{2714} EQUIPPED"
local LOCKED_TEXT = "REACH LEVEL {level}"
local PACK_TEXT = "IN {pack}"
local BUY_TEXT = "BUY R$ {price}"
local BAND_TEXT = "LOCKED \u{00B7} {requirement}"
local BAND_LEVEL_TEXT = "LEVEL {level}"
local BAND_TEXT_SIZE = 11
local BAND_LOCK_WIDTH = 26 -- área do cadeado, à esquerda do texto da faixa
local SHARED_TEXT_SIZE = 12 -- máximo dos textos quando a compra divide a linha com o bloqueio
local DESCRIPTION_TEXT_SIZE = 12
local EQUIP_TEXT_SIZE = 15
local NAME_GAP = 4 -- entre o nome e os atributos
local STAGE_GAP = 2 -- entre o palco e o nome
local UNTINTED = Color3.new(1, 1, 1)

-- Do pé do painel para cima: botões, atributos e nome. O palco fica com a altura que sobra
local STATS_HEIGHT = #LoadoutConfig.Stats * config.StatRowHeight
local ACTIONS_BOTTOM = config.DetailGap
local STATS_BOTTOM = ACTIONS_BOTTOM + config.EquipHeight + config.DetailGap
local NAME_BOTTOM = STATS_BOTTOM + STATS_HEIGHT + NAME_GAP
local STAGE_BOTTOM = NAME_BOTTOM + config.NameHeight + STAGE_GAP
-- Largura da linha dos botões na menor janela: o texto que cabe nela cabe em qualquer tela
local MIN_ACTIONS_WIDTH = config.MinSize.X * (1 - config.ListColumnScale)
	- config.Padding * 1.5
	- config.DetailInset * 2

type LockBand = {
	band: Frame,
	lock: Frame,
	label: TextLabel,
}

type State = {
	_preview: Frame,
	_icon: ItemIcon.ItemIcon?,
	_itemId: string?,
	_nameLabel: TextLabel,
	_categoryLabel: TextLabel,
	_lockBand: LockBand,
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

local function createPanel(parent: Instance): Frame
	local panel = SettingsElements.createCard(config.DetailPanelColor, parent)
	panel.Name = "Panel"
	panel.Size = UDim2.fromScale(1, 1)

	return panel
end

-- Preso ao pé do painel, a bottom pixels dele e a inset das laterais
local function placeAboveFoot(object: GuiObject, bottom: number, height: number, inset: number)
	object.AnchorPoint = Vector2.new(0, 1)
	object.Position = UDim2.new(0, inset, 1, -bottom)
	object.Size = UDim2.new(1, -inset * 2, 0, height)
end

local function createArea(name: string, panel: Instance): Frame
	local area = Instance.new("Frame")
	area.Name = name
	area.BackgroundTransparency = 1
	area.Parent = panel

	return area
end

-- O item fica direto sobre o painel, na altura que sobra acima do nome
local function createStage(panel: Instance): Frame
	local stage = createArea("Stage", panel)
	stage.Size = UDim2.new(1, 0, 1, -STAGE_BOTTOM)
	stage.ClipsDescendants = true

	return stage
end

-- Bloqueado, o item sobe e encolhe para a faixa só passar por cima do pé dele
local function placeIconHolder(holder: GuiObject, isLocked: boolean)
	local inset = config.PreviewInset * 2
	local reserved = if isLocked then config.LockBandHeight * (1 - config.LockBandOverlap) else 0

	holder.Position = UDim2.new(0.5, 0, 0.5, -reserved / 2)
	holder.Size = UDim2.new(1, -inset, 1, -(inset + reserved))
end

-- Onde entra a miniatura: larga como uma arma vista de lado e o maior que couber no palco
local function createIconHolder(stage: Instance): Frame
	local holder = createArea("Preview", stage)
	holder.AnchorPoint = Vector2.one / 2
	placeIconHolder(holder, false)

	local constraint = Instance.new("UIAspectRatioConstraint")
	constraint.AspectRatio = config.PreviewAspectRatio
	constraint.Parent = holder

	return holder
end

-- No pé do palco, de uma borda à outra do painel, com o cadeado e o que libera o item
local function createLockBand(stage: Instance): LockBand
	local band = SettingsElements.createFrame(config.LockedColor, 0, stage)
	band.Name = "LockBand"
	band.AnchorPoint = Vector2.new(0, 1)
	band.Position = UDim2.fromScale(0, 1)
	band.Size = UDim2.new(1, 0, 0, config.LockBandHeight)
	band.ZIndex = 4
	band.Visible = false

	local lock = createArea("Lock", band)
	lock.Size = UDim2.new(0, BAND_LOCK_WIDTH, 1, 0)
	LoadoutElements.createLock(UDim.new(0.5, 0), lock)

	local label = SettingsElements.createLabel("", BAND_TEXT_SIZE, band)
	label.FontFace = menu.TitleFont
	label.Size = UDim2.fromScale(1, 1)
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextStrokeTransparency = 0.5

	return { band = band, lock = lock, label = label }
end

-- Da largura do próprio texto, para a classe vir logo depois do nome
local function createRowLabel(textSize: number, order: number, row: Instance): TextLabel
	local label = SettingsElements.createLabel("", textSize, row)
	label.LayoutOrder = order
	label.Size = UDim2.fromScale(0, 1)
	label.AutomaticSize = Enum.AutomaticSize.X

	return label
end

-- O nome em destaque e, ao lado, a classe do item, menor e no meio da altura dele
local function createNameRow(panel: Instance): (TextLabel, TextLabel)
	local row = createArea("Name", panel)
	placeAboveFoot(row, NAME_BOTTOM, config.NameHeight, config.DetailTextInset)

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(0, config.CategoryGap)
	layout.Parent = row

	local name = createRowLabel(NAME_SIZE, 1, row)
	name.FontFace = menu.TitleFont
	local category = createRowLabel(config.CategoryTextSize, 2, row)
	category.TextColor3 = ui.MutedTextColor

	return name, category
end

local function createStatsFrame(panel: Instance): Frame
	local frame = createArea("Stats", panel)
	placeAboveFoot(frame, STATS_BOTTOM, STATS_HEIGHT, config.DetailTextInset)

	return frame
end

-- Ocupa o lugar dos atributos nos itens sem eles
local function createDescription(panel: Instance): TextLabel
	local label = SettingsElements.createLabel("", DESCRIPTION_TEXT_SIZE, panel)
	label.Name = "Description"
	label.TextColor3 = ui.MutedTextColor
	label.TextWrapped = true
	label.TextYAlignment = Enum.TextYAlignment.Top
	placeAboveFoot(label, STATS_BOTTOM, STATS_HEIGHT, config.DetailTextInset)

	return label
end

-- Linha dos botões, no pé do painel
local function createActions(panel: Instance): Frame
	local actions = createArea("Actions", panel)
	placeAboveFoot(actions, ACTIONS_BOTTOM, config.EquipHeight, config.DetailInset)

	return actions
end

-- Ancorado no meio, para pulsar sem sair do lugar
local function createEquipButton(actions: Instance): TextButton
	local button = LoadoutElements.createCardButton("Equip", actions)
	button.AnchorPoint = Vector2.one / 2
	button.FontFace = menu.TitleFont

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

-- À direita do botão de bloqueio, com o resto da linha
local function createBuyButton(actions: Instance): TextButton
	local button = LoadoutElements.createCardButton("Buy", actions)
	button.AnchorPoint = Vector2.new(1, 0.5)
	button.Position = UDim2.fromScale(1, 0.5)
	button.Size = UDim2.new(1 - config.LockButtonScale, -config.ActionGap / 2, 1, 0)
	button.BackgroundColor3 = ui.DeployColor
	button.BackgroundTransparency = 0
	button.FontFace = menu.TitleFont
	button.TextColor3 = menu.TextColor
	button.Visible = false
	SettingsElements.addBorder(ui.BorderColor, button)

	return button
end

function LoadoutDetails.new(parent: Instance): LoadoutDetails
	local panel = createPanel(parent)
	local stage = createStage(panel)
	local nameLabel, categoryLabel = createNameRow(panel)
	local statsFrame = createStatsFrame(panel)
	local actions = createActions(panel)
	local equipButton = createEquipButton(actions)

	return setmetatable({
		_preview = createIconHolder(stage),
		_nameLabel = nameLabel,
		_categoryLabel = categoryLabel,
		_lockBand = createLockBand(stage),
		_statsFrame = statsFrame,
		_stats = LoadoutStats.new(statsFrame),
		_description = createDescription(panel),
		_equipButton = equipButton,
		_equipStroke = SettingsElements.addBorder(ui.BorderColor, equipButton),
		_equipPulse = createPulse(equipButton),
		_buyButton = createBuyButton(actions),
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
	local weapon = item.Weapon
	self._itemId = item.Id
	self._icon = ItemIcon.new(item.Id, ViewModelConfig.Items[item.Id], self._preview, {
		Framing = if weapon then InventoryConfig.Icon.WideWeaponFraming else nil,
		AspectRatio = config.PreviewAspectRatio,
	})
	self._nameLabel.Text = string.upper(item.DisplayName)
	self._categoryLabel.Text = item.Category

	self._statsFrame.Visible = weapon ~= nil
	self._description.Visible = weapon == nil
	self._description.Text = item.Description or ""
	if weapon then
		self._stats:show(weapon)
	end
end

local function getRequirementText(self: LoadoutDetails): string
	if self._packName then
		return string.upper(self._packName)
	end

	return (string.gsub(BAND_LEVEL_TEXT, "{level}", tostring(self._requiredLevel)))
end

-- A miniatura escurece, sem fundo atrás dela, e abre espaço para a faixa. O cadeado fica logo
-- antes do texto dela, que é centralizado
local function refreshLock(self: LoadoutDetails)
	local lockBand = self._lockBand
	lockBand.band.Visible = self._isLocked
	placeIconHolder(self._preview, self._isLocked)
	if self._icon then
		self._icon:setTint(if self._isLocked then config.LockedIconColor else UNTINTED)
	end
	if not self._isLocked then
		return
	end

	local text = (string.gsub(BAND_TEXT, "{requirement}", getRequirementText(self)))
	local textWidth = (utf8.len(text) or #text) * BAND_TEXT_SIZE * ui.FontCharacterWidth
	lockBand.label.Text = text
	lockBand.lock.Position = UDim2.new(0.5, -(textWidth / 2 + BAND_LOCK_WIDTH), 0, 0)
end

local function getButtonText(self: LoadoutDetails): string
	if self._isEquipped then
		return EQUIPPED_TEXT
	end
	if self._isLocked and self._packName then
		return (string.gsub(PACK_TEXT, "{pack}", string.upper(self._packName)))
	end
	if self._isLocked then
		return (string.gsub(LOCKED_TEXT, "{level}", tostring(self._requiredLevel)))
	end

	return EQUIP_TEXT
end

-- Sozinho, o "Equip" ocupa a linha inteira; com a compra, divide a linha com ela. Sem compra
-- durante o "Deploy", como o "Equip"
local function refreshBuyButton(self: LoadoutDetails)
	local price = if self._isLocked then self._price else nil
	local isShared = price ~= nil
	local widthScale = if isShared then config.LockButtonScale else 1
	local widthOffset = if isShared then -config.ActionGap / 2 else 0
	local equipButton = self._equipButton
	local buyButton = self._buyButton

	equipButton.Position = UDim2.new(widthScale / 2, widthOffset / 2, 0.5, 0)
	equipButton.Size = UDim2.new(widthScale, widthOffset, 1, 0)
	equipButton.TextSize = SettingsElements.getFittingTextSize(
		getButtonText(self),
		if isShared then SHARED_TEXT_SIZE else EQUIP_TEXT_SIZE,
		MIN_ACTIONS_WIDTH * widthScale + widthOffset
	)

	buyButton.Visible = isShared
	buyButton.Active = not self._isDeploying
	buyButton.AutoButtonColor = not self._isDeploying
	if price then
		local text = (string.gsub(BUY_TEXT, "{price}", tostring(price)))
		buyButton.Text = text
		buyButton.TextSize = SettingsElements.getFittingTextSize(
			text,
			SHARED_TEXT_SIZE,
			MIN_ACTIONS_WIDTH * (1 - widthScale) + widthOffset
		)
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
	refreshLock(self)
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
