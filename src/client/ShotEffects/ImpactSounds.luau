--!strict
-- Som no ponto atingido, com um pool de vozes com teto: a mais antiga é reaproveitada.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local ShotEffectConfig = require(ReplicatedStorage.Shared.ShotEffectConfig)
local SoundGroups = require(script.Parent.Parent.Settings.SoundGroups)

local settings = ShotEffectConfig.ImpactSound

type Voice = {
	attachment: Attachment,
	sounds: { [string]: Sound }, -- um clone por template
}

local pool: ObjectPoolModule.ObjectPool<Voice>? = nil
local activeVoices: { Voice } = {} -- da mais antiga para a mais nova
local lastPlayTime = 0
local missingTemplates: { [string]: boolean } = {}

-- Os sons são montados no Studio e não vêm do Rojo
local function findTemplate(soundName: string): Sound?
	local sounds = ReplicatedStorage:FindFirstChild("Sounds")
	local folder = sounds and sounds:FindFirstChild(settings.FolderName)
	local template = folder and folder:FindFirstChild(soundName)
	if template and template:IsA("Sound") then
		return template
	end

	if not missingTemplates[soundName] then
		missingTemplates[soundName] = true
		warn(`ReplicatedStorage.Sounds.{settings.FolderName}.{soundName} não encontrado`)
	end

	return nil
end

local function createSound(template: Sound, attachment: Attachment): Sound
	local sound = template:Clone()
	sound.Looped = false
	sound.RollOffMode = Enum.RollOffMode.Linear
	sound.RollOffMinDistance = settings.MinDistance
	sound.RollOffMaxDistance = settings.MaxDistance
	sound.Parent = attachment
	SoundGroups.assignSfx(sound)

	return sound
end

-- nil enquanto o template faltar
local function findVoiceSound(voice: Voice, soundName: string): Sound?
	local existing = voice.sounds[soundName]
	if existing then
		return existing
	end

	local template = findTemplate(soundName)
	if not template then
		return nil
	end

	local sound = createSound(template, voice.attachment)
	voice.sounds[soundName] = sound

	return sound
end

-- O Terrain serve de base para sons em um ponto do mundo, sem criar Parts
local function createVoice(): Voice
	local attachment = Instance.new("Attachment")
	attachment.Name = "ImpactSound"
	attachment.Parent = workspace.Terrain

	local voice: Voice = { attachment = attachment, sounds = {} }
	for _, style in ShotEffectConfig.Impact.Styles do
		findVoiceSound(voice, style.SoundName)
	end

	return voice
end

local function stopVoice(voice: Voice)
	for _, sound in voice.sounds do
		sound:Stop()
	end
end

-- Espera o jogo carregar para não acusar um som que só não chegou ainda
local function createPool()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	pool = ObjectPoolModule.new({
		Create = createVoice,
		OnAcquire = function(_voice: Voice) end,
		OnRelease = stopVoice,
		InitialSize = settings.Voices,
	})
end

task.spawn(createPool)

local function takeVoice(voicePool: ObjectPoolModule.ObjectPool<Voice>): Voice
	if #activeVoices >= settings.Voices then
		voicePool:Release(table.remove(activeVoices, 1) :: Voice)
	end

	local voice = voicePool:Acquire()
	table.insert(activeVoices, voice)

	return voice
end

local ImpactSounds = {}

function ImpactSounds.play(position: Vector3, soundName: string)
	local camera = workspace.CurrentCamera
	-- Fora do alcance não se ouve, e não pode cortar o som de um impacto próximo
	if not camera or (camera.CFrame.Position - position).Magnitude > settings.MaxDistance then
		return
	end

	local now = os.clock()
	-- Sem template não há o que tocar, e a voz de outro impacto não é cortada
	if not pool or now - lastPlayTime < settings.MinInterval or not findTemplate(soundName) then
		return
	end

	local voice = takeVoice(pool)
	local sound = findVoiceSound(voice, soundName)
	if not sound then
		return
	end

	lastPlayTime = now
	voice.attachment.WorldPosition = position
	sound:Play()
end

return table.freeze(ImpactSounds)
