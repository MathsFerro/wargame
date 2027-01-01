--!strict
-- Entrada das obras no client: mostra cada uma enquanto existir e toca o som das concluídas.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockPlacementServiceClient =
	require(script.Parent.Parent.BlockPlacement.BlockPlacementServiceClient)
local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ConstructionSiteModule = require(ReplicatedStorage.Shared.Modules.ConstructionSiteModule)
local ConstructionSiteView = require(script.Parent.ConstructionSiteView)
local SiteSounds = require(script.Parent.SiteSounds)

local views: { [Instance]: ConstructionSiteView.ConstructionSiteView } = {}

local function addSite(site: Instance)
	if views[site] or not ConstructionSiteModule.isSite(site) then
		return
	end

	local construction = ConstructionSiteModule.find(site :: BasePart)
	if construction then
		views[site] = ConstructionSiteView.new(site :: BasePart, construction)
	end
end

local function removeSite(site: Instance)
	local view = views[site]
	if view then
		views[site] = nil
		view:Destroy()
	end
end

CollectionService:GetInstanceAddedSignal(ConstructionSiteConfig.Tag):Connect(addSite)
CollectionService:GetInstanceRemovedSignal(ConstructionSiteConfig.Tag):Connect(removeSite)
for _, site in CollectionService:GetTagged(ConstructionSiteConfig.Tag) do
	addSite(site)
end

RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()
	for _, view in views do
		view:update(now)
	end
end)

-- O último hit não chega pela obra, que já saiu do mapa
BlockPlacementServiceClient.onBlockPlaced(function(position)
	SiteSounds.playHit(position)
	SiteSounds.playComplete(position)
end)
