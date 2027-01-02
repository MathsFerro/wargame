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

-- Ancorado no meio, para a entrada crescer a partir do centro do bloco
local function place(object: GuiObject, position: Vector2, size: Vector2)
	local center = position + size / 2
	object.AnchorPoint = Vector2.one / 2
	object.Position = UDim2.fromOffset(center.X, center.Y)
	object.Size = UDim2.fromOffset(size.X, size.Y)
end

-- size: medida de desenho da área do mosaico
function LoadoutMosaic.new(size: Vector2, parent: Instance): LoadoutMosaic
	local gap = config.Gap
	local columnWidth = (size.X - gap * (COLUMN_COUNT - 1)) / COLUMN_COUNT
	local columnStep = columnWidth + gap
	local topSize = Vector2.new(columnWidth, size.Y - gap - config.BottomRowHeight)
	local primarySize = Vector2.new(columnWidth * 2 + gap, topSize.Y)
	local rowSize = Vector2.new(columnWidth, config.BottomRowHeight)
	local rowTop = topSize.Y + gap

	local self = setmetatable({
		_primary = LoadoutPrimaryTile.new(primarySize, parent),
		_secondary = LoadoutSecondaryTile.new(topSize, parent),
		_gadget = LoadoutRowTile.new("Gadget", columnWidth, parent),
		_throwable = LoadoutRowTile.new("Throwable", columnWidth, parent),
		_nextUnlock = LoadoutNextUnlockTile.new(parent),
	}, LoadoutMosaic)

	place(self._primary:getObject(), Vector2.zero, primarySize)
	place(self._secondary:getObject(), Vector2.new(columnStep * 2, 0), topSize)
	place(self._gadget:getObject(), Vector2.new(0, rowTop), rowSize)
	place(self._throwable:getObject(), Vector2.new(columnStep, rowTop), rowSize)
	place(self._nextUnlock:getObject(), Vector2.new(columnStep * 2, rowTop), rowSize)

	return self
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
