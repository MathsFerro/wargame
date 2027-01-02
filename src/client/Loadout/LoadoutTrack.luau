--!strict
-- Trilha de níveis de um slot: a barra, um nó por nível com item (e o do pacote no fim) e, sob cada
-- nó, os cartões dos itens. A barra e os nós ficam amarelos até o nível do jogador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutElements = require(script.Parent.LoadoutElements)
local LoadoutTrackCard = require(script.Parent.LoadoutTrackCard)
local LoadoutTrackColumns = require(script.Parent.LoadoutTrackColumns)
local LoadoutTrackScroller = require(script.Parent.LoadoutTrackScroller)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsElements = require(script.Parent.Parent.Settings.SettingsElements)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local menu = SettingsConfig.Menu
local screenConfig = LoadoutConfig.Screen
local config = screenConfig.Track

local NODE_ZINDEX = 2 -- acima da barra

-- O que a trilha mostra de cada item
export type View = {
	viewedId: string,
	equippedId: string,
	level: number,
	isLocked: (itemId: string) -> boolean,
}

type Node = { frame: Frame, label: TextLabel }

type State = {
	_columns: { LoadoutTrackColumns.Column },
	_columnStep: number, -- da borda de uma coluna à da seguinte
	_scroller: LoadoutTrackScroller.LoadoutTrackScroller,
	_fill: Frame,
	_nodes: { [number]: Node }, -- pelo índice da coluna; a coluna a mais de um nível não tem nó
	_cards: { [string]: LoadoutTrackCard.LoadoutTrackCard },
	_columnOf: { [string]: number },
}

local LoadoutTrack = {}
LoadoutTrack.__index = LoadoutTrack

export type LoadoutTrack = typeof(setmetatable({} :: State, LoadoutTrack))

-- Se todas cabem com a largura mínima, as colunas enchem a área; senão, têm a largura fixa e a
-- trilha rola
local function getColumnWidth(columnCount: number, areaWidth: number): number
	local fitting = (areaWidth - (columnCount - 1) * config.Gap) / columnCount

	return if fitting >= config.FitMinColumnWidth then fitting else config.ColumnWidth
end

local function countRows(columns: { LoadoutTrackColumns.Column }): number
	local rows = 1
	for _, column in columns do
		rows = math.max(rows, #column.items)
	end

	return rows
end

-- Sozinho na coluna, o cartão ocupa a altura toda e o nome pode ter duas linhas
local function getCardLayout(
	columnWidth: number,
	areaHeight: number,
	rows: number
): LoadoutTrackCard.CardLayout
	local cardsHeight = areaHeight - config.CardsTop
	local isTall = rows == 1

	return {
		size = Vector2.new(columnWidth, (cardsHeight - (rows - 1) * config.Gap) / rows),
		nameHeight = if isTall then config.CardTallNameHeight else config.CardNameHeight,
		isNameWrapped = isTall,
	}
end

-- Atrás dos nós, de uma ponta à outra do conteúdo
local function createBarFill(content: Instance): Frame
	local bar = SettingsElements.createFrame(ui.TrackColor, 0, content)
	bar.Name = "Bar"
	bar.Position = UDim2.fromOffset(0, (config.NodeSize.Y - config.BarHeight) / 2)
	bar.Size = UDim2.new(1, 0, 0, config.BarHeight)

	local fill = SettingsElements.createFrame(menu.AccentColor, 0, bar)
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(0, 1)

	return fill
end

local function getNodeText(column: LoadoutTrackColumns.Column): string
	if not column.level then
		return config.NodePackText
	end

	return (string.gsub(config.NodeLevelText, "{level}", tostring(column.level)))
end

-- No alto da coluna, com o centro a centerX da borda esquerda do conteúdo
local function createNode(text: string, centerX: number, content: Instance): Node
	local frame = SettingsElements.createCard(screenConfig.LockedCardColor, content)
	frame.Name = text
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.fromOffset(centerX, 0)
	frame.Size = UDim2.fromOffset(config.NodeSize.X, config.NodeSize.Y)
	frame.ZIndex = NODE_ZINDEX

	local label = LoadoutElements.createText({
		text = text,
		textSize = config.NodeTextSize,
		position = UDim2.new(),
		size = UDim2.fromScale(1, 1),
		isTitle = true,
	}, frame)
	label.TextXAlignment = Enum.TextXAlignment.Center

	return { frame = frame, label = label }
end

local function createCards(
	self: LoadoutTrack,
	layout: LoadoutTrackCard.CardLayout,
	content: Instance
)
	local rowStep = layout.size.Y + config.Gap
	for columnIndex, column in self._columns do
		local x = (columnIndex - 1) * self._columnStep
		for row, item in column.items do
			local card = LoadoutTrackCard.new(item, layout, content)
			card:getObject().Position = UDim2.fromOffset(x, config.CardsTop + (row - 1) * rowStep)
			self._cards[item.Id] = card
			self._columnOf[item.Id] = columnIndex
		end
	end
end

-- size: medida de desenho da área da trilha no menu
function LoadoutTrack.new(slot: LoadoutConfig.Slot, size: Vector2, parent: Instance): LoadoutTrack
	local columns = LoadoutTrackColumns.get(slot)
	local columnWidth = getColumnWidth(#columns, size.X)
	local columnStep = columnWidth + config.Gap
	local scroller = LoadoutTrackScroller.new({
		size = size,
		contentWidth = #columns * columnStep - config.Gap,
		step = columnStep * config.ScrollColumns,
	}, parent)
	local content = scroller:getContent()

	local self: LoadoutTrack = setmetatable({
		_columns = columns,
		_columnStep = columnStep,
		_scroller = scroller,
		_fill = createBarFill(content),
		_nodes = {} :: { [number]: Node },
		_cards = {} :: { [string]: LoadoutTrackCard.LoadoutTrackCard },
		_columnOf = {} :: { [string]: number },
	}, LoadoutTrack)

	for index, column in columns do
		if column.hasNode then
			local centerX = (index - 1) * columnStep + columnWidth / 2
			self._nodes[index] = createNode(getNodeText(column), centerX, content)
		end
	end
	createCards(self, getCardLayout(columnWidth, size.Y, countRows(columns)), content)

	return self
end

function LoadoutTrack.onItemPressed(self: LoadoutTrack, callback: (itemId: string) -> ())
	for itemId, card in self._cards do
		card:onPressed(function()
			callback(itemId)
		end)
	end
end

-- Aberta pelo nível; a do pacote, pela posse de um item dela
local function isColumnOpen(column: LoadoutTrackColumns.Column, view: View): boolean
	if column.level then
		return view.level >= column.level
	end

	for _, item in column.items do
		if not view.isLocked(item.Id) then
			return true
		end
	end

	return false
end

local function showNode(node: Node?, isOpen: boolean)
	if not node then
		return
	end

	node.frame.BackgroundColor3 = if isOpen then menu.AccentColor else screenConfig.LockedCardColor
	node.label.TextColor3 = if isOpen then ui.DarkTextColor else ui.MutedTextColor
end

-- Os nós abertos ficam amarelos, e a barra enche até o último aberto em sequência
local function showProgress(self: LoadoutTrack, view: View)
	local reachedCount = 0
	local isReaching = true
	for index, column in self._columns do
		local isOpen = isColumnOpen(column, view)
		isReaching = isReaching and isOpen
		reachedCount += if isReaching then 1 else 0
		showNode(self._nodes[index], isOpen)
	end

	local contentWidth = #self._columns * self._columnStep - config.Gap
	local reachedWidth = math.min(reachedCount * self._columnStep, contentWidth)
	self._fill.Size = UDim2.fromScale(reachedWidth / contentWidth, 1)
end

-- Item comprado aparece liberado mesmo sob um nó ainda cinza
function LoadoutTrack.show(self: LoadoutTrack, view: View)
	for itemId, card in self._cards do
		card:show(itemId == view.viewedId, itemId == view.equippedId, view.isLocked(itemId))
	end
	showProgress(self, view)
end

function LoadoutTrack.setVisible(self: LoadoutTrack, isVisible: boolean)
	self._scroller:getObject().Visible = isVisible
end

function LoadoutTrack.canScroll(self: LoadoutTrack): boolean
	return self._scroller:canScroll()
end

-- Rola até a coluna do item ficar no meio da área
function LoadoutTrack.scrollTo(self: LoadoutTrack, itemId: string)
	local columnIndex = self._columnOf[itemId]
	if not columnIndex then
		return
	end

	local columnWidth = self._columnStep - config.Gap
	self._scroller:scrollToCenter((columnIndex - 1) * self._columnStep + columnWidth / 2)
end

-- Passos da roda do mouse: positivo anda para o fim da trilha
function LoadoutTrack.scrollSteps(self: LoadoutTrack, steps: number)
	self._scroller:scrollSteps(steps)
end

function LoadoutTrack.Destroy(self: LoadoutTrack)
	for _, card in self._cards do
		card:Destroy()
	end
	table.clear(self._cards)
	self._scroller:Destroy()
end

return LoadoutTrack
