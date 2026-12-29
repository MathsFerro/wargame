--!strict
-- Pedacinhos e som de terra a cada golpe aceito em uma pilha ou Caixa de Terra, de qualquer
-- jogador.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockBreakSound = require(script.Parent.Parent.DestructibleBlock.BlockBreakSound)
local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local BlockPop = require(script.Parent.Parent.DestructibleBlock.BlockPop)
local DirtPileConfig = require(ReplicatedStorage.Shared.DirtPileConfig)
local DirtPileIcon = require(script.Parent.DirtPileIcon)
local DirtPileServiceClient = require(script.Parent.DirtPileServiceClient)

local function isNearCamera(point: Vector3, range: number): boolean
	local camera = workspace.CurrentCamera

	return camera ~= nil and (camera.CFrame.Position - point).Magnitude <= range
end

DirtPileIcon.start()

-- Golpes distantes não gastam objetos com o que não se vê nem se ouve
DirtPileServiceClient.onDug(function(point)
	if isNearCamera(point, DirtPileConfig.DebrisMaxDistance) then
		BlockPop.scatter({
			cframe = CFrame.new(point),
			size = DirtPileConfig.DebrisSourceSize,
			color = DirtPileConfig.Color,
			material = DirtPileConfig.Material,
			isDug = true,
		})
	end

	if isNearCamera(point, BlockConfig.DigSound.MaxDistance) then
		BlockBreakSound.play(point)
	end
end)
