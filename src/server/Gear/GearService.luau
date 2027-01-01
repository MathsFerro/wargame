--!strict
-- Põe o equipamento do time (capacete, mochila e faixas) em quem nasce e o recolhe antes de o
-- corpo sumir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GearPool = require(script.Parent.GearPool)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local VipService = require(script.Parent.Parent.Vip.VipService)

local kits: { [Model]: { Accessory } } = {}
local playerConnections: { [Player]: { RBXScriptConnection } } = {}

local GearService = {}

local function findTeamColor(teamName: string): Color3?
	for _, team in TeamConfig.Teams do
		if team.Name == teamName then
			return team.Color.Color
		end
	end

	return nil
end

-- "isVip" é nil nos bots e bonecos de teste
function GearService.equip(character: Model, teamName: string, isVip: boolean?)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local color = findTeamColor(teamName)
	if not humanoid or humanoid.Health <= 0 or not color or kits[character] then
		return
	end

	local kit = GearPool.acquireKit(color, isVip == true)
	kits[character] = kit
	for _, accessory in kit do
		humanoid:AddAccessory(accessory)
	end
end

function GearService.recover(character: Model)
	local kit = kits[character]
	if not kit then
		return
	end

	kits[character] = nil
	for _, accessory in kit do
		GearPool.release(accessory)
	end
end

local function onCharacterAdded(player: Player, character: Model)
	-- Antes de qualquer espera: uma compra durante ela não muda este personagem
	local isVip = VipService.isVipCharacter(player, character)

	-- O AddAccessory só prende a peça com o personagem já no Workspace
	if not character:IsDescendantOf(workspace) then
		character.AncestryChanged:Wait()
	end
	character:WaitForChild("Humanoid")
	character:WaitForChild("Head")

	-- O jogador pode ter saído ou renascido durante a espera
	-- Depois do removePlayer não haveria quem recolhesse o equipamento
	local team = player.Team
	if not playerConnections[player] or not team then
		return
	end
	if player.Character ~= character or not character:IsDescendantOf(workspace) then
		return
	end

	GearService.equip(character, team.Name, isVip)
end

local function addPlayer(player: Player)
	if playerConnections[player] then
		return
	end

	playerConnections[player] = {
		player.CharacterAdded:Connect(function(character)
			onCharacterAdded(player, character)
		end),
		-- Cobre o corpo trocado sem morte
		player.CharacterRemoving:Connect(GearService.recover),
	}
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
end

local function removePlayer(player: Player)
	if player.Character then
		GearService.recover(player.Character)
	end

	for _, connection in playerConnections[player] or {} do
		connection:Disconnect()
	end
	playerConnections[player] = nil
end

-- npcCount: os personagens sem jogador, que também precisam de equipamento no aquecimento do pool
function GearService.init(npcCount: number)
	GearPool.init(npcCount)

	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(GearService)
