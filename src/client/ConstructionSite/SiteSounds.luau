--!strict
-- Sons do hit do martelo e da peça concluída, no local da obra.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ConstructionSiteConfig = require(ReplicatedStorage.Shared.ConstructionSiteConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)
local StudioSounds = require(script.Parent.Parent.Sound.StudioSounds)

local CONFIG = ConstructionSiteConfig.Sounds

type Emitter = { name: string, attachment: Attachment, sound: Sound }
type EmitterPool = ObjectPoolModule.ObjectPool<Emitter>

local emitterPools: { [string]: EmitterPool } = {}
-- Do mais antigo para o mais novo
local activeEmitters: { Emitter } = {}
-- Avisa uma vez só: são muitos hits, e o Output encheria enquanto o áudio não existir
local missingSounds: { [string]: true } = {}

local function releaseEmitter(emitter: Emitter)
	local index = table.find(activeEmitters, emitter)
	if not index then
		return
	end

	table.remove(activeEmitters, index)
	emitterPools[emitter.name]:Release(emitter)
end

local function createEmitterPool(name: string, template: Sound): EmitterPool
	local function createEmitter(): Emitter
		local sound = StudioSounds.clone(template)
		sound.RollOffMode = Enum.RollOffMode.Linear
		sound.RollOffMinDistance = CONFIG.MinDistance
		sound.RollOffMaxDistance = CONFIG.MaxDistance

		local emitter: Emitter =
			{ name = name, attachment = Instance.new("Attachment"), sound = sound }
		sound.Parent = emitter.attachment
		sound.Ended:Connect(function()
			releaseEmitter(emitter)
		end)

		return emitter
	end

	return ObjectPoolModule.new({
		Create = createEmitter,
		OnAcquire = function(emitter: Emitter)
			-- O Terrain serve de base para sons em um ponto do mundo, sem criar Parts
			emitter.attachment.Parent = workspace.Terrain
		end,
		OnRelease = function(emitter: Emitter)
			emitter.sound:Stop()
			emitter.attachment.Parent = nil
		end,
	})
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

	local pool = createEmitterPool(name, template)
	emitterPools[name] = pool

	return pool
end

local function isTooFar(position: Vector3): boolean
	local camera = workspace.CurrentCamera

	return camera ~= nil and (camera.CFrame.Position - position).Magnitude > CONFIG.MaxDistance
end

local function playAt(name: string, position: Vector3)
	if isTooFar(position) then
		return
	end

	local pool = findEmitterPool(name)
	if not pool then
		return
	end

	-- Um áudio que não carrega nunca dispara Ended: é aqui que o emissor dele volta ao pool
	if #activeEmitters >= CONFIG.MaxActive then
		releaseEmitter(activeEmitters[1])
	end

	local emitter = pool:Acquire()
	table.insert(activeEmitters, emitter)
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
