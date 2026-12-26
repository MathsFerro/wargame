--!strict
-- Se a arma na mão do jogador local está recarregando, para quem precisa saber fora da arma.

local isReloading = false

local ReloadState = {}

function ReloadState.isReloading(): boolean
	return isReloading
end

function ReloadState.setReloading(value: boolean)
	isReloading = value
end

return table.freeze(ReloadState)
