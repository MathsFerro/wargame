--!strict
-- Armas, gadget e arremessável escolhidos por cada jogador, guardados apenas durante a sessão.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DataService = require(script.Parent.Parent.Data.DataService)
local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local LevelModule = require(ReplicatedStorage.Shared.Modules.LevelModule)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local PlayerPremiumItemsService = require(script.Parent.Parent.Player.PlayerPremiumItemsService)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local UnlockConfig = require(ReplicatedStorage.Shared.UnlockConfig)
local UnlockModule = require(ReplicatedStorage.Shared.Modules.UnlockModule)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Response = { Success: boolean, Message: string }

local choices: { [Player]: LoadoutConfig.Loadout } = {}

local LoadoutService = {}

local function isWeaponOfSlot(weaponId: string, slot: WeaponConfig.Slot): boolean
	local weapon = WeaponConfig.Weapons[weaponId]

	return weapon ~= nil and weapon.Slot == slot
end

local function isInCatalog(loadout: LoadoutConfig.Loadout): boolean
	local isGadgetValid = loadout.Gadget == LoadoutConfig.NoGadget
		or GadgetConfig.Gadgets[loadout.Gadget] ~= nil

	return isWeaponOfSlot(loadout.Primary, "Primary")
		and isWeaponOfSlot(loadout.Secondary, "Secondary")
		and isGadgetValid
		and ThrowableConfig.Throwables[loadout.Throwable] ~= nil
end

-- Sem sessão de dados, valem só os itens livres
local function getLevel(player: Player): number
	local xp = DataService.getXp(player.UserId)

	return if xp then LevelModule.fromXp(xp).level else UnlockConfig.BaseLevel
end

-- O item já aceito no mesmo slot continua valendo mesmo sem a sessão de dados: recusá-lo poderia
-- deixar o jogador sem como dar "Deploy" de novo. Pode pausar a thread na consulta da posse
local function hasNewLockedItem(player: Player, loadout: LoadoutConfig.Loadout): boolean
	local level = getLevel(player)
	local accepted = choices[player] :: any
	for slot, itemId in loadout :: any do
		local isAccepted = accepted ~= nil and accepted[slot] == itemId
		local isUnlocked = isAccepted
			or UnlockModule.isUnlocked(itemId, level)
			or PlayerPremiumItemsService.ownsItem(player, itemId)
		if not isUnlocked then
			return true
		end
	end

	return false
end

function LoadoutService.init()
	Players.PlayerRemoving:Connect(function(player)
		choices[player] = nil
	end)
end

function LoadoutService.choose(player: Player, loadout: LoadoutConfig.Loadout): Response
	if not isInCatalog(loadout) then
		return { Success = false, Message = "Invalid loadout" }
	end

	if hasNewLockedItem(player, loadout) then
		return { Success = false, Message = UnlockConfig.LockedMessage }
	end

	-- Quem saiu durante a consulta não pode voltar para a tabela
	if player.Parent ~= Players then
		return { Success = false, Message = "Player left" }
	end

	choices[player] = table.freeze(table.clone(loadout))

	return { Success = true, Message = "Loadout saved" }
end

-- Na ordem da barra de itens
function LoadoutService.getWeaponIds(player: Player): { string }
	local loadout = choices[player] or LoadoutConfig.DefaultLoadout

	return { loadout.Primary, loadout.Secondary }
end

-- nil sem gadget
function LoadoutService.getGadgetId(player: Player): string?
	local loadout = choices[player] or LoadoutConfig.DefaultLoadout

	return if loadout.Gadget == LoadoutConfig.NoGadget then nil else loadout.Gadget
end

function LoadoutService.getThrowableId(player: Player): string
	local loadout = choices[player] or LoadoutConfig.DefaultLoadout

	return loadout.Throwable
end

return table.freeze(LoadoutService)
