--!strict
-- Regra da corrida: quem pode correr, quando começa e o que a interrompe.
-- O sentido do movimento é decidido no client.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AimDownSightsService = require(script.Parent.Parent.AimDownSights.AimDownSightsService)
local BarbedWireService = require(script.Parent.Parent.BarbedWire.BarbedWireService)
local BinocularsService = require(script.Parent.Parent.Binoculars.BinocularsService)
local BlockPlacementService = require(script.Parent.Parent.BlockPlacement.BlockPlacementService)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local ConstructionSiteService =
	require(script.Parent.Parent.ConstructionSite.ConstructionSiteService)
local CrouchService = require(script.Parent.Parent.Crouch.CrouchService)
local GadgetService = require(script.Parent.Parent.Gadget.GadgetService)
local HeldWeaponSpeedService = require(script.Parent.Parent.Weapon.HeldWeaponSpeedService)
local LadderService = require(script.Parent.Parent.Ladder.LadderService)
local LeanService = require(script.Parent.Parent.Lean.LeanService)
local MovementConfig = require(ReplicatedStorage.Shared.MovementConfig)
local ShovelService = require(script.Parent.Parent.Shovel.ShovelService)
local SprintBlockModule = require(ReplicatedStorage.Shared.Modules.SprintBlockModule)
local ThrowableService = require(script.Parent.Parent.Throwable.ThrowableService)
local WalkSpeedService = require(script.Parent.Parent.Movement.WalkSpeedService)
local WaterService = require(script.Parent.Parent.Water.WaterService)
local WeaponService = require(script.Parent.Parent.Weapon.WeaponService)

export type Response = { Success: boolean, Message: string }

type Sprint = {
	character: Model,
	humanoid: Humanoid,
	connections: { RBXScriptConnection },
}

local sprints: { [Player]: Sprint } = {}
local lastStartTimes: { [Player]: number } = {}
-- Fim do atraso de retomada depois de uma ação que interrompe a corrida
local blockedUntil: { [Player]: number } = {}
-- Pedidos de ligar que chegaram cedo demais e aguardam a vez
local pendingStarts: { [Player]: thread } = {}

local SprintService = {}

local function stopSprinting(player: Player)
	local sprint = sprints[player]
	if not sprint then
		return
	end

	sprints[player] = nil
	for _, connection in sprint.connections do
		connection:Disconnect()
	end
	sprint.character:SetAttribute(MovementConfig.SprintingAttribute, false)
	WalkSpeedService.release(sprint.humanoid, "Sprint")
end

local function cancelPendingStart(player: Player)
	local pendingStart = pendingStarts[player]
	if pendingStart then
		pendingStarts[player] = nil
		task.cancel(pendingStart)
	end
end

local function cancelSprinting(player: Player)
	cancelPendingStart(player)
	stopSprinting(player)
end

local function interrupt(player: Player)
	cancelSprinting(player)
	blockedUntil[player] = os.clock() + MovementConfig.ResumeDelay
end

local function watchSprint(player: Player, humanoid: Humanoid): { RBXScriptConnection }
	local function stop()
		cancelSprinting(player)
	end

	return {
		humanoid.Died:Connect(stop),
		player.CharacterRemoving:Connect(stop),
	}
end

local function findEarliestStart(player: Player): number
	local lastStartTime = lastStartTimes[player]
	local intervalEnd = if lastStartTime
		then lastStartTime + MovementConfig.MinSprintStartInterval
		else 0

	return math.max(intervalEnd, blockedUntil[player] or 0)
end

local function startSprinting(player: Player): Response
	-- O último pedido vence
	cancelPendingStart(player)

	local character = CharacterModule.findAlive(player)
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	if not character or not humanoid then
		return { Success = false, Message = "You can't sprint right now" }
	end

	-- Cobre também o começo adiado, que pode vencer depois de o jogador agachar
	if CrouchService.isCrouching(player) then
		return { Success = false, Message = "Crouching" }
	end

	local sprint = sprints[player]
	if sprint and sprint.character == character then
		return { Success = true, Message = "Already sprinting" }
	end

	if SprintBlockModule.isBlocked(character) then
		return { Success = false, Message = "You can't sprint here" }
	end

	-- A recarga só dá lugar à corrida se o client pedir para cancelá-la, para um pedido atrasado
	-- não derrubar uma recarga automática que o jogador ainda não viu
	if WeaponService.isReloading(player) then
		return { Success = false, Message = "Reloading" }
	end

	local now = os.clock()
	local earliestStart = findEarliestStart(player)
	if now < earliestStart then
		-- Adiado em vez de recusado: o client só envia quando o estado muda
		pendingStarts[player] = task.delay(earliestStart - now, function()
			pendingStarts[player] = nil
			if player.Character == character then
				startSprinting(player)
			end
		end)
		return { Success = true, Message = "Sprinting shortly" }
	end

	lastStartTimes[player] = now
	stopSprinting(player)
	sprints[player] = {
		character = character,
		humanoid = humanoid,
		connections = watchSprint(player, humanoid),
	}
	character:SetAttribute(MovementConfig.SprintingAttribute, true)
	WalkSpeedService.request(humanoid, "Sprint", MovementConfig.SprintWalkSpeed)

	return { Success = true, Message = "Sprinting" }
end

-- isSprinting já chega como booleano, validado pelo controller
function SprintService.setSprinting(player: Player, isSprinting: boolean): Response
	if not isSprinting then
		-- Sem rate limit: um pedido de desligar nunca pode ser descartado
		cancelSprinting(player)
		return { Success = true, Message = "Stopped sprinting" }
	end

	local character = CharacterModule.findAlive(player)
	if not character then
		return { Success = false, Message = "You can't sprint right now" }
	end

	if SprintBlockModule.isBlocked(character) then
		return { Success = false, Message = "You can't sprint here" }
	end

	-- Antes de desfazer a mira, para um pedido recusado não ter efeito
	if CrouchService.isCrouching(player) then
		return { Success = false, Message = "Crouching" }
	end

	-- Só no pedido: um começo adiado não pode desfazer uma mira pedida depois dele
	AimDownSightsService.setAiming(player, false)
	-- O último comando vence
	LeanService.stop(player)

	return startSprinting(player)
end

function SprintService.init()
	WeaponService.observeShot(interrupt)
	-- Sem atraso de retomada: o jogador pode cancelar a recarga correndo logo em seguida
	WeaponService.observeReloadStart(cancelSprinting)
	ShovelService.observeSwingHit(interrupt)
	BlockPlacementService.observeBuild(interrupt)
	-- No começo e no fim: a espera da retomada conta de quando ele para de bater
	ConstructionSiteService.observeHammering(interrupt)
	GadgetService.observeUse(interrupt)
	BinocularsService.observeHoldStart(interrupt)
	ThrowableService.observeThrow(interrupt)
	AimDownSightsService.observeAimStart(interrupt)
	-- Sem atraso de retomada: pedir corrida logo em seguida levanta e corre
	CrouchService.observeCrouchStart(cancelSprinting)
	BarbedWireService.observeEnter(cancelSprinting)
	WaterService.observeEnter(cancelSprinting)
	LadderService.observeEnter(cancelSprinting)
	HeldWeaponSpeedService.observeHold(cancelSprinting)
	LeanService.observeLeanStart(cancelSprinting)

	Players.PlayerRemoving:Connect(function(player)
		cancelSprinting(player)
		lastStartTimes[player] = nil
		blockedUntil[player] = nil
	end)
end

return table.freeze(SprintService)
