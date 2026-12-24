--!strict
-- Monta a Tool provisória do bloco.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)

local BlockToolFactory = {}

function BlockToolFactory.create(): Tool
	local tool = Instance.new("Tool")
	tool.Name = BlockPlacementConfig.ToolName
	-- Soltar a ferramenta deixaria outro jogador ficar com duas
	tool.CanBeDropped = false
	tool.Grip = BlockPlacementConfig.Grip

	-- Fora dos raios para não bloquear tiros, golpes nem colocações
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = BlockPlacementConfig.Held.Size
	handle.Color = BlockPlacementConfig.Held.Color
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.Massless = true
	handle.Parent = tool

	return tool
end

return table.freeze(BlockToolFactory)
