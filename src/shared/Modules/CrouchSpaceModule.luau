--!strict
-- Se há espaço sobre um personagem deitado para ele levantar. O server decide com ela, e o
-- client a usa para não pedir o que seria recusado.

local BlockSpaceModule = require(script.Parent.BlockSpaceModule)
local CrouchConfig = require(script.Parent.Parent.CrouchConfig)
local SlopeModule = require(script.Parent.SlopeModule)
local VolumeModule = require(script.Parent.VolumeModule)

-- Do corpo deitado até a cabeça em pé
local CHECK_HEIGHT = CrouchConfig.StandingHeight
	- CrouchConfig.ProneHeight
	+ CrouchConfig.HeadroomMargin
local CHECK_SIZE = Vector3.new(CrouchConfig.HeadroomWidth, CHECK_HEIGHT, CrouchConfig.HeadroomDepth)
local CENTER_ABOVE_FEET = CrouchConfig.ProneHeight + CHECK_HEIGHT / 2

local overlapParams = OverlapParams.new()
overlapParams.FilterType = Enum.RaycastFilterType.Exclude
overlapParams.RespectCanCollide = true

local CrouchSpaceModule = {}

-- Outros personagens não contam, para ninguém prender outro ficando em cima
local function isCeiling(part: BasePart): boolean
	return not BlockSpaceModule.isCharacterPart(part)
		and not part:FindFirstAncestorWhichIsA("Accoutrement")
end

function CrouchSpaceModule.canStand(character: Model): boolean
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end

	local height = BlockSpaceModule.getFeetHeight(character, root) + CENTER_ABOVE_FEET
	local _, yaw = root.CFrame:ToEulerAnglesYXZ()
	local center = CFrame.new(root.Position.X, height, root.Position.Z) * CFrame.Angles(0, yaw, 0)
	overlapParams.FilterDescendantsInstances = { character }

	local volume = { cframe = center, size = CHECK_SIZE }
	for _, part in workspace:GetPartBoundsInBox(center, CHECK_SIZE, overlapParams) do
		-- A consulta compara caixas envolventes, que numa peça girada sobram muito
		if
			isCeiling(part)
			and VolumeModule.intersects(volume, VolumeModule.fromPart(part))
			and SlopeModule.touches(part, center, CHECK_SIZE)
		then
			return false
		end
	end

	return true
end

return table.freeze(CrouchSpaceModule)
