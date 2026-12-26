--!strict
-- Fonte única das settings no client. Só o que o jogador ajustou é enviado para salvar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)
local SettingsModule = require(ReplicatedStorage.Shared.Modules.SettingsModule)

local values = SettingsModule.getDefaults()
-- Ajustados pelo jogador: a resposta atrasada do server não os sobrescreve
local adjusted: { [string]: boolean } = {}
local changed = Instance.new("BindableEvent")
local committed = Instance.new("BindableEvent")

local SettingsState = {}

function SettingsState.get(name: string): SettingsConfig.Value
	return values[name]
end

local function update(name: string, value: SettingsConfig.Value)
	if values[name] == value then
		return
	end

	values[name] = value
	changed:Fire(name, value)
end

function SettingsState.set(name: string, value: SettingsConfig.Value)
	adjusted[name] = true
	update(name, value)
end

-- O jogador terminou o ajuste: hora de salvar
function SettingsState.commit(name: string)
	-- Tocar no controle sem mudar o valor não pode gravar o padrão por cima do que está salvo
	if not adjusted[name] then
		return
	end

	committed:Fire(name, values[name])
end

-- Volta todos os ajustes ao padrão e salva, como um ajuste feito pelo jogador
function SettingsState.reset()
	for name, value in SettingsModule.getDefaults() do
		SettingsState.set(name, value)
		SettingsState.commit(name)
	end
end

function SettingsState.applyLoaded(loaded: SettingsConfig.Settings)
	for name, value in loaded do
		if not adjusted[name] then
			update(name, value)
		end
	end
end

function SettingsState.onChanged(
	callback: (name: string, value: SettingsConfig.Value) -> ()
): RBXScriptConnection
	return changed.Event:Connect(callback)
end

function SettingsState.onCommitted(
	callback: (name: string, value: SettingsConfig.Value) -> ()
): RBXScriptConnection
	return committed.Event:Connect(callback)
end

return table.freeze(SettingsState)
