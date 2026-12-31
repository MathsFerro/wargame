--!strict
-- Peso da arma: com uma de HeldWalkSpeed na mão, o jogador anda mais devagar, mirando ou não.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HeldItemModule = require(ReplicatedStorage.Shared.Modules.HeldItemModule)
local HeldItemWatcherModule = require(script.Parent.Parent.Modules.HeldItemWatcherModule)
local WalkSpeedService = require(script.Parent.Parent.Movement.WalkSpeedService)

export type HoldObserver = (player: Player) -> ()

-- Quem está mais lento agora
local slowedHumanoids: { [Player]: Humanoid } = {}
local holdObservers: { HoldObserver } = {}

local HeldWeaponSpeedService = {}

local function release(player: Player)
	local humanoid = slowedHumanoids[player]
	if humanoid then
		slowedHumanoids[player] = nil
		WalkSpeedService.release(humanoid, "HeldWeapon")
	end
end

local function refresh(player: Player, character: Model, humanoid: Humanoid)
	local weapon = HeldItemModule.findWeapon(character)
	local walkSpeed = if weapon then weapon.HeldWalkSpeed else nil
	if not walkSpeed then
		release(player)
		return
	end

	slowedHumanoids[player] = humanoid
	WalkSpeedService.request(humanoid, "HeldWeapon", walkSpeed)
	for _, observer in holdObservers do
		observer(player)
	end
end

-- Avisa quem passa a segurar uma arma pesada
function HeldWeaponSpeedService.observeHold(observer: HoldObserver)
	table.insert(holdObservers, observer)
end

function HeldWeaponSpeedService.init()
	HeldItemWatcherModule.observe({ onChanged = refresh, onEnded = release })
end

return table.freeze(HeldWeaponSpeedService)
