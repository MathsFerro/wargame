--!strict
-- Quem tem o passe VIP, pelo atributo que o server publica. Só para exibir: bots não o têm.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UnlockModule = require(ReplicatedStorage.Shared.Modules.UnlockModule)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)

local ATTRIBUTE = UnlockModule.getOwnedAttribute(VipConfig.ItemId)

local VipStatus = {}

function VipStatus.isVip(participant: Instance): boolean
	return participant:GetAttribute(ATTRIBUTE) == true
end

return table.freeze(VipStatus)
