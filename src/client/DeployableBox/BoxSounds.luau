--!strict
-- Sons das caixas solta e destruída, na posição dela.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DeployableBoxConfig = require(ReplicatedStorage.Shared.DeployableBoxConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)

local CONFIG = DeployableBoxConfig.Sounds

type Emitter = {
	attachment: Attachment,
	sound: Sound,
}

local emitterPools: { [string]: ObjectPoolModule.ObjectPool<Emitter> } = {}

local function createEmitterPool(template: Sound): ObjectPoolModule.ObjectPool<Emitter>
	local pool: ObjectPoolModule.ObjectPool<Emitter>

	local function createEmitter(): Emitter
		local sound = StudioSounds.clone(template)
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
		local template = StudioSounds.find(name)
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

return table.freeze(BoxSounds)
