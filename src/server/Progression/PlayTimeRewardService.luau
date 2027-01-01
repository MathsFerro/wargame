--!strict
-- XP por tempo jogado: conta o tempo de quem está na partida e, a cada intervalo, só paga quem
-- agiu ou andou nele, para ficar parado não render.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BinocularsService = require(script.Parent.Parent.Binoculars.BinocularsService)
local BlockPlacementService = require(script.Parent.Parent.BlockPlacement.BlockPlacementService)
local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local ConstructionSiteService =
	require(script.Parent.Parent.ConstructionSite.ConstructionSiteService)
local GadgetService = require(script.Parent.Parent.Gadget.GadgetService)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local ProgressionService = require(script.Parent.ProgressionService)
local RepairService = require(script.Parent.Parent.Repair.RepairService)
local ShovelService = require(script.Parent.Parent.Shovel.ShovelService)
local TeamService = require(script.Parent.Parent.Team.TeamService)
local ThrowableService = require(script.Parent.Parent.Throwable.ThrowableService)
local WeaponService = require(script.Parent.Parent.Weapon.WeaponService)

local CONFIG = ProgressionConfig.PlayTime

type Window = {
	seconds: number,
	distance: number,
	hasActed: boolean,
	-- Da última amostra; o renascimento troca o personagem e não conta como caminhada
	character: Model?,
	position: Vector3,
}

local windows: { [Player]: Window } = {}

local PlayTimeRewardService = {}

local function getWindow(player: Player): Window
	local window = windows[player]
	if not window then
		window = { seconds = 0, distance = 0, hasActed = false, position = Vector3.zero }
		windows[player] = window
	end

	return window
end

local function markActive(player: Player)
	getWindow(player).hasActed = true
end

local function trackMovement(player: Player, window: Window)
	local character = CharacterModule.findAlive(player)
	local root = if character then character.PrimaryPart else nil
	if not character or not root then
		window.character = nil
		return
	end

	local position = root.Position
	if window.character == character then
		local offset = position - window.position
		window.distance += Vector2.new(offset.X, offset.Z).Magnitude
	end
	window.character = character
	window.position = position
end

local function sample(player: Player, elapsed: number)
	if not TeamService.isPlaying(player) then
		return
	end

	local window = getWindow(player)
	trackMovement(player, window)
	window.seconds += elapsed
	if window.seconds < CONFIG.Interval then
		return
	end

	local isActive = window.hasActed or window.distance >= CONFIG.MinDistance
	window.seconds = 0
	window.distance = 0
	window.hasActed = false
	if isActive then
		ProgressionService.rewardPlayTime(player)
	end
end

function PlayTimeRewardService.init()
	WeaponService.observeShot(markActive)
	ShovelService.observeSwingHit(markActive)
	BlockPlacementService.observeBuild(markActive)
	ConstructionSiteService.observeHit(markActive)
	RepairService.observeHit(markActive)
	GadgetService.observeUse(markActive)
	BinocularsService.observeHoldStart(markActive)
	ThrowableService.observeThrow(markActive)
	-- Curar ou dar escudo a um aliado também conta
	ProgressionService.observeSupport(function(owner, source)
		if source ~= "TimePlayed" then
			markActive(owner)
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		windows[player] = nil
	end)

	task.spawn(function()
		while true do
			local elapsed = task.wait(CONFIG.SampleInterval)
			for _, player in Players:GetPlayers() do
				sample(player, elapsed)
			end
		end
	end)
end

return table.freeze(PlayTimeRewardService)
