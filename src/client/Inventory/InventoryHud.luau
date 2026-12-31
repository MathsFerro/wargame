--!strict
-- Barra de itens: monta os slots e guarda a tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local InventoryHudLayout = require(script.Parent.InventoryHudLayout)
local InventorySlot = require(script.Parent.InventorySlot)
local ScreenScaleModule = require(ReplicatedStorage.Shared.Modules.ScreenScaleModule)

type State = {
	_screen: ScreenGui,
	_slots: { InventorySlot.InventorySlot },
	_connections: { RBXScriptConnection },
}

local InventoryHud = {}
InventoryHud.__index = InventoryHud

export type InventoryHud = typeof(setmetatable({} :: State, InventoryHud))

-- Centralizada embaixo; o slot equipado, maior, cresce para cima
local function createBar(parent: Instance): Frame
	local bar = Instance.new("Frame")
	bar.Name = "Bar"
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 0, 1, -InventoryConfig.MarginBottom)
	bar.Size = UDim2.new(1, 0, 0, InventoryConfig.EquippedSize)
	bar.BackgroundTransparency = 1
	bar.Parent = parent

	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	layout.Padding = UDim.new(0, InventoryConfig.SlotGap)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = bar

	return bar
end

function InventoryHud.new(playerGui: Instance, onSlotPressed: (index: number) -> ()): InventoryHud
	local screen = Instance.new("ScreenGui")
	screen.Name = "Inventory"
	screen.ResetOnSpawn = false
	screen.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	-- Os ZIndex dos slots valem entre irmãos: o que está dentro do anel fica acima da camada escura
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- O primeiro personagem demora a nascer
	screen.Enabled = false
	screen.Parent = playerGui

	local root = ScreenScaleModule.createScaledRoot(screen, InventoryHudLayout.getScale)
	local bar = createBar(root)
	local slots = {}
	local connections = {}
	for index, config in InventoryConfig.Slots do
		local slot = InventorySlot.new(index, config, bar)
		slots[index] = slot
		local pressed = slot:onPressed(function()
			onSlotPressed(index)
		end)
		for _, connection in pressed do
			table.insert(connections, connection)
		end
	end

	local scaleConnection = ScreenScaleModule.observe(function()
		for _, slot in slots do
			slot:applyScale(InventoryHudLayout.getScale())
		end
	end)
	table.insert(connections, scaleConnection)

	return setmetatable(
		{ _screen = screen, _slots = slots, _connections = connections },
		InventoryHud
	)
end

function InventoryHud.setItem(self: InventoryHud, index: number, toolName: string)
	self._slots[index]:setItem(toolName)
end

function InventoryHud.clearItem(self: InventoryHud, index: number)
	self._slots[index]:clearItem()
end

function InventoryHud.setEquipped(self: InventoryHud, toolName: string?)
	for _, slot in self._slots do
		slot:setEquipped(toolName ~= nil and slot:getToolName() == toolName)
	end
end

function InventoryHud.setCount(self: InventoryHud, index: number, count: number)
	self._slots[index]:setCount(count)
end

function InventoryHud.setDimmed(self: InventoryHud, index: number, isDimmed: boolean)
	self._slots[index]:setDimmed(isDimmed)
end

-- startedAt em os.clock(); sem ele, o slot fica sem anel
function InventoryHud.setCooldown(
	self: InventoryHud,
	index: number,
	startedAt: number?,
	duration: number?
)
	local slot = self._slots[index]
	if startedAt and duration then
		slot:startCooldown(startedAt, duration)
		return
	end

	slot:stopCooldown()
end

function InventoryHud.setBadgesVisible(self: InventoryHud, isVisible: boolean)
	for _, slot in self._slots do
		slot:setBadgeVisible(isVisible)
	end
end

function InventoryHud.setVisible(self: InventoryHud, isVisible: boolean)
	self._screen.Enabled = isVisible
end

function InventoryHud.Destroy(self: InventoryHud)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)

	for _, slot in self._slots do
		slot:Destroy()
	end
	table.clear(self._slots)
	self._screen:Destroy()
end

return InventoryHud
