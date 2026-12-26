--!strict
-- Se o menu de Settings está aberto. As entradas de ação consultam isto antes de agir.

local isOpen = false
local changed = Instance.new("BindableEvent")

local SettingsMenuState = {}

function SettingsMenuState.isOpen(): boolean
	return isOpen
end

function SettingsMenuState.setOpen(value: boolean)
	if value == isOpen then
		return
	end

	isOpen = value
	changed:Fire(value)
end

function SettingsMenuState.toggle()
	SettingsMenuState.setOpen(not isOpen)
end

function SettingsMenuState.onChanged(callback: (isOpen: boolean) -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

-- Para quem só precisa soltar o que estava fazendo
function SettingsMenuState.onOpened(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(function(value: boolean)
		if value then
			callback()
		end
	end)
end

return table.freeze(SettingsMenuState)
