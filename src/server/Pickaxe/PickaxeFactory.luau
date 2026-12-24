--!strict
-- Monta a Tool provisória da picareta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PickaxeConfig = require(ReplicatedStorage.Shared.PickaxeConfig)

local PickaxeFactory = {}

-- Fora dos raios para não bloquear tiros nem golpes
local function createPart(name: string, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Massless = true

	return part
end

function PickaxeFactory.create(): Tool
	local tool = Instance.new("Tool")
	tool.Name = PickaxeConfig.ToolName
	-- Soltar a ferramenta deixaria outro jogador ficar com duas
	tool.CanBeDropped = false
	tool.Grip = PickaxeConfig.Grip

	local handle = createPart("Handle", PickaxeConfig.Handle.Size, PickaxeConfig.Handle.Color)
	handle.Parent = tool

	local head = createPart("PickHead", PickaxeConfig.Head.Size, PickaxeConfig.Head.Color)
	head.CFrame = handle.CFrame * PickaxeConfig.Head.Offset
	head.Parent = tool

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = head
	weld.Parent = head

	return tool
end

return table.freeze(PickaxeFactory)
