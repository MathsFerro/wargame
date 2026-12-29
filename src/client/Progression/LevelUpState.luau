--!strict
-- Se o aviso de subida de nível está na tela, para quem precisa abrir espaço para ele.

local isVisible = false
local changed = Instance.new("BindableEvent")

local LevelUpState = {}

function LevelUpState.isVisible(): boolean
	return isVisible
end

function LevelUpState.setVisible(value: boolean)
	if value == isVisible then
		return
	end

	isVisible = value
	changed:Fire(value)
end

function LevelUpState.onChanged(callback: (isVisible: boolean) -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

return table.freeze(LevelUpState)
