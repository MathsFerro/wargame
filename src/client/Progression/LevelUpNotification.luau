--!strict
-- Aviso de subida de nível, um pouco acima do centro da tela: o nível novo e, abaixo, um cartão
-- com a miniatura e o nome de cada item liberado. Com o resultado da partida na tela, vai para
-- baixo da janela dele. Não captura toques.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeathButtonsState = require(script.Parent.Parent.Loadout.DeathButtonsState)
local ItemIcon = require(script.Parent.Parent.Inventory.ItemIcon)
local KillFeedConfig = require(ReplicatedStorage.Shared.KillFeedConfig)
local LevelUpState = require(script.Parent.LevelUpState)
local LoadoutCatalog = require(script.Parent.Parent.Loadout.LoadoutCatalog)
local MatchResultState = require(script.Parent.Parent.Match.MatchResultState)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local UiConfig = require(ReplicatedStorage.Shared.UiConfig)
local UnlockModule = require(ReplicatedStorage.Shared.Modules.UnlockModule)
local ViewModelConfig = require(ReplicatedStorage.Shared.ViewModelConfig)

local config = ProgressionConfig.LevelUp
local menu = SettingsConfig.Menu

local TEXT_HEIGHT = config.TitleHeight + config.UnlockedHeight
local BLOCK_HEIGHT = TEXT_HEIGHT + config.CardSize.Y

type State = {
	_screen: ScreenGui,
	_block: Frame,
	_scale: UIScale,
	_panel: Frame,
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

local function createText(textSize: number, parent: Instance): TextLabel
	local label = Instance.new("TextLabel")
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

local function createRow(parent: Instance): Frame
	local row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.ZIndex = 2
	row.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, config.CardSpacing)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = row

	return row
end

-- O fator do aviso sem limite de espaço: acompanha o tamanho da tela
local function getOwnScale(screen: ScreenGui): number
	local ownScale = math.clamp(screen.AbsoluteSize.Y / config.ReferenceHeight, 1, config.MaxScale)

	return ScreenScaleModule.combine(ownScale)
end

-- Fica acima da mira ou, se fosse cobrir os botões da tela de morte, abaixo deles
local function fitAboveCenter(self: LevelUpNotification)
	self._panel.Visible = false
	self._block.Size = UDim2.new(1, 0, 0, BLOCK_HEIGHT)
	self._title.Position = UDim2.new()
	self._title.Size = UDim2.new(1, 0, 0, config.TitleHeight)
	self._unlockedLabel.Position = UDim2.fromOffset(0, config.TitleHeight)
	self._unlockedLabel.Size = UDim2.new(1, 0, 0, config.UnlockedHeight)
	self._row.Position = UDim2.fromOffset(0, TEXT_HEIGHT)
	self._row.Size = UDim2.new(1, 0, 0, config.CardSize.Y)

	local scale = getOwnScale(self._screen)
	self._scale.Scale = scale
	local blockHeight = BLOCK_HEIGHT * scale
	-- O widget de XP cresce com o HUD, e o limite do topo acompanha
	local top = math.max(
		config.MinTop * ScreenScaleModule.getScale(),
		self._screen.AbsoluteSize.Y * config.BottomScale - blockHeight
	)

	local buttons = DeathButtonsState.getBounds()
	if buttons and top < buttons.bottom and top + blockHeight > buttons.top then
		top = buttons.bottom + config.DeathButtonsGap
	end
	self._block.Position = UDim2.new(0.5, 0, 0, top)
end

-- Em uma linha, para não cobrir o resultado nem a votação: os cartões ao lado do texto
local function fitBelowResult(self: LevelUpNotification, area: MatchResultState.FreeArea)
	local layout = config.BelowResult
	local padding = layout.Padding
	local cardCount = #self._cards
	local cardsWidth = cardCount * (config.CardSize.X + config.CardSpacing) - config.CardSpacing
	local contentWidth = layout.TextWidth
	local contentHeight = config.TitleHeight
	local textTop = padding
	if cardCount > 0 then
		contentWidth += layout.Gap + cardsWidth
		contentHeight = config.CardSize.Y
		textTop += (contentHeight - TEXT_HEIGHT) / 2
	end

	local width = contentWidth + padding * 2
	local height = contentHeight + padding * 2
	self._panel.Visible = true
	self._block.Size = UDim2.fromOffset(width, height)
	self._title.Position = UDim2.fromOffset(padding, textTop)
	self._title.Size = UDim2.fromOffset(layout.TextWidth, config.TitleHeight)
	self._unlockedLabel.Position = UDim2.fromOffset(padding, textTop + config.TitleHeight)
	self._unlockedLabel.Size = UDim2.fromOffset(layout.TextWidth, config.UnlockedHeight)
	self._row.Position = UDim2.fromOffset(padding + layout.TextWidth + layout.Gap, padding)
	self._row.Size = UDim2.fromOffset(math.max(cardsWidth, 0), config.CardSize.Y)

	local freeHeight = area.bottom - area.top - layout.Margin * 2
	local scale = math.min(getOwnScale(self._screen), area.width / width, freeHeight / height)
	self._scale.Scale = scale
	local top = (area.top + area.bottom - height * scale) / 2 - self._screen.AbsolutePosition.Y
	self._block.Position = UDim2.new(0.5, 0, 0, top)
end

local function fitToScreen(self: LevelUpNotification)
	local area = MatchResultState.getFreeArea()
	if area then
		fitBelowResult(self, area)
		return
	end

	fitAboveCenter(self)
end

local function createBlock(screen: ScreenGui): (Frame, UIScale)
	local block = Instance.new("Frame")
	block.AnchorPoint = Vector2.new(0.5, 0)
	block.BackgroundTransparency = 1
	block.Parent = screen

	local scale = Instance.new("UIScale")
	scale.Parent = block

	return block, scale
end

-- A posição e o tamanho de cada parte vêm do fitToScreen
function LevelUpNotification.new(playerGui: Instance): LevelUpNotification
	local screen = Instance.new("ScreenGui")
	screen.Name = "LevelUpNotification"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	-- A camada do widget de XP: aparece também por cima da tela de loadout
	screen.DisplayOrder = KillFeedConfig.DisplayOrder
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.Enabled = false

	local block, scale = createBlock(screen)
	-- O fundo da linha abaixo do resultado, que pode ter a tela de loadout por trás
	local panel = SettingsElements.createCard(UiConfig.BodyColor, block)
	panel.Size = UDim2.fromScale(1, 1)
	local title = createText(config.TitleTextSize, block)
	title.TextColor3 = config.TitleColor
	local unlockedLabel = createText(config.UnlockedTextSize, block)
	unlockedLabel.Text = config.UnlockedText
	local row = createRow(block)
	screen.Parent = playerGui

	local self = setmetatable({
		_screen = screen,
		_block = block,
		_scale = scale,
		_panel = panel,
		_title = title,
		_unlockedLabel = unlockedLabel,
		_row = row,
		_cards = {} :: { Frame },
		_icons = {} :: { ItemIcon.ItemIcon },
		_hideThread = nil :: thread?,
		_connections = {} :: { RBXScriptConnection },
	}, LevelUpNotification)

	local function fit()
		fitToScreen(self)
	end
	self._connections = {
		screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit),
		ScreenScaleModule.observe(fit),
		-- Morrer, renascer ou a partida acabar com o aviso na tela também o move
		DeathButtonsState.onChanged(fit),
		MatchResultState.onChanged(fit),
	}

	return self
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
	fitToScreen(self)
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
