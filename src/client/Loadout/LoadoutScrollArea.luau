--!strict
-- Área com rolagem vertical de uma aba da tela de loadout, com os blocos empilhados. A barra só
-- aparece, e só ocupa lugar, quando o conteúdo passa da área.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = require(ReplicatedStorage.Shared.UiConfig)

local scrollBar = ui.ScrollBar
local MIN_OVERFLOW = 1 -- em pixels; menos que isso é arredondamento

export type Options = {
	minHeight: number, -- do conteúdo, com os vãos e a folga
	gap: number, -- entre os blocos
	padding: number, -- em volta dos blocos
	verticalAlignment: Enum.VerticalAlignment, -- quando sobra altura
}

type State = {
	_list: ScrollingFrame,
	_holder: Frame,
	_connections: { RBXScriptConnection },
}

local LoadoutScrollArea = {}
LoadoutScrollArea.__index = LoadoutScrollArea

export type LoadoutScrollArea = typeof(setmetatable({} :: State, LoadoutScrollArea))

local function createList(parent: Instance): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Name = "Content"
	list.Size = UDim2.fromScale(1, 1)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	-- O mínimo é a própria área, para o conteúdo poder se alinhar nela em telas altas
	list.CanvasSize = UDim2.fromScale(0, 1)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Selectable = false
	list.Parent = parent

	return list
end

local function createHolder(options: Options, parent: Instance): Frame
	local holder = Instance.new("Frame")
	holder.Name = "Blocks"
	holder.Size = UDim2.fromScale(1, 1)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local constraint = Instance.new("UISizeConstraint")
	constraint.MinSize = Vector2.new(0, options.minHeight)
	constraint.Parent = holder

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, options.gap)
	layout.VerticalAlignment = options.verticalAlignment
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = holder

	local padding = Instance.new("UIPadding")
	local inset = UDim.new(0, options.padding)
	padding.PaddingTop = inset
	padding.PaddingBottom = inset
	padding.PaddingLeft = inset
	padding.PaddingRight = inset
	padding.Parent = holder

	return holder
end

-- O ScrollingFrame não tira a barra da largura dos blocos, e a mostra por frações de pixel
local function fitScrollBar(list: ScrollingFrame, holder: Frame)
	local overflow = list.AbsoluteCanvasSize.Y - list.AbsoluteSize.Y
	local canScroll = overflow > MIN_OVERFLOW
	local reserved = if canScroll then scrollBar.Thickness + scrollBar.Gap else 0

	list.ScrollingEnabled = canScroll
	list.ScrollBarThickness = if canScroll then scrollBar.Thickness else 0
	-- Mesmo com espessura 0, o Roblox ainda desenha um risco de 1 px
	list.ScrollBarImageTransparency = if canScroll then 0 else 1
	holder.Size = UDim2.new(1, -reserved, 1, 0)
end

function LoadoutScrollArea.new(parent: Instance, options: Options): LoadoutScrollArea
	local list = createList(parent)
	local holder = createHolder(options, list)
	local function fit()
		fitScrollBar(list, holder)
	end
	fit()

	return setmetatable({
		_list = list,
		_holder = holder,
		_connections = {
			list:GetPropertyChangedSignal("AbsoluteCanvasSize"):Connect(fit),
			list:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit),
		},
	}, LoadoutScrollArea)
end

-- Onde ficam os blocos, pela ordem do LayoutOrder
function LoadoutScrollArea.getHolder(self: LoadoutScrollArea): Frame
	return self._holder
end

function LoadoutScrollArea.scrollToTop(self: LoadoutScrollArea)
	self._list.CanvasPosition = Vector2.zero
end

function LoadoutScrollArea.Destroy(self: LoadoutScrollArea)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	self._list:Destroy()
end

return LoadoutScrollArea
