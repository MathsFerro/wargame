--!strict
-- Sons das caixas: os da caixa solta e destruída, na posição dela, e os pessoais (cura e escudo),
-- só para quem recebe.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local SoundGroups = require(script.Parent.Parent.Settings.SoundGroups)

local CONFIG = DeployableBoxConfig.Sounds

type Emitter = {
	attachment: Attachment,
	sound: Sound,
}

local emitterPools: { [string]: ObjectPoolModule.ObjectPool<Emitter> } = {}
local personalSounds: { [string]: Sound } = {}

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

local BoxSounds = {}

function BoxSounds.playDeploy(position: Vector3)
	playAt(CONFIG.DeployName, position)
end

function BoxSounds.playDestroy(position: Vector3)
	playAt(CONFIG.DestroyName, position)
end

local function findPersonalSound(name: string): Sound?
	if personalSounds[name] then
		return personalSounds[name]
	end

	local template = findTemplate(name)
	if not template then
		return nil
	end

	local sound = cloneSound(template)
	sound.Parent = SoundService
	personalSounds[name] = sound

	return sound
end

-- Recomeça a cada vez, mesmo que ainda esteja tocando, sem se sobrepor: o áudio pode durar mais
-- que o intervalo entre curas ou entre usos
function BoxSounds.playPersonal(name: string)
	local sound = findPersonalSound(name)
	if sound then
		sound:Play()
	end
end

return table.freeze(BoxSounds)
