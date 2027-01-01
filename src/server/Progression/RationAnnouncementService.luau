--!strict
-- Entrega os anúncios de Ração a cada jogador do time: um por vez, com ele vivo, e só enquanto a
-- Ração anunciada estiver em uso ou na fila. Publica em atributos do Player, só para exibir.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local RationService = require(script.Parent.RationService)
local XpBoostConfig = require(ReplicatedStorage.Shared.XpBoostConfig)

local ATTRIBUTES = XpBoostConfig.Attributes

type Announcement = { buyer: Player, buyerName: string, isExtra: boolean }
type Inbox = { pending: { Announcement }, freeAt: number } -- freeAt em os.clock()

local inboxes: { [Player]: Inbox } = {}
local lastId = 0

local RationAnnouncementService = {}

local function publish(player: Player, announcement: Announcement)
	lastId += 1
	player:SetAttribute(ATTRIBUTES.AnnouncementName, announcement.buyerName)
	player:SetAttribute(ATTRIBUTES.AnnouncementIsExtra, announcement.isExtra)
	-- Por último: é a mudança dele que o client observa
	player:SetAttribute(ATTRIBUTES.AnnouncementId, lastId)
end

local function deliver(player: Player, inbox: Inbox)
	local team = player.Team
	if not team or os.clock() < inbox.freeAt or not CharacterModule.findAlive(player) then
		return
	end

	while #inbox.pending > 0 do
		local announcement = table.remove(inbox.pending, 1) :: Announcement
		if RationService.isQueued(announcement.buyer, team) then
			inbox.freeAt = os.clock() + XpBoostConfig.Hud.ExplanationDuration
			publish(player, announcement)
			return
		end
	end
end

local function onAnnouncement(buyer: Player, isExtra: boolean)
	local announcement = { buyer = buyer, buyerName = buyer.DisplayName, isExtra = isExtra }
	for _, player in Players:GetPlayers() do
		if player.Team ~= buyer.Team then
			continue
		end

		local inbox = inboxes[player]
		if not inbox then
			inbox = { pending = {}, freeAt = 0 }
			inboxes[player] = inbox
		end
		table.insert(inbox.pending, announcement)
		deliver(player, inbox)
	end
end

function RationAnnouncementService.init()
	RationService.observeAnnouncement(onAnnouncement)
	-- A partida nova não anuncia o que ficou da anterior
	RationService.observeRoundEnd(function()
		table.clear(inboxes)
	end)
	Players.PlayerRemoving:Connect(function(player)
		inboxes[player] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(XpBoostConfig.SampleInterval)
			for player, inbox in inboxes do
				deliver(player, inbox)
			end
		end
	end)
end

return table.freeze(RationAnnouncementService)
