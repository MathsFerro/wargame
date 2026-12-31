--!strict
-- Quanto cada jogador andou há pouco, pelas posições que o server viu. Ele vê o personagem atrasado,
-- então quem constrói andando já está à frente. Não usa a velocidade, que vem do client.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BlockPlacementConfig = require(ReplicatedStorage.Shared.BlockPlacementConfig)

type Sample = { time: number, position: Vector3 }
type Trail = { character: Model, samples: { Sample } }

local trails: { [Player]: Trail } = {}

local function findRoot(character: Model?): BasePart?
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil

	return if root and root:IsA("BasePart") then root else nil
end

local function record(player: Player, now: number)
	local character = player.Character
	local root = findRoot(character)
	if not character or not root then
		trails[player] = nil
		return
	end

	local trail = trails[player]
	-- Renascer não é ter andado
	if not trail or trail.character ~= character then
		trail = { character = character, samples = {} }
		trails[player] = trail
	end

	local samples = trail.samples
	table.insert(samples, { time = now, position = root.Position })
	-- A mais antiga que fica é a última que já cobre a janela toda
	while samples[2] and now - samples[2].time >= BlockPlacementConfig.LagWindow do
		table.remove(samples, 1)
	end
end

local MovementTrail = {}

function MovementTrail.init()
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		for _, player in Players:GetPlayers() do
			record(player, now)
		end
	end)
	Players.PlayerRemoving:Connect(function(player)
		trails[player] = nil
	end)
end

-- O deslocamento na janela, limitado, para um client que se teleporte não alcançar longe
function MovementTrail.getDrift(player: Player): Vector3
	local trail = trails[player]
	local root = findRoot(player.Character)
	if not trail or trail.character ~= player.Character or not root then
		return Vector3.zero
	end

	local drift = root.Position - trail.samples[1].position
	local limit = BlockPlacementConfig.MaxLagDrift

	return if drift.Magnitude > limit then drift.Unit * limit else drift
end

return table.freeze(MovementTrail)
