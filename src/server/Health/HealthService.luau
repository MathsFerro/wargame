--!strict
-- Regeneração de vida dos jogadores. A padrão do Roblox é substituída por um Script "Health"
-- vazio em StarterCharacterScripts (default.project.json).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HealthConfig = require(ReplicatedStorage.Shared.HealthConfig)

local REGENERATION = HealthConfig.Regeneration

-- O que só existe enquanto o personagem está vivo
type Life = {
	humanoid: Humanoid,
	health: number, -- a última vista, para distinguir dano de cura
	lastDamageTime: number?,
	isRegenerationSuspended: boolean,
	regenerationThread: thread?,
	connections: { RBXScriptConnection },
}

local lives: { [Player]: Life } = {}
local playerConnections: { [Player]: { RBXScriptConnection } } = {}

local HealthService = {}

local function stopRegeneration(life: Life)
	if life.regenerationThread then
		task.cancel(life.regenerationThread)
		life.regenerationThread = nil
	end
end

local function regenerate(life: Life)
	local humanoid = life.humanoid
	task.wait(REGENERATION.Delay)

	while humanoid.Health > 0 and humanoid.Health < humanoid.MaxHealth do
		if not life.isRegenerationSuspended then
			humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + REGENERATION.Amount)
		end
		task.wait(REGENERATION.Interval)
	end

	life.regenerationThread = nil
end

local function restartRegeneration(life: Life)
	life.lastDamageTime = os.clock()
	stopRegeneration(life)
	life.regenerationThread = task.spawn(regenerate, life)
end

-- Golpe barrado pelo ForceField não muda a vida, e por isso não reinicia a espera
local function onHealthChanged(life: Life, health: number)
	local isDamage = health < life.health
	life.health = health
	if isDamage then
		restartRegeneration(life)
	end
end

local function endLife(player: Player)
	local life = lives[player]
	if not life then
		return
	end

	lives[player] = nil
	stopRegeneration(life)
	for _, connection in life.connections do
		connection:Disconnect()
	end
end

local function startLife(player: Player, character: Model)
	endLife(player)

	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	-- O jogador pode ter saído ou renascido durante a espera
	if player.Character ~= character or humanoid.Health <= 0 then
		return
	end

	local life: Life = {
		humanoid = humanoid,
		health = humanoid.Health,
		isRegenerationSuspended = false,
		connections = {},
	}
	lives[player] = life

	table.insert(
		life.connections,
		humanoid.HealthChanged:Connect(function(health)
			onHealthChanged(life, health)
		end)
	)
	table.insert(
		life.connections,
		humanoid.Died:Connect(function()
			endLife(player)
		end)
	)
end

local function addPlayer(player: Player)
	if playerConnections[player] then
		return
	end

	playerConnections[player] = {
		player.CharacterAdded:Connect(function(character)
			startLife(player, character)
		end),
		-- Cobre o corpo removido sem morte, como em uma queda do mapa
		player.CharacterRemoving:Connect(function()
			endLife(player)
		end),
	}
	if player.Character then
		task.spawn(startLife, player, player.Character)
	end
end

local function removePlayer(player: Player)
	endLife(player)

	for _, connection in playerConnections[player] or {} do
		connection:Disconnect()
	end
	playerConnections[player] = nil
end

function HealthService.init()
	Players.PlayerAdded:Connect(addPlayer)
	Players.PlayerRemoving:Connect(removePlayer)

	for _, player in Players:GetPlayers() do
		addPlayer(player)
	end
end

-- Para o dano que não mexe na vida, como o absorvido pelo escudo
function HealthService.registerDamage(player: Player)
	local life = lives[player]
	if life then
		restartRegeneration(life)
	end
end

-- Em os.clock(). nil sem dano nesta vida
function HealthService.getLastDamageTime(player: Player): number?
	local life = lives[player]

	return if life then life.lastDamageTime else nil
end

-- Para outra cura tomar o lugar da natural sem somar. Acaba junto com a vida do personagem e
-- não reinicia a espera
function HealthService.setRegenerationSuspended(player: Player, isSuspended: boolean)
	local life = lives[player]
	if life then
		life.isRegenerationSuspended = isSuspended
	end
end

return table.freeze(HealthService)
