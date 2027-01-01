--!strict
-- O ritmo do martelo de cada jogador, um só para a obra e o reparo. Sobrevive à troca de alvo e ao
-- parar, para nada disso acelerar os hits.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)

local nextHitTimes: { [Player]: number } = {}

local HammerRhythm = {}

function HammerRhythm.init()
	Players.PlayerRemoving:Connect(function(player)
		nextHitTimes[player] = nil
	end)
end

function HammerRhythm.isReady(player: Player, now: number): boolean
	return now >= (nextHitTimes[player] or 0)
end

-- O próximo hit só vale depois de um intervalo inteiro
function HammerRhythm.spend(player: Player, now: number)
	nextHitTimes[player] = now + ConstructionSiteConfig.HitInterval
end

return table.freeze(HammerRhythm)
