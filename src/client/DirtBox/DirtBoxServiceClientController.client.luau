--!strict
-- Entrada da Caixa de Terra no client: o ícone das caixas e, a cada golpe aceito de qualquer
-- jogador, os pedacinhos e o som de terra.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockBreakSound = require(script.Parent.Parent.DestructibleBlock.BlockBreakSound)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockPop = require(script.Parent.Parent.DestructibleBlock.BlockPop)
local DirtBoxConfig = require(ReplicatedStorage.Shared.DirtBoxConfig)
local DirtBoxServiceClient = require(script.Parent.DirtBoxServiceClient)
local DirtBoxView = require(script.Parent.DirtBoxView)

local player = Players.LocalPlayer
-- ViewportFrame em BillboardGui é desenhado a partir do PlayerGui, e não do workspace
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

local function isNearCamera(point: Vector3, range: number): boolean
	local camera = workspace.CurrentCamera

	return camera ~= nil and (camera.CFrame.Position - point).Magnitude <= range
end

-- Golpes distantes não gastam objetos com o que não se vê nem se ouve
DirtBoxServiceClient.onDug(function(point)
	if isNearCamera(point, DirtBoxConfig.DebrisMaxDistance) then
		BlockPop.scatter({
			cframe = CFrame.new(point),
			size = DirtBoxConfig.DebrisSourceSize,
			color = BlockConfig.Mound.Color,
			material = BlockConfig.Mound.Material,
			isDug = true,
		})
	end

	if isNearCamera(point, BlockConfig.DigSound.MaxDistance) then
		BlockBreakSound.play(point)
	end
end)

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
