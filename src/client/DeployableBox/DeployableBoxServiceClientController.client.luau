--!strict
-- Entrada do que toda caixa tem no client: a barra de vida, o tempo restante e os sons de soltar e destruir.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BoxHealthBar = require(script.Parent.BoxHealthBar)
local BoxSounds = require(script.Parent.BoxSounds)
local BoxTimer = require(script.Parent.BoxTimer)
local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local DeployableBoxServiceClient = require(script.Parent.DeployableBoxServiceClient)

type View = { health: BoxHealthBar.BoxHealthBar, timer: BoxTimer.BoxTimer }

local views: { [Instance]: View } = {}

local effectsFolder = Instance.new("Folder")
effectsFolder.Name = "DeployableBoxEffects"
effectsFolder.Parent = workspace

local function addBox(model: Instance)
	if model:IsA("Model") and not views[model] then
		views[model] = {
			health = BoxHealthBar.new(model, effectsFolder),
			timer = BoxTimer.new(model, effectsFolder),
		}
	end
end

local function removeBox(model: Instance)
	local view = views[model]
	if view then
		views[model] = nil
		view.health:Destroy()
		view.timer:Destroy()
	end
end

CollectionService:GetInstanceAddedSignal(DeployableBoxConfig.Tag):Connect(addBox)
CollectionService:GetInstanceRemovedSignal(DeployableBoxConfig.Tag):Connect(removeBox)
for _, model in CollectionService:GetTagged(DeployableBoxConfig.Tag) do
	addBox(model)
end

DeployableBoxServiceClient.onDeployed(BoxSounds.playDeploy)
DeployableBoxServiceClient.onDestroyed(BoxSounds.playDestroy)
