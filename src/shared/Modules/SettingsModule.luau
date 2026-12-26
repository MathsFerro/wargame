--!strict
-- Regra do que é uma setting válida, usada na leitura dos dados e nos pedidos do client.

local SettingsConfig = require(script.Parent.Parent.SettingsConfig)

local SettingsModule = {}

local function isValidNumber(field: SettingsConfig.Field, value: unknown): boolean
	if typeof(value) ~= "number" then
		return false
	end

	-- NaN é o único valor diferente de si mesmo; o infinito cai na faixa
	if value ~= value or value < field.Min or value > field.Max then
		return false
	end

	return (value - field.Min) % field.Step == 0
end

function SettingsModule.isValid(name: unknown, value: unknown): boolean
	if typeof(name) ~= "string" then
		return false
	end

	local choice = SettingsConfig.Choices[name]
	if choice then
		return typeof(value) == "string" and table.find(choice.Options, value) ~= nil
	end

	local field = SettingsConfig.Fields[name]

	return field ~= nil and isValidNumber(field, value)
end

function SettingsModule.getDefaults(): SettingsConfig.Settings
	local defaults: SettingsConfig.Settings = {}
	for name, field in SettingsConfig.Fields do
		defaults[name] = field.Default
	end
	for name, choice in SettingsConfig.Choices do
		defaults[name] = choice.Default
	end

	return defaults
end

-- Copia para target só o que for válido em source
function SettingsModule.apply(target: SettingsConfig.Settings, source: unknown)
	if typeof(source) ~= "table" then
		return
	end

	for name, value in source :: { [unknown]: unknown } do
		if SettingsModule.isValid(name, value) then
			target[name :: string] = value :: SettingsConfig.Value
		end
	end
end

return table.freeze(SettingsModule)
