--!strict
-- Lista da esquerda: um cartão em linha por item do catálogo, mostrando só os do slot escolhido.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCard = require(script.Parent.LoadoutCard)
local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local ui = require(ReplicatedStorage.Shared.UiConfig)

local config = LoadoutConfig.Screen

local ROW_STEP = config.RowHeight + config.RowGap
-- Cartões que continuam à vista acima do que a lista procura
local ROWS_ABOVE = 1

type State = {
	_list: ScrollingFrame,
	_cards: { [string]: LoadoutCard.LoadoutCard },
}

local LoadoutItemList = {}
LoadoutItemList.__index = LoadoutItemList

export type LoadoutItemList = typeof(setmetatable({} :: State, LoadoutItemList))

local function createList(parent: Instance): ScrollingFrame
	local list = Instance.new("ScrollingFrame")
	list.Name = "Items"
	list.Size = UDim2.fromScale(1, 1)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.CanvasSize = UDim2.new()
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ScrollBarThickness = ui.ScrollBar.Thickness
	list.Selectable = false
	list.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Padding = UDim.new(0, config.RowGap)
	layout.Parent = list

	-- Sem a folga, a lista corta a borda dos cartões
	local border = config.ViewedBorderThickness
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, border)
	padding.PaddingBottom = UDim.new(0, border)
	padding.PaddingLeft = UDim.new(0, border)
	padding.PaddingRight = UDim.new(0, ui.ScrollBar.Thickness + ui.ScrollBar.Gap)
	padding.Parent = list

	return list
end

function LoadoutItemList.new(parent: Instance, onViewed: (itemId: string) -> ()): LoadoutItemList
	local list = createList(parent)
	local cards: { [string]: LoadoutCard.LoadoutCard } = {}
	for itemId, item in LoadoutCatalog.Items do
		local card = LoadoutCard.new(item, list)
		card:onPressed(function()
			onViewed(itemId)
		end)
		cards[itemId] = card
	end

	return setmetatable({ _list = list, _cards = cards }, LoadoutItemList)
end

function LoadoutItemList.show(
	self: LoadoutItemList,
	slot: LoadoutConfig.Slot,
	viewedId: string,
	equippedId: string,
	isLocked: (itemId: string) -> boolean
)
	local count = 0
	for itemId, card in self._cards do
		local isInSlot = LoadoutCatalog.Items[itemId].Slot == slot
		count += if isInSlot then 1 else 0
		card:setVisible(isInSlot)
		card:setViewed(itemId == viewedId)
		card:setEquipped(itemId == equippedId)
		card:setLocked(isLocked(itemId))
	end

	-- Definida aqui, e não pelo layout, para a rolagem até um cartão valer logo depois da troca
	local height = count * ROW_STEP - config.RowGap + config.ViewedBorderThickness * 2
	self._list.CanvasSize = UDim2.fromOffset(0, height)
end

-- Os cartões à vista, de cima para baixo
function LoadoutItemList.getVisibleCards(self: LoadoutItemList): { GuiObject }
	local visible: { GuiObject } = {}
	for _, card in self._cards do
		local button = card:getObject()
		if button.Visible then
			table.insert(visible, button)
		end
	end
	table.sort(visible, function(first, second)
		return first.LayoutOrder < second.LayoutOrder
	end)

	return visible
end

-- Rola até o cartão de um item da seção à vista, deixando um acima dele. A posição vem da ordem
-- dos cartões, porque o layout ainda não se refez logo depois de trocar de seção. O Roblox limita
-- a rolagem ao fim da lista
function LoadoutItemList.scrollTo(self: LoadoutItemList, itemId: string)
	local target = self._cards[itemId]:getObject()
	local index = table.find(self:getVisibleCards(), target)
	if not index then
		return
	end

	-- A rolagem é em pixels da tela, e a janela é ampliada em telas grandes
	local height = target.AbsoluteSize.Y
	local screenScale = if height > 0 then height / config.RowHeight else 1
	local rowsAbove = math.max(index - 1 - ROWS_ABOVE, 0)
	self._list.CanvasPosition = Vector2.new(0, rowsAbove * ROW_STEP * screenScale)
end

function LoadoutItemList.Destroy(self: LoadoutItemList)
	for _, card in self._cards do
		card:Destroy()
	end
	table.clear(self._cards)
end

return LoadoutItemList
