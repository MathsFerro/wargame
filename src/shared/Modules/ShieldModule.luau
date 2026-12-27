--!strict
-- Leitura do escudo de um personagem, igual no server e no client. O valor fica em um atributo
-- que só o server escreve (ShieldService): o que o client mudar não chega a ele.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)

-- Folga da soma dos segmentos, que não são números exatos
local FULL_TOLERANCE = 0.01

local ShieldModule = {}

-- 0 sem escudo, inclusive em um personagem que acabou de nascer
function ShieldModule.read(character: Model): number
	local points = character:GetAttribute(HealthConfig.Shield.CharacterAttribute)

	return if type(points) == "number" then points else 0
end

function ShieldModule.isFull(character: Model): boolean
	return ShieldModule.read(character) >= HealthConfig.Shield.MaxPoints - FULL_TOLERANCE
end

return table.freeze(ShieldModule)
