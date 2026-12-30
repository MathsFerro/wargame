--!strict
-- Pose do R6 inclinado para o lado. O server a aplica para o tiro acertar o corpo onde ele
-- aparece, e os clients a usam para suavizar a transição. offset vai de -1 (toda a inclinação
-- para a esquerda) a 1 (para a direita).

local CrouchPoseModule = require(script.Parent.CrouchPoseModule)
local LeanConfig = require(script.Parent.Parent.LeanConfig)

-- Geometria do R6, a partir do centro da raiz
local HIPS = Vector3.new(0, -1, 0)
local HEAD = Vector3.new(0, 1.5, 0)
local LEG_X = 0.5
local LEG_HALF_HEIGHT = 1

-- O tronco gira sobre os quadris e leva a cabeça só até aqui: o resto é deslocamento
local TILT_REACH = (HEAD - HIPS).Magnitude * math.sin(LeanConfig.BodyAngle)

-- C1 das juntas dos quadris, que não mudam
local RIGHT_HIP_C1 = CFrame.new(0.5, 1, 0, 0, 0, 1, 0, 1, 0, -1, 0, 0)
local LEFT_HIP_C1 = CFrame.new(-0.5, 1, 0, 0, 0, -1, 0, 1, 0, 1, 0, 0)

local LeanPoseModule = {}

-- Onde o tronco fica, no espaço da raiz
function LeanPoseModule.bodyCFrame(offset: number): CFrame
	local shift = (LeanConfig.HeadOffset - TILT_REACH) * offset
	local drop = LeanConfig.BodyDrop * math.abs(offset)

	return CFrame.new(shift, -drop, 0)
		* CFrame.new(HIPS)
		* CFrame.Angles(0, 0, -LeanConfig.BodyAngle * offset)
		* CFrame.new(-HIPS)
end

-- Quanto a cabeça sai do lugar, para a câmera ir junto sem passar dela
function LeanPoseModule.headOffset(offset: number): Vector3
	return LeanPoseModule.bodyCFrame(offset) * HEAD - HEAD
end

-- Composta com a pose deitada (prone de 0 a 1): a mesma junta serve às duas
function LeanPoseModule.rootC0(offset: number, prone: number): CFrame
	return LeanPoseModule.bodyCFrame(offset) * CrouchPoseModule.rootC0(prone)
end

-- A perna continua presa ao quadril e aponta para onde o pé estava. side é 1 na direita
local function hipC0(offset: number, side: number, c1: CFrame): CFrame
	local body = LeanPoseModule.bodyCFrame(offset)
	local foot = Vector3.new(LEG_X * side, HIPS.Y - LEG_HALF_HEIGHT * 2, 0)
	local top = body * Vector3.new(LEG_X * side, HIPS.Y, 0)
	local direction = top - foot
	local leg = CFrame.new(top)
		* CFrame.Angles(0, 0, -math.atan2(direction.X, direction.Y))
		* CFrame.new(0, -LEG_HALF_HEIGHT, 0)

	return body:Inverse() * leg * c1
end

-- C0 dos quadris direito e esquerdo
function LeanPoseModule.hipC0s(offset: number): (CFrame, CFrame)
	return hipC0(offset, 1, RIGHT_HIP_C1), hipC0(offset, -1, LEFT_HIP_C1)
end

function LeanPoseModule.isLeaning(character: Instance): boolean
	local amount = character:GetAttribute(LeanConfig.AmountAttribute)

	return type(amount) == "number" and amount > 0
end

-- De -1 a 1, como publicado pelo server
function LeanPoseModule.getOffset(character: Instance): number
	local side = character:GetAttribute(LeanConfig.SideAttribute)
	local amount = character:GetAttribute(LeanConfig.AmountAttribute)
	if type(side) ~= "number" or type(amount) ~= "number" then
		return 0
	end

	return side * amount
end

-- Deitado ou inclinado, a cabeça passa do corpo que colide e pode entrar em uma parede
function LeanPoseModule.isHeadAwayFromBody(character: Instance): boolean
	return CrouchPoseModule.isProne(character) or LeanPoseModule.isLeaning(character)
end

-- A raiz continua no centro do corpo inclinado: invisível, não pode parar tiro nem golpe
function LeanPoseModule.isLeaningRoot(part: BasePart): boolean
	local model = part.Parent

	return part.Name == "HumanoidRootPart" and model ~= nil and LeanPoseModule.isLeaning(model)
end

return table.freeze(LeanPoseModule)
