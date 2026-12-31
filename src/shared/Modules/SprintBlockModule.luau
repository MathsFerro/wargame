--!strict
-- O que impede a corrida, igual no server e no client: os lugares e a batida em uma obra, em
-- atributos que o server publica no personagem, e a arma pesada na mão, lida da própria Tool para não
-- depender de um aviso atrasado.

local BarbedWireConfig = require(script.Parent.Parent.BarbedWireConfig)
local ConstructionSiteConfig = require(script.Parent.Parent.ConstructionSiteConfig)
local HeldItemModule = require(script.Parent.HeldItemModule)
local LadderConfig = require(script.Parent.Parent.LadderConfig)
local WaterConfig = require(script.Parent.Parent.WaterConfig)

local ATTRIBUTES = {
	BarbedWireConfig.CharacterAttribute,
	WaterConfig.CharacterAttribute,
	LadderConfig.CharacterAttribute,
	ConstructionSiteConfig.HammeringAttribute,
}

local SprintBlockModule = {}

function SprintBlockModule.isBlockedByWeapon(character: Instance): boolean
	local weapon = HeldItemModule.findWeapon(character)

	return weapon ~= nil and weapon.HeldWalkSpeed ~= nil
end

function SprintBlockModule.isBlocked(character: Instance): boolean
	for _, attribute in ATTRIBUTES do
		if character:GetAttribute(attribute) == true then
			return true
		end
	end

	return SprintBlockModule.isBlockedByWeapon(character)
end

return table.freeze(SprintBlockModule)
