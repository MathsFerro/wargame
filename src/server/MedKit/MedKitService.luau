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

-- Dono da caixa médica do time cuja área cobre a posição
function MedKitService.findAreaOwner(team: Team, position: Vector3): Player?
	return DeployableBoxService.findOwnerNear(MedKitConfig, team, position, MedKitConfig.Radius)
end

return table.freeze(MedKitService)
