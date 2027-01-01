--!strict
-- Regra da mira pela arma: quem está mirando anda mais devagar.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local LadderConfig = require(ReplicatedStorage.Shared.LadderConfig)
local LadderService = require(script.Parent.Parent.Ladder.LadderService)
local WalkSpeedService = require(script.Parent.Parent.Movement.WalkSpeedService)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponService = require(script.Parent.Parent.Weapon.WeaponService)

export type Response = { Success: boolean, Message: string }
export type AimStartObserver = (player: Player) -> ()

type Aiming = {
	humanoid: Humanoid,
	connections: { RBXScriptConnection },
}

local aimingPlayers: { [Player]: Aiming } = {}
local lastStartTimes: { [Player]: number } = {}
-- Pedidos de ligar que chegaram antes do intervalo mínimo e aguardam a vez
local pendingStarts: { [Player]: thread } = {}
local aimStartObservers: { AimStartObserver } = {}

local AimDownSightsService = {}

local function stopAiming(player: Player)
	local aiming = aimingPlayers[player]
	if not aiming then
		return
	end

	aimingPlayers[player] = nil
	for _, connection in aiming.connections do
		connection:Disconnect()
	end
	WalkSpeedService.release(aiming.humanoid, "Aim")
end

local function cancelPendingStart(player: Player)
	local pendingStart = pendingStarts[player]
	if pendingStart then
		pendingStarts[player] = nil
		task.cancel(pendingStart)
	end
end

local function cancelAiming(player: Player)
	cancelPendingStart(player)
	stopAiming(player)
end

-- Trocar de item, morrer ou perder o personagem desfaz a mira sem depender do client
local function watchAiming(
	player: Player,
	character: Model,
	humanoid: Humanoid
): { RBXScriptConnection }
	local function stop()
		stopAiming(player)
	end

	local function onChildChanged(child: Instance)
		if child:IsA("Tool") then
			stop()
		end
	end

	return {
		character.ChildAdded:Connect(onChildChanged),
		character.ChildRemoved:Connect(onChildChanged),
		humanoid.Died:Connect(stop),
		player.CharacterRemoving:Connect(stop),
	}
end

local function startAiming(player: Player): Response
	-- O último pedido vence
	cancelPendingStart(player)

	local now = os.clock()
	local lastStartTime = lastStartTimes[player]
	if lastStartTime and now - lastStartTime < WeaponConfig.Server.MinAimInterval then
		-- Adiado em vez de recusado: o client já está mirando e não repete o pedido
		local remaining = WeaponConfig.Server.MinAimInterval - (now - lastStartTime)
		pendingStarts[player] = task.delay(remaining, function()
			pendingStarts[player] = nil
			startAiming(player)
		end)
		return { Success = true, Message = "Aiming shortly" }
	end

	local character = CharacterModule.findAlive(player)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not character or not humanoid then
		return { Success = false, Message = "You can't aim right now" }
	end
	if character:GetAttribute(LadderConfig.CharacterAttribute) then
		return { Success = false, Message = "You can't aim on a ladder" }
	end

	local weapon = WeaponService.findUsableWeapon(character)
	local walkSpeed = if weapon then weapon.AimWalkSpeed else nil
	if not walkSpeed then
		return { Success = false, Message = "You can't aim right now" }
	end

	lastStartTimes[player] = now
	stopAiming(player)
	aimingPlayers[player] = {
		humanoid = humanoid,
		connections = watchAiming(player, character, humanoid),
	}
	WalkSpeedService.request(humanoid, "Aim", walkSpeed)
	for _, observer in aimStartObservers do
		observer(player)
	end

	return { Success = true, Message = "Aiming" }
end

-- isAiming já chega como booleano, validado pelo controller
function AimDownSightsService.setAiming(player: Player, isAiming: boolean): Response
	if isAiming then
		return startAiming(player)
	end

	-- Sem rate limit: um pedido de desligar nunca pode ser descartado
	cancelAiming(player)

	return { Success = true, Message = "Stopped aiming" }
end

-- Avisa o começo de cada mira aceita, inclusive a adiada
function AimDownSightsService.observeAimStart(observer: AimStartObserver)
	table.insert(aimStartObservers, observer)
end

function AimDownSightsService.isAiming(player: Player): boolean
	return aimingPlayers[player] ~= nil
end

function AimDownSightsService.init()
	WeaponService.setAimQuery(AimDownSightsService.isAiming)
	WeaponService.observeReloadStart(cancelAiming)
	LadderService.observeEnter(cancelAiming)

	Players.PlayerRemoving:Connect(function(player)
		cancelAiming(player)
		lastStartTimes[player] = nil
	end)
end

return table.freeze(AimDownSightsService)
