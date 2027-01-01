--!strict
-- Identificação dos aliados: um Highlight por aliado, reaproveitado a cada respawn, e um
-- losango novo a cada personagem. O aliado é um jogador, um bot ou um fantoche de teste com time.
-- O contorno atravessa paredes, então a distância e a fumaça são conferidas aqui.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Teams = game:GetService("Teams")

local AllyMarker = require(script.Parent.AllyMarker)
local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local TestDummyConfig = require(ReplicatedStorage.Shared.TestDummyConfig)

local localPlayer = Players.LocalPlayer

-- Personagens sem jogador: cada um é um aliado novo, e não o corpo novo do mesmo
local NPC_TAGS = { TestDummyConfig.TeamTag, BotConfig.CharacterTag }

type State = {
	_folder: Folder,
	_highlights: { [Instance]: Highlight },
	_markers: { [Instance]: AllyMarker.AllyMarker },
	_subjectConnections: { [Instance]: { RBXScriptConnection } },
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
	highlight.Enabled = false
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

-- Time e corpo de um jogador ou de um personagem sem jogador
local function getTeamAndCharacter(subject: Instance): (Team?, Model?)
	if subject:IsA("Player") then
		return subject.Team, subject.Character
	end

	local bot = ParticipantModule.fromCharacter(subject :: Model)
	if bot then
		return ParticipantModule.getTeam(bot), subject :: Model
	end

	local teamName = subject:GetAttribute(TestDummyConfig.TeamAttribute)
	if typeof(teamName) ~= "string" then
		return nil, nil
	end

	return Teams:FindFirstChild(teamName) :: Team?, subject :: Model
end

-- A fumaça só esconde o contorno se tampar a cabeça e o tronco
local function isHiddenBySmoke(origin: Vector3, character: Model, root: BasePart): boolean
	if not SmokeVolumeModule.isSegmentBlocked(origin, root.Position) then
		return false
	end

	local head = character:FindFirstChild("Head") :: BasePart?

	return not head or SmokeVolumeModule.isSegmentBlocked(origin, head.Position)
end

local function updateVisibility(highlight: Highlight)
	local camera = workspace.CurrentCamera
	local character = highlight.Adornee :: Model?
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not camera or not character or not root then
		highlight.Enabled = false
		return
	end

	local origin = camera.CFrame.Position
	local isNear = (root.Position - origin).Magnitude <= TeamConfig.AllyHighlight.MaxDistance
	highlight.Enabled = isNear and not isHiddenBySmoke(origin, character, root)
end

local function removeMarker(self: AllyHighlights, subject: Instance)
	local marker = self._markers[subject]
	if marker then
		marker:Destroy()
		self._markers[subject] = nil
	end
end

local function removeIndicators(self: AllyHighlights, subject: Instance)
	removeMarker(self, subject)

	local highlight = self._highlights[subject]
	if highlight then
		highlight:Destroy()
		self._highlights[subject] = nil
	end
end

local function refresh(self: AllyHighlights, subject: Instance)
	local team, character = getTeamAndCharacter(subject)
	if subject == localPlayer or not team or team ~= localPlayer.Team or not character then
		removeIndicators(self, subject)
		return
	end

	local highlight = self._highlights[subject] or createHighlight(self._folder)
	self._highlights[subject] = highlight
	local color = getHighlightColor(team)
	highlight.OutlineColor = color
	highlight.Adornee = character
	updateVisibility(highlight)

	removeMarker(self, subject)
	self._markers[subject] = AllyMarker.new(character, color, self._folder)
end

local function refreshAll(self: AllyHighlights)
	for subject in self._subjectConnections do
		refresh(self, subject)
	end
end

local function watch(self: AllyHighlights, subject: Instance)
	if subject == localPlayer or self._subjectConnections[subject] then
		return
	end

	local function update()
		refresh(self, subject)
	end

	self._subjectConnections[subject] = if subject:IsA("Player")
		then {
			subject.CharacterAdded:Connect(update),
			subject:GetPropertyChangedSignal("Team"):Connect(update),
		}
		else {}
	update()
end

local function unwatch(self: AllyHighlights, subject: Instance)
	for _, connection in self._subjectConnections[subject] or {} do
		connection:Disconnect()
	end
	self._subjectConnections[subject] = nil
	removeIndicators(self, subject)
end

function AllyHighlights.new(): AllyHighlights
	local folder = Instance.new("Folder")
	folder.Name = "AllyHighlights"
	folder.Parent = workspace

	local self = setmetatable({
		_folder = folder,
		_highlights = {} :: { [Instance]: Highlight },
		_markers = {} :: { [Instance]: AllyMarker.AllyMarker },
		_subjectConnections = {} :: { [Instance]: { RBXScriptConnection } },
		_connections = {} :: { RBXScriptConnection },
	}, AllyHighlights)

	local function watchSubject(subject: Instance)
		watch(self, subject)
	end

	local function unwatchSubject(subject: Instance)
		unwatch(self, subject)
	end

	local elapsed = 0

	self._connections = {
		RunService.Heartbeat:Connect(function(deltaTime)
			elapsed += deltaTime
			if elapsed < TeamConfig.AllyHighlight.VisibilityInterval then
				return
			end
			elapsed = 0
			for _, highlight in self._highlights do
				updateVisibility(highlight)
			end
		end),
		Players.PlayerAdded:Connect(watchSubject),
		Players.PlayerRemoving:Connect(unwatchSubject),
		localPlayer:GetPropertyChangedSignal("Team"):Connect(function()
			refreshAll(self)
		end),
	}

	for _, player in Players:GetPlayers() do
		watch(self, player)
	end
	for _, tag in NPC_TAGS do
		local added = CollectionService:GetInstanceAddedSignal(tag)
		local removed = CollectionService:GetInstanceRemovedSignal(tag)
		table.insert(self._connections, added:Connect(watchSubject))
		table.insert(self._connections, removed:Connect(unwatchSubject))
		for _, character in CollectionService:GetTagged(tag) do
			watch(self, character)
		end
	end

	return self
end

function AllyHighlights.Destroy(self: AllyHighlights)
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)

	for subject in table.clone(self._subjectConnections) do
		unwatch(self, subject)
	end

	self._folder:Destroy()
end

return AllyHighlights
