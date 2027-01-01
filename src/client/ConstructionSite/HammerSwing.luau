--!strict
-- O ritmo da martelada na tela, um só para a obra e o reparo, como no server.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ViewModelHands = require(script.Parent.Parent.ViewModel.ViewModelHands)

local nextSwingTime = 0

local HammerSwing = {}

-- Começa um intervalo inteiro a partir de agora
function HammerSwing.restart()
	nextSwingTime = os.clock() + ConstructionSiteConfig.HitInterval
end

-- Chamada a cada frame enquanto se bate: só move o martelo quando o intervalo acaba
function HammerSwing.update()
	if os.clock() < nextSwingTime then
		return
	end

	HammerSwing.restart()
	ViewModelHands.swing()
end

return table.freeze(HammerSwing)
