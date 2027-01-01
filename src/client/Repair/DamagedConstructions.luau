--!strict
-- As construções com vida abaixo do máximo, pela vida replicada, e quais estão na pausa depois de um
-- dano. Evita percorrer todas as peças do mapa a cada frame.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockHealthModule = require(ReplicatedStorage.Shared.Modules.BlockHealthModule)
local ConstructionModule = require(ReplicatedStorage.Shared.Modules.ConstructionModule)
local RepairConfig = require(ReplicatedStorage.Shared.RepairConfig)
local RepairModule = require(ReplicatedStorage.Shared.Modules.RepairModule)

type Wear = { health: number, pausedUntil: number }

local wears: { [BasePart]: Wear } = {}
local damaged: { [BasePart]: true } = {}
-- As danificadas com RepairsByVolume no catálogo: quem mira precisa procurá-las pelo volume
local damagedByVolume: { [BasePart]: true } = {}

local DamagedConstructions = {}

-- Compara com a última vida vista: a queda é um dano, de qualquer origem, e recomeça a pausa
function DamagedConstructions.refresh(construction: BasePart)
	local health = BlockHealthModule.getHealth(construction)
	local wear = wears[construction]
	if not wear then
		-- Quem recebe a peça já danificada não viu o dano. O server continua recusando os hits
		wear = { health = health, pausedUntil = 0 }
		wears[construction] = wear
	end
	if health < wear.health then
		wear.pausedUntil = os.clock() + RepairConfig.DamagePause
	end

	wear.health = health
	local isDamaged = RepairModule.isDamaged(construction)
	local entry = ConstructionModule.find(construction)
	local isAimedByVolume = entry ~= nil and entry.RepairsByVolume == true
	damaged[construction] = if isDamaged then true else nil
	damagedByVolume[construction] = if isDamaged and isAimedByVolume then true else nil
end

function DamagedConstructions.forget(construction: BasePart)
	wears[construction] = nil
	damaged[construction] = nil
	damagedByVolume[construction] = nil
end

-- Não altere a tabela retornada
function DamagedConstructions.getAll(): { [BasePart]: true }
	return damaged
end

-- Não altere a tabela retornada
function DamagedConstructions.getAimedByVolume(): { [BasePart]: true }
	return damagedByVolume
end

function DamagedConstructions.isDamaged(construction: BasePart): boolean
	return damaged[construction] == true
end

function DamagedConstructions.isPaused(construction: BasePart): boolean
	local wear = wears[construction]

	return wear ~= nil and os.clock() < wear.pausedUntil
end

return table.freeze(DamagedConstructions)
