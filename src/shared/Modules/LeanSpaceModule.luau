--!strict
-- Quanto da inclinação cabe ao lado de um personagem, e se a cabeça fora do corpo não está
-- atrás de uma parede. O server decide com ele, e o client o usa para mostrar o mesmo.

local LeanConfig = require(script.Parent.Parent.LeanConfig)
local LeanPoseModule = require(script.Parent.LeanPoseModule)
local SceneryModule = require(script.Parent.SceneryModule)

local BODY_HALF_WIDTH = 1
-- O quanto a sonda começa para dentro do corpo
local INSET = BODY_HALF_WIDTH - LeanConfig.SpaceProbeHalfWidth

type Probe = {
	size: Vector3,
	height: number, -- do centro da raiz ao da sonda
	reach: number, -- quanto essa parte do corpo anda na inclinação inteira
}

-- Quanto um ponto da lateral do corpo em pé se afasta, na inclinação inteira
local function findReach(height: number): number
	local point = Vector3.new(BODY_HALF_WIDTH, height, 0)

	return (LeanPoseModule.bodyCFrame(1) * point).X - BODY_HALF_WIDTH
end

local function createProbe(bottom: number, top: number, reachHeight: number): Probe
	return {
		size = Vector3.new(
			LeanConfig.SpaceProbeHalfWidth * 2,
			top - bottom,
			LeanConfig.SpaceProbeDepth
		),
		height = (bottom + top) / 2,
		reach = findReach(reachHeight),
	}
end

-- Em cima, o peito e a cabeça, que andam mais; embaixo, a cintura, para se inclinar ao lado de
-- uma cobertura baixa o quanto couber
local PROBES: { Probe } = {
	createProbe(0.05, 1.95, 2),
	createProbe(-0.9, 0, 0),
}

local LeanSpaceModule = {}

-- De 0 (parede encostada) a 1 (cabe tudo). side é -1 ou 1
function LeanSpaceModule.findAmount(character: Model, side: number): number
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return 0
	end

	local _, yaw = root.CFrame:ToEulerAnglesYXZ()
	local frame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
	local amount = 1
	for _, probe in PROBES do
		local length = probe.reach + INSET + LeanConfig.SpaceMargin
		local start = frame * CFrame.new(0, probe.height, 0)
		local result = SceneryModule.castBox(start, probe.size, frame.RightVector * side * length)
		if result then
			local room = result.Distance - INSET - LeanConfig.SpaceMargin
			amount = math.min(amount, math.max(room / probe.reach, 0))
		end
	end

	return amount
end

-- Um raio que nasce dentro de uma peça a ignora: sem isto, a cabeça dentro da parede a atravessa
function LeanSpaceModule.isHeadClear(character: Model, head: BasePart): boolean
	if not LeanPoseModule.isHeadAwayFromBody(character) then
		return true
	end

	local root = character:FindFirstChild("HumanoidRootPart")

	return root ~= nil
		and root:IsA("BasePart")
		and SceneryModule.isVisible(root.Position, head.Position)
end

return table.freeze(LeanSpaceModule)
