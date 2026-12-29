--!strict
-- Os losangos sobre os inimigos marcados pelo time, cada um pelo tempo da marca.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AllyMarker = require(script.Parent.Parent.Team.AllyMarker)
local BinocularsConfig = require(ReplicatedStorage.Shared.BinocularsConfig)
local CharacterLookupModule = require(ReplicatedStorage.Shared.Modules.CharacterLookupModule)
local HelmetConfig = require(ReplicatedStorage.Shared.HelmetConfig)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)

type Mark = { marker: AllyMarker.AllyMarker, expiry: thread }

type State = {
	_folder: Folder,
	_marks: { [Model]: Mark },
}

local BinocularsMarks = {}
BinocularsMarks.__index = BinocularsMarks

export type BinocularsMarks = typeof(setmetatable({} :: State, BinocularsMarks))

-- A cor forte do time do inimigo. Boneco sem time usa a do capacete dele
local function findColor(target: Model): Color3
	local teamName = CharacterLookupModule.getTeamName(target) or HelmetConfig.DummyTeamName
	for _, team in TeamConfig.Teams do
		if team.Name == teamName then
			return team.HighlightColor
		end
	end

	return Color3.new(1, 1, 1)
end

function BinocularsMarks.new(): BinocularsMarks
	local folder = Instance.new("Folder")
	folder.Name = "BinocularsMarks"
	folder.Parent = workspace

	return setmetatable({ _folder = folder, _marks = {} :: { [Model]: Mark } }, BinocularsMarks)
end

local function remove(self: BinocularsMarks, target: Model)
	local mark = self._marks[target]
	if mark then
		self._marks[target] = nil
		mark.marker:Destroy()
	end
end

-- Marcar de novo renova o tempo
function BinocularsMarks.add(self: BinocularsMarks, target: Model)
	local previous = self._marks[target]
	if previous then
		task.cancel(previous.expiry)
		remove(self, target)
	end

	self._marks[target] = {
		marker = AllyMarker.new(target, findColor(target), self._folder, BinocularsConfig.Marker),
		expiry = task.delay(BinocularsConfig.MarkDuration, remove, self, target),
	}
end

function BinocularsMarks.clear(self: BinocularsMarks)
	for target, mark in self._marks do
		task.cancel(mark.expiry)
		remove(self, target)
	end
end

function BinocularsMarks.Destroy(self: BinocularsMarks)
	self:clear()
	self._folder:Destroy()
end

return BinocularsMarks
