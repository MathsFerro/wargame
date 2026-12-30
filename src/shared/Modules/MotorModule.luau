--!strict
-- Juntas de um personagem R6, pelo nome da peça que as guarda e pelo nome da junta.

local MotorModule = {}

function MotorModule.find(character: Model, partName: string, jointName: string): Motor6D?
	local part = character:FindFirstChild(partName)
	local motor = if part then part:FindFirstChild(jointName) else nil

	return if motor and motor:IsA("Motor6D") then motor else nil
end

-- Sem a junta (peça já destruída), não faz nada
function MotorModule.setC0(character: Model, partName: string, jointName: string, c0: CFrame)
	local motor = MotorModule.find(character, partName, jointName)
	if motor then
		motor.C0 = c0
	end
end

return table.freeze(MotorModule)
