--!strict
-- Lê o boost de XP que o server publica em atributos do Player. Só serve para exibir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local XpBoostConfig = require(ReplicatedStorage.Shared.XpBoostConfig)

local ATTRIBUTES = XpBoostConfig.Attributes

export type State = {
	endsAt: number, -- em GetServerTimeNow
	source: XpBoostConfig.Source,
	buyerName: string?, -- só na Ração
}

local player = Players.LocalPlayer

local XpBoostServiceClient = {}

local function readState(): State?
	local endsAt = player:GetAttribute(ATTRIBUTES.EndsAt)
	local source = player:GetAttribute(ATTRIBUTES.Source)
	if type(endsAt) ~= "number" or type(source) ~= "string" then
		return nil
	end

	local buyerName = player:GetAttribute(ATTRIBUTES.BuyerName)

	return { endsAt = endsAt, source = source :: any, buyerName = buyerName :: string? }
end

-- Quanto a XP ganha agora é multiplicada, para as telas que a mostram
function XpBoostServiceClient.getMultiplier(): number
	return if readState() then XpBoostConfig.Multiplier else 1
end

-- Chama na hora e a cada mudança. nil com o relógio parado
function XpBoostServiceClient.observe(callback: (state: State?) -> ())
	local function notify()
		callback(readState())
	end
	player:GetAttributeChangedSignal(ATTRIBUTES.EndsAt):Connect(notify)
	player:GetAttributeChangedSignal(ATTRIBUTES.Source):Connect(notify)
	player:GetAttributeChangedSignal(ATTRIBUTES.BuyerName):Connect(notify)
	notify()
end

-- Chama quando um boost começa, e não a cada retomada
function XpBoostServiceClient.observeStart(callback: () -> ())
	player:GetAttributeChangedSignal(ATTRIBUTES.StartedAt):Connect(callback)
	if player:GetAttribute(ATTRIBUTES.StartedAt) then
		callback()
	end
end

-- Chama a cada anúncio de Ração que o server entrega a este jogador
function XpBoostServiceClient.observeAnnouncement(callback: (name: string, isExtra: boolean) -> ())
	local function notify()
		local name = player:GetAttribute(ATTRIBUTES.AnnouncementName)
		if player:GetAttribute(ATTRIBUTES.AnnouncementId) and type(name) == "string" then
			callback(name, player:GetAttribute(ATTRIBUTES.AnnouncementIsExtra) == true)
		end
	end
	player:GetAttributeChangedSignal(ATTRIBUTES.AnnouncementId):Connect(notify)
	notify()
end

return table.freeze(XpBoostServiceClient)
