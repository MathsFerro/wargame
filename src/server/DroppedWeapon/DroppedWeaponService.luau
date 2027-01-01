--!strict
-- Regra das armas no chão: quem morre deixa a primária, e quem pega troca a sua pela do chão.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local DroppedWeaponConfig = require(ReplicatedStorage.Shared.DroppedWeaponConfig)
local DroppedWeaponGround = require(script.Parent.DroppedWeaponGround)
local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)
local ReachModule = require(script.Parent.Parent.Modules.ReachModule)
local StarterToolService = require(script.Parent.Parent.Equipment.StarterToolService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponService = require(script.Parent.Parent.Weapon.WeaponService)

export type Response = { Success: boolean, Message: string }

local MAX_DISTANCE = DroppedWeaponConfig.Prompt.MaxDistance
	+ DroppedWeaponConfig.Server.DistanceTolerance

local characterConnections: { [Player]: RBXScriptConnection } = {}
local lifeConnections: { [Player]: { RBXScriptConnection } } = {}
-- A arma que a última morte de cada um deixou no chão. Pode já ter sido pega ou expirado
local deathDrops: { [Player]: DroppedWeaponGround.Drop } = {}
local primaryIds: { string } = {}
local random = Random.new()

local DroppedWeaponService = {}

local function findRoot(character: Model): BasePart?
	local root = character:FindFirstChild("HumanoidRootPart")

	return if root and root:IsA("BasePart") then root else nil
end

-- Died e a remoção do corpo avisam a mesma morte: takePrimary só responde à primeira
local function onDeath(player: Player, character: Model)
	-- O corpo de quem está saindo do servidor também é removido
	if player.Parent ~= Players then
		return
	end

	local weaponId = StarterToolService.takePrimary(player, character)
	local root = findRoot(character)
	if not weaponId or not root then
		return
	end

	local ammo = WeaponService.getAmmo(player, weaponId)
	deathDrops[player] = if ammo
		then DroppedWeaponGround.add(weaponId, ammo, root.Position)
		else nil
end

local function disconnectLife(player: Player)
	for _, connection in lifeConnections[player] or {} do
		connection:Disconnect()
	end
	lifeConnections[player] = nil
end

local function watchCharacter(player: Player, character: Model)
	disconnectLife(player)

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- O jogador pode ter saído ou renascido durante a espera
	if player.Parent ~= Players or player.Character ~= character then
		return
	end

	lifeConnections[player] = {
		humanoid.Died:Connect(function()
			onDeath(player, character)
		end),
		-- Cobre o corpo destruído sem morte, como em uma queda do mapa
		character.AncestryChanged:Connect(function()
			if not character:IsDescendantOf(workspace) then
				onDeath(player, character)
			end
		end),
	}

	if humanoid.Health <= 0 then
		onDeath(player, character)
	end
end

local function addPlayer(player: Player)
	if characterConnections[player] then
		return
	end

	characterConnections[player] = player.CharacterAdded:Connect(function(character)
		watchCharacter(player, character)
	end)
	if player.Character then
		task.spawn(watchCharacter, player, player.Character)
	end
end

local function removePlayer(player: Player)
	disconnectLife(player)
	deathDrops[player] = nil

	local connection = characterConnections[player]
	if connection then
		connection:Disconnect()
		characterConnections[player] = nil
	end
end

local function reject(message: string): Response
	return { Success = false, Message = message }
end

-- part já chega com o tipo validado pelo controller.
-- Nada aqui pode pausar a thread: entre achar a arma no chão e retirá-la não passa outro pedido
function DroppedWeaponService.pickUp(player: Player, part: BasePart): Response
	local found = DroppedWeaponGround.find(part)
	if not found then
		return reject("That weapon is gone")
	end

	local character, head = CharacterModule.findAlive(player)
	local oldWeaponId = StarterToolService.findPrimary(player)
	local oldAmmo = if oldWeaponId then WeaponService.getAmmo(player, oldWeaponId) else nil
	if not character or not head or not oldWeaponId or not oldAmmo then
		return reject("You can't pick up a weapon right now")
	end
	-- Pegar saca a arma nova
	if character:GetAttribute(LadderConfig.CharacterAttribute) then
		return reject("You can't pick up a weapon on a ladder")
	end

	local promptPosition = found.position + Vector3.yAxis * DroppedWeaponConfig.Prompt.Height
	if not ReachModule.canReach(character, head, promptPosition, MAX_DISTANCE) then
		return reject("Weapon out of reach")
	end

	local drop = DroppedWeaponGround.take(part) :: DroppedWeaponGround.Drop
	-- Antes da troca: sacar com o pente vazio é o que começa a recarga
	WeaponService.setAmmo(player, drop.weaponId, drop.ammo)
	StarterToolService.swapPrimary(player, drop.weaponId)

	local lifted = drop.position + Vector3.yAxis * DroppedWeaponConfig.ResettleLift
	DroppedWeaponGround.add(oldWeaponId, oldAmmo, lifted)
	-- Só agora, para a arma largada não reusar o objeto que outro jogador ainda pode pedir
	DroppedWeaponGround.recycle(drop)

	return { Success = true, Message = "Weapon picked up" }
end

-- O boneco de teste não segura arma: deixa uma primária sorteada, com pente sorteado
function DroppedWeaponService.dropRandom(body: Model)
	local root = findRoot(body)
	if not root then
		return
	end

	local weaponId = primaryIds[random:NextInteger(1, #primaryIds)]
	local ammo = random:NextInteger(0, WeaponConfig.Weapons[weaponId].MagazineSize)
	DroppedWeaponGround.add(weaponId, ammo, root.Position)
end

-- Um bot morreu com esta arma e estas balas
function DroppedWeaponService.dropFromBot(body: Model, weaponId: string, ammo: number)
	local root = findRoot(body)
	if root then
		DroppedWeaponGround.addFromBot(weaponId, ammo, root.Position)
	end
end

-- Quem revive volta com a própria arma, que não pode ficar também no chão. Sem efeito se ela já
-- foi pega ou expirou
function DroppedWeaponService.removeDeathDrop(player: Player)
	local drop = deathDrops[player]
	deathDrops[player] = nil
	if drop then
		DroppedWeaponGround.removeDrop(drop)
	end
end

function DroppedWeaponService.clear()
	DroppedWeaponGround.clear()
end

function DroppedWeaponService.init()
	for weaponId, weapon in WeaponConfig.Weapons do
		if weapon.Slot == "Primary" then
			table.insert(primaryIds, weaponId)
		end
	end
	DroppedWeaponGround.init()

	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)
	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

return table.freeze(DroppedWeaponService)
