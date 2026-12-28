--!strict
-- O que a tela de loadout oferece em cada slot: as armas, os gadgets e os arremessáveis dos
-- catálogos, no mesmo formato.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GadgetConfig = require(ReplicatedStorage.Shared.GadgetConfig)
local LoadoutConfig = require(ReplicatedStorage.Shared.LoadoutConfig)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)

export type Item = {
	Id: string,
	DisplayName: string,
	Slot: LoadoutConfig.Slot,
	MenuOrder: number,
	IsLocked: boolean,
	Price: number, -- só vale no item bloqueado
	Weapon: WeaponConfig.Weapon?, -- com ele, o painel mostra os atributos
	Description: string?, -- sem atributos, o painel mostra este texto
}

local items: { [string]: Item } = {}

for id, weapon in WeaponConfig.Weapons do
	items[id] = table.freeze({
		Id = id,
		DisplayName = weapon.DisplayName,
		Slot = weapon.Slot :: LoadoutConfig.Slot,
		MenuOrder = weapon.MenuOrder,
		IsLocked = false,
		Price = 0,
		Weapon = weapon,
	})
end

for id, gadget in GadgetConfig.Gadgets do
	items[id] = table.freeze({
		Id = id,
		DisplayName = gadget.DisplayName,
		Slot = "Gadget" :: LoadoutConfig.Slot,
		MenuOrder = gadget.MenuOrder,
		IsLocked = not gadget.IsUnlocked,
		Price = gadget.Price,
		Description = gadget.Description,
	})
end

for id, throwable in ThrowableConfig.Throwables do
	items[id] = table.freeze({
		Id = id,
		DisplayName = throwable.DisplayName,
		Slot = "Throwable" :: LoadoutConfig.Slot,
		MenuOrder = throwable.MenuOrder,
		IsLocked = not throwable.IsUnlocked,
		Price = throwable.Price,
		Description = throwable.Description,
	})
end

return table.freeze({ Items = table.freeze(items) })
