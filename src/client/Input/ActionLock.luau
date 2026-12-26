--!strict
-- Trava as ações do jogo enquanto algum menu pedir. As entradas de ação consultam isto antes de
-- agir.

local owners: { [string]: true } = {}
local changed = Instance.new("BindableEvent")

local ActionLock = {}

function ActionLock.isLocked(): boolean
	return next(owners) ~= nil
end

function ActionLock.set(owner: string, isLocked: boolean)
	local wasLocked = ActionLock.isLocked()
	owners[owner] = if isLocked then true else nil

	if ActionLock.isLocked() ~= wasLocked then
		changed:Fire(not wasLocked)
	end
end

function ActionLock.onChanged(callback: (isLocked: boolean) -> ()): RBXScriptConnection
	return changed.Event:Connect(callback)
end

-- Para quem só precisa soltar o que estava fazendo
function ActionLock.onLocked(callback: () -> ()): RBXScriptConnection
	return changed.Event:Connect(function(isLocked: boolean)
		if isLocked then
			callback()
		end
	end)
end

return table.freeze(ActionLock)
