--!strict
-- Som do arremesso, de onde o arremessável sai. Poucas vozes reaproveitadas em rodízio.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)
local ThrowableConfig = require(ReplicatedStorage.Shared.ThrowableConfig)

local CONFIG = ThrowableConfig.ThrowSound

type Voice = { attachment: Attachment, sound: Sound }

local voices: { Voice } = {}
local nextIndex = 1
-- Avisa uma vez só, e não a cada arremesso
local isMissing = false

local function createVoice(template: Sound): Voice
	local sound = StudioSounds.clone(template)
	sound.RollOffMode = Enum.RollOffMode.Linear
	sound.RollOffMinDistance = CONFIG.MinDistance
	sound.RollOffMaxDistance = CONFIG.MaxDistance

	-- O Terrain serve de base para sons em um ponto do mundo, sem criar Parts
	local attachment = Instance.new("Attachment")
	sound.Parent = attachment
	attachment.Parent = workspace.Terrain

	return { attachment = attachment, sound = sound }
end

local function findVoice(): Voice?
	local voice = voices[nextIndex]
	if voice or isMissing then
		return voice
	end

	local template = StudioSounds.find(CONFIG.Name)
	if not template then
		isMissing = true
		return nil
	end

	voice = createVoice(template)
	voices[nextIndex] = voice

	return voice
end

local function isTooFar(position: Vector3): boolean
	local camera = workspace.CurrentCamera

	return camera ~= nil and (camera.CFrame.Position - position).Magnitude > CONFIG.MaxDistance
end

local ThrowSound = {}

function ThrowSound.play(position: Vector3)
	if isTooFar(position) then
		return
	end

	local voice = findVoice()
	if not voice then
		return
	end

	nextIndex = nextIndex % CONFIG.Voices + 1
	voice.attachment.WorldPosition = position
	voice.sound:Play()
end

return table.freeze(ThrowSound)
