--!strict
-- Conteúdo da aba de novidades, só para leitura: o bloco dourado com a versão atual, à esquerda, e a
-- lista com rolagem, à direita. Também decide o selo da aba na tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutElements = require(script.Parent.Parent.Loadout.LoadoutElements)
local TileElements = require(script.Parent.Parent.Ui.TileElements)
local UpdatesConfig = require(ReplicatedStorage.Shared.UpdatesConfig)
local UpdatesElements = require(script.Parent.UpdatesElements)
local UpdatesServiceClient = require(script.Parent.UpdatesServiceClient)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = UpdatesConfig.Panel

local LIST_LEFT = config.SummaryWidth + config.Gap
-- À direita dos blocos, para a barra de rolagem não os cobrir
local SCROLL_BAR_SPACE = ui.ScrollBar.Thickness + ui.ScrollBar.Gap

type BadgeCallback = (isVisible: boolean) -> ()

type State = {
	_list: ScrollingFrame,
	_holder: Frame, -- recebe os blocos
	_hint: TextLabel,
	-- Nesta sessão: os blocos já foram montados. Aberta antes de os dados chegarem, o server é
	-- avisado quando eles chegarem
	_wasOpened: boolean,
	_badgeCallback: BadgeCallback?,
	_connections: { RBXScriptConnection },
}

local UpdatesPanel = {}
UpdatesPanel.__index = UpdatesPanel

export type UpdatesPanel = typeof(setmetatable({} :: State, UpdatesPanel))

-- O selo some assim que a aba é aberta, sem esperar o server
local function refreshBadge(self: UpdatesPanel)
	local hasUnseen = UpdatesServiceClient.hasUnseen()
	if hasUnseen and self._wasOpened then
		UpdatesServiceClient.markSeen()
	end
	if self._badgeCallback then
		self._badgeCallback(hasUnseen and not self._wasOpened)
	end
end

-- Uma linha do bloco da versão, no centro da largura dele
local function createSummaryLine(options: LoadoutElements.TextOptions, tile: Frame): TextLabel
	local label = LoadoutElements.createText(options, tile)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return label
end

-- Bloco dourado com o título, a versão mais nova e, no pé, a dica de rolagem, que é devolvida
local function createSummary(parent: Instance): TextLabel
	local padding = config.SummaryPadding
	local width = UDim.new(1, -padding * 2)
	local tile = TileElements.createGoldTile(parent)
	tile.Name = "Summary"
	tile.Size = UDim2.new(0, config.SummaryWidth, 1, 0)

	createSummaryLine({
		text = UpdatesConfig.TitleText,
		textSize = config.SummaryTitleTextSize,
		position = UDim2.fromOffset(padding, padding),
		size = UDim2.new(width.Scale, width.Offset, 0, config.SummaryTitleHeight),
		isTitle = true,
		color = ui.GoldColor,
	}, tile)

	local newest = UpdatesConfig.Versions[1]
	createSummaryLine({
		text = if newest then UpdatesElements.formatVersion(newest) else "",
		textSize = config.SummaryVersionTextSize,
		position = UDim2.fromOffset(padding, padding + config.SummaryTitleHeight),
		size = UDim2.new(width.Scale, width.Offset, 0, config.SummaryVersionHeight),
		isTitle = true,
	}, tile)

	local hint = createSummaryLine({
		text = UpdatesConfig.ScrollHintText,
		textSize = config.HintTextSize,
		position = UDim2.new(0, padding, 1, -(padding + config.HintHeight)),
		size = UDim2.new(width.Scale, width.Offset, 0, config.HintHeight),
		color = ui.MutedTextColor,
	}, tile)
	hint.Visible = false

	return hint
end

local function createList(parent: Instance): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.Position = UDim2.fromOffset(LIST_LEFT, 0)
	list.Size = UDim2.new(1, -LIST_LEFT, 1, 0)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = ui.ScrollBar.Thickness
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.Selectable = false
	list.Parent = parent

	return list
end

-- Na largura da lista, com a altura dos blocos. A folga em volta evita que a rolagem corte o
-- contorno deles, e a da direita é o espaço da barra
local function createHolder(list: ScrollingFrame): Frame
	local inset = UDim.new(0, config.ContentPadding)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = inset
	padding.PaddingBottom = inset
	padding.PaddingLeft = inset
	padding.PaddingRight = UDim.new(0, SCROLL_BAR_SPACE)
	padding.Parent = list

	local holder = Instance.new("Frame")
	holder.Name = "Blocks"
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 0)
	holder.AutomaticSize = Enum.AutomaticSize.Y
	holder.Parent = list

	return holder
end

-- A dica só aparece quando há o que rolar
local function refreshHint(self: UpdatesPanel)
	local list = self._list
	self._hint.Visible = list.AbsoluteCanvasSize.Y > list.AbsoluteWindowSize.Y
end

-- Os blocos só são montados na primeira abertura
function UpdatesPanel.new(parent: Instance): UpdatesPanel
	local list = createList(parent)

	local self: UpdatesPanel = setmetatable({
		_list = list,
		_holder = createHolder(list),
		_hint = createSummary(parent),
		_wasOpened = false,
		_badgeCallback = nil :: BadgeCallback?,
		_connections = {} :: { RBXScriptConnection },
	}, UpdatesPanel)

	local function onListResized()
		refreshHint(self)
	end
	self._connections = {
		UpdatesServiceClient.onUnseenChanged(function()
			refreshBadge(self)
		end),
		list:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(onListResized),
		list:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(onListResized),
	}

	return self
end

-- Avisa na hora e a cada mudança
function UpdatesPanel.onBadgeChanged(self: UpdatesPanel, callback: BadgeCallback)
	self._badgeCallback = callback
	refreshBadge(self)
end

-- A aba apareceu: a lista volta ao topo
function UpdatesPanel.show(self: UpdatesPanel)
	if not self._wasOpened then
		self._wasOpened = true
		UpdatesElements.fill(UpdatesConfig.Versions, self._holder)
	end
	self._list.CanvasPosition = Vector2.zero
	refreshHint(self)
	refreshBadge(self)
end

function UpdatesPanel.Destroy(self: UpdatesPanel)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._list:Destroy()
end

return UpdatesPanel
