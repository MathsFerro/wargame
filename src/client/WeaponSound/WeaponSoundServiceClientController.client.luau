--!strict
-- Entrada dos sons de arma: o saque é percebido pela Tool que aparece no personagem,
-- e o server avisa o tiro dos outros jogadores e o início das recargas.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WeaponSounds = require(script.Parent.WeaponSounds)

local events = ReplicatedStorage:WaitForChild("Events")
local weaponSound = events:WaitForChild("WeaponSound") :: RemoteEvent

local characterConnections: { [Model]: { RBXScriptConnection } } = {}

local function playEquip(character: Model, child: Instance)
	if child:IsA("Tool") then
		WeaponSounds.play(character, child.Name, "Equip")
	end
end

local function stopReloadOnDeath(character: Model, connections: { RBXScriptConnection })
	local humanoid = character:WaitForChild("Humanoid", math.huge) :: Humanoid
	-- O personagem pode ter saído durante a espera
	if characterConnections[character] ~= connections then
		return
	end

	table.insert(
		connections,
		humanoid.Died:Connect(function()
			WeaponSounds.stopReload(character)
		end)
	)
end

local function watchCharacter(character: Model)
	local connections = {
		character.ChildAdded:Connect(function(child)
			playEquip(character, child)
		end),
		-- Guardar a arma cancela a recarga
		character.ChildRemoved:Connect(function(child)
			if child:IsA("Tool") then
				WeaponSounds.stopReload(character)
			end
		end),
	}
	characterConnections[character] = connections
	task.spawn(stopReloadOnDeath, character, connections)
end

local function unwatchCharacter(character: Model)
	local connections = characterConnections[character]
	if not connections then
		return
	end

	characterConnections[character] = nil
	for _, connection in connections do
		connection:Disconnect()
	end
	WeaponSounds.release(character)
end

local function watchPlayer(player: Player)
	player.CharacterAdded:Connect(function(character)
		watchCharacter(character)

		-- A Tool pode chegar junto do personagem, sem disparar o ChildAdded
		local tool = character:FindFirstChildWhichIsA("Tool")
		if tool then
			playEquip(character, tool)
		end
	end)
	player.CharacterRemoving:Connect(unwatchCharacter)

	-- Quem já estava em jogo não toca o saque de novo
	if player.Character then
		watchCharacter(player.Character)
	end
end

local function unwatchPlayer(player: Player)
	if player.Character then
		unwatchCharacter(player.Character)
	end
end

weaponSound.OnClientEvent:Connect(
	function(character: Model?, weaponId: string, kind: "Shoot" | "Reload" | "StopReload" | "Swing")
		if not character then
			return
		end

		if kind == "StopReload" then
			WeaponSounds.stopReload(character)
			return
		end

		if kind == "Swing" then
			WeaponSounds.playSwing(character)
			return
		end

		WeaponSounds.play(character, weaponId, kind)
	end
)

Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(unwatchPlayer)
for _, player in Players:GetPlayers() do
	watchPlayer(player)
end
