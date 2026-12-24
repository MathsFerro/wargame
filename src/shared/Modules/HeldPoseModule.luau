--!strict
-- Geometria das poses do HeldPoseConfig no R6.

local HeldPoseConfig = require(script.Parent.Parent.HeldPoseConfig)

-- O Roblox prende a Tool na mão girada 90 graus em relação ao braço
local HAND_ROTATION = CFrame.Angles(math.rad(-90), 0, 0)

local HeldPoseModule = {}

-- Giro (e saída do ombro) do braço em relação ao tronco.
-- inwardSign é 1 no braço direito e -1 no esquerdo
function HeldPoseModule.armAim(arm: HeldPoseConfig.Arm, inwardSign: number): CFrame
	return CFrame.Angles(0, arm.Yaw * inwardSign, 0)
		* CFrame.Angles(arm.Pitch, 0, 0)
		* CFrame.new(0, -arm.Extend, 0)
end

-- Tool.Grip que, com o braço na pose, deixa o item alinhado com o tronco.
-- holdFrame é o Handle visto do ponto de pega, nos eixos do tronco
function HeldPoseModule.toolGrip(toolName: string, holdFrame: CFrame): CFrame
	local pose = HeldPoseConfig.Poses[toolName]
	assert(pose, `item "{toolName}" sem pose no HeldPoseConfig`)

	local handRotation = HeldPoseModule.armAim(pose.RightArm, 1).Rotation * HAND_ROTATION

	return holdFrame:Inverse() * CFrame.new(-pose.GripOffset) * handRotation
end

return table.freeze(HeldPoseModule)
