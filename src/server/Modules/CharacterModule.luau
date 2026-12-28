--!strict
-- Consultas sobre personagens no server.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TestDummyConfig = require(ReplicatedStorage.Shared.TestDummyConfig)

local CharacterModule = {}

-- Os personagens dos jogadores e os bonecos de teste, vivos ou não
function CharacterModule.findAll(): { Model }
	local characters = CollectionService:GetTagged(TestDummyConfig.Tag) :: { any }
	for _, player in Players:GetPlayers() do
		if player.Character then
			table.insert(characters, player.Character)
		end
	end

	return characters
end

-- Retorna o personagem vivo e a cabeça dele, ou nil se o jogador não puder agir
function CharacterModule.findAlive(player: Player): (Model?, BasePart?)
	local character = player.Character
	if not character or not character:IsDescendantOf(workspace) then
		return nil, nil
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local head = character:FindFirstChild("Head")
	if not humanoid or humanoid.Health <= 0 or not head or not head:IsA("BasePart") then
		return nil, nil
	end

	return character, head
end

-- O Roblox só deixa uma Tool na mão, mas um client modificado pode mover várias para o
-- personagem e usar todas sem trocar de item nem pagar o saque
function CharacterModule.hasSeveralTools(character: Model): boolean
	local toolCount = 0
	for _, child in character:GetChildren() do
		if child:IsA("Tool") then
			toolCount += 1
		end
	end

	return toolCount > 1
end

return table.freeze(CharacterModule)
