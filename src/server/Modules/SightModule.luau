--!strict
-- O que tampa a visão no server: cenário, blocos, construções e fumaça. Personagens, caixas, arame
-- farpado e vãos não tampam.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SceneryModule = require(ReplicatedStorage.Shared.Modules.SceneryModule)
local SmokeVolumeModule = require(ReplicatedStorage.Shared.Modules.SmokeVolumeModule)

local SightModule = {}

function SightModule.isVisible(from: Vector3, to: Vector3): boolean
	return SceneryModule.isVisible(from, to) and not SmokeVolumeModule.isSegmentBlocked(from, to)
end

return table.freeze(SightModule)
