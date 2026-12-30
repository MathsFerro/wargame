--!strict
-- Cura quem está na área de uma caixa do próprio time.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local HealthService = require(script.Parent.Parent.Health.HealthService)
local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)
local MedKitService = require(script.Parent.MedKitService)
local ProgressionService = require(script.Parent.Parent.Progression.ProgressionService)

local HEAL = MedKitConfig.Heal

export type HealObserver = (player: Player) -> ()

-- Sobrevive à saída e volta à área, para entrar e sair não curar mais rápido
local nextHealTimes: { [Player]: number } = {}
local healObserver: HealObserver? = nil

local MedKitHealer = {}

-- O Humanoid de quem está vivo dentro de uma área do próprio time, e o dono da caixa
local function findPatient(player: Player): (Humanoid?, Player?)
	local character = CharacterModule.findAlive(player)
	local team = player.Team
	if not character or not team then
		return nil, nil
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return nil, nil
	end

	local owner = MedKitService.findAreaOwner(team, root.Position)
	if not owner then
		return nil, nil
	end

	return character:FindFirstChildOfClass("Humanoid"), owner
end

local function update(player: Player)
	local humanoid, owner = findPatient(player)
	-- A cura da caixa substitui a natural, sem somar
	HealthService.setRegenerationSuspended(player, humanoid ~= nil)
	if not humanoid or humanoid.Health >= humanoid.MaxHealth then
		return
	end

	local now = os.clock()
	local lastDamageTime = HealthService.getLastDamageTime(player)
	if lastDamageTime and now - lastDamageTime < HEAL.DamagePause then
		return
	end

	local nextHealTime = nextHealTimes[player] or now
	if now < nextHealTime then
		return
	end

	-- Somar ao horário previsto impede que o intervalo da conferência atrase a cura
	nextHealTimes[player] = math.max(nextHealTime, now - HEAL.CheckInterval) + HEAL.Interval
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + HEAL.Amount)
	if healObserver then
		healObserver(player)
	end
	if owner then
		ProgressionService.rewardSupport(owner, player, "Heal")
	end
end

-- Avisa cada cura que de fato devolveu vida
function MedKitHealer.observeHeal(observer: HealObserver)
	healObserver = observer
end

function MedKitHealer.init()
	Players.PlayerRemoving:Connect(function(player)
		nextHealTimes[player] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(HEAL.CheckInterval)
			for _, player in Players:GetPlayers() do
				update(player)
			end
		end
	end)
end

return table.freeze(MedKitHealer)
