--!strict
-- Entrada do que toda caixa tem no client: a barra de vida e os sons de soltar e destruir.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoxHealthBar = require(script.Parent.BoxHealthBar)
local BoxSounds = require(script.Parent.BoxSounds)
local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local DeployableBoxServiceClient = require(script.Parent.DeployableBoxServiceClient)

local bars: { [Instance]: BoxHealthBar.BoxHealthBar } = {}

local effectsFolder = Instance.new("Folder")
effectsFolder.Name = "DeployableBoxEffects"
effectsFolder.Parent = workspace

local function addBox(model: Instance)
	if model:IsA("Model") and not bars[model] then
		bars[model] = BoxHealthBar.new(model, effectsFolder)
	end
end

local function removeBox(model: Instance)
	local bar = bars[model]
	if bar then
		bars[model] = nil
		bar:Destroy()
	end
end

CollectionService:GetInstanceAddedSignal(DeployableBoxConfig.Tag):Connect(addBox)
CollectionService:GetInstanceRemovedSignal(DeployableBoxConfig.Tag):Connect(removeBox)
for _, model in CollectionService:GetTagged(DeployableBoxConfig.Tag) do
	addBox(model)
end

DeployableBoxServiceClient.onDeployed(BoxSounds.playDeploy)
DeployableBoxServiceClient.onDestroyed(BoxSounds.playDestroy)
