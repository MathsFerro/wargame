--!strict
-- Se o tempo do respawn está parado pelo menu de compra do Self-revive, para a contagem na tela
-- parar junto. Quem para o respawn de fato é o server.

local isPaused = false
local changed = Instance.new("BindableEvent")

local RespawnPauseState = {}

function RespawnPauseState.isPaused(): boolean
	return isPaused
end

function RespawnPauseState.setPaused(value: boolean)
	if value == isPaused then
		return
	end

	isPaused = value
	changed:Fire()
end

function RespawnPauseState.onChanged(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

return table.freeze(RespawnPauseState)
