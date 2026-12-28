--!strict
-- Sons de ReplicatedStorage.Sounds, comuns às features: busca, cópia no grupo SFX e os pessoais,
-- sem posição e ouvidos só por quem recebe.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local SoundGroups = require(script.Parent.Parent.Settings.SoundGroups)

local personalSounds: { [string]: Sound } = {}

local StudioSounds = {}

-- Os sons são montados no Studio e não vêm do Rojo
function StudioSounds.find(name: string): Sound?
	local sounds = ReplicatedStorage:FindFirstChild("Sounds")
	local template = sounds and sounds:FindFirstChild(name)
	if not template or not template:IsA("Sound") then
		warn(`Sound não encontrado: ReplicatedStorage.Sounds.{name}`)
		return nil
	end

	return template
end

function StudioSounds.clone(template: Sound): Sound
	local sound = template:Clone()
	sound.Looped = false
	SoundGroups.assignSfx(sound)

	return sound
end

local function findPersonalSound(name: string): Sound?
	if personalSounds[name] then
		return personalSounds[name]
	end

	local template = StudioSounds.find(name)
	if not template then
		return nil
	end

	local sound = StudioSounds.clone(template)
	sound.Parent = SoundService
	personalSounds[name] = sound

	return sound
end

-- Recomeça a cada vez, mesmo que ainda esteja tocando, sem se sobrepor: o áudio pode durar mais
-- que o intervalo entre um toque e outro
function StudioSounds.playPersonal(name: string)
	local sound = findPersonalSound(name)
	if sound then
		sound:Play()
	end
end

return table.freeze(StudioSounds)
