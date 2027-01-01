--!strict
-- Cura quem está na área de uma caixa do próprio time, jogador ou bot.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharacterModule = require(script.Parent.Parent.Modules.CharacterModule)
local HealthService = require(script.Parent.Parent.Health.HealthService)
local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)
local MedKitService = require(script.Parent.MedKitService)
local ParticipantModule = require(ReplicatedStorage.Shared.Modules.ParticipantModule)
local ProgressionService = require(script.Parent.Parent.Progression.ProgressionService)

local HEAL = MedKitConfig.Heal

type Participant = ParticipantModule.Participant

export type HealObserver = (player: Player) -> ()

-- Sobrevive à saída e volta à área, para entrar e sair não curar mais rápido
local nextHealTimes: { [Participant]: number } = {}
local healObserver: HealObserver? = nil

local MedKitHealer = {}

-- O Humanoid de quem está vivo dentro de uma área do próprio time, e o dono da caixa
local function findPatient(participant: Participant): (Humanoid?, Player?)
	local character = CharacterModule.findAlive(participant)
	local team = ParticipantModule.getTeam(participant)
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

-- Um bot não vê a cura, e curá-lo não dá XP ao dono
local function reportHeal(participant: Participant, owner: Player?)
	if not participant:IsA("Player") then
		return
	end

	if healObserver then
		healObserver(participant)
	end
	if owner then
		ProgressionService.rewardSupport(owner, participant, "Heal")
	end
end

local function update(participant: Participant)
	local humanoid, owner = findPatient(participant)
	-- A cura da caixa substitui a natural, sem somar
	HealthService.setRegenerationSuspended(participant, humanoid ~= nil)
	if not humanoid or humanoid.Health >= humanoid.MaxHealth then
		return
	end

	local now = os.clock()
	local lastDamageTime = HealthService.getLastDamageTime(participant)
	if lastDamageTime and now - lastDamageTime < HEAL.DamagePause then
		return
	end

	local nextHealTime = nextHealTimes[participant] or now
	if now < nextHealTime then
		return
	end

	-- Somar ao horário previsto impede que o intervalo da conferência atrase a cura
	nextHealTimes[participant] = math.max(nextHealTime, now - HEAL.CheckInterval) + HEAL.Interval
	humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + HEAL.Amount)
	reportHeal(participant, owner)
end

-- Avisa cada cura que de fato devolveu vida a um jogador
function MedKitHealer.observeHeal(observer: HealObserver)
	healObserver = observer
end

-- Chamar quando o bot deixa a vaga
function MedKitHealer.forgetBot(bot: Participant)
	nextHealTimes[bot] = nil
end

function MedKitHealer.init()
	Players.PlayerRemoving:Connect(function(player)
		nextHealTimes[player] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(HEAL.CheckInterval)
			for _, participant in ParticipantModule.findAll() do
				update(participant)
			end
		end
	end)
end

return table.freeze(MedKitHealer)
