--!strict
-- A setting de gráficos no client. Os enfeites consultam isto antes de aparecer.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsState = require(script.Parent.SettingsState)

local SETTING_NAME = "GraphicsQuality"

-- O que o lugar tinha, para o "High" restaurar. Lido antes de qualquer troca
local placeShadows = Lighting.GlobalShadows

local GraphicsQuality = {}

function GraphicsQuality.isLow(): boolean
	return SettingsState.get(SETTING_NAME) == SettingsConfig.GraphicsQuality.Low
end

-- Ignora as outras settings. A mudança no Lighting é local: não vale para os outros jogadores
function GraphicsQuality.applySetting(name: string)
	if name == SETTING_NAME then
		Lighting.GlobalShadows = placeShadows and not GraphicsQuality.isLow()
	end
end

return table.freeze(GraphicsQuality)
