--!strict
-- Resolve um disparo no server: o que o raio atinge e quanto dano causa.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local DeployableBoxModule = require(ReplicatedStorage.Shared.Modules.DeployableBoxModule)
local DeployableBoxService = require(script.Parent.Parent.DeployableBox.DeployableBoxService)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local ShotPatternModule = require(ReplicatedStorage.Shared.Modules.ShotPatternModule)
local ShotRayModule = require(ReplicatedStorage.Shared.Modules.ShotRayModule)
local ShotRewind = require(script.Parent.ShotRewind)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

type Participant = ParticipantModule.Participant

export type Shot = {
	shooter: Participant,
	shooterCharacter: Model,
	weapon: WeaponConfig.Weapon,
	origin: Vector3,
	direction: Vector3,
	-- Compensação de atraso, em segundos (ver ShotRewind). Sem ela, como no tiro de um bot, os alvos
	-- valem onde estão
	delay: number?,
}

export type Result = {
	Hits: { CombatFeedbackService.Hit }, -- um por personagem atingido (bloco não conta)
	Impacts: { ShotEffectConfig.ShotImpact }, -- um por projétil
}

-- O que os projéteis de um tiro somaram em um personagem
type CharacterDamage = {
	character: Model,
	position: Vector3, -- do primeiro projétil que o acertou
	damage: number,
	headDamage: number,
}

-- Soma dos projéteis por alvo: cada um leva o dano uma vez só
type Tally = {
	blocks: { [BasePart]: number },
	boxes: { [Model]: boolean }, -- o tiro conta como um golpe em cada caixa
	characters: { [Humanoid]: CharacterDamage },
}

local ShotResolver = {}

function ShotResolver.isPathClear(shooterCharacter: Model, from: Vector3, to: Vector3): boolean
	return ShotRayModule.cast(shooterCharacter, from, to - from) == nil
end

-- Fração do dano da arma que sobra à distância do tiro
local function getDamageScale(weapon: WeaponConfig.Weapon, distance: number): number
	local falloff = weapon.DamageFalloff
	if not falloff then
		return 1
	end

	local span = falloff.EndDistance - falloff.StartDistance
	local progress = math.clamp((distance - falloff.StartDistance) / span, 0, 1)

	return 1 + (falloff.MinScale - 1) * progress
end

local function addCharacterDamage(shot: Shot, tally: Tally, part: BasePart, position: Vector3)
	local humanoid, character = CharacterDamageModule.findHumanoid(part)
	if not humanoid or not character or humanoid.Health <= 0 then
		return
	end

	if CharacterDamageModule.isAlly(shot.shooter, character) then
		return
	end

	local weapon = shot.weapon
	local isHead = part.Name == "Head" and part.Parent == character
	local baseDamage = if isHead then weapon.HeadDamage else weapon.BodyDamage
	-- A origem já foi validada pelo WeaponService
	local damage = baseDamage * getDamageScale(weapon, (position - shot.origin).Magnitude)

	local total = tally.characters[humanoid]
		or { character = character, position = position, damage = 0, headDamage = 0 }
	total.damage += damage
	if isHead then
		total.headDamage += damage
	end
	tally.characters[humanoid] = total
end

local function addToTally(shot: Shot, tally: Tally, part: BasePart, position: Vector3)
	local block = ConstructionModule.findRoot(part)
	if DestructibleBlockService.canBeDamaged(block) then
		-- A terra só para a bala: quem a quebra é a pá e a granada
		if not BlockHealthModule.isConstruction(block) then
			return
		end
		tally.blocks[block] = (tally.blocks[block] or 0) + shot.weapon.BlockDamage
		return
	end

	-- A caixa para a bala sem marcador de acerto nem número de dano
	local box = DeployableBoxModule.find(part)
	if box then
		tally.boxes[box] = true
		return
	end

	addCharacterDamage(shot, tally, part, position)
end

local function damageStructures(shooter: Participant, tally: Tally)
	-- Um bot não recebe terra, XP nem estatística pelo que destrói
	local attacker = if shooter:IsA("Player") then shooter else nil
	for block, damage in tally.blocks do
		DestructibleBlockService.applyDamage(block, damage, false, attacker)
	end

	-- As caixas só levam dano de jogadores
	if not attacker then
		return
	end
	for box in tally.boxes do
		DeployableBoxService.damage(box, attacker)
	end
end

local function applyDamage(
	shooter: Participant,
	humanoid: Humanoid,
	total: CharacterDamage
): CharacterDamageModule.DamageResult
	if not ParticipantModule.isBot(shooter) then
		return CharacterDamageModule.apply(humanoid, total.damage)
	end

	-- Antes do dano: o aviso da morte pode chegar antes de a eliminação ser relatada
	StatsService.expectBotKill(total.character)
	local result = CharacterDamageModule.apply(humanoid, total.damage)
	if not result.IsElimination then
		StatsService.cancelBotKill(total.character)
	end

	return result
end

local function damageCharacters(shooter: Participant, tally: Tally): { CombatFeedbackService.Hit }
	local hits: { CombatFeedbackService.Hit } = {}
	for humanoid, total in tally.characters do
		local result = applyDamage(shooter, humanoid, total)
		StatsService.reportDamage(shooter, total.character, result.Damage)
		if result.HasHit then
			table.insert(hits, {
				Target = total.character,
				Position = total.position,
				Damage = result.Damage,
				IsHeadshot = total.headDamage >= total.damage / 2,
				IsElimination = result.IsElimination,
				IsShielded = result.IsShielded,
				HasBrokenShield = result.HasBrokenShield,
			})
		end
	end

	return hits
end

function ShotResolver.resolve(shot: Shot): Result
	local tally: Tally = { blocks = {}, boxes = {}, characters = {} }
	local impacts: { ShotEffectConfig.ShotImpact } = {}

	-- Todos os raios antes de qualquer dano: um projétil não passa por um bloco que outro do
	-- mesmo tiro quebrou
	for _, direction in ShotPatternModule.getDirections(shot.weapon, shot.direction) do
		local displacement = direction * shot.weapon.Range
		local trace = if shot.delay
			then ShotRewind.trace(shot.shooterCharacter, shot.origin, displacement, shot.delay)
			else ShotRayModule.trace(shot.shooterCharacter, shot.origin, displacement)
		if trace.Part then
			addToTally(shot, tally, trace.Part, trace.EndPoint)
		end
		table.insert(impacts, {
			EndPoint = trace.EndPoint,
			Normal = trace.Normal,
			Surface = trace.Surface,
		})
	end

	damageStructures(shot.shooter, tally)

	return { Hits = damageCharacters(shot.shooter, tally), Impacts = impacts }
end

return table.freeze(ShotResolver)
