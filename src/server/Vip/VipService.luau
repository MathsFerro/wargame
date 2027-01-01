--!strict
-- Quem é VIP, para o server. O visual é decidido uma só vez por personagem: uma compra com ele vivo
-- não muda nada nele, e uniforme e equipamento sempre concordam.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlayerPremiumItemsService = require(script.Parent.Parent.Player.PlayerPremiumItemsService)
local VipConfig = require(ReplicatedStorage.Shared.VipConfig)

local VipService = {}

-- Só a posse já confirmada: não pausa a thread. Vale na hora, para a XP
function VipService.isVip(player: Player): boolean
	return PlayerPremiumItemsService.isConfirmed(player, VipConfig.ItemId)
end

-- Quem perguntar primeiro decide o visual do personagem; os demais leem o mesmo valor. Essa primeira
-- pergunta, uma por nascimento, também consulta de novo a posse ainda não confirmada
function VipService.isVipCharacter(player: Player, character: Model): boolean
	local decided = character:GetAttribute(VipConfig.CharacterAttribute)
	if decided ~= nil then
		return decided == true
	end

	local isVip = VipService.isVip(player)
	character:SetAttribute(VipConfig.CharacterAttribute, isVip)
	-- Só depois de decidir, para a resposta valer no visual apenas no próximo nascimento. Não pausa
	PlayerPremiumItemsService.recheckOwnership(player, VipConfig.ItemId)

	return isVip
end

return table.freeze(VipService)
