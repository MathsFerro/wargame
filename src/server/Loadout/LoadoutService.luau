--!strict
-- Armas escolhidas por cada jogador, guardadas apenas durante a sessão.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Response = { Success: boolean, Message: string }

local choices: { [Player]: WeaponConfig.Loadout } = {}

local LoadoutService = {}

local function isWeaponOfSlot(weaponId: string, slot: WeaponConfig.Slot): boolean
	local weapon = WeaponConfig.Weapons[weaponId]

	return weapon ~= nil and weapon.Slot == slot
end

function LoadoutService.init()
	Players.PlayerRemoving:Connect(function(player)
		choices[player] = nil
	end)
end

function LoadoutService.choose(player: Player, loadout: WeaponConfig.Loadout): Response
	local isValid = isWeaponOfSlot(loadout.Primary, "Primary")
		and isWeaponOfSlot(loadout.Secondary, "Secondary")
	if not isValid then
		return { Success = false, Message = "Invalid loadout" }
	end

	choices[player] = table.freeze(table.clone(loadout))

	return { Success = true, Message = "Loadout saved" }
end

-- Na ordem da barra de itens
function LoadoutService.getWeaponIds(player: Player): { string }
	local loadout = choices[player] or WeaponConfig.DefaultLoadout

	return { loadout.Primary, loadout.Secondary }
end

return table.freeze(LoadoutService)
