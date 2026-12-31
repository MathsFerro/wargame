--!strict
-- Sons do hit do martelo e da peça concluída, no local da obra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)

local CONFIG = ConstructionSiteConfig.Sounds

type Emitter = { attachment: Attachment, sound: Sound }
type EmitterPool = ObjectPoolModule.ObjectPool<Emitter>

local emitterPools: { [string]: EmitterPool } = {}
-- Avisa uma vez só: são muitos hits, e o Output encheria enquanto o áudio não existir
local missingSounds: { [string]: true } = {}

local function createEmitterPool(template: Sound): EmitterPool
	local pool: EmitterPool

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

local function findEmitterPool(name: string): EmitterPool?
	if emitterPools[name] or missingSounds[name] then
		return emitterPools[name]
	end

	local template = StudioSounds.find(name)
	if not template then
		missingSounds[name] = true
		return nil
	end

	local pool = createEmitterPool(template)
	emitterPools[name] = pool

	return pool
end

local function playAt(name: string, position: Vector3)
	local pool = findEmitterPool(name)
	if not pool then
		return
	end

	local emitter = pool:Acquire()
	emitter.attachment.WorldPosition = position
	emitter.sound:Play()
end

local SiteSounds = {}

function SiteSounds.playHit(position: Vector3)
	playAt(CONFIG.HitName, position)
end

function SiteSounds.playComplete(position: Vector3)
	playAt(CONFIG.CompleteName, position)
end

return table.freeze(SiteSounds)
