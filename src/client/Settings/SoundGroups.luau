--!strict
-- Grupos de volume. Todo som novo entra em um deles: efeitos em SFX e músicas em Music.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local SettingsConfig = require(ReplicatedStorage.Shared.SettingsConfig)

local names = SettingsConfig.SoundGroups
local music = SoundService:WaitForChild(names.Music) :: SoundGroup
local sfx = SoundService:WaitForChild(names.Sfx) :: SoundGroup

local groupsBySetting: { [string]: SoundGroup } = {
	MusicVolume = music,
	SfxVolume = sfx,
}

local SoundGroups = {}

function SoundGroups.assignSfx(sound: Sound)
	sound.SoundGroup = sfx
end

-- Ignora settings que não são de volume
function SoundGroups.applySetting(name: string, percent: number)
	local group = groupsBySetting[name]
	if group then
		group.Volume = percent / 100
	end
end

local function assignIfSound(instance: Instance)
	if instance:IsA("Sound") then
		SoundGroups.assignSfx(instance)
	end
end

-- Passos, pulo, queda e morte são criados pelo Roblox dentro da raiz do personagem
local function watchCharacter(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", math.huge)
	if not root then
		return
	end

	root.ChildAdded:Connect(assignIfSound)
	for _, child in root:GetChildren() do
		assignIfSound(child)
	end
end

local function watchPlayer(player: Player)
	player.CharacterAdded:Connect(watchCharacter)
	if player.Character then
		task.spawn(watchCharacter, player.Character)
	end
end

function SoundGroups.watchCharacterSounds()
	Players.PlayerAdded:Connect(watchPlayer)
	for _, player in Players:GetPlayers() do
		watchPlayer(player)
	end
end

return table.freeze(SoundGroups)
