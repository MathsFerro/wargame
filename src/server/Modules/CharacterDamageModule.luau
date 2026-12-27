--!strict
-- Dano em personagens (jogadores e bonecos), comum às armas e à pá.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)

local CharacterDamageModule = {}

CharacterDamageModule.findHumanoid = CharacterLookupModule.findHumanoid

-- Não há fogo amigo
function CharacterDamageModule.isAlly(attacker: Player, targetCharacter: Model): boolean
	local target = Players:GetPlayerFromCharacter(targetCharacter)

	return target ~= nil and attacker.Team ~= nil and target.Team == attacker.Team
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
