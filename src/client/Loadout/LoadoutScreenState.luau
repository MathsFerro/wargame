--!strict
-- Se a tela de loadout está aberta.

local isOpen = false
local changed = Instance.new("BindableEvent")
local openedByButton = Instance.new("BindableEvent")

local LoadoutScreenState = {}

function LoadoutScreenState.isOpen(): boolean
	return isOpen
end

function LoadoutScreenState.setOpen(value: boolean)
	if value == isOpen then
		return
	end

	isOpen = value
	changed:Fire(value)
end

function LoadoutScreenState.onChanged(callback: (isOpen: boolean) -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

-- O botão do topo abriu a tela: o Scoreboard aberto se fecha
function LoadoutScreenState.notifyOpenedByButton()
	openedByButton:Fire()
end

function LoadoutScreenState.onOpenedByButton(callback: () -> ()): RBXScriptConnection
	return openedByButton.Event:Connect(callback)
end

return table.freeze(LoadoutScreenState)
