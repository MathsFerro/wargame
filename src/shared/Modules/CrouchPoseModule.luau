--!strict
-- Pose dos quadris do R6 agachado. O server a aplica para o tiro acertar as pernas onde elas
-- aparecem, e os clients a usam para suavizar a transição.

local CrouchConfig = require(script.Parent.Parent.CrouchConfig)

export type Hip = { jointName: string, standingC0: CFrame, pitch: number }

local CrouchPoseModule = {}

CrouchPoseModule.Hips = table.freeze({
	table.freeze({
		jointName = "Right Hip",
		standingC0 = CrouchConfig.RightHip,
		pitch = CrouchConfig.RightLegPitch,
	}),
	table.freeze({
		jointName = "Left Hip",
		standingC0 = CrouchConfig.LeftHip,
		pitch = CrouchConfig.LeftLegPitch,
	}),
}) :: { Hip }

-- amount vai de 0 (em pé) a 1 (agachado)
function CrouchPoseModule.hipC0(hip: Hip, amount: number): CFrame
	local standing = hip.standingC0
	local position = standing.Position + Vector3.yAxis * CrouchConfig.HipLift * amount

	return CFrame.new(position) * CFrame.Angles(hip.pitch * amount, 0, 0) * standing.Rotation
end

return table.freeze(CrouchPoseModule)
