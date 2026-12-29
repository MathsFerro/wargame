--!strict
-- Resolve um disparo no server: o que o raio atinge e quanto dano causa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local DeployableBoxModule = require(ReplicatedStorage.Shared.Modules.DeployableBoxModule)
local DeployableBoxService = require(script.Parent.Parent.DeployableBox.DeployableBoxService)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local DirtMoundService = require(script.Parent.Parent.DestructibleBlock.DirtMoundService)
local DirtStripModule = require(ReplicatedStorage.Shared.Modules.DirtStripModule)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local ShotRayModule = require(ReplicatedStorage.Shared.Modules.ShotRayModule)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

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

function ShotResolver.isPathClear(shooterCharacter: Model, from: Vector3, to: Vector3): boolean
	return ShotRayModule.cast(shooterCharacter, from, to - from) == nil
end

-- nil se o disparo não causou dano em um personagem
local function applyDamage(
	shot: Shot,
	part: BasePart,
	position: Vector3
): CombatFeedbackService.Hit?
	local weapon = shot.weapon
	if DestructibleBlockService.canBeDamaged(part) then
		local response =
			DestructibleBlockService.applyDamage(part, weapon.BlockDamage, false, shot.shooter)
		-- Construções não contam como blocos destruídos
		if response.HasBroken and not BlockHealthModule.isConstruction(part) then
			StatsService.reportBlockDestroyed(shot.shooter)
		end
		return nil
	end

	-- A caixa para a bala sem marcador de acerto nem número de dano
	local box = DeployableBoxModule.find(part)
	if box then
		DeployableBoxService.damage(box, shot.shooter)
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
	local result = CharacterDamageModule.apply(humanoid, damage)
	StatsService.reportDamage(shot.shooter, character, result.Damage)
	if not result.HasHit then
		return nil
	end

	return {
		Target = character,
		Position = position,
		Damage = result.Damage,
		IsHeadshot = isHeadshot,
		IsElimination = result.IsElimination,
		IsShielded = result.IsShielded,
		HasBrokenShield = result.HasBrokenShield,
	}
end

function ShotResolver.resolve(shot: Shot): Result
	local displacement = shot.direction * shot.weapon.Range
	local trace = ShotRayModule.trace(shot.shooterCharacter, shot.origin, displacement)
	local part = trace.Part
	-- Na faixa do monte, o dano vai para o bloco atingido, recortado agora
	if part and DirtStripModule.isStrip(part) then
		part = DirtMoundService.carveStruck(part, trace.EndPoint, trace.Normal)
	end
	local hit = if part then applyDamage(shot, part, trace.EndPoint) else nil

	return {
		Hit = hit,
		EndPoint = trace.EndPoint,
		Normal = trace.Normal,
		Surface = trace.Surface,
	}
end

return table.freeze(ShotResolver)
