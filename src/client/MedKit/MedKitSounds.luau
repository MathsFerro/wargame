--!strict
-- Sons da caixa médica: os da caixa solta e destruída, na posição dela, e o da cura, só para quem
-- a recebe.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local MedKitConfig = require(ReplicatedStorage.Shared.MedKitConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local SoundGroups = require(script.Parent.Parent.Settings.SoundGroups)

local CONFIG = MedKitConfig.Sounds

type Emitter = {
	attachment: Attachment,
	sound: Sound,
}

local emitterPools: { [string]: ObjectPoolModule.ObjectPool<Emitter> } = {}
local healSound: Sound? = nil

-- Os sons são montados no Studio e não vêm do Rojo
local function findTemplate(name: string): Sound?
	local sounds = ReplicatedStorage:FindFirstChild("Sounds")
	local template = sounds and sounds:FindFirstChild(name)
	if not template or not template:IsA("Sound") then
		warn(`Sound não encontrado: ReplicatedStorage.Sounds.{name}`)
		return nil
	end

	return template
end

local function cloneSound(template: Sound): Sound
	local sound = template:Clone()
	sound.Looped = false
	SoundGroups.assignSfx(sound)

	return sound
end

local function createEmitterPool(template: Sound): ObjectPoolModule.ObjectPool<Emitter>
	local pool: ObjectPoolModule.ObjectPool<Emitter>

	local function createEmitter(): Emitter
		local sound = cloneSound(template)
		sound.RollOffMode = Enum.RollOffMode.Linear
		sound.RollOffMinDistance = CONFIG.MinDistance
		sound.RollOffMaxDistance = CONFIG.MaxDistance

		local emitter: Emitter = { attachment = Instance.new("Attachment"), sound = sound }
		sound.Parent = emitter.attachment
		sound.Ended:Connect(function()
			pool:Release(emitter)
		end)

		return emitter
	end

	pool = ObjectPoolModule.new({
		Create = createEmitter,
		OnAcquire = function(emitter: Emitter)
			-- O Terrain serve de base para sons em um ponto do mundo, sem criar Parts
			emitter.attachment.Parent = workspace.Terrain
		end,
		OnRelease = function(emitter: Emitter)
			emitter.attachment.Parent = nil
		end,
	})

	return pool
end

local function playAt(name: string, position: Vector3)
	local pool = emitterPools[name]
	if not pool then
		local template = findTemplate(name)
		if not template then
			return
		end

		pool = createEmitterPool(template)
		emitterPools[name] = pool
	end

	local emitter = pool:Acquire()
	emitter.attachment.WorldPosition = position
	emitter.sound:Play()
end

local MedKitSounds = {}

function MedKitSounds.playDeploy(position: Vector3)
	playAt(CONFIG.DeployName, position)
end

function MedKitSounds.playDestroy(position: Vector3)
	playAt(CONFIG.DestroyName, position)
end

local function findHealSound(): Sound?
	if healSound then
		return healSound
	end

	local template = findTemplate(CONFIG.HealName)
	if not template then
		return nil
	end

	local sound = cloneSound(template)
	sound.Parent = SoundService
	healSound = sound

	return sound
end

-- Recomeça a cada cura, mesmo que ainda esteja tocando: o áudio dura mais que o intervalo entre
-- curas, e esperar o fim o tiraria do ritmo delas
function MedKitSounds.playHeal()
	local sound = findHealSound()
	if sound then
		sound:Play()
	end
end

return table.freeze(MedKitSounds)
