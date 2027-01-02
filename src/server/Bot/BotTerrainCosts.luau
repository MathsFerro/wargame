--!strict
-- O que os caminhos evitam sem proibir: a água, os buracos do chão e o arame farpado do time inimigo.
-- Cada um leva um PathfindingModifier, e o custo do rótulo entra em cada cálculo. Também avisa das
-- rampas e das portas prontas.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotDoorLinks = require(script.Parent.BotDoorLinks)
local BotHoleCosts = require(script.Parent.BotHoleCosts)
local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotPathShapes = require(script.Parent.BotPathShapes)
local BotRampWedges = require(script.Parent.BotRampWedges)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local TeamConfig = require(ReplicatedStorage.Shared.TeamConfig)
local WaterConfig = require(ReplicatedStorage.Shared.WaterConfig)

local MODIFIER_NAME = "BotPathCost"
-- Diferente de "Water", que é o nome de um material do Terrain
local WATER_LABEL = "BotWater"
local WIRE_LABEL_PREFIX = "BotBarbedWire"
local WIRE_ID = ConstructionConfig.Catalog.BarbedWire.Id
local RAMP_ID = ConstructionConfig.Catalog.Ramp.Id
local DOOR_ID = ConstructionConfig.Catalog.DoorWall.Id

local BotTerrainCosts = {}

local function mark(part: Instance, label: string)
	if part:FindFirstChild(MODIFIER_NAME) then
		return
	end

	local modifier = Instance.new("PathfindingModifier")
	modifier.Name = MODIFIER_NAME
	modifier.Label = label
	modifier.Parent = part
end

-- As cópias guardadas dos mapas também têm a tag
local function onWaterAdded(water: Instance)
	if water:IsDescendantOf(workspace) then
		mark(water, WATER_LABEL)
	end
end

-- A tag só existe nas prontas, nunca nas obras
local function onConstructionAdded(part: Instance)
	local construction = ConstructionModule.find(part)
	if not construction then
		return
	end
	if construction.Id == RAMP_ID then
		BotRampWedges.add(part)
		return
	end
	if construction.Id == DOOR_ID then
		BotDoorLinks.add(part :: BasePart)
		return
	end

	local teamName = part:GetAttribute(ConstructionConfig.TeamAttribute)
	if construction.Id == WIRE_ID and teamName then
		mark(part, WIRE_LABEL_PREFIX .. tostring(teamName))
	end
end

-- Os custos para um bot do time, no formato do CreatePath
function BotTerrainCosts.get(teamName: string): { [string]: number }
	local costs = {
		[WATER_LABEL] = BotNavigationConfig.Costs.Water,
		[BotHoleCosts.Label] = BotNavigationConfig.Costs.Hole,
	}
	for _, settings in TeamConfig.Teams do
		if settings.Name ~= teamName then
			costs[WIRE_LABEL_PREFIX .. settings.Name] = BotNavigationConfig.Costs.BarbedWire
		end
	end

	return costs
end

function BotTerrainCosts.init()
	BotPathShapes.init()
	BotHoleCosts.init()
	CollectionService:GetInstanceAddedSignal(WaterConfig.Tag):Connect(onWaterAdded)
	for _, water in CollectionService:GetTagged(WaterConfig.Tag) do
		onWaterAdded(water)
	end

	CollectionService:GetInstanceAddedSignal(ConstructionConfig.Tag):Connect(onConstructionAdded)
	for _, part in CollectionService:GetTagged(ConstructionConfig.Tag) do
		onConstructionAdded(part)
	end
end

return table.freeze(BotTerrainCosts)
