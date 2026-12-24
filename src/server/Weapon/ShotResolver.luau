--!strict
-- Resolve um disparo no server: o que o raio atinge e quanto dano causa.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

-- Reaproveitado para não criar um objeto por disparo. Nada aqui pausa a thread.
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

local ShotResolver = {}

-- Acessórios são atravessados para um chapéu não anular o acerto na cabeça
local function castRay(
	shooterCharacter: Model,
	origin: Vector3,
	displacement: Vector3
): RaycastResult?
	raycastParams.FilterDescendantsInstances = { shooterCharacter }

	while true do
		local result = workspace:Raycast(origin, displacement, raycastParams)
		if not result then
			return nil
		end

		local accessory = result.Instance:FindFirstAncestorWhichIsA("Accoutrement")
		if not accessory then
			return result
		end

		raycastParams:AddToFilter(accessory)
	end
end

local function findHumanoid(part: Instance): (Humanoid?, Model?)
	local model = part:FindFirstAncestorOfClass("Model")

	while model do
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		if humanoid then
			return humanoid, model
		end
		model = model:FindFirstAncestorOfClass("Model")
	end

	return nil, nil
end

local function isAlly(shooter: Player, targetCharacter: Model): boolean
	local target = Players:GetPlayerFromCharacter(targetCharacter)

	return target ~= nil and shooter.Team ~= nil and target.Team == shooter.Team
end

function ShotResolver.isPathClear(shooterCharacter: Model, from: Vector3, to: Vector3): boolean
	return castRay(shooterCharacter, from, to - from) == nil
end

-- Retorna se o disparo causou dano em um personagem (bloco não conta como acerto) e o personagem
-- que ele eliminou, se houver
function ShotResolver.resolve(
	shooter: Player,
	shooterCharacter: Model,
	origin: Vector3,
	direction: Vector3
): (boolean, Model?)
	local result = castRay(shooterCharacter, origin, direction * WeaponConfig.Range)
	if not result then
		return false, nil
	end

	if DestructibleBlockService.canBeDamaged(result.Instance) then
		DestructibleBlockService.applyDamage(result.Instance, WeaponConfig.BlockDamage)
		return false, nil
	end

	local humanoid, character = findHumanoid(result.Instance)
	if not humanoid or not character or humanoid.Health <= 0 then
		return false, nil
	end

	if isAlly(shooter, character) then
		return false, nil
	end

	local isHeadshot = result.Instance.Name == "Head" and result.Instance.Parent == character
	local multiplier = if isHeadshot then WeaponConfig.HeadshotMultiplier else 1
	local healthBefore = humanoid.Health

	-- TakeDamage respeita o ForceField, e nesse caso não há acerto a confirmar
	humanoid:TakeDamage(WeaponConfig.Damage * multiplier)

	local hasHit = humanoid.Health < healthBefore
	local isElimination = hasHit and humanoid.Health <= 0

	return hasHit, if isElimination then character else nil
end

return table.freeze(ShotResolver)
