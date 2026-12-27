--!strict
-- Resolve um disparo no server: o que o raio atinge e quanto dano causa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local CrouchPoseModule = require(ReplicatedStorage.Shared.Modules.CrouchPoseModule)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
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
	Hit: CombatFeedbackService.Hit?, -- dano causado em um personagem (bloco não conta)
	EndPoint: Vector3, -- onde a bala parou, ou o alcance da arma se nada foi atingido
	Normal: Vector3,
	Surface: ShotEffectConfig.Surface,
}

local ShotResolver = {}

-- Acessórios são atravessados para um chapéu não anular o acerto na cabeça, e a raiz de quem está
-- deitado, por ser invisível
local function findPassThrough(part: BasePart): Instance?
	if CrouchPoseModule.isProneRoot(part) then
		return part
	end

	return part:FindFirstAncestorWhichIsA("Accoutrement")
end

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

		local passThrough = findPassThrough(result.Instance)
		if not passThrough then
			return result
		end

		raycastParams:AddToFilter(passThrough)
	end
end

function ShotResolver.isPathClear(shooterCharacter: Model, from: Vector3, to: Vector3): boolean
	return castRay(shooterCharacter, from, to - from) == nil
end

local function classifySurface(result: RaycastResult): ShotEffectConfig.Surface
	local part = result.Instance
	if CharacterDamageModule.findHumanoid(part) then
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

-- nil se o disparo não tirou vida de um personagem
local function applyDamage(
	shot: Shot,
	part: BasePart,
	position: Vector3
): CombatFeedbackService.Hit?
	local weapon = shot.weapon
	if DestructibleBlockService.canBeDamaged(part) then
		if DestructibleBlockService.applyDamage(part, weapon.BlockDamage).HasBroken then
			StatsService.reportBlockDestroyed(shot.shooter)
		end
		return nil
	end

	local humanoid, character = CharacterDamageModule.findHumanoid(part)
	if not humanoid or not character or humanoid.Health <= 0 then
		return nil
	end

	if CharacterDamageModule.isAlly(shot.shooter, character) then
		return nil
	end

	local isHeadshot = part.Name == "Head" and part.Parent == character
	local damage = if isHeadshot then weapon.HeadDamage else weapon.BodyDamage
	local hasHit, isElimination, damageDealt = CharacterDamageModule.apply(humanoid, damage)
	StatsService.reportDamage(shot.shooter, character, damageDealt)
	if not hasHit then
		return nil
	end

	return {
		Target = character,
		Position = position,
		Damage = damageDealt,
		IsHeadshot = isHeadshot,
		IsElimination = isElimination,
	}
end

function ShotResolver.resolve(shot: Shot): Result
	local displacement = shot.direction * shot.weapon.Range
	local result = castRay(shot.shooterCharacter, shot.origin, displacement)
	if not result then
		return {
			EndPoint = shot.origin + displacement,
			Normal = Vector3.zero,
			Surface = "None",
		}
	end

	-- Antes do dano: o bloco pode ser destruído e o eliminado some
	local surface = classifySurface(result)
	local hit = applyDamage(shot, result.Instance, result.Position)

	return {
		Hit = hit,
		EndPoint = result.Position,
		Normal = result.Normal,
		Surface = surface,
	}
end

return table.freeze(ShotResolver)
