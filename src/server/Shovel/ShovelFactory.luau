--!strict
-- Monta a Tool provisória da pá.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HeldPoseModule = require(ReplicatedStorage.Shared.Modules.HeldPoseModule)
local ShovelConfig = require(ReplicatedStorage.Shared.ShovelConfig)

local ShovelFactory = {}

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

function ShovelFactory.create(): Tool
	local tool = Instance.new("Tool")
	tool.Name = ShovelConfig.ToolName
	-- Soltar a ferramenta deixaria outro jogador ficar com duas
	tool.CanBeDropped = false
	tool.Grip = HeldPoseModule.toolGrip(ShovelConfig.ToolName, ShovelConfig.HoldFrame)

	local handle = createPart("Handle", ShovelConfig.Handle.Size, ShovelConfig.Handle.Color)
	handle.Parent = tool

	local blade = createPart("Blade", ShovelConfig.Blade.Size, ShovelConfig.Blade.Color)
	blade.CFrame = handle.CFrame * ShovelConfig.Blade.Offset
	blade.Parent = tool

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = handle
	weld.Part1 = blade
	weld.Parent = blade

	return tool
end

return table.freeze(ShovelFactory)
