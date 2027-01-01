--!strict
-- Entrada dos sons de arma: o saque é percebido pela Tool que aparece no personagem,
-- e o server avisa o tiro dos outros jogadores e o início das recargas. O giro dos canos, com o
-- som dele, vem do atributo do personagem e, no jogador local, do próprio pedido, sem esperar o server.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BarrelSpinEffects = require(script.Parent.Parent.Weapon.BarrelSpinEffects)
local BotConfig = require(ReplicatedStorage.Shared.BotConfig)
local LocalDeath = require(script.Parent.Parent.Team.LocalDeath)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponSounds = require(script.Parent.WeaponSounds)
local WeaponSpin = require(script.Parent.Parent.Weapon.WeaponSpin)

local events = ReplicatedStorage:WaitForChild("Events")
local weaponSound = events:WaitForChild("WeaponSound") :: RemoteEvent

local localPlayer = Players.LocalPlayer
local characterConnections: { [Model]: { RBXScriptConnection } } = {}

local function playEquip(character: Model, child: Instance)
	if child:IsA("Tool") then
		WeaponSounds.play(character, child.Name, "Equip")
	end
end

local function stopOnDeath(character: Model, connections: { RBXScriptConnection })
	local humanoid = character:WaitForChild("Humanoid", math.huge) :: Humanoid
	-- O personagem pode ter saído durante a espera
	if characterConnections[character] ~= connections then
		return
	end

	table.insert(
		connections,
		humanoid.Died:Connect(function()
			WeaponSounds.stopReload(character)
			BarrelSpinEffects.stop(character)
		end)
	)
end

local function updateSpin(character: Model)
	if character ~= localPlayer.Character then
		local isOn = character:GetAttribute(WeaponConfig.SpinningAttribute) == true
		BarrelSpinEffects.setSpinning(character, isOn)
	end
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
		character:GetAttributeChangedSignal(WeaponConfig.SpinningAttribute):Connect(function()
			updateSpin(character)
		end),
	}
	characterConnections[character] = connections
	task.spawn(stopOnDeath, character, connections)
	-- Quem entra no meio da partida encontra canos já girando
	updateSpin(character)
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
	BarrelSpinEffects.stop(character)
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

-- Só para os sons de um bot pararem com a morte e serem soltos com o corpo. Ele nasce com a arma na
-- mão, sem som de saque
local function watchBotCharacter(instance: Instance)
	local character = instance :: Model
	local connections: { RBXScriptConnection } = {}
	characterConnections[character] = connections
	task.spawn(stopOnDeath, character, connections)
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

WeaponSpin.onChanged(function()
	local character = localPlayer.Character
	if character then
		BarrelSpinEffects.setSpinning(character, WeaponSpin.isOn())
	end
end)

-- A queda do mapa não dispara o Humanoid.Died aqui
LocalDeath.observe(function()
	local character = localPlayer.Character
	if character then
		BarrelSpinEffects.stop(character)
	end
end)

CollectionService:GetInstanceAddedSignal(BotConfig.CharacterTag):Connect(watchBotCharacter)
CollectionService:GetInstanceRemovedSignal(BotConfig.CharacterTag):Connect(function(instance)
	unwatchCharacter(instance :: Model)
end)
for _, character in CollectionService:GetTagged(BotConfig.CharacterTag) do
	watchBotCharacter(character)
end

Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(unwatchPlayer)
for _, player in Players:GetPlayers() do
	watchPlayer(player)
end
