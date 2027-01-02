--!strict
-- O que dá para sacar em uma escada: as armas e o martelo. O client usa na barra de itens, e o server,
-- para desfazer as outras trocas.

local BlockPlacementConfig = require(script.Parent.Parent.BlockPlacementConfig)
local WeaponConfig = require(script.Parent.Parent.WeaponConfig)

local LadderItemModule = {}

function LadderItemModule.canSwitchTo(toolName: string): boolean
	return WeaponConfig.Weapons[toolName] ~= nil or toolName == BlockPlacementConfig.ToolName
end

return table.freeze(LadderItemModule)
