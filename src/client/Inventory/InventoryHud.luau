--!strict
-- Barra de itens: monta os slots e guarda a tela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local InventoryConfig = require(ReplicatedStorage.Shared.InventoryConfig)
local InventorySlot = require(script.Parent.InventorySlot)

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
	-- Os ZIndex dos slots valem entre irmãos: o que está dentro do anel fica acima da camada escura
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	-- O primeiro personagem demora a nascer
	screen.Enabled = false
	screen.Parent = playerGui

	local bar = createBar(screen)
	local slots = {}
	local connections = {}
	for index, config in InventoryConfig.Slots do
		local slot = InventorySlot.new(index, config, bar)
		slots[index] = slot
		if not config.ReservedName then
			local connection = slot:onPressed(function()
				onSlotPressed(index)
			end)
			table.insert(connections, connection)
		end
	end

	return setmetatable(
		{ _screen = screen, _slots = slots, _connections = connections },
		InventoryHud
	)
end

function InventoryHud.setItem(self: InventoryHud, index: number, toolName: string)
	self._slots[index]:setItem(toolName)
end

function InventoryHud.setEquipped(self: InventoryHud, toolName: string?)
	for _, slot in self._slots do
		slot:setEquipped(toolName ~= nil and slot:getToolName() == toolName)
	end
end

function InventoryHud.setCount(self: InventoryHud, index: number, count: number)
	self._slots[index]:setCount(count)
end

function InventoryHud.setBlockCount(self: InventoryHud, count: number)
	for index, config in InventoryConfig.Slots do
		if config.ShowsBlockCount then
			self._slots[index]:setCount(count)
		end
	end
end

-- Só o slot com o item dado mostra o anel; nil esconde todos
function InventoryHud.setCooldown(
	self: InventoryHud,
	toolName: string?,
	startedAt: number,
	duration: number
)
	for _, slot in self._slots do
		if toolName and slot:getToolName() == toolName then
			slot:startCooldown(startedAt, duration)
		else
			slot:stopCooldown()
		end
	end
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
