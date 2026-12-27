--!strict
-- Pose do R6 deitado. O server a aplica para o tiro acertar o corpo onde ele aparece, e os clients
-- a usam para suavizar a transição.

local CrouchConfig = require(script.Parent.Parent.CrouchConfig)

local CrouchPoseModule = {}

-- C0 das juntas do R6 em pé. Fixos, para quem entra depois não tomar a pose deitada como original.
-- O C1 da RootJoint é igual ao C0 dela
CrouchPoseModule.Standing = table.freeze({
	Root = CFrame.new(0, 0, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
	Neck = CFrame.new(0, 1, 0, -1, 0, 0, 0, 0, 1, 0, 1, 0),
	RightShoulder = CFrame.new(1, 0.5, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0),
	LeftShoulder = CFrame.new(-1, 0.5, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0),
})

-- Inclina uma junta do tronco sem tirá-la do lugar
function CrouchPoseModule.tiltC0(standing: CFrame, pitch: number): CFrame
	return CFrame.new(standing.Position) * CFrame.Angles(pitch, 0, 0) * standing.Rotation
end

-- amount vai de 0 (em pé) a 1 (deitado)
function CrouchPoseModule.rootC0(amount: number): CFrame
	local offset = Vector3.new(0, -CrouchConfig.BodyDrop, CrouchConfig.BodyShift) * amount

	return CFrame.new(offset)
		* CFrame.Angles(-CrouchConfig.BodyAngle * amount, 0, 0)
		* CrouchPoseModule.Standing.Root
end

-- Transform que gira o membro em torno da junta, no espaço do tronco
function CrouchPoseModule.limbTransform(c0: CFrame, rotation: CFrame): CFrame
	return c0.Rotation:Inverse() * rotation * c0.Rotation
end

function CrouchPoseModule.isProne(character: Instance): boolean
	return character:GetAttribute(CrouchConfig.CrouchingAttribute) == true
end

-- A raiz continua em pé sobre o corpo deitado: invisível, não pode parar tiro nem golpe
function CrouchPoseModule.isProneRoot(part: BasePart): boolean
	local model = part.Parent

	return part.Name == "HumanoidRootPart" and model ~= nil and CrouchPoseModule.isProne(model)
end

return table.freeze(CrouchPoseModule)
