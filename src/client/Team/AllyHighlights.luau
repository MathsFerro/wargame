--!strict
-- Contorno dos aliados: um Highlight por aliado, reaproveitado a cada respawn.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

local localPlayer = Players.LocalPlayer

type State = {
	_folder: Folder,
	_highlights: { [Player]: Highlight },
	_playerConnections: { [Player]: { RBXScriptConnection } },
	_connections: { RBXScriptConnection },
}

local AllyHighlights = {}
AllyHighlights.__index = AllyHighlights

export type AllyHighlights = typeof(setmetatable({} :: State, AllyHighlights))

local function createHighlight(parent: Instance): Highlight
	local settings = TeamConfig.AllyHighlight
	local highlight = Instance.new("Highlight")
	highlight.OutlineTransparency = settings.OutlineTransparency
	highlight.FillTransparency = settings.FillTransparency
	highlight.DepthMode = settings.DepthMode
	highlight.Parent = parent

	return highlight
end

local function getHighlightColor(team: Team): Color3
	for _, settings in TeamConfig.Teams do
		if settings.Name == team.Name then
			return settings.HighlightColor
		end
	end

	return team.TeamColor.Color
end

local function removeHighlight(self: AllyHighlights, player: Player)
	local highlight = self._highlights[player]
	if highlight then
		highlight:Destroy()
		self._highlights[player] = nil
	end
end

local function refresh(self: AllyHighlights, player: Player)
	local team = player.Team
	local character = player.Character
	if player == localPlayer or not team or team ~= localPlayer.Team or not character then
		removeHighlight(self, player)
		return
	end

	local highlight = self._highlights[player] or createHighlight(self._folder)
	self._highlights[player] = highlight
	local color = getHighlightColor(team)
	highlight.OutlineColor = color
	highlight.FillColor = color
	highlight.Adornee = character
end

local function refreshAll(self: AllyHighlights)
	for _, player in Players:GetPlayers() do
		refresh(self, player)
	end
end

local function watchPlayer(self: AllyHighlights, player: Player)
	if player == localPlayer or self._playerConnections[player] then
		return
	end

	local function update()
		refresh(self, player)
	end

	self._playerConnections[player] = {
		player.CharacterAdded:Connect(update),
		player:GetPropertyChangedSignal("Team"):Connect(update),
	}
	update()
end

local function unwatchPlayer(self: AllyHighlights, player: Player)
	for _, connection in self._playerConnections[player] or {} do
		connection:Disconnect()
	end
	self._playerConnections[player] = nil
	removeHighlight(self, player)
end

function AllyHighlights.new(): AllyHighlights
	local folder = Instance.new("Folder")
	folder.Name = "AllyHighlights"
	folder.Parent = workspace

	local self = setmetatable({
		_folder = folder,
		_highlights = {} :: { [Player]: Highlight },
		_playerConnections = {} :: { [Player]: { RBXScriptConnection } },
		_connections = {} :: { RBXScriptConnection },
	}, AllyHighlights)

	self._connections = {
		Players.PlayerAdded:Connect(function(player)
			watchPlayer(self, player)
		end),
		Players.PlayerRemoving:Connect(function(player)
			unwatchPlayer(self, player)
		end),
		localPlayer:GetPropertyChangedSignal("Team"):Connect(function()
			refreshAll(self)
		end),
	}

	for _, player in Players:GetPlayers() do
		watchPlayer(self, player)
	end

	return self
end

function AllyHighlights.Destroy(self: AllyHighlights)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)

	for player in table.clone(self._playerConnections) do
		unwatchPlayer(self, player)
	end

	self._folder:Destroy()
end

return AllyHighlights
