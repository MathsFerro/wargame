--!strict
-- Toca os sons de arma presos ao personagem: só quem está perto escuta, e o som o acompanha.
-- Os Sounds são criados no primeiro uso e reaproveitados até o personagem sair.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local SoundGroups = require(script.Parent.Parent.Settings.SoundGroups)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponSoundConfig = require(ReplicatedStorage.Shared.WeaponSoundConfig)

type Voices = { sounds: { Sound }, nextIndex: number }

type CharacterSounds = {
	attachment: Attachment,
	voices: { [string]: Voices }, -- pelo nome do Sound no Studio
}

local characters: { [Model]: CharacterSounds } = {}
local hitVoices: Voices? = nil
local missingTemplates: { [string]: boolean } = {}

local WeaponSounds = {}

-- Sem folderName, o Sound fica direto em Sounds
local function findTemplate(folderName: string?, soundName: string): Sound?
	local sounds = ReplicatedStorage:FindFirstChild("Sounds")
	local folder = if folderName then sounds and sounds:FindFirstChild(folderName) else sounds
	local template = folder and folder:FindFirstChild(soundName)
	if template and template:IsA("Sound") then
		return template
	end

	if not missingTemplates[soundName] then
		missingTemplates[soundName] = true
		local path = if folderName then `{folderName}.{soundName}` else soundName
		warn(`ReplicatedStorage.Sounds.{path} não encontrado`)
	end

	return nil
end

-- nil se o personagem ainda não chegou a este client
local function findCharacterSounds(character: Model): CharacterSounds?
	local existing = characters[character]
	if existing and existing.attachment.Parent then
		return existing
	end

	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return nil
	end

	local attachment = Instance.new("Attachment")
	attachment.Name = "WeaponSounds"
	attachment.Parent = root

	local characterSounds: CharacterSounds = { attachment = attachment, voices = {} }
	characters[character] = characterSounds

	return characterSounds
end

local function createVoices(
	template: Sound,
	settings: WeaponSoundConfig.Settings,
	attachment: Attachment
): Voices
	local sounds = {}
	for _ = 1, settings.Voices do
		local sound = template:Clone()
		sound.Looped = false
		sound.RollOffMode = Enum.RollOffMode.Linear
		sound.RollOffMinDistance = settings.MinDistance
		sound.RollOffMaxDistance = settings.MaxDistance
		sound.Parent = attachment
		SoundGroups.assignSfx(sound)
		table.insert(sounds, sound)
	end

	return { sounds = sounds, nextIndex = 1 }
end

local function playNextVoice(voices: Voices)
	voices.sounds[voices.nextIndex]:Play()
	voices.nextIndex = voices.nextIndex % #voices.sounds + 1
end

local function playSound(
	character: Model,
	folderName: string?,
	soundName: string,
	kind: WeaponSoundConfig.Kind
)
	local characterSounds = findCharacterSounds(character)
	if not characterSounds then
		return
	end

	local voices = characterSounds.voices[soundName]
	if not voices then
		local template = findTemplate(folderName, soundName)
		if not template then
			return
		end

		local settings = WeaponSoundConfig.Kinds[kind]
		voices = createVoices(template, settings, characterSounds.attachment)
		characterSounds.voices[soundName] = voices
	end

	playNextVoice(voices)
end

-- Arma sem SoundName no catálogo é silenciosa
function WeaponSounds.play(character: Model, weaponId: string, kind: WeaponSoundConfig.Kind)
	local weapon = WeaponConfig.Weapons[weaponId]
	local folderName = if weapon then weapon.SoundName else nil
	if not folderName then
		return
	end

	playSound(character, folderName, folderName .. kind, kind)
end

function WeaponSounds.playSwing(character: Model)
	playSound(character, nil, WeaponSoundConfig.SwingSoundName, "Swing")
end

-- Sem posição: o Sound fica no SoundService e só este client escuta
local function createHitVoices(template: Sound): Voices
	local sounds = {}
	for _ = 1, WeaponSoundConfig.HitSoundVoices do
		local sound = template:Clone()
		sound.Looped = false
		SoundGroups.assignSfx(sound)
		sound.Parent = SoundService
		table.insert(sounds, sound)
	end

	return { sounds = sounds, nextIndex = 1 }
end

-- Confirmação de acerto para quem atirou
function WeaponSounds.playHit()
	local voices = hitVoices
	if not voices then
		local template = findTemplate(nil, WeaponSoundConfig.HitSoundName)
		if not template then
			return
		end

		voices = createHitVoices(template)
		hitVoices = voices
	end

	playNextVoice(voices)
end

-- Interrompe a recarga de qualquer arma do personagem
function WeaponSounds.stopReload(character: Model)
	local characterSounds = characters[character]
	if not characterSounds then
		return
	end

	for soundName, voices in characterSounds.voices do
		if string.match(soundName, "Reload$") then
			for _, sound in voices.sounds do
				sound:Stop()
			end
		end
	end
end

function WeaponSounds.release(character: Model)
	local characterSounds = characters[character]
	if not characterSounds then
		return
	end

	characters[character] = nil
	characterSounds.attachment:Destroy()
end

return table.freeze(WeaponSounds)
