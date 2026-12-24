--!strict
-- Deslocamento da câmera para o ombro direito, encurtado quando há parede ao lado.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CameraConfig = require(ReplicatedStorage.Shared.CameraConfig)
local CameraMode = require(script.Parent.CameraMode)
local SpringModule = require(ReplicatedStorage.Shared.Modules.SpringModule)

local settings = CameraConfig.ThirdPerson

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

type State = {
	_character: Model,
	_rootPart: BasePart,
	_distance: SpringModule.Spring<number>,
}

local ShoulderOffset = {}
ShoulderOffset.__index = ShoulderOffset

export type ShoulderOffset = typeof(setmetatable({} :: State, ShoulderOffset))

local function findCharacter(part: Instance): Model?
	local model = part:FindFirstAncestorOfClass("Model")

	while model do
		if model:FindFirstChildOfClass("Humanoid") then
			return model
		end
		model = model:FindFirstAncestorOfClass("Model")
	end

	return nil
end

-- Só o cenário encurta o ombro: os outros personagens são atravessados
local function findWallDistance(character: Model, origin: Vector3, displacement: Vector3): number?
	raycastParams.FilterDescendantsInstances = { character }

	while true do
		local result = workspace:Raycast(origin, displacement, raycastParams)
		if not result then
			return nil
		end

		local otherCharacter = findCharacter(result.Instance)
		if not otherCharacter then
			return result.Distance
		end

		raycastParams:AddToFilter(otherCharacter)
	end
end

function ShoulderOffset.new(character: Model, rootPart: BasePart): ShoulderOffset
	return setmetatable({
		_character = character,
		_rootPart = rootPart,
		_distance = SpringModule.new(0, {
			Frequency = settings.ShoulderSpring.Frequency,
			DampingRatio = settings.ShoulderSpring.DampingRatio,
			Manual = true,
		}),
	}, ShoulderOffset)
end

-- Retorna a distância que se busca e o máximo que ainda não atravessa a parede
local function findLimits(self: ShoulderOffset): (number, number)
	local rootPart = self._rootPart
	local origin = rootPart.Position + Vector3.yAxis * settings.ShoulderHeight
	local reach = settings.ShoulderOffset + settings.WallEaseMargin
	local displacement = rootPart.CFrame.RightVector * reach
	local wallDistance = findWallDistance(self._character, origin, displacement)
	if not wallDistance then
		return settings.ShoulderOffset, settings.ShoulderOffset
	end

	local target = math.clamp(wallDistance - settings.WallEaseMargin, 0, settings.ShoulderOffset)
	local limit = math.clamp(wallDistance - settings.WallMargin, 0, settings.ShoulderOffset)

	return target, limit
end

-- Relativo à raiz do personagem, como Humanoid.CameraOffset. Zero na 1ª pessoa
function ShoulderOffset.update(self: ShoulderOffset, deltaTime: number): Vector3
	if not CameraMode.isThirdPerson() then
		self._distance:SetPosition(0)
		self._distance:SetTarget(0)
		return Vector3.zero
	end

	local target, limit = findLimits(self)
	self._distance:SetTarget(target)
	self._distance:Step(deltaTime)
	-- A suavização nunca passa do limite, senão a câmera atravessaria a parede
	if self._distance:GetPosition() > limit then
		self._distance:SetPosition(limit)
	end

	return Vector3.xAxis * self._distance:GetPosition()
end

function ShoulderOffset.Destroy(self: ShoulderOffset)
	self._distance:Destroy()
end

return ShoulderOffset
