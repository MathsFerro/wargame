--!strict
-- Som de terra quebrada, tocado na posição do bloco: só quem está perto escuta.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BlockConfig = require(ReplicatedStorage.Shared.BlockConfig)
local ObjectPoolModule = require(ReplicatedStorage.Shared.Modules.ObjectPoolModule)

local settings = BlockConfig.DigSound

type Emitter = {
	attachment: Attachment,
	sound: Sound,
}

local emitterPool: ObjectPoolModule.ObjectPool<Emitter>

-- O som é montado no Studio e não vem do Rojo
local function findTemplate(): Sound?
	local sounds = ReplicatedStorage:FindFirstChild("Sounds")
	local template = sounds and sounds:FindFirstChild(settings.Name)

	return if template and template:IsA("Sound") then template else nil
end

local function createEmitter(): Emitter
	local attachment = Instance.new("Attachment")
	local sound = (findTemplate() :: Sound):Clone()
	sound.Looped = false
	sound.RollOffMode = Enum.RollOffMode.Linear
	sound.RollOffMinDistance = settings.MinDistance
	sound.RollOffMaxDistance = settings.MaxDistance
	sound.Parent = attachment

	local emitter = { attachment = attachment, sound = sound }
	sound.Ended:Connect(function()
		emitterPool:Release(emitter)
	end)

	return emitter
end

emitterPool = ObjectPoolModule.new({
	Create = createEmitter,
	OnAcquire = function(emitter: Emitter)
		-- O Terrain serve de base para sons em um ponto do mundo, sem criar Parts
		emitter.attachment.Parent = workspace.Terrain
	end,
	OnRelease = function(emitter: Emitter)
		emitter.attachment.Parent = nil
	end,
})

local BlockBreakSound = {}

function BlockBreakSound.play(position: Vector3)
	if not findTemplate() then
		warn(`ReplicatedStorage.Sounds.{settings.Name} não encontrado`)
		return
	end

	local emitter = emitterPool:Acquire()
	emitter.attachment.WorldPosition = position
	emitter.sound:Play()
end

return table.freeze(BlockBreakSound)
