--!strict
-- Faz os caminhos reconhecerem a rampa do martelo como subida. Ela é uma tábua fina, vazada por baixo,
-- que o cálculo de caminho ignora, e os bots entravam embaixo dela. Cada rampa pronta ganha uma cunha
-- sólida e invisível, que só o cálculo vê.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BotNavigationConfig = require(ReplicatedStorage.Shared.BotNavigationConfig)
local BotPathShapes = require(script.Parent.BotPathShapes)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)

local BotRampWedges = {}

local function createWedge(volume: { cframe: CFrame, size: Vector3 }): BasePart
	local wedge = Instance.new("WedgePart")
	wedge.Size = volume.size
	-- A rampa sobe para a frente, e o WedgePart, para trás
	wedge.CFrame = volume.cframe
		* CFrame.new(0, -BotNavigationConfig.RampWedgeDrop, 0)
		* CFrame.Angles(0, math.pi, 0)

	return wedge
end

-- ramp é uma rampa pronta. A cunha some junto com ela
function BotRampWedges.add(ramp: Instance)
	local volume = ConstructionModule.findVolume(ramp)
	-- O aviso pode chegar depois de a rampa já ter sido destruída, ou de novo se ela mudar de pai
	if not volume or BotPathShapes.has(ramp) or not ramp:IsDescendantOf(workspace) then
		return
	end

	BotPathShapes.add(ramp, { createWedge(volume) })
end

return table.freeze(BotRampWedges)
