--!strict
-- Monta a Tool do martelo de construção.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)
local HeldPoseModule = require(ReplicatedStorage.Shared.Modules.HeldPoseModule)

local BlockToolFactory = {}

-- Fora dos raios para não bloquear tiros, golpes nem colocações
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

function BlockToolFactory.create(): Tool
	local tool = Instance.new("Tool")
	tool.Name = BlockPlacementConfig.ToolName
	-- Soltar a ferramenta deixaria outro jogador ficar com duas
	tool.CanBeDropped = false
	tool.Grip =
		HeldPoseModule.toolGrip(BlockPlacementConfig.ToolName, BlockPlacementConfig.HoldFrame)

	local handleSpec, headSpec = BlockPlacementConfig.Handle, BlockPlacementConfig.Head
	local handle = createPart("Handle", handleSpec.Size, handleSpec.Color)
	handle.Parent = tool

	local head = createPart("Head", headSpec.Size, headSpec.Color)
	head.CFrame = handle.CFrame * headSpec.Offset
	head.Parent = tool

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = head
	weld.Parent = head

	return tool
end

return table.freeze(BlockToolFactory)
