--!strict
-- O que uma explosão atinge e quanto: personagens, blocos, construções, caixas e arame. A
-- cobertura é conferida antes de qualquer estrutura quebrar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local CharacterDamageModule = require(script.Parent.Parent.Modules.CharacterDamageModule)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local CombatFeedbackService = require(script.Parent.Parent.CombatFeedback.CombatFeedbackService)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local DeathCamService = require(script.Parent.Parent.DeathCam.DeathCamService)
local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local DeployableBoxModule = require(ReplicatedStorage.Shared.Modules.DeployableBoxModule)
local DeployableBoxService = require(script.Parent.Parent.DeployableBox.DeployableBoxService)
local DestructibleBlockService =
	require(script.Parent.Parent.DestructibleBlock.DestructibleBlockService)
local DirtMoundService = require(script.Parent.Parent.DestructibleBlock.DirtMoundService)
local DirtStripModule = require(ReplicatedStorage.Shared.Modules.DirtStripModule)
local KillFeedService = require(script.Parent.Parent.KillFeed.KillFeedService)
local StatsService = require(script.Parent.Parent.Stats.StatsService)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local ThrowableTrajectoryModule =
	require(ReplicatedStorage.Shared.Modules.ThrowableTrajectoryModule)

-- Perto das pontas de cada membro, sem chegar na face
local BODY_SAMPLE = 0.45

export type Blast = {
	thrower: Player,
	team: Team, -- o do arremesso, mesmo que o dono troque depois
	throwable: ThrowableConfig.Throwable,
	explosion: ThrowableConfig.Explosion, -- a do throwable
	position: Vector3,
}

type Target = { character: Model, humanoid: Humanoid, position: Vector3, damage: number }

local ExplosionResolver = {}

-- Basta um ponto do corpo à vista: só a cobertura do corpo todo anula o dano
local function isExposed(position: Vector3, character: Model): boolean
	for _, part in character:GetChildren() do
		if not part:IsA("BasePart") or part.Name == "HumanoidRootPart" then
			continue
		end

		local reach = part.CFrame.UpVector * part.Size.Y * BODY_SAMPLE
		for _, point in { part.Position, part.Position + reach, part.Position - reach } do
			if not ThrowableTrajectoryModule.isCovered(position, point) then
				return true
			end
		end
	end

	return false
end

local function getDamage(explosion: ThrowableConfig.Explosion, distance: number): number
	local falloff = math.clamp(
		(distance - explosion.FullDamageRadius) / (explosion.Radius - explosion.FullDamageRadius),
		0,
		1
	)

	return explosion.MaxDamage + (explosion.MinDamage - explosion.MaxDamage) * falloff
end

-- O próprio dono sempre conta; os aliados do time do arremesso, nunca
local function isSpared(blast: Blast, character: Model): boolean
	if character == blast.thrower.Character then
		return false
	end

	return CharacterDamageModule.getTeamName(character) == blast.team.Name
end

local function findTarget(blast: Blast, character: Model): Target?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local torso = character:FindFirstChild("Torso") or character:FindFirstChild("HumanoidRootPart")
	if not character:IsDescendantOf(workspace) or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	if not torso or not torso:IsA("BasePart") or isSpared(blast, character) then
		return nil
	end

	local explosion = blast.explosion
	local distance = (torso.Position - blast.position).Magnitude
	if distance > explosion.Radius or not isExposed(blast.position, character) then
		return nil
	end

	return {
		character = character,
		humanoid = humanoid,
		position = torso.Position,
		damage = getDamage(explosion, distance),
	}
end

local function isBoxExposed(position: Vector3, box: Model): boolean
	local info = DeployableBoxService.getInfo(box)
	if not info then
		return false
	end

	local height = Vector3.yAxis * DeployableBoxConfig.Size.Y
	for _, point in { info.position + height / 2, info.position + height } do
		if not ThrowableTrajectoryModule.isCovered(position, point) then
			return true
		end
	end

	return false
end

local function findExposedBoxes(parts: { BasePart }, position: Vector3): { Model }
	local boxes: { Model } = {}
	local checked: { [Model]: boolean } = {}
	for _, part in parts do
		local box = DeployableBoxModule.find(part)
		if not box or checked[box] then
			continue
		end

		checked[box] = true
		if isBoxExposed(position, box) then
			table.insert(boxes, box)
		end
	end

	return boxes
end

local function damageBlock(blast: Blast, block: BasePart, amount: number)
	local response = DestructibleBlockService.applyDamage(block, amount, false, blast.thrower)
	-- Construções não contam como blocos destruídos
	if response.HasBroken and not BlockHealthModule.isConstruction(block) then
		StatsService.reportBlockDestroyed(blast.thrower)
	end
end

-- A faixa do monte não leva dano: os blocos dela ao alcance são recortados e quebrados
local function breakStripBlocks(blast: Blast, strip: BasePart)
	local explosion = blast.explosion
	local radius = if DirtStripModule.isFloor(strip)
		then explosion.FloorBlockRadius
		else explosion.BlockRadius
	for _, block in DirtMoundService.carveSphere(strip, blast.position, radius) do
		damageBlock(blast, block, BlockConfig.MaxHealth)
	end
end

-- Uma construção pode ter várias peças que colidem, e leva o dano uma vez só
local function findStructures(parts: { BasePart }): { BasePart }
	local structures: { BasePart } = {}
	local checked: { [BasePart]: boolean } = {}
	for _, part in parts do
		local structure = ConstructionModule.findRoot(part)
		if not checked[structure] then
			checked[structure] = true
			table.insert(structures, structure)
		end
	end

	return structures
end

local function damageStructure(blast: Blast, part: BasePart)
	if DirtStripModule.isStrip(part) then
		breakStripBlocks(blast, part)
		return
	end

	if not DestructibleBlockService.canBeDamaged(part) then
		return
	end

	local explosion = blast.explosion
	if not BlockHealthModule.isConstruction(part) then
		if (part.Position - blast.position).Magnitude <= explosion.BlockRadius then
			damageBlock(blast, part, BlockConfig.MaxHealth)
		end
		return
	end

	-- O arame inimigo some de uma vez, e o do próprio time fica intacto
	if ConstructionModule.isPassable(part) then
		if part:GetAttribute(ConstructionConfig.TeamAttribute) ~= blast.team.Name then
			damageBlock(blast, part, BlockHealthModule.getMaxHealth(part))
		end
		return
	end

	local construction = ConstructionModule.find(part)
	local override = construction and explosion.ConstructionDamageById[construction.Id]
	damageBlock(blast, part, override or explosion.ConstructionDamage)
end

local function reportElimination(blast: Blast, character: Model)
	local weaponId = blast.throwable.Id
	KillFeedService.reportKill(blast.thrower, character, weaponId)
	StatsService.reportKill(blast.thrower, character, weaponId, false)
	DeathCamService.reportElimination(blast.thrower, character)
end

-- Retorna o acerto a avisar ao dono. nil no próprio dono, em quem trocou de time e agora é aliado
-- dele, e quando nada saiu
local function damageTarget(blast: Blast, target: Target): CombatFeedbackService.Hit?
	local thrower, character = blast.thrower, target.character
	local result = CharacterDamageModule.apply(target.humanoid, target.damage)
	if not result.HasHit then
		return nil
	end

	local isSelf = character == thrower.Character
	if isSelf or CharacterDamageModule.isAlly(thrower, character) then
		local victim = Players:GetPlayerFromCharacter(character)
		if victim then
			CombatFeedbackService.reportDamageTaken(victim, result.Damage, thrower, blast.position)
		end
		return nil
	end

	StatsService.reportDamage(thrower, character, result.Damage)
	if result.IsElimination then
		reportElimination(blast, character)
	end

	return {
		Target = character,
		Position = target.position,
		Damage = result.Damage,
		IsHeadshot = false,
		IsElimination = result.IsElimination,
		IsShielded = result.IsShielded,
		HasBrokenShield = result.HasBrokenShield,
		Origin = blast.position,
	}
end

-- Nada aqui pode pausar a thread
function ExplosionResolver.explode(blast: Blast)
	local parts = workspace:GetPartBoundsInRadius(blast.position, blast.explosion.Radius)

	local targets: { Target } = {}
	for _, character in CharacterModule.findAll() do
		local target = findTarget(blast, character)
		if target then
			table.insert(targets, target)
		end
	end
	local boxes = findExposedBoxes(parts, blast.position)

	DestructibleBlockService.groupBreaks(function()
		for _, structure in findStructures(parts) do
			damageStructure(blast, structure)
		end
	end)

	for _, box in boxes do
		DeployableBoxService.destroyIfEnemy(box, blast.team)
	end

	local hits: { CombatFeedbackService.Hit } = {}
	for _, target in targets do
		local hit = damageTarget(blast, target)
		if hit then
			table.insert(hits, hit)
		end
	end
	CombatFeedbackService.reportHits(blast.thrower, hits)
end

return table.freeze(ExplosionResolver)
