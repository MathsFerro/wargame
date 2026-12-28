--!strict
-- Dano em personagens (jogadores e bonecos), comum às armas e à pá.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthService = require(script.Parent.Parent.Health.HealthService)
local ShieldService = require(script.Parent.Parent.Shield.ShieldService)

local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local ShieldModule = require(ReplicatedStorage.Shared.Modules.ShieldModule)
local TestDummyConfig = require(ReplicatedStorage.Shared.TestDummyConfig)

export type DamageResult = {
	HasHit: boolean,
	IsElimination: boolean,
	Damage: number, -- o que de fato saiu, somando escudo e vida
	IsShielded: boolean, -- ainda sobrou escudo depois do golpe
	HasBrokenShield: boolean,
}

local NO_HIT: DamageResult = table.freeze({
	HasHit = false,
	IsElimination = false,
	Damage = 0,
	IsShielded = false,
	HasBrokenShield = false,
})

local CharacterDamageModule = {}

CharacterDamageModule.findHumanoid = CharacterLookupModule.findHumanoid

-- Os fantoches de teste com time valem como aliados de quem é do mesmo time
function CharacterDamageModule.getTeamName(character: Model): string?
	local player = Players:GetPlayerFromCharacter(character)
	if not player then
		return character:GetAttribute(TestDummyConfig.TeamAttribute)
	end

	local team = player.Team

	return if team then team.Name else nil
end

-- Não há fogo amigo
function CharacterDamageModule.isAlly(attacker: Player, targetCharacter: Model): boolean
	local team = attacker.Team

	return team ~= nil and CharacterDamageModule.getTeamName(targetCharacter) == team.Name
end

-- Quem ataca abre mão da proteção ao nascer
function CharacterDamageModule.endSpawnProtection(character: Model)
	for _, child in character:GetChildren() do
		if child:IsA("ForceField") then
			child:Destroy()
		end
	end
end

-- Dano absorvido pelo escudo também é dano tomado: reinicia a regeneração e pausa a cura
local function registerShieldDamage(character: Model)
	local player = Players:GetPlayerFromCharacter(character)
	if player then
		HealthService.registerDamage(player)
	end
end

-- O escudo sai primeiro, e o que passar dele no mesmo golpe vai para a vida
function CharacterDamageModule.apply(humanoid: Humanoid, damage: number): DamageResult
	local character = humanoid.Parent
	-- A proteção ao nascer barra o golpe inteiro, sem gastar o escudo
	if
		not character
		or not character:IsA("Model")
		or character:FindFirstChildOfClass("ForceField")
	then
		return NO_HIT
	end

	local absorbed = ShieldService.absorb(character, damage)
	if absorbed > 0 then
		registerShieldDamage(character)
	end

	local healthBefore = humanoid.Health
	if damage > absorbed then
		humanoid:TakeDamage(damage - absorbed)
	end

	local dealt = absorbed + healthBefore - math.max(humanoid.Health, 0)
	local isShielded = ShieldModule.read(character) > 0

	return {
		HasHit = dealt > 0,
		IsElimination = dealt > 0 and humanoid.Health <= 0,
		Damage = dealt,
		IsShielded = isShielded,
		HasBrokenShield = absorbed > 0 and not isShielded,
	}
end

return table.freeze(CharacterDamageModule)
