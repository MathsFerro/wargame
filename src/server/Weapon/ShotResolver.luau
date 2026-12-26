--!strict
-- Resolve um disparo no server: o que o raio atinge e quanto dano causa.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

-- Reaproveitado para não criar um objeto por disparo. Nada aqui pausa a thread.
local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Exclude

export type Shot = {
	shooter: Player,
	shooterCharacter: Model,
	weapon: WeaponConfig.Weapon,
	origin: Vector3,
	direction: Vector3,
}

export type Result = {
	HasHit: boolean, -- causou dano em um personagem (bloco não conta)
	IsHeadshot: boolean, -- o dano foi na cabeça
	EliminatedCharacter: Model?,
	EndPoint: Vector3, -- onde a bala parou, ou o alcance da arma se nada foi atingido
	Normal: Vector3,
	Surface: ShotEffectConfig.Surface,
}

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

local function classifySurface(result: RaycastResult): ShotEffectConfig.Surface
	local part = result.Instance
	if findHumanoid(part) then
		return "Character"
	end

	-- A transparência do Terrain não diz se ele aparece
	if part.Transparency >= 1 and not part:IsA("Terrain") then
		return "None"
	end

	if DestructibleBlockService.canBeDamaged(part) then
		return "Dirt"
	end

	return if ShotEffectConfig.DirtMaterials[result.Material] then "Dirt" else "Hard"
end

-- Retorna se causou dano em um personagem, se foi na cabeça e o personagem eliminado, se houver
local function applyDamage(shot: Shot, part: BasePart): (boolean, boolean, Model?)
	local weapon = shot.weapon
	if DestructibleBlockService.canBeDamaged(part) then
		DestructibleBlockService.applyDamage(part, weapon.BlockDamage)
		return false, false, nil
	end

	local humanoid, character = findHumanoid(part)
	if not humanoid or not character or humanoid.Health <= 0 then
		return false, false, nil
	end

	if isAlly(shot.shooter, character) then
		return false, false, nil
	end

	local isHeadshot = part.Name == "Head" and part.Parent == character
	local healthBefore = humanoid.Health

	-- TakeDamage respeita o ForceField, e nesse caso não há acerto a confirmar
	humanoid:TakeDamage(if isHeadshot then weapon.HeadDamage else weapon.BodyDamage)

	local hasHit = humanoid.Health < healthBefore
	local isElimination = hasHit and humanoid.Health <= 0

	return hasHit, hasHit and isHeadshot, if isElimination then character else nil
end

function ShotResolver.resolve(shot: Shot): Result
	local displacement = shot.direction * shot.weapon.Range
	local result = castRay(shot.shooterCharacter, shot.origin, displacement)
	if not result then
		return {
			HasHit = false,
			IsHeadshot = false,
			EndPoint = shot.origin + displacement,
			Normal = Vector3.zero,
			Surface = "None",
		}
	end

	-- Antes do dano: o bloco pode ser destruído e o eliminado some
	local surface = classifySurface(result)
	local hasHit, isHeadshot, eliminatedCharacter = applyDamage(shot, result.Instance)

	return {
		HasHit = hasHit,
		IsHeadshot = isHeadshot,
		EliminatedCharacter = eliminatedCharacter,
		EndPoint = result.Position,
		Normal = result.Normal,
		Surface = surface,
	}
end

return table.freeze(ShotResolver)
