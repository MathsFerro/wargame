--!strict
-- Dano em personagens (jogadores e bonecos), comum às armas e à pá.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local TestDummyConfig = require(ReplicatedStorage.Shared.TestDummyConfig)

local CharacterDamageModule = {}

CharacterDamageModule.findHumanoid = CharacterLookupModule.findHumanoid

-- Os fantoches de teste com time valem como aliados de quem é do mesmo time
local function getTeamName(character: Model): string?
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

	return team ~= nil and getTeamName(targetCharacter) == team.Name
end

-- Quem ataca abre mão da proteção ao nascer
function CharacterDamageModule.endSpawnProtection(character: Model)
	for _, child in character:GetChildren() do
		if child:IsA("ForceField") then
			child:Destroy()
		end
	end
end

-- Retorna se o dano entrou, se ele eliminou e quanto de vida foi tirado
function CharacterDamageModule.apply(humanoid: Humanoid, damage: number): (boolean, boolean, number)
	local healthBefore = humanoid.Health

	-- TakeDamage respeita o ForceField, e nesse caso não há acerto a confirmar
	humanoid:TakeDamage(damage)

	local hasHit = humanoid.Health < healthBefore

	return hasHit, hasHit and humanoid.Health <= 0, healthBefore - math.max(humanoid.Health, 0)
end

return table.freeze(CharacterDamageModule)
