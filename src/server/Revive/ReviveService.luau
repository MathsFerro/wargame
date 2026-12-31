--!strict
-- Regra do Self-revive: valida o pedido, gasta o item, faz o jogador voltar no local da morte com
-- os itens daquela vida e devolve o item se algo falhar. Sem saldo, abre a compra.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockInventoryService = require(script.Parent.Parent.BlockPlacement.BlockInventoryService)
local DroppedWeaponService = require(script.Parent.Parent.DroppedWeapon.DroppedWeaponService)
local PlayerProductsService = require(script.Parent.Parent.Player.PlayerProductsService)
local ProductConfig = require(ReplicatedStorage.Shared.ProductConfig)
local ReviveConfig = require(ReplicatedStorage.Shared.ReviveConfig)
local ReviveSpot = require(script.Parent.ReviveSpot)
local StarterToolService = require(script.Parent.Parent.Equipment.StarterToolService)
local TeamService = require(script.Parent.Parent.Team.TeamService)
local WeaponService = require(script.Parent.Parent.Weapon.WeaponService)

export type Response = { Success: boolean, Message: string }

-- O que o jogador tinha ao morrer
type Belongings = {
	kit: StarterToolService.Kit,
	ammo: { [string]: number },
	dirt: number,
}

-- Uma compra aberta pela tela de morte. Vale só para a morte em que foi aberta
type PendingPurchase = {
	death: TeamService.Death,
	isPromptClosed: boolean,
}

local NO_ROOM_MESSAGE = "No room to revive here"
local PRODUCT = ProductConfig.Products[ReviveConfig.ProductKey]

local pendingPurchases: { [Player]: PendingPurchase } = {}

local ReviveService = {}

local function reject(message: string): Response
	return { Success = false, Message = message }
end

local function readBelongings(player: Player, death: TeamService.Death): Belongings?
	local kit = StarterToolService.getKit(player, death.character)
	if not kit then
		return nil
	end

	local ammo: { [string]: number } = {}
	for _, weaponId in kit.weaponIds do
		ammo[weaponId] = WeaponService.getAmmo(player, weaponId)
	end

	return { kit = kit, ammo = ammo, dirt = BlockInventoryService.getCount(player) }
end

local function restoreBelongings(player: Player, belongings: Belongings)
	BlockInventoryService.restore(player, belongings.dirt)
	-- Antes de sacar: é o saque com o pente vazio que começa a recarga
	for weaponId, ammo in belongings.ammo do
		WeaponService.setAmmo(player, weaponId, ammo)
	end
	StarterToolService.deliver(player, belongings.kit)
end

-- Se o jogador voltou. Pausa a thread enquanto o personagem é criado
local function spawnAt(player: Player, spot: CFrame, belongings: Belongings): boolean
	local character = TeamService.revive(player, spot)
	if not character then
		return false
	end

	-- Os services que repõem pentes e terra no CharacterAdded precisam ter terminado
	task.wait()
	-- A partida pode ter acabado e recolhido o personagem nesse meio tempo
	if player.Character ~= character then
		return false
	end

	restoreBelongings(player, belongings)
	DroppedWeaponService.removeDeathDrop(player)

	return true
end

-- Até o TeamService.revive nada pausa a thread: dois pedidos juntos não gastam dois itens, e o
-- respawn automático não passa no meio
local function useRevive(player: Player, death: TeamService.Death): Response
	local belongings = readBelongings(player, death)
	if not belongings then
		return reject("You can't revive right now")
	end

	local spot = ReviveSpot.find(death.cframe)
	if not spot then
		return reject(NO_ROOM_MESSAGE)
	end

	if not PlayerProductsService.spendSelfRevive(player) then
		return reject("You don't have a Self-Revive")
	end

	if not spawnAt(player, spot, belongings) then
		PlayerProductsService.refundSelfRevive(player)
		return reject("Couldn't revive")
	end

	return { Success = true, Message = "Revived" }
end

-- O respawn espera a compra, até o limite
local function openPurchase(player: Player, death: TeamService.Death): Response
	if PRODUCT.Id == ProductConfig.NoProductId then
		return reject("Self-Revive isn't available yet")
	end

	local pending = pendingPurchases[player]
	if pending and pending.death == death then
		return reject("Finish your purchase first")
	end

	-- Sem onde voltar, a compra não reviveria
	if not ReviveSpot.find(death.cframe) then
		return reject(NO_ROOM_MESSAGE)
	end

	pendingPurchases[player] = { death = death, isPromptClosed = false }
	TeamService.delayRespawn(player, death, ReviveConfig.PurchaseTimeout)

	local isOk, message = pcall(function()
		MarketplaceService:PromptProductPurchase(player, PRODUCT.Id)
	end)
	if not isOk then
		warn(`[Revive] falha ao abrir a compra do produto {PRODUCT.Id}: {message}`)
		pendingPurchases[player] = nil
		TeamService.resumeRespawn(player, death)
		return reject("Couldn't open the purchase")
	end

	return { Success = true, Message = "Purchase opened" }
end

-- O client pode forjar este aviso: ele só controla a espera. Quem credita é o recibo
local function onPromptFinished(userId: number, productId: number, isPurchased: boolean)
	local player = Players:GetPlayerByUserId(userId)
	local pending = if player then pendingPurchases[player] else nil
	if not player or not pending or productId ~= PRODUCT.Id or pending.isPromptClosed then
		return
	end

	if not isPurchased then
		pendingPurchases[player] = nil
		TeamService.resumeRespawn(player, pending.death)
		return
	end

	pending.isPromptClosed = true
	TeamService.delayRespawn(player, pending.death, ReviveConfig.ReceiptTimeout)
end

-- A compra aberta na tela de morte revive sozinha. Fora dela, ou em outra morte, só fica no saldo
local function onCredit(player: Player)
	local pending = pendingPurchases[player]
	if not pending then
		return
	end

	pendingPurchases[player] = nil
	if TeamService.getDeath(player) ~= pending.death then
		return
	end

	local response = useRevive(player, pending.death)
	if not response.Success then
		TeamService.resumeRespawn(player, pending.death)
	end
end

function ReviveService.init()
	PlayerProductsService.observeCredit(onCredit)
	MarketplaceService.PromptProductPurchaseFinished:Connect(onPromptFinished)
	Players.PlayerRemoving:Connect(function(player)
		pendingPurchases[player] = nil
	end)
end

-- Usa um item do saldo ou, sem nenhum, abre a compra do x1
function ReviveService.request(player: Player): Response
	local death = TeamService.getDeath(player)
	if not death then
		return reject("You can't revive right now")
	end

	local balance = PlayerProductsService.getSelfRevives(player)
	if not balance then
		return reject("Your data isn't loaded yet")
	end

	if balance <= 0 then
		return openPurchase(player, death)
	end

	return useRevive(player, death)
end

return table.freeze(ReviveService)
