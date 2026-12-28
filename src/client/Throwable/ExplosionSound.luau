--!strict
-- Som da explosão no ponto dela. Poucas vozes reaproveitadas em rodízio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SoundGroups = require(script.Parent.Parent.Settings.SoundGroups)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)

local CONFIG = ThrowableConfig.Sound

type Voice = { attachment: Attachment, sound: Sound }

local voices: { Voice } = {}
local nextIndex = 1
local hasWarned = false

-- O som é montado no Studio e não vem do Rojo
local function findTemplate(): Sound?
	local sounds = ReplicatedStorage:FindFirstChild("Sounds")
	local template = sounds and sounds:FindFirstChild(CONFIG.Name)
	if template and template:IsA("Sound") then
		return template
	end

	if not hasWarned then
		hasWarned = true
		warn(`Sound não encontrado: ReplicatedStorage.Sounds.{CONFIG.Name}`)
	end

	return nil
end

local function createVoice(template: Sound): Voice
	local sound = template:Clone()
	sound.Looped = false
	sound.RollOffMode = Enum.RollOffMode.Linear
	sound.RollOffMinDistance = CONFIG.MinDistance
	sound.RollOffMaxDistance = CONFIG.MaxDistance
	SoundGroups.assignSfx(sound)

	-- O Terrain serve de base para sons em um ponto do mundo, sem criar Parts
	local attachment = Instance.new("Attachment")
	sound.Parent = attachment
	attachment.Parent = workspace.Terrain

	return { attachment = attachment, sound = sound }
end

local ExplosionSound = {}

function ExplosionSound.play(position: Vector3)
	local voice = voices[nextIndex]
	if not voice then
		local template = findTemplate()
		if not template then
			return
		end

		voice = createVoice(template)
		voices[nextIndex] = voice
	end

	nextIndex = nextIndex % CONFIG.Voices + 1
	voice.attachment.WorldPosition = position
	voice.sound:Play()
end

return table.freeze(ExplosionSound)
