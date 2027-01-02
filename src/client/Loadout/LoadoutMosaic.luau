--!strict
-- Mosaico da aba "Loadout": em cima, o bloco da primária (dois terços da largura) e o da
-- secundária; embaixo, as linhas do gadget e do arremessável e o bloco do próximo desbloqueio.
-- Cada slot tem o próprio "CHANGE".

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LoadoutCatalog = require(script.Parent.LoadoutCatalog)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local LoadoutNextUnlockTile = require(script.Parent.LoadoutNextUnlockTile)
local LoadoutPrimaryTile = require(script.Parent.LoadoutPrimaryTile)
local LoadoutRowTile = require(script.Parent.LoadoutRowTile)
local LoadoutSecondaryTile = require(script.Parent.LoadoutSecondaryTile)

local config = LoadoutConfig.Screen.Mosaic

local COLUMN_COUNT = 3
-- A fileira de baixo e o vão até a de cima
local BOTTOM_SPACE = config.BottomRowHeight + config.Gap

type State = {
	_primary: LoadoutPrimaryTile.LoadoutPrimaryTile,
	_secondary: LoadoutSecondaryTile.LoadoutSecondaryTile,
	_gadget: LoadoutRowTile.LoadoutRowTile,
	_throwable: LoadoutRowTile.LoadoutRowTile,
	_nextUnlock: LoadoutNextUnlockTile.LoadoutNextUnlockTile,
}

local LoadoutMosaic = {}
LoadoutMosaic.__index = LoadoutMosaic

export type LoadoutMosaic = typeof(setmetatable({} :: State, LoadoutMosaic))

-- Ancorado no meio, para a entrada crescer a partir do centro
local function place(object: GuiObject, left: number, width: number, rowY: UDim, height: UDim)
	object.AnchorPoint = Vector2.one / 2
	object.Position = UDim2.new(UDim.new(0, left + width / 2), rowY)
	object.Size = UDim2.new(UDim.new(0, width), height)
end

local function getColumnWidth(size: Vector2): number
	return (size.X - config.Gap * (COLUMN_COUNT - 1)) / COLUMN_COUNT
end

-- A fileira de cima fica com a altura que sobra
local function getTopSize(size: Vector2): Vector2
	return Vector2.new(getColumnWidth(size), size.Y - BOTTOM_SPACE)
end

-- size: medida de desenho da área do mosaico. A largura é fixa; a altura muda por resize
function LoadoutMosaic.new(size: Vector2, parent: Instance): LoadoutMosaic
	local columnWidth = getColumnWidth(size)
	local columnStep = columnWidth + config.Gap
	local topSize = getTopSize(size)

	local self = setmetatable({
		_primary = LoadoutPrimaryTile.new(topSize.Y, parent),
		_secondary = LoadoutSecondaryTile.new(topSize, parent),
		_gadget = LoadoutRowTile.new("Gadget", columnWidth, parent),
		_throwable = LoadoutRowTile.new("Throwable", columnWidth, parent),
		_nextUnlock = LoadoutNextUnlockTile.new(parent),
	}, LoadoutMosaic)

	local topY = UDim.new(0.5, -BOTTOM_SPACE / 2)
	local topHeight = UDim.new(1, -BOTTOM_SPACE)
	local rowY = UDim.new(1, -config.BottomRowHeight / 2)
	local rowHeight = UDim.new(0, config.BottomRowHeight)
	place(self._primary:getObject(), 0, columnStep + columnWidth, topY, topHeight)
	place(self._secondary:getObject(), columnStep * 2, columnWidth, topY, topHeight)
	place(self._gadget:getObject(), 0, columnWidth, rowY, rowHeight)
	place(self._throwable:getObject(), columnStep, columnWidth, rowY, rowHeight)
	place(self._nextUnlock:getObject(), columnStep * 2, columnWidth, rowY, rowHeight)

	return self
end

-- Os blocos já acompanham a área; só o enquadramento das miniaturas precisa da medida
function LoadoutMosaic.resize(self: LoadoutMosaic, size: Vector2)
	local topSize = getTopSize(size)
	self._primary:resize(topSize.Y)
	self._secondary:resize(topSize)
end

function LoadoutMosaic.onChangePressed(
	self: LoadoutMosaic,
	callback: (slot: LoadoutConfig.Slot) -> ()
)
	self._primary:onChangePressed(function()
		callback("Primary")
	end)
	self._secondary:onChangePressed(function()
		callback("Secondary")
	end)
	self._gadget:onChangePressed(function()
		callback("Gadget")
	end)
	self._throwable:onChangePressed(function()
		callback("Throwable")
	end)
end

-- Um slot sem item conhecido (como o gadget vazio) mantém o que já mostrava
function LoadoutMosaic.show(self: LoadoutMosaic, equipped: LoadoutConfig.Loadout)
	local items = LoadoutCatalog.Items
	local primary = items[equipped.Primary]
	local secondary = items[equipped.Secondary]
	local gadget = items[equipped.Gadget]
	local throwable = items[equipped.Throwable]

	if primary then
		self._primary:show(primary)
	end
	if secondary then
		self._secondary:show(secondary)
	end
	if gadget then
		self._gadget:show(gadget)
	end
	if throwable then
		self._throwable:show(throwable)
	end
end

-- progress: de 0 a 1. Sem item, o bloco some
function LoadoutMosaic.showNextUnlock(
	self: LoadoutMosaic,
	item: LoadoutCatalog.Item?,
	progress: number
)
	self._nextUnlock:show(item, progress)
end

-- Os blocos, na ordem da entrada
function LoadoutMosaic.getObjects(self: LoadoutMosaic): { GuiObject }
	return {
		self._primary:getObject(),
		self._secondary:getObject(),
		self._gadget:getObject(),
		self._throwable:getObject(),
		self._nextUnlock:getObject(),
	}
end

function LoadoutMosaic.Destroy(self: LoadoutMosaic)
	self._primary:Destroy()
	self._secondary:Destroy()
	self._gadget:Destroy()
	self._throwable:Destroy()
	self._nextUnlock:Destroy()
end

return LoadoutMosaic
