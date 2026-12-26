--!strict
-- Se o menu de Settings está aberto.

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

return table.freeze(SettingsMenuState)
