--!strict
-- Os lugares em que não se corre, iguais no server e no client. Cada um é um atributo que o server
-- publica no personagem.

local BarbedWireConfig = require(script.Parent.Parent.BarbedWireConfig)
local WaterConfig = require(script.Parent.Parent.WaterConfig)

local ATTRIBUTES = { BarbedWireConfig.CharacterAttribute, WaterConfig.CharacterAttribute }

local SprintBlockModule = {}

function SprintBlockModule.isBlocked(character: Instance): boolean
	for _, attribute in ATTRIBUTES do
		if character:GetAttribute(attribute) == true then
			return true
		end
	end

	return false
end

return table.freeze(SprintBlockModule)
