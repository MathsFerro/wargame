--!strict
-- Entrada da Caixa de Terra no client: o ícone das caixas.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DirtBoxConfig = require(ReplicatedStorage.Shared.DirtBoxConfig)
local DirtBoxView = require(script.Parent.DirtBoxView)

local player = Players.LocalPlayer
-- ViewportFrame em BillboardGui é desenhado a partir do PlayerGui, como o ícone da pilha
local playerGui = player:WaitForChild("PlayerGui")
local views: { [Instance]: DirtBoxView.DirtBoxView } = {}

local function addBox(model: Instance)
	if model:IsA("Model") and not views[model] then
		views[model] = DirtBoxView.new(model, playerGui)
	end
end

local function removeBox(model: Instance)
	local view = views[model]
	if view then
		views[model] = nil
		view:Destroy()
	end
end

player:GetPropertyChangedSignal("Team"):Connect(function()
	for _, view in views do
		view:refresh()
	end
end)

CollectionService:GetInstanceAddedSignal(DirtBoxConfig.Tag):Connect(addBox)
CollectionService:GetInstanceRemovedSignal(DirtBoxConfig.Tag):Connect(removeBox)
for _, model in CollectionService:GetTagged(DirtBoxConfig.Tag) do
	addBox(model)
end
