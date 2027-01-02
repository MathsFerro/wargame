--!strict
-- Monta a Tool da pá: o ponto de pega, no meio do cabo, e a malha presa a ele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HeldPoseModule = require(ReplicatedStorage.Shared.Modules.HeldPoseModule)
local ItemMeshModule = require(ReplicatedStorage.Shared.Modules.ItemMeshModule)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

local ShovelFactory = {}

function ShovelFactory.create(): Tool
	local tool = Instance.new("Tool")
	tool.Name = ShovelConfig.ToolName
	-- Soltar a ferramenta deixaria outro jogador ficar com duas
	tool.CanBeDropped = false
	tool.Grip = HeldPoseModule.toolGrip(ShovelConfig.ToolName, ShovelConfig.HoldFrame)

	local handle = ItemMeshModule.create(ItemMeshModule.grip("Handle", CFrame.identity))
	handle.Parent = tool

	local bodySpec = ItemMeshModule.spec(ShovelConfig.MeshKey)
	local body = ItemMeshModule.create(bodySpec)
	body.CFrame = handle.CFrame * bodySpec.Offset
	body.Parent = tool

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = body
	weld.Parent = body

	return tool
end

return table.freeze(ShovelFactory)
