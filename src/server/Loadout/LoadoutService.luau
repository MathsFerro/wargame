--!strict
-- Armas, gadget e arremessável escolhidos por cada jogador, guardados apenas durante a sessão.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Response = { Success: boolean, Message: string }

local choices: { [Player]: LoadoutConfig.Loadout } = {}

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

function LoadoutService.choose(player: Player, loadout: LoadoutConfig.Loadout): Response
	local isValid = isWeaponOfSlot(loadout.Primary, "Primary")
		and isWeaponOfSlot(loadout.Secondary, "Secondary")
	local gadget = GadgetConfig.Gadgets[loadout.Gadget]
	if not isValid or not gadget then
		return { Success = false, Message = "Invalid loadout" }
	end

	if not gadget.IsUnlocked then
		return { Success = false, Message = "Gadget is locked" }
	end

	local throwable = ThrowableConfig.Throwables[loadout.Throwable]
	if not throwable then
		return { Success = false, Message = "Invalid loadout" }
	end

	if not throwable.IsUnlocked then
		return { Success = false, Message = "Throwable is locked" }
	end

	choices[player] = table.freeze(table.clone(loadout))

	return { Success = true, Message = "Loadout saved" }
end

-- Na ordem da barra de itens
function LoadoutService.getWeaponIds(player: Player): { string }
	local loadout = choices[player] or LoadoutConfig.DefaultLoadout

	return { loadout.Primary, loadout.Secondary }
end

function LoadoutService.getGadgetId(player: Player): string
	local loadout = choices[player] or LoadoutConfig.DefaultLoadout

	return loadout.Gadget
end

function LoadoutService.getThrowableId(player: Player): string
	local loadout = choices[player] or LoadoutConfig.DefaultLoadout

	return loadout.Throwable
end

return table.freeze(LoadoutService)
