--!strict
-- Caixa médica: solta a caixa e diz quem está na área dela. O que ela tem em comum com as outras
-- caixas fica no DeployableBoxService.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeployableBoxService = require(script.Parent.Parent.DeployableBox.DeployableBoxService)
local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)

local MedKitService = {}

-- direction já chega validada. Nada aqui pode pausar a thread
function MedKitService.drop(owner: Player, character: Model, direction: Vector3)
	DeployableBoxService.drop(owner, character, direction, MedKitConfig)
end

-- Diz se a posição está na área de alguma caixa médica do time
function MedKitService.isInArea(team: Team, position: Vector3): boolean
	return DeployableBoxService.isNear(MedKitConfig, team, position, MedKitConfig.Radius)
end

return table.freeze(MedKitService)
