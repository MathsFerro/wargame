--!strict
-- Regra das settings: entrega as do jogador e valida o que ele pede para salvar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsModule = require(ReplicatedStorage.Shared.Modules.SettingsModule)

export type Response = { Success: boolean, Message: string, Settings: SettingsConfig.Settings? }

local SettingsService = {}

-- Pausa a thread até os dados carregarem
function SettingsService.get(player: Player): Response
	local settings = DataService.getSettings(player.UserId)
	if not settings then
		return { Success = false, Message = "Settings unavailable" }
	end

	return { Success = true, Message = "Settings loaded", Settings = settings }
end

-- Um campo inválido recusa o pedido inteiro
function SettingsService.save(player: Player, request: unknown): Response
	if typeof(request) ~= "table" then
		return { Success = false, Message = "Invalid settings" }
	end

	local changes: SettingsConfig.Settings = {}
	for name, value in request :: { [unknown]: unknown } do
		if not SettingsModule.isValid(name, value) then
			return { Success = false, Message = "Invalid settings" }
		end
		changes[name :: string] = value :: SettingsConfig.Value
	end

	if not DataService.updateSettings(player.UserId, changes) then
		return { Success = false, Message = "Settings unavailable" }
	end

	return { Success = true, Message = "Settings saved" }
end

return table.freeze(SettingsService)
