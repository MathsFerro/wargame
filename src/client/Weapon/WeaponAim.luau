--!strict
-- Mira da arma na 3ª pessoa: acha o ponto sob o centro da tela e mira nele a partir da cabeça.
-- O server recusaria um tiro saindo da câmera, que fica longe do personagem.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimRay = require(script.Parent.Parent.Camera.AimRay)
local ShotRayModule = require(ReplicatedStorage.Shared.Modules.ShotRayModule)

local MIN_AIM_DISTANCE = 0.001

local WeaponAim = {}

-- Para no mesmo que o raio do server
local function findAimPoint(character: Model, from: Vector3, displacement: Vector3): Vector3
	local result = ShotRayModule.cast(character, from, displacement)

	return if result then result.Position else from + displacement
end

-- Retorna a origem e a direção do tiro, ou nil se o personagem não tiver cabeça
function WeaponAim.fromHead(camera: Camera, character: Model, range: number): (Vector3?, Vector3?)
	local head = character:FindFirstChild("Head")
	if not head or not head:IsA("BasePart") then
		return nil, nil
	end

	local start, direction = AimRay.fromScreenCenter(camera, head)
	local toPoint = findAimPoint(character, start, direction * range) - head.Position
	if toPoint.Magnitude < MIN_AIM_DISTANCE then
		return head.Position, direction
	end

	return head.Position, toPoint.Unit
end

return table.freeze(WeaponAim)
