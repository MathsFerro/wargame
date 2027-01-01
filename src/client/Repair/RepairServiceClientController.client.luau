--!strict
-- Entrada do reparo no client: observa a vida e os hits de reparo de cada construção e atualiza as
-- barras. A mira e o martelo são do controle do BlockPlacement.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local ConstructionConfig = require(ReplicatedStorage.Shared.ConstructionConfig)
local DamagedConstructions = require(script.Parent.DamagedConstructions)
local RepairBars = require(script.Parent.RepairBars)
local RepairConfig = require(ReplicatedStorage.Shared.RepairConfig)
local RepairEffects = require(script.Parent.RepairEffects)

local RENDER_STEP_NAME = "RepairBars"

local watches: { [Instance]: { RBXScriptConnection } } = {}

local function watch(instance: Instance)
	if not instance:IsA("BasePart") or watches[instance] then
		return
	end

	local construction = instance :: BasePart
	watches[construction] = {
		construction:GetAttributeChangedSignal(BlockConfig.HealthAttribute):Connect(function()
			DamagedConstructions.refresh(construction)
		end),
		construction:GetAttributeChangedSignal(RepairConfig.CountAttribute):Connect(function()
			RepairEffects.play(construction)
		end),
	}
	DamagedConstructions.refresh(construction)
end

local function unwatch(instance: Instance)
	local connections = watches[instance]
	if not connections then
		return
	end

	watches[instance] = nil
	for _, connection in connections do
		connection:Disconnect()
	end
	DamagedConstructions.forget(instance :: BasePart)
end

CollectionService:GetInstanceAddedSignal(ConstructionConfig.Tag):Connect(watch)
CollectionService:GetInstanceRemovedSignal(ConstructionConfig.Tag):Connect(unwatch)
for _, construction in CollectionService:GetTagged(ConstructionConfig.Tag) do
	watch(construction)
end

-- Depois da câmera e do balanço, como o fantasma: a barra é posta sobre a linha de visão
RunService:BindToRenderStep(RENDER_STEP_NAME, Enum.RenderPriority.Last.Value, RepairBars.update)
