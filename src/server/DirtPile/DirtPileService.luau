--!strict
-- Regra da pilha de terra: só o próprio time cava, e cada golpe aceito repõe o estoque.
-- A geometria e a cadência do golpe são validadas antes, pelo ShovelService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockInventoryService = require(script.Parent.Parent.BlockPlacement.BlockInventoryService)
local DirtPileConfig = require(ReplicatedStorage.Shared.DirtPileConfig)
local DirtPileModule = require(ReplicatedStorage.Shared.Modules.DirtPileModule)

export type DugObserver = (point: Vector3) -> ()

local dugObservers: { DugObserver } = {}

local DirtPileService = {}

function DirtPileService.canDig(player: Player, pile: Model): boolean
	return DirtPileModule.isTeamPile(player, pile)
end

-- Avisa cada golpe aceito que tira terra (da pilha ou da Caixa de Terra), mesmo com o
-- estoque cheio
function DirtPileService.observeDug(observer: DugObserver)
	table.insert(dugObservers, observer)
end

function DirtPileService.reportDug(point: Vector3)
	for _, observer in dugObservers do
		observer(point)
	end
end

function DirtPileService.dig(player: Player, point: Vector3)
	BlockInventoryService.add(player, DirtPileConfig.DirtPerHit)
	DirtPileService.reportDug(point)
end

return table.freeze(DirtPileService)
