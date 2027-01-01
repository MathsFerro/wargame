--!strict
-- Regra do Self-revive: valida o pedido, faz o jogador voltar no local da morte com os itens daquela
-- vida e só então gasta o item. Sem saldo, o menu de compra para o tempo do respawn, e o pedido abre
-- a compra do pacote escolhido.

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

-- Uma compra aberta pela tela de morte, à espera do recibo
type PendingPurchase = {
	deathId: number,
	paidAt: number?, -- quando a janela fechou com a compra feita. nil com ela aberta
}

local NO_ROOM_MESSAGE = "No room to revive here"

-- Ids do que a tela de morte vende
local PRODUCT_IDS: { [number]: boolean } = {}
for _, productKey in ReviveConfig.ProductKeys do
	PRODUCT_IDS[ProductConfig.Products[productKey].Id] = true
end

-- Da mais antiga para a mais nova: o recibo não diz de que morte veio, e pode atrasar ou não chegar
local pendingPurchases: { [Player]: { PendingPurchase } } = {}
-- Quem está com o menu de compra aberto, pelo id da morte em que o abriu
local openMenus: { [Player]: number } = {}
local savedPurchaseObservers: { (player: Player) -> () } = {}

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

local function isInGame(player: Player, character: Model): boolean
	local humanoid = character:FindFirstChildOfClass("Humanoid")

	return player.Character == character
		and character:IsDescendantOf(workspace)
		and humanoid ~= nil
		and humanoid.Health > 0
end

-- Se o jogador voltou. Pausa a thread enquanto o personagem é criado
local function spawnAt(player: Player, spot: CFrame): boolean
	local character = TeamService.revive(player, spot)
	if not character then
		return false
	end

	-- Os services que repõem pentes e terra no CharacterAdded precisam ter terminado
	task.wait()

	-- O jogador pode ter saído, ou a partida acabado, nesse meio tempo
	return isInGame(player, character)
end

-- O item só é gasto com o jogador de volta, para uma falha não custar nada. Um item não serve para
-- dois revives: nada pausa a thread até o TeamService.revive, que encerra a morte, e a próxima só
-- aceita revive depois da entrega dos itens, feita logo após o gasto
local function useRevive(player: Player, death: TeamService.Death): Response
	local balance = PlayerProductsService.getSelfRevives(player)
	if not balance or balance < 1 then
		return reject("You don't have a Self-Revive")
	end

	local belongings = readBelongings(player, death)
	if not belongings then
		return reject("You can't revive right now")
	end

	local spot = ReviveSpot.find(death.cframe)
	if not spot then
		return reject(NO_ROOM_MESSAGE)
	end

	if not spawnAt(player, spot) then
		return reject("Couldn't revive")
	end

	-- Sem sessão de dados não há o que gastar, e quem já voltou não é punido por isso
	if not PlayerProductsService.spendSelfRevive(player) then
		warn(`[Revive] {player.UserId} reviveu sem gastar: a sessão de dados acabou`)
	end
	restoreBelongings(player, belongings)
	DroppedWeaponService.removeDeathDrop(player)

	return { Success = true, Message = "Revived" }
end

-- As compras lembradas, já sem as pagas há tempo demais. Conferido na leitura, sem thread
local function readPurchases(player: Player): { PendingPurchase }
	local purchases: { PendingPurchase } = {}
	for _, pending in pendingPurchases[player] or {} do
		if not pending.paidAt or os.clock() - pending.paidAt < ReviveConfig.PurchaseMemory then
			table.insert(purchases, pending)
		end
	end
	pendingPurchases[player] = if #purchases > 0 then purchases else nil

	return purchases
end

local function findByDeath(purchases: { PendingPurchase }, death: TeamService.Death?): number?
	for index, pending in purchases do
		if death and pending.deathId == death.id then
			return index
		end
	end

	return nil
end

-- O Roblox mostra uma janela de compra por vez, então no máximo uma está aberta
local function findOpen(purchases: { PendingPurchase }): number?
	for index, pending in purchases do
		if not pending.paidAt then
			return index
		end
	end

	return nil
end

local function removeOpenPurchase(player: Player)
	local purchases = readPurchases(player)
	local index = findOpen(purchases)
	if index then
		table.remove(purchases, index)
	end
end

local function addPurchase(player: Player, death: TeamService.Death)
	-- Uma janela deixada aberta em outra morte passa a valer para esta
	removeOpenPurchase(player)
	local purchases = readPurchases(player)
	table.insert(purchases, { deathId = death.id })
	if #purchases > ReviveConfig.MaxPendingPurchases then
		table.remove(purchases, 1)
	end
	pendingPurchases[player] = purchases
end

-- A compra a que um recibo responde: a da morte atual ou, sem ela, a mais antiga
local function takePurchase(player: Player): PendingPurchase?
	local purchases = readPurchases(player)
	local index = findByDeath(purchases, TeamService.getDeath(player)) or 1

	return table.remove(purchases, index)
end

-- Sem compra em andamento: com o menu ainda aberto, o tempo do respawn continua parado; senão, volta
-- a correr
local function restoreWait(player: Player, death: TeamService.Death)
	if openMenus[player] == death.id then
		TeamService.pauseRespawn(player, death, ReviveConfig.MenuTimeout)
		return
	end

	TeamService.resumeRespawn(player, death)
end

-- nil fora do que a tela de morte vende
local function findProduct(productKey: string?): ProductConfig.Product?
	if not productKey or not table.find(ReviveConfig.ProductKeys, productKey) then
		return nil
	end

	return ProductConfig.Products[productKey]
end

-- O respawn espera a compra, até o limite
local function openPurchase(
	player: Player,
	death: TeamService.Death,
	product: ProductConfig.Product
): Response
	if product.Id == ProductConfig.NoProductId then
		return reject("Self-Revive isn't available yet")
	end

	if findByDeath(readPurchases(player), death) then
		return reject("Finish your purchase first")
	end

	-- Sem onde voltar, a compra não reviveria
	if not ReviveSpot.find(death.cframe) then
		return reject(NO_ROOM_MESSAGE)
	end

	addPurchase(player, death)
	TeamService.delayRespawn(player, death, ReviveConfig.PurchaseTimeout)

	local isOk, message = pcall(function()
		MarketplaceService:PromptProductPurchase(player, product.Id)
	end)
	if not isOk then
		warn(`[Revive] falha ao abrir a compra do produto {product.Id}: {message}`)
		removeOpenPurchase(player)
		restoreWait(player, death)
		return reject("Couldn't open the purchase")
	end

	return { Success = true, Message = "Purchase opened" }
end

-- O client pode forjar este aviso: ele só controla a espera. Quem credita é o recibo
local function onPromptFinished(userId: number, productId: number, isPurchased: boolean)
	local player = Players:GetPlayerByUserId(userId)
	if not player or not PRODUCT_IDS[productId] then
		return
	end

	local purchases = readPurchases(player)
	local index = findOpen(purchases)
	if not index then
		return
	end

	local pending = purchases[index]
	local death = TeamService.getDeath(player)
	local isSameDeath = death ~= nil and death.id == pending.deathId
	if isPurchased then
		pending.paidAt = os.clock()
	else
		table.remove(purchases, index)
	end
	if not death or not isSameDeath then
		return
	end

	if isPurchased then
		TeamService.delayRespawn(player, death, ReviveConfig.ReceiptTimeout)
		return
	end

	restoreWait(player, death)
end

local function reviveFromPurchase(player: Player, pending: PendingPurchase): boolean
	local death = TeamService.getDeath(player)
	if not death or death.id ~= pending.deathId then
		return false
	end

	local response = useRevive(player, death)
	if not response.Success then
		TeamService.resumeRespawn(player, death)
	end

	return response.Success
end

-- A compra aberta na tela de morte revive sozinha, gastando um item do que foi creditado. Se aquela
-- morte já não aceita, ou o revive falha, fica tudo no saldo, e o jogador é avisado. A da loja só
-- soma ao saldo
local function onCredit(player: Player, productId: number)
	local pending = if PRODUCT_IDS[productId] then takePurchase(player) else nil
	if not pending or reviveFromPurchase(player, pending) then
		return
	end

	for _, observer in savedPurchaseObservers do
		observer(player)
	end
end

function ReviveService.init()
	PlayerProductsService.observeCredit(onCredit)
	MarketplaceService.PromptProductPurchaseFinished:Connect(onPromptFinished)
	Players.PlayerRemoving:Connect(function(player)
		pendingPurchases[player] = nil
		openMenus[player] = nil
	end)
end

-- Avisa cada compra da tela de morte que ficou no saldo sem reviver
function ReviveService.observeSavedPurchase(observer: (player: Player) -> ())
	table.insert(savedPurchaseObservers, observer)
end

-- O menu de compra abriu: o tempo do respawn para, até o limite. Só para quem está sem saldo, em
-- uma morte que aceita o revive. O client pode forjar o aviso, que só atrasa o próprio respawn
function ReviveService.openMenu(player: Player)
	local death = TeamService.getDeath(player)
	if not death or PlayerProductsService.getSelfRevives(player) ~= 0 then
		return
	end

	-- Com uma compra desta morte em andamento, a espera já é a dela
	if findByDeath(readPurchases(player), death) then
		return
	end

	openMenus[player] = death.id
	TeamService.pauseRespawn(player, death, ReviveConfig.MenuTimeout)
end

-- O menu fechou: o tempo volta a correr, e quem já o esgotou renasce. Uma compra em andamento
-- continua segurando o respawn
function ReviveService.closeMenu(player: Player)
	openMenus[player] = nil

	local death = TeamService.getDeath(player)
	if death and not findByDeath(readPurchases(player), death) then
		TeamService.resumeRespawn(player, death)
	end
end

-- Usa um item do saldo ou, sem nenhum, abre a compra do pacote escolhido, que só vale nesse caso
function ReviveService.request(player: Player, productKey: string?): Response
	local death = TeamService.getDeath(player)
	if not death then
		return reject("You can't revive right now")
	end

	local balance = PlayerProductsService.getSelfRevives(player)
	if not balance then
		return reject("Your data isn't loaded yet")
	end

	if balance > 0 then
		return useRevive(player, death)
	end

	local product = findProduct(productKey)
	if not product then
		return reject("Choose a Self-Revive pack")
	end

	return openPurchase(player, death, product)
end

return table.freeze(ReviveService)
