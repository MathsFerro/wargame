--!strict
-- Põe o capacete do time em quem nasce e o recolhe antes de o corpo sumir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HelmetPool = require(script.Parent.HelmetPool)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local helmets: { [Model]: Accessory } = {}
local playerConnections: { [Player]: { RBXScriptConnection } } = {}

local HelmetService = {}

local function findTeamColor(teamName: string): Color3?
	for _, team in TeamConfig.Teams do
		if team.Name == teamName then
			return team.Color.Color
		end
	end

	return nil
end

function HelmetService.equip(character: Model, teamName: string)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local color = findTeamColor(teamName)
	if not humanoid or humanoid.Health <= 0 or not color or helmets[character] then
		return
	end

	local helmet = HelmetPool.acquire(color)
	helmets[character] = helmet
	humanoid:AddAccessory(helmet)
end

function HelmetService.recover(character: Model)
	local helmet = helmets[character]
	if not helmet then
		return
	end

	helmets[character] = nil
	HelmetPool.release(helmet)
end

local function onCharacterAdded(player: Player, character: Model)
	-- O AddAccessory só prende o capacete com o personagem já no Workspace
	if not character:IsDescendantOf(workspace) then
		character.AncestryChanged:Wait()
	end
	character:WaitForChild("Humanoid")
	character:WaitForChild("Head")

	-- O jogador pode ter saído ou renascido durante a espera
	-- Depois do removePlayer não haveria quem recolhesse o capacete
	local team = player.Team
	if not playerConnections[player] or not team then
		return
	end
	if player.Character ~= character or not character:IsDescendantOf(workspace) then
		return
	end

	HelmetService.equip(character, team.Name)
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
		player.CharacterRemoving:Connect(HelmetService.recover),
	}
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
end

local function removePlayer(player: Player)
	if player.Character then
		HelmetService.recover(player.Character)
	end

	for _, connection in playerConnections[player] or {} do
		connection:Disconnect()
	end
	playerConnections[player] = nil
end

-- dummyCount: os personagens sem jogador, que também precisam de capacete no aquecimento do pool
function HelmetService.init(dummyCount: number)
	HelmetPool.init(dummyCount)

	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(HelmetService)
