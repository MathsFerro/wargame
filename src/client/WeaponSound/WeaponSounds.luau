--!strict
-- Toca os sons de arma presos ao personagem: só quem está perto escuta, e o som o acompanha.
-- Os Sounds são criados no primeiro uso e reaproveitados até o personagem sair.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local SoundGroups = require(script.Parent.Parent.Settings.SoundGroups)
local WeaponConfig = require(ReplicatedStorage.Shared.WeaponConfig)
local WeaponSoundConfig = require(ReplicatedStorage.Shared.WeaponSoundConfig)

type Voices = {
	sounds: { Sound },
	nextIndex: number,
	kind: WeaponSoundConfig.Kind?, -- nil nos sons sem posição
}

type CharacterSounds = {
	attachment: Attachment,
	voices: { [string]: Voices }, -- pelo nome do Sound no Studio
	shootStopThreads: { [string]: thread }, -- corte do tiro pendente, pelo nome do Sound
}

-- O que decide o som de um acerto confirmado pelo server
export type HitOutcome = {
	IsHeadshot: boolean,
	IsElimination: boolean,
	IsShielded: boolean, -- o alvo ainda tem escudo depois do golpe
	HasBrokenShield: boolean,
}

local characters: { [Model]: CharacterSounds } = {}
local flatVoices: { [string]: Voices } = {} -- sons sem posição, pelo nome
local missingTemplates: { [string]: boolean } = {}

local WeaponSounds = {}

local function speedUpReload(voices: Voices, weapon: WeaponConfig.Weapon)
	local soundLength = weapon.ReloadSoundLength
	if not soundLength then
		return
	end

	for _, sound in voices.sounds do
		sound.PlaybackSpeed *= soundLength / weapon.ReloadDuration
	end
end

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

	local characterSounds: CharacterSounds =
		{ attachment = attachment, voices = {}, shootStopThreads = {} }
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

-- Os valores do tipo de som, com o alcance próprio do tiro de uma arma silenciosa
local function findSettings(
	kind: WeaponSoundConfig.Kind,
	weapon: WeaponConfig.Weapon?
): WeaponSoundConfig.Settings
	local settings = WeaponSoundConfig.Kinds[kind]
	local maxDistance = if weapon then weapon.ShootSoundMaxDistance else nil
	if kind ~= "Shoot" or not maxDistance then
		return settings
	end

	return {
		MinDistance = settings.MinDistance,
		MaxDistance = maxDistance,
		Voices = settings.Voices,
	}
end

local function playNextVoice(voices: Voices)
	voices.sounds[voices.nextIndex]:Play()
	voices.nextIndex = voices.nextIndex % #voices.sounds + 1
end

local function stopVoices(voices: Voices)
	for _, sound in voices.sounds do
		sound:Stop()
	end
end

-- Cada tiro adia o corte: o som só para quando os tiros param, sejam os próprios ou os de outros
local function scheduleShootStop(
	characterSounds: CharacterSounds,
	soundName: string,
	voices: Voices,
	delay: number
)
	local threads = characterSounds.shootStopThreads
	if threads[soundName] then
		task.cancel(threads[soundName])
	end

	threads[soundName] = task.delay(delay, function()
		threads[soundName] = nil
		stopVoices(voices)
	end)
end

local function playSound(
	character: Model,
	folderName: string?,
	soundName: string,
	kind: WeaponSoundConfig.Kind,
	weapon: WeaponConfig.Weapon?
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

		local settings = findSettings(kind, weapon)
		voices = createVoices(template, settings, characterSounds.attachment)
		voices.kind = kind
		characterSounds.voices[soundName] = voices

		if weapon and kind == "Reload" then
			speedUpReload(voices, weapon)
		end
	end

	playNextVoice(voices)
	if weapon and kind == "Shoot" and weapon.ShootSoundStopDelay then
		scheduleShootStop(characterSounds, soundName, voices, weapon.ShootSoundStopDelay)
	end
end

-- Arma sem SoundName no catálogo é silenciosa
function WeaponSounds.play(character: Model, weaponId: string, kind: WeaponSoundConfig.Kind)
	local weapon = WeaponConfig.Weapons[weaponId]
	if not weapon or not weapon.SoundName then
		return
	end

	playSound(character, weapon.SoundName, weapon.SoundName .. kind, kind, weapon)
end

-- O começo do giro corta o fim do anterior, e o contrário
function WeaponSounds.playSpin(character: Model, weaponId: string, isStarting: boolean)
	local weapon = WeaponConfig.Weapons[weaponId]
	if not weapon or not weapon.SoundName or not weapon.Spin then
		return
	end

	local soundName = if isStarting then weapon.Spin.UpSoundName else weapon.Spin.DownSoundName
	WeaponSounds.stopSpin(character)
	playSound(character, weapon.SoundName, soundName, "Spin", weapon)
end

function WeaponSounds.playSwing(character: Model)
	playSound(character, nil, WeaponSoundConfig.SwingSoundName, "Swing")
end

-- Sem posição: o Sound fica no SoundService e só este client escuta
local function createFlatVoices(template: Sound): Voices
	local sounds = {}
	for _ = 1, WeaponSoundConfig.FlatSoundVoices do
		local sound = template:Clone()
		sound.Looped = false
		SoundGroups.assignSfx(sound)
		sound.Parent = SoundService
		table.insert(sounds, sound)
	end

	return { sounds = sounds, nextIndex = 1 }
end

local function playFlat(soundName: string)
	local voices = flatVoices[soundName]
	if not voices then
		local template = findTemplate(nil, soundName)
		if not template then
			return
		end

		voices = createFlatVoices(template)
		flatVoices[soundName] = voices
	end

	playNextVoice(voices)
end

-- Um só som por acerto: a eliminação vence a quebra do escudo, que vence o acerto no escudo,
-- que vence a cabeça, que vence o corpo
local function findHitSoundName(hit: HitOutcome): string
	if hit.IsElimination then
		return WeaponSoundConfig.EliminationSoundName
	end
	if hit.HasBrokenShield then
		return WeaponSoundConfig.ShieldBrokenSoundName
	end
	if hit.IsShielded then
		return WeaponSoundConfig.ShieldHitSoundName
	end

	return if hit.IsHeadshot
		then WeaponSoundConfig.HeadshotSoundName
		else WeaponSoundConfig.HitSoundName
end

-- Confirmação de acerto para quem atacou. shotAt, em os.clock(), é o disparo mais recente: se a
-- resposta do server já chegou depois do atraso, o som toca na hora
function WeaponSounds.playHit(shotAt: number, hit: HitOutcome)
	local soundName = findHitSoundName(hit)
	local remaining = shotAt + WeaponSoundConfig.HitSoundDelay - os.clock()
	if remaining <= 0 then
		playFlat(soundName)
		return
	end

	task.delay(remaining, playFlat, soundName)
end

function WeaponSounds.playDamageTaken()
	playFlat(WeaponSoundConfig.DamageSoundName)
end

-- Para os sons de um tipo, de qualquer arma do personagem
local function stopKind(character: Model, kind: WeaponSoundConfig.Kind)
	local characterSounds = characters[character]
	if not characterSounds then
		return
	end

	for _, voices in characterSounds.voices do
		if voices.kind == kind then
			stopVoices(voices)
		end
	end
end

function WeaponSounds.stopReload(character: Model)
	stopKind(character, "Reload")
end

function WeaponSounds.stopSpin(character: Model)
	stopKind(character, "Spin")
end

function WeaponSounds.release(character: Model)
	local characterSounds = characters[character]
	if not characterSounds then
		return
	end

	characters[character] = nil
	for _, thread in characterSounds.shootStopThreads do
		task.cancel(thread)
	end
	characterSounds.attachment:Destroy()
end

return table.freeze(WeaponSounds)
