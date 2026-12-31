--!strict
-- Aviso de subida de nível, um pouco acima do centro da tela: o nível novo e, abaixo, um cartão
-- com a miniatura e o nome de cada item liberado. Não captura toques.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeathButtonsState = require(script.Parent.Parent.Loadout.DeathButtonsState)
local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local KillFeedConfig = require(ReplicatedStorage.Shared.KillFeedConfig)
local LevelUpState = require(script.Parent.LevelUpState)
local LoadoutCatalog = require(script.Parent.Parent.Loadout.LoadoutCatalog)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local UnlockModule = require(ReplicatedStorage.Shared.Modules.UnlockModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local config = ProgressionConfig.LevelUp
local menu = SettingsConfig.Menu

local BLOCK_HEIGHT = config.TitleHeight + config.UnlockedHeight + config.CardSize.Y

type State = {
	_screen: ScreenGui,
	_title: TextLabel,
	_unlockedLabel: TextLabel,
	_row: Frame,
	_cards: { Frame },
	_icons: { ItemIcon.ItemIcon },
	_hideThread: thread?,
	_connections: { RBXScriptConnection },
}

local LevelUpNotification = {}
LevelUpNotification.__index = LevelUpNotification

export type LevelUpNotification = typeof(setmetatable({} :: State, LevelUpNotification))

local function createText(
	textSize: number,
	height: number,
	top: number,
	parent: Instance
): TextLabel
	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromOffset(0, top)
	label.Size = UDim2.new(1, 0, 0, height)
	label.BackgroundTransparency = 1
	label.FontFace = menu.TitleFont
	label.TextSize = textSize
	label.TextColor3 = menu.TextColor
	label.TextStrokeColor3 = config.OutlineColor
	label.TextStrokeTransparency = 0
	label.ZIndex = 2
	label.Parent = parent

	return label
end

local function createRow(top: number, parent: Instance): Frame
	local row = Instance.new("Frame")
	row.Position = UDim2.fromOffset(0, top)
	row.Size = UDim2.new(1, 0, 0, config.CardSize.Y)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, config.CardSpacing)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = row

	return row
end

-- Acompanha o tamanho da tela e fica acima da mira ou, se fosse cobrir os botões da tela de morte, abaixo deles
local function fitToScreen(screen: ScreenGui, block: Frame, scale: UIScale)
	local height = screen.AbsoluteSize.Y
	local hudScale = ScreenScaleModule.getScale()
	local ownScale = math.clamp(height / config.ReferenceHeight, 1, config.MaxScale)
	scale.Scale = ScreenScaleModule.combine(ownScale)
	local blockHeight = BLOCK_HEIGHT * scale.Scale
	-- O widget de XP cresce com o HUD, e o limite do topo acompanha
	local top = math.max(config.MinTop * hudScale, height * config.BottomScale - blockHeight)

	local buttons = DeathButtonsState.getBounds()
	if buttons and top < buttons.bottom and top + blockHeight > buttons.top then
		top = buttons.bottom + config.DeathButtonsGap
	end
	block.Position = UDim2.new(0.5, 0, 0, top)
end

function LevelUpNotification.new(playerGui: Instance): LevelUpNotification
	local screen = Instance.new("ScreenGui")
	screen.Name = "LevelUpNotification"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	-- A camada do widget de XP: aparece também por cima da tela de loadout
	screen.DisplayOrder = KillFeedConfig.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Enabled = false

	local block = Instance.new("Frame")
	block.AnchorPoint = Vector2.new(0.5, 0)
	block.Size = UDim2.new(1, 0, 0, BLOCK_HEIGHT)
	block.BackgroundTransparency = 1
	block.Parent = screen

	local title = createText(config.TitleTextSize, config.TitleHeight, 0, block)
	title.TextColor3 = config.TitleColor
	local unlockedLabel =
		createText(config.UnlockedTextSize, config.UnlockedHeight, config.TitleHeight, block)
	unlockedLabel.Text = config.UnlockedText
	local row = createRow(config.TitleHeight + config.UnlockedHeight, block)
	screen.Parent = playerGui

	local scale = Instance.new("UIScale")
	scale.Parent = block
	local function fit()
		fitToScreen(screen, block, scale)
	end
	-- A conexão é desfeita junto com a tela, no Destroy
	screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	local connections = {
		ScreenScaleModule.observe(fit),
		-- Morrer ou renascer com o aviso na tela também o move
		DeathButtonsState.onChanged(fit),
	}

	return setmetatable({
		_screen = screen,
		_title = title,
		_unlockedLabel = unlockedLabel,
		_row = row,
		_cards = {} :: { Frame },
		_icons = {} :: { ItemIcon.ItemIcon },
		_hideThread = nil :: thread?,
		_connections = connections,
	}, LevelUpNotification)
end

local function addCard(self: LevelUpNotification, itemId: string)
	local card = SettingsElements.createFrame(menu.CardColor, config.CardTransparency, self._row)
	SettingsElements.addCorner(card)
	card.Name = itemId
	card.Size = UDim2.fromOffset(config.CardSize.X, config.CardSize.Y)
	card.LayoutOrder = #self._cards + 1

	local iconHolder = Instance.new("Frame")
	iconHolder.AnchorPoint = Vector2.new(0.5, 0)
	iconHolder.Position = UDim2.new(0.5, 0, 0, config.IconTop)
	iconHolder.Size = UDim2.fromOffset(config.IconSize, config.IconSize)
	iconHolder.BackgroundTransparency = 1
	iconHolder.Parent = card

	local name = string.upper(LoadoutCatalog.Items[itemId].DisplayName)
	local label = SettingsElements.createLabel(name, config.NameTextSize, card)
	label.Position = UDim2.new(0, 0, 1, -config.NameHeight)
	label.Size = UDim2.new(1, 0, 0, config.NameHeight)
	label.FontFace = menu.TitleFont
	label.TextStrokeColor3 = config.OutlineColor
	label.TextStrokeTransparency = 0
	label.ZIndex = 2
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextTruncate = Enum.TextTruncate.AtEnd

	table.insert(self._cards, card)
	table.insert(self._icons, ItemIcon.new(itemId, ViewModelConfig.Items[itemId], iconHolder))
end

local function clearCards(self: LevelUpNotification)
	for _, icon in self._icons do
		icon:Destroy()
	end
	for _, card in self._cards do
		card:Destroy()
	end
	table.clear(self._icons)
	table.clear(self._cards)
end

local function cancelHide(self: LevelUpNotification)
	if self._hideThread then
		task.cancel(self._hideThread)
		self._hideThread = nil
	end
end

function LevelUpNotification.hide(self: LevelUpNotification)
	cancelHide(self)
	clearCards(self)
	self._screen.Enabled = false
	LevelUpState.setVisible(false)
end

-- Outra subida com o aviso na tela soma os itens aos que já estão nele e reinicia o tempo
function LevelUpNotification.show(self: LevelUpNotification, previousLevel: number, level: number)
	cancelHide(self)
	for _, itemId in UnlockModule.getUnlockedBetween(previousLevel, level) do
		addCard(self, itemId)
	end

	self._title.Text = (string.gsub(config.Text, "{level}", tostring(level)))
	self._unlockedLabel.Visible = #self._cards > 0
	self._screen.Enabled = true
	LevelUpState.setVisible(true)
	self._hideThread = task.delay(config.Duration, function()
		self._hideThread = nil
		self:hide()
	end)
end

function LevelUpNotification.Destroy(self: LevelUpNotification)
	self:hide()
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._screen:Destroy()
end

return LevelUpNotification
