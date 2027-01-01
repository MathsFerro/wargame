--!strict
-- Caixa de Terra: solta a caixa com o estoque cheio e dá terra a cada golpe de pá do time dela.
-- A geometria e a cadência do golpe são validadas antes, pelo ShovelService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockInventoryService = require(script.Parent.Parent.BlockPlacement.BlockInventoryService)
local DeployableBoxService = require(script.Parent.Parent.DeployableBox.DeployableBoxService)
local DirtBoxConfig = require(ReplicatedStorage.Shared.DirtBoxConfig)

export type DugObserver = (point: Vector3) -> ()

local dugObservers: { DugObserver } = {}

local DirtBoxService = {}

local function reportDug(point: Vector3)
	for _, observer in dugObservers do
		observer(point)
	end
end

-- Avisa cada golpe aceito que tira terra, mesmo com o jogador cheio
function DirtBoxService.observeDug(observer: DugObserver)
	table.insert(dugObservers, observer)
end

-- direction já chega validada. Nada aqui pode pausar a thread
function DirtBoxService.deploy(owner: Player, character: Model, direction: Vector3)
	local model = DeployableBoxService.drop(owner, character, direction, DirtBoxConfig)
	if model then
		model:SetAttribute(DirtBoxConfig.StockAttribute, DirtBoxConfig.Stock)
	end
end

-- Só o dono e os aliados pegam terra
function DirtBoxService.canDig(player: Player, model: Model): boolean
	local box = DeployableBoxService.getInfo(model)

	return box ~= nil and model:HasTag(DirtBoxConfig.Tag) and player.Team == box.team
end

-- Um golpe já aceito. Com o jogador cheio, há os efeitos, mas a caixa não gasta.
-- Nada aqui pode pausar a thread: entre conferir o estoque e gastá-lo não passa outro golpe
function DirtBoxService.dig(player: Player, model: Model, point: Vector3)
	local box = DeployableBoxService.getInfo(model)
	if not box or not DirtBoxService.canDig(player, model) then
		return
	end

	local stock = model:GetAttribute(DirtBoxConfig.StockAttribute)
	if type(stock) ~= "number" or stock <= 0 then
		return
	end

	reportDug(point)
	if BlockInventoryService.isFull(player) then
		return
	end

	-- A caixa gasta o mesmo de qualquer jogador; o passe só muda o que ele recebe
	local spent = math.min(DirtBoxConfig.DirtPerHit, stock)
	BlockInventoryService.addDug(player, spent)
	model:SetAttribute(DirtBoxConfig.StockAttribute, stock - spent)
	if stock - spent <= 0 then
		DeployableBoxService.destroy(box.owner)
	end
end

return table.freeze(DirtBoxService)
