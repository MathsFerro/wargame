--!strict
-- Grupos de volume. Todo som novo entra em um deles: efeitos em SFX e músicas em Music.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

-- Nome que o Roblox dá ao som de morte que ele cria no personagem. O jogo não o usa
local DEATH_SOUND_NAME = "Died"

-- O que está sendo observado no personagem atual de cada jogador
type CharacterWatch = { character: RBXScriptConnection, root: RBXScriptConnection? }

local characterWatches: { [Player]: CharacterWatch } = {}

-- Sem o grupo no lugar, um local mantém os sons e o volume funcionando em vez de travar
-- quem requer este módulo
local function findGroup(name: string): SoundGroup
	local found = SoundService:WaitForChild(name, SettingsConfig.SoundGroupTimeout)
	if found and found:IsA("SoundGroup") then
		return found
	end

	warn(`[Settings] SoundService.{name} não encontrado; usando um grupo local`)
	local fallback = Instance.new("SoundGroup")
	fallback.Name = name
	fallback.Volume = 1
	fallback.Parent = SoundService

	return fallback
end

local names = SettingsConfig.SoundGroups
local music = findGroup(names.Music)
local sfx = findGroup(names.Sfx)

local groupsBySetting: { [string]: SoundGroup } = {
	MusicVolume = music,
	SfxVolume = sfx,
}

local SoundGroups = {}

function SoundGroups.assignSfx(sound: Sound)
	sound.SoundGroup = sfx
end

-- Ignora settings que não são de volume
function SoundGroups.applySetting(name: string, percent: SettingsConfig.Value)
	local group = groupsBySetting[name]
	if group and typeof(percent) == "number" then
		group.Volume = percent / 100
	end
end

local function assignIfSound(instance: Instance)
	if instance:IsA("Sound") then
		SoundGroups.assignSfx(instance)
		-- Mudo em vez de destruído: o script de sons do Roblox ainda o procura ao morrer
		if instance.Name == DEATH_SOUND_NAME then
			instance.Volume = 0
		end
	end
end

local function unwatchCharacter(player: Player)
	local watch = characterWatches[player]
	if not watch then
		return
	end

	characterWatches[player] = nil
	watch.character:Disconnect()
	if watch.root then
		watch.root:Disconnect()
	end
end

-- Passos, pulo, queda e morte são criados pelo Roblox dentro da raiz do personagem. Ela pode
-- demorar a chegar ou chegar de novo, como em um personagem distante com StreamingEnabled
local function watchCharacter(player: Player, character: Model)
	unwatchCharacter(player)

	local watch: CharacterWatch
	local function watchRoot(child: Instance)
		if child.Name ~= "HumanoidRootPart" then
			return
		end

		if watch.root then
			watch.root:Disconnect()
		end
		watch.root = child.ChildAdded:Connect(assignIfSound)
		for _, sound in child:GetChildren() do
			assignIfSound(sound)
		end
	end

	watch = { character = character.ChildAdded:Connect(watchRoot), root = nil }
	characterWatches[player] = watch
	for _, child in character:GetChildren() do
		watchRoot(child)
	end
end

local function watchPlayer(player: Player)
	player.CharacterAdded:Connect(function(character)
		watchCharacter(player, character)
	end)
	player.CharacterRemoving:Connect(function()
		unwatchCharacter(player)
	end)
	if player.Character then
		watchCharacter(player, player.Character)
	end
end

function SoundGroups.watchCharacterSounds()
	Players.PlayerAdded:Connect(watchPlayer)
	Players.PlayerRemoving:Connect(unwatchCharacter)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
end

return table.freeze(SoundGroups)
